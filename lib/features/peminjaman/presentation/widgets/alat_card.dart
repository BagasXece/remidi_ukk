import 'package:flutter/material.dart';
import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';

class AlatCard extends StatelessWidget {
  final Alat alat;
  final VoidCallback onPinjam;

  const AlatCard({Key? key, required this.alat, required this.onPinjam})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alat.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Kode: ${alat.kode}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(alat.statusText),
                  backgroundColor: alat.isAvailable
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: alat.isAvailable ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('Kondisi', alat.kondisiString),
                      if (alat.lokasi != null)
                        _buildInfoRow('Lokasi', alat.lokasi!),
                      _buildInfoRow(
                        'Harga Perkiraan',
                        'Rp ${alat.hargaPerkiraan.toString()}',
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: alat.isAvailable ? onPinjam : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('PINJAM'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
