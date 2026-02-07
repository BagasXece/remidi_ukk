import 'package:flutter/material.dart';
import '../../data/models/persetujuan_model.dart';

enum PersetujuanType { approve, reject }

class PersetujuanDialog extends StatefulWidget {
  final PersetujuanType type;
  final PeminjamanDetail peminjaman;
  final Function(String)? onConfirm;

  const PersetujuanDialog({
    Key? key,
    required this.type,
    required this.peminjaman,
    this.onConfirm,
  }) : super(key: key);

  @override
  _PersetujuanDialogState createState() => _PersetujuanDialogState();
}

class _PersetujuanDialogState extends State<PersetujuanDialog> {
  final TextEditingController _alasanController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _alasanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isApprove = widget.type == PersetujuanType.approve;
    final title = isApprove ? 'Setujui Peminjaman' : 'Tolak Peminjaman';
    final buttonText = isApprove ? 'SETUJUI' : 'TOLAK';
    final buttonColor = isApprove ? Colors.green : Colors.red;
    final icon = isApprove ? Icons.check_circle : Icons.cancel;

    return AlertDialog(
      title: Row(
        children: [
          Icon(icon, color: buttonColor),
          const SizedBox(width: 8),
          Text(title),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.peminjaman.kodePeminjaman,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Peminjam: ${widget.peminjaman.peminjam.displayName}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              'Total Alat: ${widget.peminjaman.items.length} item',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            if (!isApprove)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alasan Penolakan:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _alasanController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan alasan penolakan...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Catatan: Alasan penolakan akan dikirimkan ke peminjam',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            if (isApprove)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konfirmasi Persetujuan:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Dengan menyetujui, Anda mengonfirmasi bahwa:',
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Alat tersedia dan dalam kondisi baik\n'
                      '• Peminjam memiliki akses yang valid\n'
                      '• Jadwal tidak bentrok dengan peminjaman lain\n'
                      '• Semua persyaratan terpenuhi',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('BATAL'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : () => _handleConfirm(),
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: Colors.white,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(buttonText),
        ),
      ],
    );
  }

  void _handleConfirm() async {
    if (widget.type == PersetujuanType.reject) {
      final alasan = _alasanController.text.trim();
      if (alasan.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap masukkan alasan penolakan'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    await Future.delayed(const Duration(milliseconds: 500));

    if (widget.onConfirm != null) {
      if (widget.type == PersetujuanType.reject) {
        widget.onConfirm!(_alasanController.text.trim());
      } else {
        widget.onConfirm!('');
      }
    }
  }
}