class AppConstants {
  static const String appName = 'Sistem Peminjaman Alat';
  static const String supabaseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'your-anon-key-here';
  
  // API Endpoints
  static const String createUserEndpoint = '/functions/v1/create-user';
  static const String updateUserEndpoint = '/functions/v1/update-user';
  static const String deleteUserEndpoint = '/functions/v1/delete-user';
  
  // SharedPreferences keys
  static const String prefUserId = 'user_id';
  static const String prefUserEmail = 'user_email';
  static const String prefUserDisplayName = 'user_display_name';
  static const String prefUserRole = 'user_role';
  static const String prefUserStatus = 'user_status';
  static const String prefLastLogin = 'last_login';
  
  // Validation messages
  static const String emailRequired = 'Email wajib diisi';
  static const String emailInvalid = 'Format email tidak valid';
  static const String passwordRequired = 'Password wajib diisi';
  static const String passwordMinLength = 'Password minimal 6 karakter';
  static const String fieldRequired = 'Field ini wajib diisi';
  
  // Error messages
  static const String networkError = 'Koneksi jaringan bermasalah';
  static const String serverError = 'Terjadi kesalahan pada server';
  static const String authError = 'Autentikasi gagal';
  static const String sessionExpired = 'Sesi telah berakhir';
  
  // Success messages
  static const String loginSuccess = 'Login berhasil';
  static const String logoutSuccess = 'Logout berhasil';
  static const String updateSuccess = 'Update berhasil';
}