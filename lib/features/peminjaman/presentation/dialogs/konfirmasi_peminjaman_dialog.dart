import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';

class KonfirmasiPeminjamanDialog extends StatelessWidget {
  final Alat alat;
  final DateTime tanggalMulai;
  final DateTime tanggalKembali;
  final String alasan;
  final VoidCallback onConfirm;

  const KonfirmasiPeminjamanDialog({
    Key? key,
    required this.alat,
    required this.tanggalMulai,
    required this.tanggalKembali,
    required this.alasan,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy');
    final durasi = tanggalKembali.difference(tanggalMulai).inDays;

    return AlertDialog(
      title: const Text('Konfirmasi Peminjaman'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Harap periksa data peminjaman sebelum mengajukan:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            
            // Alat
            _buildDetailRow('Alat', alat.nama),
            _buildDetailRow('Kode', alat.kode),
            const Divider(),
            
            // Tanggal
            _buildDetailRow('Tanggal Mulai', dateFormat.format(tanggalMulai)),
            _buildDetailRow('Tanggal Kembali', dateFormat.format(tanggalKembali)),
            _buildDetailRow('Durasi', '$durasi hari'),
            const Divider(),
            
            // Alasan
            if (alasan.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alasan Peminjaman:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alasan,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const Divider(),
                ],
              ),
            
            // Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Dengan mengonfirmasi, Anda menyetujui ketentuan peminjaman alat dan bertanggung jawab atas alat yang dipinjam.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('BATAL'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
          ),
          child: const Text('KONFIRMASI PEMINJAMAN'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}