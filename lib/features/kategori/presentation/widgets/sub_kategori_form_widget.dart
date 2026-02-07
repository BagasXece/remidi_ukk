import 'package:flutter/material.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';

class SubKategoriFormWidget extends StatefulWidget {
  final String? initialSubKategoriId;
  final List<Kategori> kategoriList;
  final List<SubKategori> subKategoriList;
  final VoidCallback onCancel;
  final Function(SubKategori) onSubmit;

  const SubKategoriFormWidget({
    Key? key,
    this.initialSubKategoriId,
    required this.kategoriList,
    required this.subKategoriList,
    required this.onCancel,
    required this.onSubmit,
  }) : super(key: key);

  @override
  _SubKategoriFormWidgetState createState() => _SubKategoriFormWidgetState();
}

class _SubKategoriFormWidgetState extends State<SubKategoriFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  String? _selectedKategoriId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.initialSubKategoriId != null) {
      final subKategori = widget.subKategoriList.firstWhere(
        (s) => s.id == widget.initialSubKategoriId,
      );
      _kodeController.text = subKategori.kode;
      _namaController.text = subKategori.nama;
      _selectedKategoriId = subKategori.kategoriId;
    } else if (widget.kategoriList.isNotEmpty) {
      _selectedKategoriId = widget.kategoriList.first.id;
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedKategoriId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih kategori induk terlebih dahulu'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      // Check for duplicate kode in same kategori
      final existingKode = widget.subKategoriList
          .where((s) => s.kategoriId == _selectedKategoriId)
          .where(
            (s) => s.kode.toUpperCase() == _kodeController.text.toUpperCase(),
          )
          .where(
            (s) =>
                widget.initialSubKategoriId == null ||
                s.id != widget.initialSubKategoriId,
          )
          .isNotEmpty;

      if (existingKode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kode sub kategori sudah digunakan untuk kategori ini',
            ),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final subKategori = SubKategori.create(
        kategoriId: _selectedKategoriId!,
        kode: _kodeController.text.trim(),
        nama: _namaController.text.trim(),
      );

      widget.onSubmit(subKategori);
    }
  }

  String? _validateKode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kode sub kategori wajib diisi';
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
      return 'Nama sub kategori wajib diisi';
    }
    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedKategori = widget.kategoriList.firstWhere(
      (k) => k.id == _selectedKategoriId,
      orElse: () =>
          Kategori(id: '', kode: '', nama: '', createdAt: DateTime.now()),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Form Sub Kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedKategoriId,
            decoration: const InputDecoration(
              labelText: 'Kategori Induk *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
            items: widget.kategoriList.map((kategori) {
              return DropdownMenuItem<String>(
                value: kategori.id,
                child: Text('${kategori.kode} - ${kategori.nama}'),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedKategoriId = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Kategori induk wajib dipilih';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kategori terpilih: ${selectedKategori.kode} - ${selectedKategori.nama}',
                  style: TextStyle(
                    color: _selectedKategoriId == null
                        ? Colors.red
                        : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (selectedKategori.id.isNotEmpty)
                Chip(
                  label: Text(
                    '${selectedKategori.subKategoriCount} sub kategori',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: Colors.blue[50],
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _kodeController,
            decoration: const InputDecoration(
              labelText: 'Kode Sub Kategori *',
              hintText: 'Contoh: OSCOP, MTR, MKRSP',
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
              labelText: 'Nama Sub Kategori *',
              hintText: 'Contoh: Oscilloscope, Multimeter, Mikroskop',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category_outlined),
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
                        widget.initialSubKategoriId == null
                            ? 'Simpan'
                            : 'Update',
                      ),
              ),
            ],
          ),
          if (widget.initialSubKategoriId != null)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Text(
                'Sub Kategori ID: ${widget.initialSubKategoriId}',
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
