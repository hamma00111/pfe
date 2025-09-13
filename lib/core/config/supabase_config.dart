import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://yjcopixznzprehftnymq.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlqY29waXh6bnpwcmVoZnRueW1xIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTMxNzgxNjYsImV4cCI6MjA2ODc1NDE2Nn0.BhLKrFyMmKtmpHuoCdlJ_coTo8HQuPKcNj_UGhHIXOA';

  ///  Initialisation de Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  /// Accès direct au client Supabase
  static SupabaseClient get client => Supabase.instance.client;
}
