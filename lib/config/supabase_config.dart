import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    await dotenv.load(fileName: ".env");

    await Supabase.initialize(
      url: dotenv.get('SUPABASE_URL'),
      anonKey: dotenv.get('SUPABASE_ANON_KEY'),
      debug: true,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static Future<String?> getSessionToken() async {
    final session = Supabase.instance.client.auth.currentSession;
    return session?.accessToken;
  }
}
