import 'package:flutter/material.dart';

enum PeminjamanStatus {
  menunggu,
  disetujui,
  ditolak,
  dibatalkan,
  selesai;

  String get displayName {
    switch (this) {
      case PeminjamanStatus.menunggu:
        return 'Menunggu';
      case PeminjamanStatus.disetujui:
        return 'Disetujui';
      case PeminjamanStatus.ditolak:
        return 'Ditolak';
      case PeminjamanStatus.dibatalkan:
        return 'Dibatalkan';
      case PeminjamanStatus.selesai:
        return 'Selesai';
    }
  }

  Color get color {
    switch (this) {
      case PeminjamanStatus.menunggu:
        return Colors.orange;
      case PeminjamanStatus.disetujui:
        return Colors.green;
      case PeminjamanStatus.ditolak:
        return Colors.red;
      case PeminjamanStatus.dibatalkan:
        return Colors.grey;
      case PeminjamanStatus.selesai:
        return Colors.blue;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case PeminjamanStatus.menunggu:
        return Colors.orange.shade50;
      case PeminjamanStatus.disetujui:
        return Colors.green.shade50;
      case PeminjamanStatus.ditolak:
        return Colors.red.shade50;
      case PeminjamanStatus.dibatalkan:
        return Colors.grey.shade50;
      case PeminjamanStatus.selesai:
        return Colors.blue.shade50;
    }
  }

  bool get canEdit => this == PeminjamanStatus.menunggu;
  bool get canDelete => this == PeminjamanStatus.menunggu;
  bool get canApprove => this == PeminjamanStatus.menunggu;
  bool get canReject => this == PeminjamanStatus.menunggu;
  bool get canCancel =>
      this == PeminjamanStatus.menunggu || this == PeminjamanStatus.disetujui;
  bool get canComplete => this == PeminjamanStatus.disetujui;
  bool get canUpdateStatus =>
      this != PeminjamanStatus.selesai &&
      this != PeminjamanStatus.dibatalkan &&
      this != PeminjamanStatus.ditolak;

  IconData get icon {
    switch (this) {
      case PeminjamanStatus.menunggu:
        return Icons.timer_outlined;
      case PeminjamanStatus.disetujui:
        return Icons.check_circle_outline_rounded;
      case PeminjamanStatus.ditolak:
        return Icons.cancel_outlined;
      case PeminjamanStatus.dibatalkan:
        return Icons.remove_circle_outline_rounded;
      case PeminjamanStatus.selesai:
        return Icons.assignment_turned_in_outlined;
    }
  }
}

enum PeminjamanItemStatus {
  menunggu,
  dipinjam,
  dikembalikan,
  dibatalkan;

  String get displayName {
    switch (this) {
      case PeminjamanItemStatus.menunggu:
        return 'Menunggu';
      case PeminjamanItemStatus.dipinjam:
        return 'Dipinjam';
      case PeminjamanItemStatus.dikembalikan:
        return 'Dikembalikan';
      case PeminjamanItemStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }

  Color get color {
    switch (this) {
      case PeminjamanItemStatus.menunggu:
        return Colors.orange;
      case PeminjamanItemStatus.dipinjam:
        return Colors.blue;
      case PeminjamanItemStatus.dikembalikan:
        return Colors.green;
      case PeminjamanItemStatus.dibatalkan:
        return Colors.red;
    }
  }
}
