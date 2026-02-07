import 'package:flutter/material.dart';
import '../models/report_summary.dart';
import '../models/report_filter.dart';

class SummaryCards extends StatelessWidget {
  final ReportSummary? summary;
  final ReportFilter filter;

  const SummaryCards({Key? key, required this.summary, required this.filter})
    : super(key: key);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'late':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'approved':
        return Icons.thumb_up;
      case 'pending':
        return Icons.access_time;
      case 'rejected':
        return Icons.thumb_down;
      case 'late':
        return Icons.warning;
      case 'total':
        return Icons.summarize;
      case 'fines':
        return Icons.money;
      default:
        return Icons.info;
    }
  }

  Widget _buildSummaryCard({
    required String title,
    required dynamic value,
    required String status,
    Color? color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(status),
                  color: color ?? _getStatusColor(status),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color ?? _getStatusColor(status),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final s = summary!;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 900
          ? 4
          : MediaQuery.of(context).size.width > 600
          ? 2
          : 2,
      childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.5 : 1.2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildSummaryCard(
          title: 'Total Peminjaman',
          value: s.total,
          status: 'total',
        ),
        _buildSummaryCard(
          title: 'Disetujui',
          value: s.approved,
          status: 'approved',
        ),
        _buildSummaryCard(
          title: 'Menunggu',
          value: s.pending,
          status: 'pending',
        ),
        _buildSummaryCard(
          title: 'Selesai',
          value: s.completed,
          status: 'completed',
        ),
        _buildSummaryCard(
          title: 'Ditolak',
          value: s.rejected,
          status: 'rejected',
        ),
        _buildSummaryCard(
          title: 'Terlambat',
          value: s.lateReturns,
          status: 'late',
        ),
        _buildSummaryCard(
          title: 'Total Denda',
          value: 'Rp ${s.totalFines.toStringAsFixed(0)}',
          status: 'fines',
          color: Colors.purple,
        ),
        _buildSummaryCard(
          title: 'Aktif',
          value: s.activeLoans,
          status: 'active',
          color: Colors.blue,
        ),
      ],
    );
  }
}
