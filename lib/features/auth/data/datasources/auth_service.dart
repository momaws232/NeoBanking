import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/supabase_config.dart';
import '../models/user_model.dart';

/// Authentication service handling Supabase Auth operations
/// Supports hybrid login with Email OR 14-digit Egyptian National ID
class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  /// Get current user
  User? get currentUser => _supabase.auth.currentUser;

  /// Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// Sign in with email or National ID and password
  /// 
  /// If [credential] is a 14-digit number, looks up email from national_id_lookup table.
  /// Otherwise, treats it as an email.
  Future<AuthResponse> signIn({
    required String credential,
    required String password,
  }) async {
    String email = credential;

    // Check if credential is a National ID (14 digits)
    if (_isNationalId(credential)) {
      email = await _getEmailFromNationalId(credential);
    }

    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Register a new user with email, password, and National ID
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String nationalId,
    String? phoneNumber,
  }) async {
    // 1. Create auth user
    final authResponse = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'national_id': nationalId,
      },
    );

    if (authResponse.user == null) {
      throw Exception('Failed to create user');
    }

    final userId = authResponse.user!.id;

    // 2. Create user profile in users table
    await _supabase.from(SupabaseConfig.usersTable).insert({
      'id': userId,
      'email': email,
      'national_id': nationalId,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'balance': 0.0,
      'is_account_verified': false,
      'kyc_status': 'pending',
    });

    // 3. Create national_id_lookup entry for hybrid login
    await _supabase.from(SupabaseConfig.nationalIdLookupTable).insert({
      'national_id': nationalId,
      'email': email,
      'user_id': userId,
    });

    return authResponse;
  }

  /// Get user profile from database
  Future<UserModel?> getUserProfile(String userId) async {
    final response = await _supabase
        .from(SupabaseConfig.usersTable)
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromSupabase(response);
  }

  /// Stream user profile changes
  Stream<UserModel?> userProfileStream(String userId) {
    return _supabase
        .from(SupabaseConfig.usersTable)
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) {
          if (data.isEmpty) return null;
          return UserModel.fromSupabase(data.first);
        });
  }

  /// Mark user as KYC verified
  Future<void> verifyUserKYC(String userId) async {
    await _supabase.from(SupabaseConfig.usersTable).update({
      'is_account_verified': true,
      'kyc_status': 'verified',
    }).eq('id', userId);
  }

  /// Update user profile
  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    await _supabase
        .from(SupabaseConfig.usersTable)
        .update(data)
        .eq('id', userId);
  }

  /// Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  /// Delete user account
  Future<void> deleteAccount(String userId) async {
    // Delete from national_id_lookup
    await _supabase
        .from(SupabaseConfig.nationalIdLookupTable)
        .delete()
        .eq('user_id', userId);
    
    // Delete user profile
    await _supabase
        .from(SupabaseConfig.usersTable)
        .delete()
        .eq('id', userId);
  }

  // Helper: Check if credential is a National ID (14 digits)
  bool _isNationalId(String credential) {
    return RegExp(r'^\d{14}$').hasMatch(credential);
  }

  // Helper: Look up email from National ID
  Future<String> _getEmailFromNationalId(String nationalId) async {
    final response = await _supabase
        .from(SupabaseConfig.nationalIdLookupTable)
        .select('email')
        .eq('national_id', nationalId)
        .maybeSingle();

    if (response == null) {
      throw AuthException('No account found with this National ID');
    }

    return response['email'] as String;
  }

  /// Map Supabase auth errors to user-friendly messages
  static String getErrorMessage(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Invalid email/National ID or password';
        case 'Email not confirmed':
          return 'Please verify your email first';
        case 'User already registered':
          return 'An account with this email already exists';
        default:
          return error.message;
      }
    }
    return error.toString();
  }
}
