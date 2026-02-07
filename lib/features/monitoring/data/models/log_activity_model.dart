import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

enum LogOperation {
  insert,
  update,
  delete,
  approve,
  reject,
  return_,
  system,
  login,
  logout,
}

class LogActivity extends Equatable {
  final String id;
  final DateTime eventTime;
  final String? userId;
  final String? userRole;
  final String tableName;
  final String recordId;
  final LogOperation operation;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final String? ipAddress;
  final String? userAgent;
  final List<String>? changedColumns;
  final String? applicationName;
  final String? userEmail;
  final String? userName;

  const LogActivity({
    required this.id,
    required this.eventTime,
    this.userId,
    this.userRole,
    required this.tableName,
    required this.recordId,
    required this.operation,
    this.oldData,
    this.newData,
    this.ipAddress,
    this.userAgent,
    this.changedColumns,
    this.applicationName,
    this.userEmail,
    this.userName,
  });

  factory LogActivity.fromJson(Map<String, dynamic> json) {
    return LogActivity(
      id: json['id'].toString(),
      eventTime: DateTime.parse(json['event_time']),
      userId: json['user_id'],
      userRole: json['user_role'],
      tableName: json['table_name'],
      recordId: json['record_id']?.toString() ?? '',
      operation: _parseOperation(json['operation']),
      oldData: json['old_data'] != null
          ? Map<String, dynamic>.from(json['old_data'])
          : null,
      newData: json['new_data'] != null
          ? Map<String, dynamic>.from(json['new_data'])
          : null,
      ipAddress: json['ip_address'],
      userAgent: json['user_agent'],
      changedColumns: json['changed_columns'] != null
          ? List<String>.from(json['changed_columns'])
          : null,
      applicationName: json['application_name'],
      userEmail: json['user_email'],
      userName: json['user_name'],
    );
  }

  static LogOperation _parseOperation(String operation) {
    switch (operation.toLowerCase()) {
      case 'insert':
        return LogOperation.insert;
      case 'update':
        return LogOperation.update;
      case 'delete':
        return LogOperation.delete;
      case 'approve':
      case 'approve_peminjaman':
        return LogOperation.approve;
      case 'reject':
      case 'ditolak':
        return LogOperation.reject;
      case 'return':
      case 'pengembalian':
        return LogOperation.return_;
      case 'login':
        return LogOperation.login;
      case 'logout':
        return LogOperation.logout;
      case 'system':
        return LogOperation.system;
      default:
        return LogOperation.update;
    }
  }

  String get operationText {
    switch (operation) {
      case LogOperation.insert:
        return 'Tambah Data';
      case LogOperation.update:
        return 'Perbarui Data';
      case LogOperation.delete:
        return 'Hapus Data';
      case LogOperation.approve:
        return 'Persetujuan';
      case LogOperation.reject:
        return 'Penolakan';
      case LogOperation.return_:
        return 'Pengembalian';
      case LogOperation.login:
        return 'Login';
      case LogOperation.logout:
        return 'Logout';
      case LogOperation.system:
        return 'Sistem';
    }
  }

  String get operationIcon {
    switch (operation) {
      case LogOperation.insert:
        return '➕';
      case LogOperation.update:
        return '✏️';
      case LogOperation.delete:
        return '🗑️';
      case LogOperation.approve:
        return '✅';
      case LogOperation.reject:
        return '❌';
      case LogOperation.return_:
        return '↩️';
      case LogOperation.login:
        return '🔐';
      case LogOperation.logout:
        return '🚪';
      case LogOperation.system:
        return '⚙️';
    }
  }

  Color get operationColor {
    switch (operation) {
      case LogOperation.insert:
        return Colors.green;
      case LogOperation.update:
        return Colors.blue;
      case LogOperation.delete:
        return Colors.red;
      case LogOperation.approve:
        return Colors.green;
      case LogOperation.reject:
        return Colors.red;
      case LogOperation.return_:
        return Colors.orange;
      case LogOperation.login:
        return Colors.purple;
      case LogOperation.logout:
        return Colors.grey;
      case LogOperation.system:
        return Colors.deepPurple;
    }
  }

  String get tableDisplayName {
    switch (tableName) {
      case 'alat':
        return 'Alat';
      case 'peminjaman':
        return 'Peminjaman';
      case 'peminjaman_item':
        return 'Item Peminjaman';
      case 'pengembalian_item':
        return 'Pengembalian';
      case 'app_users':
        return 'Pengguna';
      case 'kategori_alat':
        return 'Kategori Alat';
      case 'sub_kategori_alat':
        return 'Sub Kategori';
      case 'denda_tarif':
        return 'Tarif Denda';
      case 'sistem_konfigurasi':
        return 'Konfigurasi Sistem';
      default:
        return tableName;
    }
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(eventTime);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return DateFormat('dd/MM/yy HH:mm').format(eventTime);
    }
  }

  String get detailedTime {
    return DateFormat('dd/MM/yyyy HH:mm:ss').format(eventTime);
  }

  String get userDisplayName {
    if (userName != null && userName!.isNotEmpty) {
      return userName!;
    }
    if (userEmail != null) {
      return userEmail!.split('@').first;
    }
    if (userRole == 'system') {
      return 'Sistem';
    }
    return 'User $userId';
  }

  String? get summary {
    if (operation == LogOperation.update && changedColumns != null) {
      return 'Mengubah kolom: ${changedColumns!.join(', ')}';
    }
    if (oldData != null && newData != null) {
      return 'Perubahan data';
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_time': eventTime.toIso8601String(),
      'user_id': userId,
      'user_role': userRole,
      'table_name': tableName,
      'record_id': recordId,
      'operation': operationText,
      'ip_address': ipAddress,
      'user_agent': userAgent,
      'user_display': userDisplayName,
      'formatted_time': formattedTime,
      'detailed_time': detailedTime,
      'summary': summary,
    };
  }

  @override
  List<Object?> get props => [
    id,
    eventTime,
    userId,
    tableName,
    recordId,
    operation,
  ];
}
