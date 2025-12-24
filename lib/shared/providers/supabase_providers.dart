import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Provider for Supabase client instance
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Provider for Supabase Auth instance
final supabaseAuthProvider = Provider<GoTrueClient>((ref) {
  return ref.watch(supabaseClientProvider).auth;
});

/// Stream of auth state changes
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseAuthProvider).onAuthStateChange;
});

/// Provider for current user - watches auth state to auto-update
final currentUserProvider = Provider<User?>((ref) {
  // Watch the auth state to trigger updates when user logs in/out
  final authState = ref.watch(authStateChangesProvider);
  
  // Return current user from auth state or from current session
  return authState.when(
    data: (state) => state.session?.user,
    loading: () => ref.read(supabaseAuthProvider).currentUser,
    error: (_, __) => ref.read(supabaseAuthProvider).currentUser,
  );
});
