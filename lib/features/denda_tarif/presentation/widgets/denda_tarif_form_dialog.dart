import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/domain/entities/denda_tarif.dart';
import 'package:peminjaman_alat_app/features/kategori/presentation/bloc/kategori_bloc.dart';
import 'package:peminjaman_alat_app/features/kategori/presentation/bloc/kategori_state.dart';

class DendaTarifFormDialog extends StatefulWidget {
  final DendaTarif? dendaTarif;

  const DendaTarifFormDialog({Key? key, this.dendaTarif}) : super(key: key);

  @override
  State<DendaTarifFormDialog> createState() => _DendaTarifFormDialogState();
}

class _DendaTarifFormDialogState extends State<DendaTarifFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _subKategoriId;
  late JenisDenda _jenisDenda;
  late TextEditingController _tarifController;
  late TextEditingController _keteranganController;

  @override
  void initState() {
    super.initState();
    _subKategoriId = widget.dendaTarif?.subKategoriId ?? '';
    _jenisDenda = widget.dendaTarif?.jenisDenda ?? JenisDenda.keterlambatan;
    _tarifController = TextEditingController(
      text: widget.dendaTarif?.tarif.toString() ?? '',
    );
    _keteranganController = TextEditingController(
      text: widget.dendaTarif?.keterangan ?? '',
    );
  }

  @override
  void dispose() {
    _tarifController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.dendaTarif == null ? 'Tambah Denda Tarif' : 'Edit Denda Tarif',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<KategoriBloc, KategoriState>(
                builder: (context, state) {
                  final subCategories = state.subKategoriList;

                  return DropdownButtonFormField<String>(
                    value: _subKategoriId.isEmpty ? null : _subKategoriId,
                    decoration: const InputDecoration(
                      labelText: 'Sub Kategori',
                    ),
                    items: subCategories.map<DropdownMenuItem<String>>((sc) {
                      return DropdownMenuItem<String>(
                        value: sc.id,
                        child: Text(sc.nama),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _subKategoriId = value!;
                      });
                    },
                    validator: (value) => value == null || value.isEmpty
                        ? 'Pilih sub kategori'
                        : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<JenisDenda>(
                value: _jenisDenda,
                decoration: const InputDecoration(labelText: 'Jenis Denda'),
                items: JenisDenda.values.map((jd) {
                  return DropdownMenuItem(
                    value: jd,
                    child: Text(jd.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _jenisDenda = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tarifController,
                decoration: const InputDecoration(
                  labelText: 'Tarif (Rupiah)',
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Masukkan tarif';
                  if (int.tryParse(value) == null)
                    return 'Masukkan angka valid';
                  if (int.parse(value) <= 0) return 'Tarif harus > 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _keteranganController,
                decoration: const InputDecoration(labelText: 'Keterangan'),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newDendaTarif = DendaTarif(
                id: widget.dendaTarif?.id ?? '',
                subKategoriId: _subKategoriId,
                jenisDenda: _jenisDenda,
                tarif: int.parse(_tarifController.text),
                keterangan: _keteranganController.text,
                createdAt: widget.dendaTarif?.createdAt ?? DateTime.now(),
              );
              Navigator.pop(context, newDendaTarif);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
