import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/alat.dart';
import '../../../kategori/domain/entities/kategori.dart';
import '../../../kategori/presentation/bloc/kategori_bloc.dart';
import '../bloc/alat_bloc.dart';
import '../bloc/alat_event.dart';

import '../../../kategori/presentation/bloc/kategori_state.dart';

class AlatFormWidget extends StatefulWidget {
  final Alat? initialAlat;
  final VoidCallback onCancel;
  final Function(Alat) onSubmit;

  const AlatFormWidget({
    Key? key,
    this.initialAlat,
    required this.onCancel,
    required this.onSubmit,
  }) : super(key: key);

  @override
  _AlatFormWidgetState createState() => _AlatFormWidgetState();
}

class _AlatFormWidgetState extends State<AlatFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _jumlahController = TextEditingController(text: '1');

  String? _selectedSubKategoriId;
  String? _selectedSubKategoriNama;
  String? _selectedKategoriNama;
  KondisiAlat _selectedKondisi = KondisiAlat.baik;
  StatusAlat _selectedStatus = StatusAlat.tersedia;
  Uint8List? _selectedImageBytes;
  String? _selectedFileName;
  String? _existingFotoUrl;

  @override
  void initState() {
    super.initState();
    // Load fresh data when form opens
    // Data kategori sudah dimuat di main.dart saat inisialisasi BlocProvider

    _initializeForm();
  }

  void _initializeForm() {
    if (widget.initialAlat != null) {
      final alat = widget.initialAlat!;
      _namaController.text = alat.nama;
      _hargaController.text = alat.hargaPerkiraan.toString();
      _lokasiController.text = alat.lokasi ?? '';
      _selectedSubKategoriId = alat.subKategoriId;
      _selectedSubKategoriNama = alat.subKategoriNama;
      _selectedKategoriNama = alat.kategoriNama;
      _selectedKondisi = alat.kondisi;
      _selectedStatus = alat.status;
      _existingFotoUrl = alat.fotoUrl;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedFileName = pickedFile.name;
        _existingFotoUrl = null;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _selectedFileName = null;
      _existingFotoUrl = null;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedSubKategoriId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih sub kategori terlebih dahulu'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final alat = Alat(
        id: widget.initialAlat?.id ?? '',
        kode: widget.initialAlat?.kode ?? '',
        nama: _namaController.text.trim(),
        subKategoriId: _selectedSubKategoriId!,
        subKategoriNama: _selectedSubKategoriNama,
        kategoriNama: _selectedKategoriNama,
        kondisi: _selectedKondisi,
        status: _selectedStatus,
        hargaPerkiraan: int.parse(_hargaController.text),
        lokasi: _lokasiController.text.isNotEmpty
            ? _lokasiController.text
            : null,
        fotoUrl: _existingFotoUrl,
        createdAt: widget.initialAlat?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final jumlah = int.tryParse(_jumlahController.text) ?? 1;

      // Kirim data alat beserta gambar (jika ada) ke parent
      // Parent (AlatPage) akan memicu event Bloc yang sesuai
      if (widget.initialAlat == null && jumlah > 1) {
        context.read<AlatBloc>().add(
          CreateBulkAlatEvent(
            alat: alat,
            jumlah: jumlah,
            imageBytes: _selectedImageBytes,
            fileName: _selectedFileName,
          ),
        );
      } else if (_selectedImageBytes != null && _selectedFileName != null) {
        if (widget.initialAlat == null) {
          context.read<AlatBloc>().add(
            CreateAlatEvent(
              alat,
              imageBytes: _selectedImageBytes,
              fileName: _selectedFileName,
            ),
          );
        } else {
          context.read<AlatBloc>().add(
            UpdateAlatEvent(
              alat,
              imageBytes: _selectedImageBytes,
              fileName: _selectedFileName,
            ),
          );
        }
      } else {
        widget.onSubmit(alat);
      }
    }
  }

  String? _validateNama(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama alat wajib diisi';
    }
    if (value.length < 3) {
      return 'Nama alat minimal 3 karakter';
    }
    return null;
  }

  String? _validateHarga(String? value) {
    if (value == null || value.isEmpty) {
      return 'Harga perkiraan wajib diisi';
    }
    final harga = int.tryParse(value);
    if (harga == null) {
      return 'Masukkan angka yang valid';
    }
    if (harga <= 0) {
      return 'Harga harus lebih dari 0';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.inventory, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    widget.initialAlat == null
                        ? 'Tambah Alat Baru'
                        : 'Edit Alat',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: widget.onCancel,
                    tooltip: 'Batal',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Image Section
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _selectedImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                _selectedImageBytes!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : _existingFotoUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _existingFotoUrl!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(
                              Icons.photo_camera,
                              size: 50,
                              color: Colors.grey,
                            ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo),
                          label: const Text('Pilih Foto'),
                        ),
                        if (_selectedImageBytes != null ||
                            _existingFotoUrl != null)
                          const SizedBox(width: 8),
                        if (_selectedImageBytes != null ||
                            _existingFotoUrl != null)
                          ElevatedButton.icon(
                            onPressed: _removeImage,
                            icon: const Icon(Icons.delete),
                            label: const Text('Hapus'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Format: JPG, PNG, GIF (maks. 5MB)',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Form Fields
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Alat *',
                  hintText: 'Masukkan nama alat',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory),
                ),
                validator: _validateNama,
              ),

              const SizedBox(height: 16),

              // Kategori Selection
              BlocBuilder<KategoriBloc, KategoriState>(
                builder: (context, state) {
                  if (state.status == KategoriStatus.loading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: LinearProgressIndicator(),
                    );
                  }

                  if (state.status == KategoriStatus.failure) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Gagal memuat kategori: ${state.errorMessage}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  // Group subkagori by kategori for display
                  // Use a simpler approach: just show available subkategories locally
                  // Grouping logic can be complex in UI, better to just show "Sub Kategori (Kategori)"

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kategori *',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedSubKategoriId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category),
                          hintText: 'Pilih Sub Kategori',
                        ),
                        items: state.subKategoriList.map((subKategori) {
                          // Find parent kategori name
                          final kategori = state.kategoriList.firstWhere(
                            (k) => k.id == subKategori.kategoriId,
                            orElse: () => Kategori(
                              id: '',
                              kode: '',
                              nama: '?',
                              createdAt: DateTime.now(),
                            ),
                          );

                          return DropdownMenuItem<String>(
                            value: subKategori.id,
                            child: Text(
                              '${subKategori.nama} (${kategori.nama})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedSubKategoriId = value;
                            final selected = state.subKategoriList.firstWhere(
                              (item) => item.id == value,
                            );

                            final kategori = state.kategoriList.firstWhere(
                              (k) => k.id == selected.kategoriId,
                              orElse: () => Kategori(
                                id: '',
                                kode: '',
                                nama: '?',
                                createdAt: DateTime.now(),
                              ),
                            );

                            _selectedSubKategoriNama = selected.nama;
                            _selectedKategoriNama = kategori.nama;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Sub kategori wajib dipilih';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kondisi *',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<KondisiAlat>(
                          value: _selectedKondisi,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.health_and_safety),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: KondisiAlat.baik,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Baik'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: KondisiAlat.rusak,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Rusak'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: KondisiAlat.hilang,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Hilang'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedKondisi = value!;
                              // Auto-update status berdasarkan kondisi
                              if (_selectedKondisi == KondisiAlat.baik) {
                                _selectedStatus = StatusAlat.tersedia;
                              } else if (_selectedKondisi ==
                                  KondisiAlat.rusak) {
                                _selectedStatus = StatusAlat.perbaikan;
                              } else {
                                _selectedStatus = StatusAlat.tidak_tersedia;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status *',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<StatusAlat>(
                          value: _selectedStatus,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.info),
                          ),
                          items: [..._getAvailableStatusOptions()],
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(
                  labelText: 'Harga Perkiraan (Rp) *',
                  hintText: 'Masukkan harga perkiraan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: _validateHarga,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _lokasiController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi Penyimpanan',
                  hintText: 'Contoh: Rak A, Lantai 2',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
              ),

              if (widget.initialAlat == null) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _jumlahController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Alat *',
                    hintText: 'Masukkan jumlah alat identik',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.numbers),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah wajib diisi';
                    }
                    final n = int.tryParse(value);
                    if (n == null || n <= 0) {
                      return 'Masukkan angka lebih dari 0';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: widget.onCancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                    ),
                    child: Text(
                      widget.initialAlat == null ? 'Simpan' : 'Update',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<StatusAlat>> _getAvailableStatusOptions() {
    switch (_selectedKondisi) {
      case KondisiAlat.baik:
        return [
          DropdownMenuItem(
            value: StatusAlat.tersedia,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.tersedia.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Tersedia'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: StatusAlat.dipesan,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.dipesan.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Dipesan'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: StatusAlat.dipinjam,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.dipinjam.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Dipinjam'),
              ],
            ),
          ),
        ];
      case KondisiAlat.rusak:
        return [
          DropdownMenuItem(
            value: StatusAlat.perbaikan,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.perbaikan.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Perbaikan'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: StatusAlat.tidak_tersedia,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.tidak_tersedia.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Tidak Tersedia'),
              ],
            ),
          ),
        ];
      case KondisiAlat.hilang:
        return [
          DropdownMenuItem(
            value: StatusAlat.tidak_tersedia,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: StatusAlat.tidak_tersedia.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Tidak Tersedia'),
              ],
            ),
          ),
        ];
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _lokasiController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }
}

// Extension untuk warna status
extension StatusColor on StatusAlat {
  Color get color {
    switch (this) {
      case StatusAlat.tersedia:
        return Colors.green;
      case StatusAlat.dipesan:
        return Colors.orange;
      case StatusAlat.dipinjam:
        return Colors.blue;
      case StatusAlat.perbaikan:
        return Colors.red;
      case StatusAlat.tidak_tersedia:
        return Colors.grey;
    }
  }
}
