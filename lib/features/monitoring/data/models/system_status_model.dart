import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SystemStatus extends Equatable {
  final int totalAlat;
  final int alatTersedia;
  final int alatDipesan;
  final int alatDipinjam;
  final int alatRusak;
  final int alatHilang;
  final int peminjamanMenunggu;
  final int peminjamanAktif;
  final int peminjamanDitolak30hari;
  final int peminjamanDibatalkan30hari;
  final int keterlambatanAktif;
  final int totalDenda30hari;
  final int userAktif;
  final int userTergantung;
  final int userNonaktif;
  final int configTier1Hari;
  final int configMaxPerpanjangan;
  final DateTime tanggalLaporan;
  final DateTime waktuGenerate;
  final int seqPeminjamanCounter;
  final double systemHealthScore;

  const SystemStatus({
    required this.totalAlat,
    required this.alatTersedia,
    required this.alatDipesan,
    required this.alatDipinjam,
    required this.alatRusak,
    required this.alatHilang,
    required this.peminjamanMenunggu,
    required this.peminjamanAktif,
    required this.peminjamanDitolak30hari,
    required this.peminjamanDibatalkan30hari,
    required this.keterlambatanAktif,
    required this.totalDenda30hari,
    required this.userAktif,
    required this.userTergantung,
    required this.userNonaktif,
    required this.configTier1Hari,
    required this.configMaxPerpanjangan,
    required this.tanggalLaporan,
    required this.waktuGenerate,
    required this.seqPeminjamanCounter,
    this.systemHealthScore = 100.0,
  });

  factory SystemStatus.fromJson(Map<String, dynamic> json) {
    return SystemStatus(
      totalAlat: (json['total_alat'] ?? 0) as int,
      alatTersedia: (json['alat_tersedia'] ?? 0) as int,
      alatDipesan: (json['alat_dipesan'] ?? 0) as int,
      alatDipinjam: (json['alat_dipinjam'] ?? 0) as int,
      alatRusak: (json['alat_rusak'] ?? 0) as int,
      alatHilang: (json['alat_hilang'] ?? 0) as int,
      peminjamanMenunggu: (json['peminjaman_menunggu'] ?? 0) as int,
      peminjamanAktif: (json['peminjaman_aktif'] ?? 0) as int,
      peminjamanDitolak30hari: (json['peminjaman_ditolak_30hari'] ?? 0) as int,
      peminjamanDibatalkan30hari:
          (json['peminjaman_dibatalkan_30hari'] ?? 0) as int,
      keterlambatanAktif: (json['keterlambatan_aktif'] ?? 0) as int,
      totalDenda30hari: (json['total_denda_30hari'] ?? 0) as int,
      userAktif: (json['user_aktif'] ?? 0) as int,
      userTergantung: (json['user_tergantung'] ?? 0) as int,
      userNonaktif: (json['user_nonaktif'] ?? 0) as int,
      configTier1Hari: (json['config_tier1_hari'] ?? 3) as int,
      configMaxPerpanjangan: (json['config_max_perpanjangan'] ?? 3) as int,
      tanggalLaporan: DateTime.parse(
        json['tanggal_laporan'] ?? DateTime.now().toIso8601String(),
      ),
      waktuGenerate: DateTime.parse(
        json['waktu_generate'] ?? DateTime.now().toIso8601String(),
      ),
      seqPeminjamanCounter: (json['seq_peminjaman_counter'] ?? 0) as int,
      systemHealthScore: _calculateHealthScore(json),
    );
  }

  static double _calculateHealthScore(Map<String, dynamic> json) {
    int score = 100;

    // Kurangi score berdasarkan masalah
    if ((json['alat_rusak'] ?? 0) > 0) {
      score -= (json['alat_rusak'] as int) * 2;
    }
    if ((json['alat_hilang'] ?? 0) > 0) {
      score -= (json['alat_hilang'] as int) * 5;
    }
    if ((json['keterlambatan_aktif'] ?? 0) > 0) {
      score -= (json['keterlambatan_aktif'] as int) * 3;
    }
    if ((json['user_nonaktif'] ?? 0) > 0) {
      score -= (json['user_nonaktif'] as int);
    }

    return score.clamp(0, 100).toDouble();
  }

  Map<String, dynamic> toStatsMap() {
    return {
      'alat_total': totalAlat,
      'alat_tersedia': alatTersedia,
      'alat_dipinjam': alatDipinjam,
      'alat_rusak_hilang': alatRusak + alatHilang,
      'peminjaman_aktif': peminjamanAktif,
      'peminjaman_menunggu': peminjamanMenunggu,
      'keterlambatan': keterlambatanAktif,
      'denda_30hari': totalDenda30hari,
      'user_aktif': userAktif,
      'health_score': systemHealthScore,
    };
  }

  String get formattedWaktuGenerate {
    return DateFormat('dd/MM/yyyy HH:mm:ss').format(waktuGenerate);
  }

  double get alatUtilizationRate {
    if (totalAlat == 0) return 0.0;
    return ((alatDipesan + alatDipinjam) / totalAlat * 100);
  }

  double get peminjamanApprovalRate {
    final totalProcessed =
        peminjamanAktif + peminjamanDitolak30hari + peminjamanDibatalkan30hari;
    if (totalProcessed == 0) return 0.0;
    return (peminjamanAktif / totalProcessed * 100);
  }

  String get healthStatus {
    if (systemHealthScore >= 90) return 'Sangat Baik';
    if (systemHealthScore >= 80) return 'Baik';
    if (systemHealthScore >= 70) return 'Cukup';
    if (systemHealthScore >= 60) return 'Perhatian';
    return 'Kritis';
  }

  Color get healthColor {
    if (systemHealthScore >= 90) return Colors.green;
    if (systemHealthScore >= 80) return Colors.lightGreen;
    if (systemHealthScore >= 70) return Colors.yellow;
    if (systemHealthScore >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  List<Object?> get props => [
    totalAlat,
    alatTersedia,
    alatDipinjam,
    waktuGenerate,
  ];
}
