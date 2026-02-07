import 'package:equatable/equatable.dart';

enum UserRole { admin, petugas, peminjam, system }
enum UserStatus { aktif, tergantung, nonaktif }

class AppUser extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final UserStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id_user'] ?? json['id'],
      email: json['email'],
      displayName: json['display_name'] ?? '',
      role: _stringToRole(json['role']),
      status: _stringToStatus(json['status']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      deletedAt: json['deleted_at'] != null 
          ? DateTime.parse(json['deleted_at']) 
          : null,
    );
  }

  static UserRole _stringToRole(String role) {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'petugas':
        return UserRole.petugas;
      case 'system':
        return UserRole.system;
      default:
        return UserRole.peminjam;
    }
  }

  static UserStatus _stringToStatus(String status) {
    switch (status) {
      case 'tergantung':
        return UserStatus.tergantung;
      case 'nonaktif':
        return UserStatus.nonaktif;
      default:
        return UserStatus.aktif;
    }
  }

  String get roleString {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.petugas:
        return 'Petugas';
      case UserRole.system:
        return 'System';
      default:
        return 'Peminjam';
    }
  }

  bool get isActive => status == UserStatus.aktif;
  bool get isAdmin => role == UserRole.admin;
  bool get isPetugas => role == UserRole.petugas;
  bool get isPeminjam => role == UserRole.peminjam;

  @override
  List<Object?> get props => [
    id, 
    email, 
    displayName, 
    role, 
    status, 
    createdAt,
  ];
}