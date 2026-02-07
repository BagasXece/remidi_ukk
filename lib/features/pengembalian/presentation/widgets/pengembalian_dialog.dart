import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/features/pengembalian/bloc/pengembalian_state.dart';
import '../../bloc/pengembalian_bloc.dart';
import '../../bloc/pengembalian_event.dart';
import '../../data/models/pengembalian_model.dart';
import 'denda_detail_widget.dart';
import 'kondisi_alat_selector.dart';

class PengembalianDialog extends StatefulWidget {
  final PeminjamanItemAktif item;
  final String peminjamNama;
  final Function(String kondisi, String catatan) onConfirm;

  const PengembalianDialog({
    Key? key,
    required this.item,
    required this.peminjamNama,
    required this.onConfirm,
  }) : super(key: key);

  @override
  _PengembalianDialogState createState() => _PengembalianDialogState();
}

class _PengembalianDialogState extends State<PengembalianDialog> {
  String _selectedKondisi = 'baik';
  final TextEditingController _catatanController = TextEditingController();
  bool _isCalculating = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  void _hitungDenda(BuildContext context) {
    if (_isCalculating) return;
    
    setState(() => _isCalculating = true);
    
    final bloc = context.read<PengembalianBloc>();
    bloc.add(HitungDendaEvent(
      peminjamanItemId: widget.item.id,
      kondisiKembali: _selectedKondisi,
      waktuKembali: DateTime.now(),
    ));
  }

  void _handleConfirm() {
    if (_isSubmitting) return;
    
    setState(() => _isSubmitting = true);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      widget.onConfirm(_selectedKondisi, _catatanController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PengembalianBloc, PengembalianState>(
      listener: (context, state) {
        if (state.status.toString().contains('calculated')) {
          setState(() => _isCalculating = false);
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.keyboard_return, color: Colors.blue),
                    const SizedBox(width: 8),
                    const Text(
                      'Pengembalian Alat',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Detail Alat
                const Text(
                  'Detail Alat:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('Nama Alat', widget.item.alatNama),
                      _buildDetailRow('Kode', widget.item.alatKode),
                      _buildDetailRow('Kategori', widget.item.kategori),
                      _buildDetailRow('Jatuh Tempo', widget.item.jatuhTempoText),
                      _buildDetailRow('Peminjam', widget.peminjamNama),
                      if (widget.item.isTerlambat)
                        _buildDetailRow(
                          'Keterlambatan',
                          '${widget.item.hariTerlambat} hari',
                          color: Colors.red,
                        ),
                      _buildDetailRow(
                        'Harga Alat',
                        'Rp ${widget.item.hargaPerkiraan}',
                        color: Colors.blue,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Pilih Kondisi
                const Text(
                  'Kondisi Kembali:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),

                KondisiAlatSelector(
                  selectedKondisi: _selectedKondisi,
                  onChanged: (value) {
                    setState(() => _selectedKondisi = value);
                    // Reset denda preview jika kondisi berubah
                    context.read<PengembalianBloc>().add(
                      const ResetDendaPreviewEvent(),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Tombol Hitung Denda
                BlocBuilder<PengembalianBloc, PengembalianState>(
                  builder: (context, state) {
                    final hasDendaPreview = state.hasDendaPreview;
                    final isCalculating = state.isCalculating;
                    
                    return Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: isCalculating ? null : () => _hitungDenda(context),
                          icon: const Icon(Icons.calculate),
                          label: isCalculating
                              ? const Text('MENGHITUNG...')
                              : const Text('HITUNG DENDA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        
                        if (hasDendaPreview && state.dendaPreview != null)
                          Column(
                            children: [
                              const SizedBox(height: 16),
                              DendaDetailWidget(dendaDetail: state.dendaPreview!),
                            ],
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Catatan
                const Text(
                  'Catatan (Opsional):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Tambahkan catatan pengembalian...',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Warning
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PERHATIAN:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '• Data pengembalian tidak dapat diubah setelah disimpan\n'
                        '• Denda menjadi final setelah konfirmasi\n'
                        '• Pastikan kondisi alat sesuai dengan kenyataan\n'
                        '• Verifikasi dengan peminjam sebelum konfirmasi',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                        child: const Text('BATAL'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _handleConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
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
                            : const Text('KONFIRMASI PENGEMBALIAN'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: color != null ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}