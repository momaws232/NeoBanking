/// Supabase Configuration for NeoBank App
/// Project: NeoBanking (wlzwymoulanghqudohry)

class SupabaseConfig {
  SupabaseConfig._();

  /// Supabase project URL
  static const String supabaseUrl = 'https://wlzwymoulanghqudohry.supabase.co';

  /// Supabase anon (public) key
  static const String supabaseAnonKey = 
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Indsend5bW91bGFuZ2hxdWRvaHJ5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1NzEzODcsImV4cCI6MjA4MjE0NzM4N30.R1UF6WdoLFQ8JvyCAta30wXbvnVi9pGkDyvDAY4Op5Q';

  /// Database table names
  static const String usersTable = 'users';
  static const String nationalIdLookupTable = 'national_id_lookup';
  static const String cardsTable = 'cards';
  static const String transactionsTable = 'transactions';
  static const String budgetsTable = 'budgets';
}
