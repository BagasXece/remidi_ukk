import 'package:peminjaman_alat_app/features/persetujuan/data/models/persetujuan_model.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

class PersetujuanValidator {
  static String? validateAlasanPenolakan(String? alasan) {
    if (alasan == null || alasan.isEmpty) {
      return 'Alasan penolakan wajib diisi';
    }

    if (alasan.length < 10) {
      return 'Alasan penolakan minimal 10 karakter';
    }

    if (alasan.length > 500) {
      return 'Alasan penolakan maksimal 500 karakter';
    }

    return null;
  }

  static bool isPeminjamanValidForApproval(
    List<PeminjamanItemDetail> items,
    List<Map<String, dynamic>> unavailableAlat,
  ) {
    // Validasi 1: Semua alat harus tersedia
    if (unavailableAlat.isNotEmpty) {
      return false;
    }

    // Validasi 2: Tidak ada alat dengan status dipinjam/dikembalikan
    for (var item in items) {
      if (item.status != PeminjamanItemStatus.menunggu) {
        return false;
      }
    }

    // Validasi 3: Jatuh tempo harus di masa depan
    final now = DateTime.now();
    for (var item in items) {
      if (item.jatuhTempo.isBefore(now)) {
        return false;
      }
    }

    return true;
  }

  static bool canPeminjamanBeRejected(PeminjamanStatus status) {
    return status == PeminjamanStatus.menunggu;
  }

  static bool canPeminjamanBeApproved(PeminjamanStatus status) {
    return status == PeminjamanStatus.menunggu;
  }

  static bool canPeminjamanBeCancelled(PeminjamanStatus status) {
    return status == PeminjamanStatus.menunggu;
  }

  static String? validateJatuhTempo(DateTime jatuhTempo) {
    final now = DateTime.now();

    if (jatuhTempo.isBefore(now)) {
      return 'Jatuh tempo tidak boleh di masa lalu';
    }

    // Maksimal peminjaman 30 hari
    final maxDate = now.add(const Duration(days: 30));
    if (jatuhTempo.isAfter(maxDate)) {
      return 'Jatuh tempo maksimal 30 hari dari sekarang';
    }

    return null;
  }
}
