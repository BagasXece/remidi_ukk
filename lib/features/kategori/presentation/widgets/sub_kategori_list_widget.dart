import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';

class SubKategoriListWidget extends StatelessWidget {
  final List<SubKategori> subKategoriList;
  final List<Kategori> kategoriList;
  final bool isLoading;
  final bool isAdmin;
  final Function(String) onEdit;
  final Function(String, String, int) onDelete;
  final VoidCallback onRefresh;

  const SubKategoriListWidget({
    Key? key,
    required this.subKategoriList,
    required this.kategoriList,
    required this.isLoading,
    this.isAdmin = false,
    required this.onEdit,
    required this.onDelete,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading && subKategoriList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (subKategoriList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.category_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada data sub kategori',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Klik "Tambah Sub Kategori" untuk menambahkan',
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
          (states) => Colors.green[50],
        ),
        columns: [
          DataColumn(label: Text('Kode')),
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Kategori Induk')),
          DataColumn(label: Text('Alat'), numeric: true),
          DataColumn(label: Text('Tanggal Dibuat')),
          if (isAdmin) DataColumn(label: Text('Aksi')),
        ],
        rows: subKategoriList.map((subKategori) {
          final kategori = kategoriList.firstWhere(
            (k) => k.id == subKategori.kategoriId,
            orElse: () => Kategori(
              id: '',
              kode: '?',
              nama: 'Tidak Diketahui',
              createdAt: DateTime.now(),
            ),
          );

          return DataRow(
            cells: [
              DataCell(
                Text(
                  subKategori.kode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              DataCell(Text(subKategori.nama)),
              DataCell(
                Chip(
                  label: Text(
                    '${kategori.kode} - ${kategori.nama}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: Colors.blue[50],
                ),
              ),
              DataCell(
                Chip(
                  label: Text(
                    subKategori.alatCount.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: subKategori.alatCount > 0
                      ? Colors.orange[50]
                      : Colors.grey[50],
                ),
              ),
              DataCell(
                Text(DateFormat('dd/MM/yyyy').format(subKategori.createdAt)),
              ),
              if (isAdmin)
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        color: Colors.blue,
                        onPressed: () => onEdit(subKategori.id),
                        tooltip: 'Edit Sub Kategori',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20),
                        color: subKategori.hasAlat ? Colors.grey : Colors.red,
                        onPressed: subKategori.hasAlat
                            ? null
                            : () => onDelete(
                                subKategori.id,
                                subKategori.nama,
                                subKategori.alatCount,
                              ),
                        tooltip: subKategori.hasAlat
                            ? 'Tidak bisa hapus: memiliki alat'
                            : 'Hapus Sub Kategori',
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
