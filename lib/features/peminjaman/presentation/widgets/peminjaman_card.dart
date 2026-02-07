import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/peminjaman.dart';

class PeminjamanListWidget extends StatelessWidget {
  final List<Peminjaman> peminjamanList;
  final bool isLoading;
  final Function(String) onEdit;
  final Function(String, String) onDelete;
  final Function(Peminjaman) onViewDetail;
  final Function(Peminjaman) onUpdateStatus;
  final VoidCallback onRefresh;

  const PeminjamanListWidget({
    Key? key,
    required this.peminjamanList,
    required this.isLoading,
    required this.onEdit,
    required this.onDelete,
    required this.onViewDetail,
    required this.onUpdateStatus,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    if (isLoading && peminjamanList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (peminjamanList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.list_alt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada data peminjaman',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            // const SizedBox(height: 8),
            // const Text(
            //   'Klik "Tambah Peminjaman" untuk menambahkan',
            //   style: TextStyle(color: Colors.grey),
            // ),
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
        headingRowColor: WidgetStateProperty.resolveWith(
          (states) => Colors.blue[50],
        ),
        columns: const [
          DataColumn(label: Text('Kode')),
          DataColumn(label: Text('Peminjam')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Items')),
          DataColumn(label: Text('Progress')),
          DataColumn(label: Text('Tanggal')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: peminjamanList.map((peminjaman) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  peminjaman.kodePeminjaman,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      peminjaman.peminjamNama ?? 'N/A',
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      peminjaman.peminjamEmail ?? '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              DataCell(
                Chip(
                  label: Text(
                    peminjaman.status.displayName,
                    style: TextStyle(
                      color: peminjaman.status.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: peminjaman.status.backgroundColor,
                ),
              ),
              DataCell(
                Tooltip(
                  message:
                      'Dipinjam: ${peminjaman.itemsDipinjam}\n'
                      'Dikembalikan: ${peminjaman.itemsDikembalikan}\n'
                      'Terlambat: ${peminjaman.itemsTerlambat}',
                  child: Row(
                    children: [
                      Text(peminjaman.totalItems.toString()),
                      if (peminjaman.itemsTerlambat > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Icon(
                            Icons.warning,
                            color: Colors.red,
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 100,
                  child: LinearProgressIndicator(
                    value: peminjaman.progressPercentage / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      peminjaman.progressPercentage == 100
                          ? Colors.green
                          : Colors.blue,
                    ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  dateFormat.format(peminjaman.createdAt),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    // View Detail
                    IconButton(
                      icon: const Icon(Icons.visibility, size: 20),
                      color: Colors.blue,
                      onPressed: () => onViewDetail(peminjaman),
                      tooltip: 'Lihat Detail',
                    ),

                    // Edit (only for waiting status)
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      color: peminjaman.status.canEdit
                          ? Colors.orange
                          : Colors.grey,
                      onPressed: peminjaman.status.canEdit
                          ? () => onEdit(peminjaman.id)
                          : null,
                      tooltip: peminjaman.status.canEdit
                          ? 'Edit Peminjaman'
                          : 'Tidak bisa edit',
                    ),

                    // Status Update
                    IconButton(
                      icon: const Icon(Icons.update, size: 20),
                      color: peminjaman.status.canUpdateStatus
                          ? Colors.green
                          : Colors.grey,
                      onPressed: peminjaman.status.canUpdateStatus
                          ? () => onUpdateStatus(peminjaman)
                          : null,
                      tooltip: 'Update Status',
                    ),

                    // Delete (only for waiting status)
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: peminjaman.status.canDelete
                          ? Colors.red
                          : Colors.grey,
                      onPressed: peminjaman.status.canDelete
                          ? () => onDelete(
                              peminjaman.id,
                              peminjaman.kodePeminjaman,
                            )
                          : null,
                      tooltip: peminjaman.status.canDelete
                          ? 'Hapus Peminjaman'
                          : 'Tidak bisa hapus',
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
