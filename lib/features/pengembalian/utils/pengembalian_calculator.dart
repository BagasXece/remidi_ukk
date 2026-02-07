import 'package:flutter/material.dart';

class PengembalianCalculator {
  static int calculateTerlambatDays(DateTime jatuhTempo, DateTime waktuKembali) {
    if (waktuKembali.isBefore(jatuhTempo) || 
        waktuKembali.isAtSameMomentAs(jatuhTempo)) {
      return 0;
    }
    
    final difference = waktuKembali.difference(jatuhTempo);
    return difference.inDays + (difference.inHours % 24 > 0 ? 1 : 0); // Ceil
  }

  static bool isValidReturnDate(DateTime waktuKembali) {
    final now = DateTime.now();
    final maxFuture = now.add(const Duration(hours: 1)); // Max 1 jam di masa depan
    
    return !waktuKembali.isAfter(maxFuture);
  }

  static bool canReturnItem(bool isDipinjam, DateTime? waktuKembali) {
    if (!isDipinjam) return false;
    if (waktuKembali == null) return true;
    
    return isValidReturnDate(waktuKembali);
  }

  static String formatCurrency(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  static String getDendaDescription(int dendaTerlambat, int dendaKondisi) {
    if (dendaTerlambat > 0 && dendaKondisi > 0) {
      return 'Kombinasi keterlambatan dan kerusakan/hilang';
    } else if (dendaTerlambat > 0) {
      return 'Keterlambatan pengembalian';
    } else if (dendaKondisi > 0) {
      return 'Kerusakan/hilang alat';
    } else {
      return 'Tidak ada denda';
    }
  }

  static Color getDendaColor(int totalDenda) {
    if (totalDenda == 0) return Colors.green;
    if (totalDenda <= 50000) return Colors.orange;
    return Colors.red;
  }
}