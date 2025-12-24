import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../shared/providers/supabase_providers.dart';
import '../../data/datasources/auth_service.dart';
import '../../data/models/user_model.dart';

/// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(supabaseClientProvider));
});

/// Stream of Supabase auth state changes
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseAuthProvider).onAuthStateChange;
});

/// Provider for current user profile
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  
  final authService = ref.watch(authServiceProvider);
  return authService.userProfileStream(user.id);
});

/// Provider to check if user needs KYC
final needsKycProvider = Provider<bool>((ref) {
  final profileAsync = ref.watch(userProfileProvider);
  return profileAsync.when(
    data: (profile) => profile?.needsKyc ?? false,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// Provider for balance visibility toggle
final balanceVisibleProvider = StateProvider<bool>((ref) => true);

/// Auth state notifier for handling login/signup/signout actions
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthService _authService;
  final Ref _ref;

  AuthNotifier(this._authService, this._ref) : super(const AsyncValue.data(null));

  /// Sign in with email or National ID
  Future<bool> signIn({
    required String credential,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signIn(
        credential: credential,
        password: password,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(AuthService.getErrorMessage(e), st);
      return false;
    }
  }

  /// Sign up new user
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String nationalId,
    String? phoneNumber,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        nationalId: nationalId,
        phoneNumber: phoneNumber,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(AuthService.getErrorMessage(e), st);
      return false;
    }
  }

  /// Complete KYC verification
  Future<bool> completeKyc() async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('No user logged in');
      
      await _authService.verifyUserKYC(user.id);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
    }
  }

  /// Get error message
  String? get errorMessage {
    return state.when(
      data: (_) => null,
      loading: () => null,
      error: (error, _) => error.toString(),
    );
  }

  /// Check if loading
  bool get isLoading => state.isLoading;
}

/// Provider for AuthNotifier
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref,
  );
});
