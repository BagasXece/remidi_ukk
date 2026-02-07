import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/kategori.dart';

class KategoriListWidget extends StatelessWidget {
  final List<Kategori> kategoriList;
  final bool isLoading;
  final bool isAdmin;
  final Function(String) onEdit;
  final Function(String, String, int) onDelete;
  final VoidCallback onRefresh;

  const KategoriListWidget({
    Key? key,
    required this.kategoriList,
    required this.isLoading,
    this.isAdmin = false,
    required this.onEdit,
    required this.onDelete,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading && kategoriList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (kategoriList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.category, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada data kategori',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Klik "Tambah Kategori" untuk menambahkan',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: DataTable(
        headingRowColor: MaterialStateProperty.resolveWith(
          (states) => Colors.blue[50],
        ),
        columns: [
          const DataColumn(label: Text('Kode')),
          const DataColumn(label: Text('Nama')),
          const DataColumn(label: Text('Sub Kategori'), numeric: true),
          const DataColumn(label: Text('Tanggal Dibuat')),
          if (isAdmin) const DataColumn(label: Text('Aksi')),
        ],
        rows: kategoriList.map((kategori) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  kategori.kode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              DataCell(Text(kategori.nama)),
              DataCell(
                Chip(
                  label: Text(
                    kategori.subKategoriCount.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: kategori.subKategoriCount > 0
                      ? Colors.green[50]
                      : Colors.grey[50],
                ),
              ),
              DataCell(
                Text(DateFormat('dd/MM/yyyy').format(kategori.createdAt)),
              ),
              if (isAdmin)
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        color: Colors.blue,
                        onPressed: () => onEdit(kategori.id),
                        tooltip: 'Edit Kategori',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20),
                        color: kategori.hasSubKategori
                            ? Colors.grey
                            : Colors.red,
                        onPressed: kategori.hasSubKategori
                            ? null
                            : () => onDelete(
                                kategori.id,
                                kategori.nama,
                                kategori.subKategoriCount,
                              ),
                        tooltip: kategori.hasSubKategori
                            ? 'Tidak bisa hapus: memiliki sub kategori'
                            : 'Hapus Kategori',
                      ),
                    ],
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
