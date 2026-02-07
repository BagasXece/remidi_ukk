import 'package:intl/intl.dart';

class LogFormatter {
  static String formatOperation(String operation) {
    switch (operation.toLowerCase()) {
      case 'insert':
        return 'Tambah Data';
      case 'update':
        return 'Perbarui Data';
      case 'delete':
        return 'Hapus Data';
      case 'approve':
        return 'Persetujuan';
      case 'reject':
        return 'Penolakan';
      case 'return':
        return 'Pengembalian';
      default:
        return operation;
    }
  }

  static String formatTable(String tableName) {
    switch (tableName.toLowerCase()) {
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
        return 'Kategori';
      case 'sub_kategori_alat':
        return 'Sub Kategori';
      case 'denda_tarif':
        return 'Tarif Denda';
      default:
        return tableName;
    }
  }

  static String formatDateTime(DateTime dateTime, {bool full = false}) {
    if (full) {
      return DateFormat('dd/MM/yyyy HH:mm:ss').format(dateTime);
    }
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }

  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} hari ${duration.inHours.remainder(24)} jam';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} jam ${duration.inMinutes.remainder(60)} menit';
    } else {
      return '${duration.inMinutes} menit';
    }
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
  }

  static String formatNumber(int number) {
    final formatter = NumberFormat('#,###');
    return formatter.format(number);
  }

  static String formatPercentage(double value) {
    return '${(value * 100).toStringAsFixed(1)}%';
  }

  static String truncateText(String text, {int maxLength = 50}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String maskSensitiveData(String data) {
    // Mask email addresses
    final emailRegex = RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}');
    var masked = data.replaceAllMapped(emailRegex, (match) {
      final email = match.group(0)!;
      final parts = email.split('@');
      if (parts[0].length > 2) {
        return '${parts[0].substring(0, 2)}***@${parts[1]}';
      }
      return '***@${parts[1]}';
    });

    // Mask IP addresses (optional)
    final ipRegex = RegExp(r'\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b');
    masked = masked.replaceAllMapped(ipRegex, (match) {
      final ip = match.group(0)!;
      final parts = ip.split('.');
      return '${parts[0]}.${parts[1]}.***.***';
    });

    return masked;
  }
}