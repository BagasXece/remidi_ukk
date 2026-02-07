import 'package:flutter/material.dart';
import '../../data/models/denda_model.dart';

class DendaDetailWidget extends StatelessWidget {
  final DendaDetail dendaDetail;

  const DendaDetailWidget({
    Key? key,
    required this.dendaDetail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: dendaDetail.adaDenda 
            ? Colors.red.withOpacity(0.05)
            : Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: dendaDetail.adaDenda ? Colors.red : Colors.green,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                dendaDetail.adaDenda ? Icons.money_off : Icons.check_circle,
                color: dendaDetail.adaDenda ? Colors.red : Colors.green,
              ),
              const SizedBox(width: 8),
              Text(
                dendaDetail.adaDenda ? 'Detail Denda' : 'Tidak Ada Denda',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: dendaDetail.adaDenda ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),

          if (dendaDetail.adaDenda) ...[
            const SizedBox(height: 12),
            _buildDetailRow('Kondisi Kembali', dendaDetail.kondisiKembaliText,
                color: dendaDetail.kondisiColor),
            _buildDetailRow('Waktu Kembali', dendaDetail.waktuKembaliText),
            _buildDetailRow('Jatuh Tempo', dendaDetail.jatuhTempoText),
            _buildDetailRow('Terlambat', '${dendaDetail.terlambatHari} hari'),
            _buildDetailRow('Tarif per Hari', 'Rp ${dendaDetail.tarifPerHari}'),
            
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            
            if (dendaDetail.dendaTerlambat > 0)
              _buildDetailRow('Denda Keterlambatan', 
                  'Rp ${dendaDetail.dendaTerlambat}'),
            if (dendaDetail.dendaKondisi > 0)
              _buildDetailRow('Denda Kondisi Alat', 
                  'Rp ${dendaDetail.dendaKondisi}'),
            
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            
            _buildDetailRow(
              'Total Denda',
              'Rp ${dendaDetail.totalDenda}',
              isBold: true,
              color: Colors.red,
            ),
            _buildDetailRow(
              'Persentase dari Harga Alat',
              '${dendaDetail.persentaseDenda.toStringAsFixed(1)}%',
            ),
            _buildDetailRow(
              'Maksimal Denda',
              '${dendaDetail.maxDendaCap}% dari harga alat',
            ),
            
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.yellow[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      dendaDetail.hanyaTerlambat
                          ? 'Denda hanya untuk keterlambatan'
                          : dendaDetail.hanyaKondisi
                              ? 'Denda hanya untuk kondisi alat'
                              : 'Denda kombinasi keterlambatan dan kondisi',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            const Text(
              'Alat dikembalikan tepat waktu dan dalam kondisi baik',
              style: TextStyle(color: Colors.green),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label, 
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}