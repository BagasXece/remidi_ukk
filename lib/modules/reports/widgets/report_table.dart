import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report_data.dart';
import '../models/report_filter.dart';

class ReportTable extends StatelessWidget {
  final List<ReportData> data;
  final ReportFilter filter;
  final VoidCallback? onExport;

  const ReportTable({
    Key? key,
    required this.data,
    required this.filter,
    this.onExport,
  }) : super(key: key);

  List<DataColumn> _getColumns() {
    switch (filter.reportType) {
      case ReportType.loan:
        return [
          const DataColumn(label: Text('Kode')),
          const DataColumn(label: Text('Peminjam')),
          const DataColumn(label: Text('Tanggal')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Petugas')),
        ];
      case ReportType.return_:
        return [
          const DataColumn(label: Text('Kode Alat')),
          const DataColumn(label: Text('Nama Alat')),
          const DataColumn(label: Text('Tanggal Kembali')),
          const DataColumn(label: Text('Kondisi')),
          const DataColumn(label: Text('Terlambat (hari)')),
          const DataColumn(label: Text('Denda')),
        ];
      case ReportType.fine:
        return [
          const DataColumn(label: Text('Kode Peminjaman')),
          const DataColumn(label: Text('Peminjam')),
          const DataColumn(label: Text('Tanggal')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Denda')),
          const DataColumn(label: Text('Terlambat')),
        ];
      case ReportType.activity:
        return [
          const DataColumn(label: Text('Aksi')),
          const DataColumn(label: Text('User')),
          const DataColumn(label: Text('Tanggal')),
          const DataColumn(label: Text('Tabel')),
          const DataColumn(label: Text('Detail')),
        ];
    }
  }

  List<DataRow> _getRows(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return data.map((item) {
      switch (filter.reportType) {
        case ReportType.loan:
          return DataRow(
            cells: [
              DataCell(Text(item.code)),
              DataCell(Text(item.name)),
              DataCell(Text(dateFormat.format(item.date))),
              DataCell(
                Chip(
                  label: Text(
                    _formatStatus(item.status),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(item.status),
                ),
              ),
              DataCell(Text(item.petugasName ?? '-')),
            ],
          );
        case ReportType.return_:
          return DataRow(
            cells: [
              DataCell(Text(item.code)),
              DataCell(Text(item.name)),
              DataCell(Text(dateFormat.format(item.date))),
              DataCell(
                Chip(
                  label: Text(
                    _formatStatus(item.status),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(item.status),
                ),
              ),
              DataCell(Text(item.daysLate?.toString() ?? '0')),
              DataCell(Text('Rp ${item.amount.toStringAsFixed(0)}')),
            ],
          );
        case ReportType.fine:
          return DataRow(
            cells: [
              DataCell(Text(item.code)),
              DataCell(Text(item.name)),
              DataCell(Text(dateFormat.format(item.date))),
              DataCell(
                Chip(
                  label: Text(
                    _formatStatus(item.status),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(item.status),
                ),
              ),
              DataCell(Text('Rp ${item.amount.toStringAsFixed(0)}')),
              DataCell(Text(item.daysLate?.toString() ?? '0')),
            ],
          );
        case ReportType.activity:
          return DataRow(
            cells: [
              DataCell(
                Chip(
                  label: Text(
                    item.actionType ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getActionColor(item.actionType),
                ),
              ),
              DataCell(Text(item.name)),
              DataCell(Text(dateFormat.format(item.date))),
              DataCell(Text(item.status)),
              DataCell(
                const Icon(Icons.visibility, size: 20),
                onTap: () => _showDetail(context, item),
              ),
            ],
          );
      }
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'selesai':
      case 'baik':
      case 'dibayar':
        return Colors.green;
      case 'disetujui':
      case 'tepat_waktu':
        return Colors.blue;
      case 'menunggu':
      case 'belum_dibayar':
        return Colors.orange;
      case 'ditolak':
      case 'rusak':
      case 'hilang':
        return Colors.red;
      case 'terlambat':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getActionColor(String? action) {
    switch (action) {
      case 'INSERT':
        return Colors.green;
      case 'UPDATE':
        return Colors.blue;
      case 'DELETE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'disetujui':
        return 'Disetujui';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      case 'dibatalkan':
        return 'Dibatalkan';
      case 'baik':
        return 'Baik';
      case 'rusak':
        return 'Rusak';
      case 'hilang':
        return 'Hilang';
      case 'tepat_waktu':
        return 'Tepat Waktu';
      case 'terlambat':
        return 'Terlambat';
      case 'dibayar':
        return 'Dibayar';
      case 'belum_dibayar':
        return 'Belum Dibayar';
      default:
        return status;
    }
  }

  void _showDetail(BuildContext context, ReportData item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Aktivitas'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Aksi: ${item.actionType ?? '-'}'),
            Text('User: ${item.name}'),
            Text(
              'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(item.date)}',
            ),
            Text('Tabel: ${item.status}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.table_chart, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Data Laporan (${data.length} items)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (onExport != null)
                  ElevatedButton.icon(
                    onPressed: onExport,
                    icon: const Icon(Icons.download),
                    label: const Text('EXPORT'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: _getColumns(),
                    rows: _getRows(context),
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.resolveWith(
                      (states) => Colors.blue.shade50,
                    ),
                    dataRowMinHeight: 50,
                    dataRowMaxHeight: 60,
                    columnSpacing: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
