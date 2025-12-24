import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/supabase_providers.dart';
import '../../data/datasources/dashboard_service.dart';
import '../../data/models/card_model.dart';
import '../../data/models/transaction_model.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import 'dart:ui';

/// Provider for DashboardService
final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(ref.watch(supabaseClientProvider));
});

/// Provider for user's cards
final userCardsProvider = FutureProvider<List<CardModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  
  final service = ref.watch(dashboardServiceProvider);
  return service.getUserCards(user.id);
});

/// Provider for user's transactions (Recent - limit 10)
final userTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  
  final service = ref.watch(dashboardServiceProvider);
  return service.getUserTransactions(user.id, limit: 10);
});

/// Provider for full transaction history (limit 100)
final fullTransactionHistoryProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  
  final service = ref.watch(dashboardServiceProvider);
  return service.getUserTransactions(user.id, limit: 100);
});

/// Provider for user profile with balance - uses stream for real-time updates
final dashboardUserProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  
  final supabase = ref.watch(supabaseClientProvider);
  
  // Use Supabase stream for real-time updates
  return supabase
      .from('users')
      .stream(primaryKey: ['id'])
      .eq('id', user.id)
      .map((data) {
        if (data.isEmpty) return null;
        return UserModel.fromSupabase(data.first);
      });
});

/// Provider for category spending
final categorySpendingProvider = FutureProvider<Map<SpendingCategory, double>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return {};
  
  final service = ref.watch(dashboardServiceProvider);
  return service.getCategorySpending(user.id);
});

/// Provider for income and expenses
final incomeExpensesProvider = FutureProvider<Map<String, double>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return {'income': 0.0, 'expenses': 0.0};
  
  final service = ref.watch(dashboardServiceProvider);
  return service.getIncomeExpenses(user.id);
});

/// Auth state notifier for handling transactions
class TransactionNotifier extends StateNotifier<AsyncValue<void>> {
  final DashboardService _service;
  final Ref _ref;

  TransactionNotifier(this._service, this._ref) : super(const AsyncValue.data(null));

  Future<bool> sendMoney({
    required String recipientCredential,
    required double amount,
    required SpendingCategory category,
    String? description,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('User not logged in');

      // 1. Get current balance from profile
      final profile = await _service.getUserProfile(user.id);
      if (profile == null) throw Exception('Could not fetch profile');

      // 2. Find recipient
      final recipient = await _service.findUserByCredential(recipientCredential);
      if (recipient == null) throw Exception('Recipient not found. Check the ID or Email.');
      if (recipient.uid == user.id) {
        throw Exception('Cannot send money to yourself. This ID (${recipient.nationalId}) belongs to your profile (${recipient.fullName}).');
      }

      // 3. Perform secure atomic transfer via RPC
      // This happens on the server side, so no RLS issues with updating other users.
      final success = await _service.transferMoney(
        recipientId: recipient.uid,
        amount: amount,
        category: category,
        description: description,
      );

      if (!success) throw Exception('Transaction failed');

      _ref.read(notificationsProvider.notifier).addNotification(
        title: 'Money Sent',
        message: 'Successfully sent ${amount.toStringAsFixed(2)} EGP to recipient.',
      );
      
      state = const AsyncValue.data(null);
      _invalidateProviders();
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return false;
    }
  }

  Future<bool> topUp({
    required double amount,
    required String cardId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('User not logged in');

      final profile = await _service.getUserProfile(user.id);
      if (profile == null) throw Exception('Could not fetch profile');

      final success = await _service.performTransaction(
        userId: user.id,
        type: TransactionType.credit,
        category: SpendingCategory.other,
        amount: amount,
        merchantName: 'Card Top-up',
        currentBalance: profile.balance,
      );

      if (!success) throw Exception('Top-up failed');

      _ref.read(notificationsProvider.notifier).addNotification(
        title: 'Top Up Successful',
        message: 'Added ${amount.toStringAsFixed(2)} EGP to your balance.',
      );

      state = const AsyncValue.data(null);
      _invalidateProviders();
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return false;
    }
  }

  Future<bool> recordExpense({
    required String merchantName,
    required double amount,
    required SpendingCategory category,
    String? description,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('User not logged in');

      final profile = await _service.getUserProfile(user.id);
      if (profile == null) throw Exception('Could not fetch profile');

      if (profile.balance < amount) throw Exception('Insufficient balance');

      final success = await _service.performTransaction(
        userId: user.id,
        type: TransactionType.debit,
        category: category,
        amount: amount,
        merchantName: merchantName,
        description: description,
        currentBalance: profile.balance,
      );

      if (!success) throw Exception('Failed to record expense');

      _ref.read(notificationsProvider.notifier).addNotification(
        title: 'Expense Recorded',
        message: 'Recorded $merchantName expense of ${amount.toStringAsFixed(2)} EGP.',
      );

      state = const AsyncValue.data(null);
      _invalidateProviders();
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return false;
    }
  }

  void _invalidateProviders() {
    _ref.invalidate(dashboardUserProvider);
    _ref.invalidate(userTransactionsProvider);
    _ref.invalidate(incomeExpensesProvider);
    _ref.invalidate(categorySpendingProvider);
  }

  Future<bool> updateProfile({required String fullName}) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('User not logged in');

      await _service.updateProfile(user.id, fullName: fullName);
      
      _ref.read(notificationsProvider.notifier).addNotification(
        title: 'Profile Updated',
        message: 'Your profile information has been successfully updated.',
      );

      state = const AsyncValue.data(null);
      // Invalidate profile to show new name immediately
      _ref.invalidate(dashboardUserProvider);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return false;
    }
  }
}

final transactionNotifierProvider = StateNotifierProvider<TransactionNotifier, AsyncValue<void>>((ref) {
  return TransactionNotifier(ref.watch(dashboardServiceProvider), ref);
});
