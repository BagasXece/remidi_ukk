import 'package:flutter/material.dart';
import '../../domain/entities/peminjaman_status.dart';

class StatusUpdateDialog extends StatefulWidget {
  final PeminjamanStatus currentStatus;
  final Function(PeminjamanStatus) onStatusSelected;

  const StatusUpdateDialog({
    Key? key,
    required this.currentStatus,
    required this.onStatusSelected,
  }) : super(key: key);

  @override
  _StatusUpdateDialogState createState() => _StatusUpdateDialogState();
}

class _StatusUpdateDialogState extends State<StatusUpdateDialog> {
  PeminjamanStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.currentStatus;
  }

  List<PeminjamanStatus> get _availableStatuses {
    switch (widget.currentStatus) {
      case PeminjamanStatus.menunggu:
        return [
          PeminjamanStatus.disetujui,
          PeminjamanStatus.ditolak,
          PeminjamanStatus.dibatalkan,
        ];
      case PeminjamanStatus.disetujui:
        return [
          PeminjamanStatus.selesai,
          PeminjamanStatus.dibatalkan,
        ];
      case PeminjamanStatus.ditolak:
      case PeminjamanStatus.dibatalkan:
      case PeminjamanStatus.selesai:
        return [];
    }
  }

  String _getStatusDescription(PeminjamanStatus status) {
    switch (status) {
      case PeminjamanStatus.disetujui:
        return 'Setujui peminjaman ini. Alat akan berstatus dipinjam.';
      case PeminjamanStatus.ditolak:
        return 'Tolak permintaan peminjaman ini. Peminjaman tidak dapat dilanjutkan.';
      case PeminjamanStatus.dibatalkan:
        return 'Batalkan peminjaman ini. Status akan diubah menjadi dibatalkan.';
      case PeminjamanStatus.selesai:
        return 'Tandai peminjaman sebagai selesai. Pastikan semua alat sudah dikembalikan.';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableStatuses = _availableStatuses;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Status Peminjaman',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Status saat ini: ${widget.currentStatus.displayName}',
              style: TextStyle(
                color: widget.currentStatus.color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (availableStatuses.isEmpty)
              const Text(
                'Status ini tidak dapat diubah lagi.',
                style: TextStyle(color: Colors.grey),
              )
            else
              Column(
                children: availableStatuses.map((status) {
                  return RadioListTile<PeminjamanStatus>(
                    title: Text(
                      status.displayName,
                      style: TextStyle(
                        color: status.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(_getStatusDescription(status)),
                    value: status,
                    groupValue: _selectedStatus,
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    },
                    secondary: Icon(
                      _getStatusIcon(status),
                      color: status.color,
                    ),
                  );
                }).toList(),
              ),
            
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _selectedStatus == null || 
                            _selectedStatus == widget.currentStatus
                      ? null
                      : () {
                          widget.onStatusSelected(_selectedStatus!);
                        },
                  child: const Text('Update Status'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(PeminjamanStatus status) {
    switch (status) {
      case PeminjamanStatus.disetujui:
        return Icons.check_circle;
      case PeminjamanStatus.ditolak:
        return Icons.cancel;
      case PeminjamanStatus.dibatalkan:
        return Icons.block;
      case PeminjamanStatus.selesai:
        return Icons.done_all;
      default:
        return Icons.info;
    }
  }
}