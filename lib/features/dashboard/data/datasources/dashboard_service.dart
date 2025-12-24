import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/card_model.dart';
import '../models/transaction_model.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../../core/config/supabase_config.dart';

/// Dashboard service for fetching user data from Supabase
class DashboardService {
  final SupabaseClient _supabase;

  DashboardService(this._supabase);

  /// Get user's cards
  Future<List<CardModel>> getUserCards(String userId) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.cardsTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((data) => CardModel.fromSupabase(data))
          .toList();
    } catch (e) {
      print('Error fetching cards: $e');
      return [];
    }
  }

  /// Get user's transactions
  Future<List<TransactionModel>> getUserTransactions(String userId, {int limit = 10}) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.transactionsTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((data) => TransactionModel.fromSupabase(data))
          .toList();
    } catch (e) {
      print('Error fetching transactions: $e');
      return [];
    }
  }

  /// Get user profile with balance
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromSupabase(response);
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  /// Get spending by category
  Future<Map<SpendingCategory, double>> getCategorySpending(String userId) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.transactionsTable)
          .select('category, amount')
          .eq('user_id', userId)
          .eq('type', 'debit');

      Map<SpendingCategory, double> spending = {};
      for (final row in response) {
        final categoryStr = row['category'] as String? ?? 'other';
        final category = SpendingCategory.values.firstWhere(
          (e) => e.name == categoryStr,
          orElse: () => SpendingCategory.other,
        );
        final amount = (row['amount'] as num?)?.toDouble() ?? 0.0;
        spending[category] = (spending[category] ?? 0.0) + amount;
      }
      return spending;
    } catch (e) {
      print('Error fetching spending: $e');
      return {};
    }
  }

  /// Calculate income and expenses
  Future<Map<String, double>> getIncomeExpenses(String userId) async {
    try {
      final transactions = await getUserTransactions(userId, limit: 100);
      
      double income = 0;
      double expenses = 0;
      
      for (final tx in transactions) {
        if (tx.type == TransactionType.credit) {
          income += tx.amount;
        } else {
          expenses += tx.amount;
        }
      }
      
      return {'income': income, 'expenses': expenses};
    } catch (e) {
      print('Error calculating income/expenses: $e');
      return {'income': 0.0, 'expenses': 0.0};
    }
  }

  /// Add a new card
  Future<CardModel?> addCard({
    required String userId,
    required String cardNumber,
    required String cardholderName,
    required String expiryDate,
  }) async {
    try {
      final cardType = CardModel.detectCardType(cardNumber);
      final response = await _supabase
          .from(SupabaseConfig.cardsTable)
          .insert({
            'user_id': userId,
            'card_type': cardType,
            'card_number': cardNumber,
            'cardholder_name': cardholderName,
            'expiry_date': expiryDate,
            'is_default': false,
          })
          .select()
          .single();

      return CardModel.fromSupabase(response);
    } catch (e) {
      print('Error adding card: $e');
      return null;
    }
  }

  /// Add a new transaction
  Future<TransactionModel?> addTransaction({
    required String userId,
    required TransactionType type,
    required SpendingCategory category,
    required double amount,
    String? merchantName,
    String? description,
  }) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.transactionsTable)
          .insert({
            'user_id': userId,
            'type': type.name,
            'category': category.name,
            'amount': amount,
            'merchant_name': merchantName,
            'description': description,
            'status': 'completed',
          })
          .select()
          .single();

      return TransactionModel.fromSupabase(response);
    } catch (e) {
      print('Error adding transaction: $e');
      return null;
    }
  }

  /// Update user balance
  Future<bool> updateBalance(String userId, double newBalance) async {
    try {
      await _supabase
          .from(SupabaseConfig.usersTable)
          .update({'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error updating balance: $e');
      return false;
    }
  }

  /// Perform a transaction (atomic-ish balance update + transaction record)
  Future<bool> performTransaction({
    required String userId,
    required TransactionType type,
    required SpendingCategory category,
    required double amount,
    String? merchantName,
    String? description,
    required double currentBalance,
  }) async {
    try {
      // 1. Calculate new balance
      final newBalance = type == TransactionType.credit 
          ? currentBalance + amount 
          : currentBalance - amount;

      if (newBalance < 0 && type == TransactionType.debit) {
        throw Exception('Insufficient balance');
      }

      // 2. Update balance in users table
      final balanceUpdated = await updateBalance(userId, newBalance);
      if (!balanceUpdated) throw Exception('Failed to update balance');

      // 3. Add transaction record
      final transaction = await addTransaction(
        userId: userId,
        type: type,
        category: category,
        amount: amount,
        merchantName: merchantName,
        description: description,
      );

      return transaction != null;
    } catch (e) {
      print('Transaction failed: $e');
      return false;
    }
  }

  /// Search for a user by email or National ID (for Send Money)
  Future<UserModel?> findUserByCredential(String credential) async {
    try {
      // Check if it's national ID (14 digits)
      final isNationalId = RegExp(r'^\d{14}$').hasMatch(credential);
      
      // Step 1: Find the user ID from the lookup table (usually more permissive RLS)
      final lookupResponse = await _supabase
          .from(SupabaseConfig.nationalIdLookupTable)
          .select('user_id')
          .eq(isNationalId ? 'national_id' : 'email', credential)
          .maybeSingle();

      if (lookupResponse == null) return null;
      final userId = lookupResponse['user_id'] as String;
      final email = lookupResponse['email'] as String? ?? (isNationalId ? '' : credential);
      final nationalId = lookupResponse['national_id'] as String? ?? (isNationalId ? credential : null);
      
      // Step 2: Try to fetch the full profile using the user ID
      // If RLS blocks this, we construct a partial model from the lookup data
      try {
        final profile = await getUserProfile(userId);
        if (profile != null) return profile;
      } catch (e) {
        print('Could not fetch full profile (likely RLS), using fallback: $e');
      }

      // Fallback: Return partial user model so transaction can proceed
      return UserModel(
        uid: userId,
        email: email,
        nationalId: nationalId,
        fullName: 'Verified User', // We don't have the name if RLS blocks us
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('Error finding user: $e');
      return null;
    }
  }

  /// Perform secure atomic transfer (RPC)
  Future<bool> transferMoney({
    required String recipientId,
    required double amount,
    required SpendingCategory category,
    String? description,
  }) async {
    try {
      final success = await _supabase.rpc<bool>('transfer_money', params: {
        'recipient_id': recipientId,
        'amount': amount,
        'param_category': category.name,
        'param_description': description ?? '',
      });
      return success;
    } catch (e) {
      print('Transfer RPC failed: $e');
      throw Exception('Transfer failed: ${e.toString()}');
    }
  }

  /// Update user profile
  Future<void> updateProfile(String userId, {String? fullName}) async {
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (fullName != null) updates['full_name'] = fullName;

    await _supabase
        .from(SupabaseConfig.usersTable)
        .update(updates)
        .eq('id', userId);
  }
}
