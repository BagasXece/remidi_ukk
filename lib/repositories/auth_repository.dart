import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../config/supabase_config.dart';

class AuthRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  Future<AppUser> login(String email, String password) async {
    try {
      // 1. Login ke Supabase Auth
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed: User not found');
      }

      // 2. Ambil data user dari tabel app_users
      final userData = await _supabase
          .from('app_users')
          .select()
          .eq('id_user', response.user!.id)
          .single()
          .timeout(const Duration(seconds: 10));

      // 3. Validasi status user
      final appUser = AppUser.fromJson(userData);

      if (!appUser.isActive) {
        await _supabase.auth.signOut();
        throw Exception('Akun tidak aktif. Status: ${appUser.status}');
      }

      // 4. Set session context untuk trigger
      // DISABLED: Database function 'set_config' not implemented yet
      // await _setSessionContext(appUser);

      return appUser;
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } on AuthException catch (e) {
      throw Exception('Authentication error: ${e.message}');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<AppUser?> getCurrentUser() async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) return null;

      final userData = await _supabase
          .from('app_users')
          .select()
          .eq('id_user', currentUser.id)
          .single();

      return AppUser.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final session = _supabase.auth.currentSession;
    return session != null;
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}
