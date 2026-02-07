class PeminjamanValidator {
  static String? validateTanggalMulai(DateTime? tanggalMulai) {
    if (tanggalMulai == null) {
      return 'Tanggal mulai harus diisi';
    }
    
    if (tanggalMulai.isBefore(DateTime.now())) {
      return 'Tanggal mulai tidak boleh di masa lalu';
    }
    
    return null;
  }

  static String? validateTanggalKembali(
    DateTime? tanggalKembali,
    DateTime? tanggalMulai,
  ) {
    if (tanggalKembali == null) {
      return 'Tanggal kembali harus diisi';
    }
    
    if (tanggalMulai != null && tanggalKembali.isBefore(tanggalMulai)) {
      return 'Tanggal kembali harus setelah tanggal mulai';
    }
    
    if (tanggalKembali.isBefore(DateTime.now())) {
      return 'Tanggal kembali tidak boleh di masa lalu';
    }
    
    return null;
  }

  static String? validateDurasi(
    DateTime tanggalMulai,
    DateTime tanggalKembali,
    int maxDurasi,
  ) {
    final durasi = tanggalKembali.difference(tanggalMulai).inDays;
    
    if (durasi < 1) {
      return 'Durasi peminjaman minimal 1 hari';
    }
    
    if (durasi > maxDurasi) {
      return 'Durasi peminjaman maksimal $maxDurasi hari';
    }
    
    return null;
  }

  static String? validateAlat(Object? alat) {
    if (alat == null) {
      return 'Pilih alat yang akan dipinjam';
    }
    return null;
  }
}