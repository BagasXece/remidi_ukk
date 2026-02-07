import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<AppUser>> getUsers();
  Future<void> createUser(AppUser user, String password);
  Future<void> updateUser(AppUser user);
  Future<void> deleteUser(String id);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final SupabaseClient supabaseClient;

  UserRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<AppUser>> getUsers() async {
    final response = await supabaseClient
        .from('app_users')
        .select()
        .filter('deleted_at', 'is', null)
        .order('created_at', ascending: false);

    return (response as List).map((json) => AppUser.fromJson(json)).toList();
  }

  @override
  Future<void> createUser(AppUser user, String password) async {
    final response = await supabaseClient.functions.invoke(
      'create-user',
      body: {
        'email': user.email,
        'password': password,
        'display_name': user.displayName,
        'role': user.role.name,
      },
    );

    if (response.status != 200 && response.status != 201) {
      final errorBody = response.data;
      throw Exception(errorBody['message'] ?? 'Gagal membuat user');
    }
  }

  @override
  Future<void> updateUser(AppUser user) async {
    final response = await supabaseClient.functions.invoke(
      'update-user',
      body: {
        'user_id': user.id,
        'updates': {
          'display_name': user.displayName,
          'role': user.role.name,
          'status': user.status.name,
        },
      },
    );

    if (response.status != 200) {
      final errorBody = response.data;
      throw Exception(errorBody['message'] ?? 'Gagal mengupdate user');
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    final response = await supabaseClient.functions.invoke(
      'delete-user',
      body: {'user_id': id},
    );

    if (response.status != 200) {
      final errorBody = response.data;
      throw Exception(errorBody['message'] ?? 'Gagal menghapus user');
    }
  }
}
