import 'package:flutter/material.dart';
import '../../domain/entities/kategori.dart';

class KategoriFormWidget extends StatefulWidget {
  final String? initialKategoriId;
  final List<Kategori> kategoriList;
  final VoidCallback onCancel;
  final Function(Kategori) onSubmit;

  const KategoriFormWidget({
    Key? key,
    this.initialKategoriId,
    required this.kategoriList,
    required this.onCancel,
    required this.onSubmit,
  }) : super(key: key);

  @override
  _KategoriFormWidgetState createState() => _KategoriFormWidgetState();
}

class _KategoriFormWidgetState extends State<KategoriFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.initialKategoriId != null) {
      final kategori = widget.kategoriList.firstWhere(
        (k) => k.id == widget.initialKategoriId,
        orElse: () => Kategori.create(kode: '', nama: ''),
      );
      if (kategori.id.isNotEmpty) {
        _kodeController.text = kategori.kode;
        _namaController.text = kategori.nama;
      }
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Check for duplicate kode
      final existingKode = widget.kategoriList
          .where(
            (k) => k.kode.toUpperCase() == _kodeController.text.toUpperCase(),
          )
          .where(
            (k) =>
                widget.initialKategoriId == null ||
                k.id != widget.initialKategoriId,
          )
          .isNotEmpty;

      if (existingKode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kode kategori sudah digunakan'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Construct the object to send back.
      // If it's an update, we should pass the original ID.
      // If it's new, the BLoC/Repository will likely handle ID generation or the ID from create() will be ignored/replaced by backend.
      // However, Kategori.create generates a 'temp' ID or empty.
      // Let's ensure we pass the correct ID if editing.

      final resultKategori = widget.initialKategoriId != null
          ? Kategori(
              id: widget.initialKategoriId!,
              kode: _kodeController.text.trim(),
              nama: _namaController.text.trim(),
              createdAt:
                  DateTime.now(), // This value might be ignored by update logic
            )
          : Kategori.create(
              kode: _kodeController.text.trim(),
              nama: _namaController.text.trim(),
            );

      widget.onSubmit(resultKategori);
    }
  }

  String? _validateKode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kode kategori wajib diisi';
    }
    if (value.length < 2) {
      return 'Kode minimal 2 karakter';
    }
    if (!RegExp(r'^[A-Z0-9_]+$').hasMatch(value.toUpperCase())) {
      return 'Kode hanya boleh huruf kapital, angka, dan underscore';
    }
    return null;
  }

  String? _validateNama(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama kategori wajib diisi';
    }
    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Form Kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _kodeController,
            decoration: const InputDecoration(
              labelText: 'Kode Kategori *',
              hintText: 'Contoh: ELK, MEK, OPT',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.code),
              helperText: 'Huruf kapital, angka, underscore',
            ),
            textCapitalization: TextCapitalization.characters,
            validator: _validateKode,
            onChanged: (value) {
              setState(() {
                _kodeController.text = value.toUpperCase();
                _kodeController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _kodeController.text.length),
                );
              });
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _namaController,
            decoration: const InputDecoration(
              labelText: 'Nama Kategori *',
              hintText: 'Contoh: Elektronik, Mekanik, Optik',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
            validator: _validateNama,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : widget.onCancel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                ),
                child: const Text('Batal'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        widget.initialKategoriId == null ? 'Simpan' : 'Update',
                      ),
              ),
            ],
          ),
          if (widget.initialKategoriId != null)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Text(
                'Kategori ID: ${widget.initialKategoriId}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'monospace',
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    super.dispose();
  }
}
