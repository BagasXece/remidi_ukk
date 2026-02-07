import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_state.dart';
import '../../../alat/domain/entities/alat.dart';
import '../../domain/entities/peminjaman_item.dart';

class PeminjamanItemFormWidget extends StatefulWidget {
  final Function(PeminjamanItem) onAddItem;
  final String peminjamanId;
  final bool canAddItems;
  final List<String> existingAlatIds;

  const PeminjamanItemFormWidget({
    Key? key,
    required this.onAddItem,
    required this.peminjamanId,
    required this.canAddItems,
    required this.existingAlatIds,
  }) : super(key: key);

  @override
  _PeminjamanItemFormWidgetState createState() =>
      _PeminjamanItemFormWidgetState();
}

class _PeminjamanItemFormWidgetState extends State<PeminjamanItemFormWidget> {
  final _alatSearchController = TextEditingController();
  final _jatuhTempoController = TextEditingController();
  Alat? _selectedAlat;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _updateJatuhTempoText();
  }

  void _updateJatuhTempoText() {
    _jatuhTempoController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
  }

  void _handleAlatSearch(String query) {
    if (query.length < 2) return;

    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<PeminjamanBloc>().add(SearchAvailableAlatEvent(query));
    });
  }

  void _selectAlat(Alat alat) {
    setState(() {
      _selectedAlat = alat;
      _alatSearchController.text = '${alat.kode} - ${alat.nama}';
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _updateJatuhTempoText();
      });
    }
  }

  void _addItem() {
    if (_selectedAlat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih alat terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!widget.canAddItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak bisa menambah item pada peminjaman ini'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (widget.existingAlatIds.contains(_selectedAlat!.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alat ini sudah ditambahkan'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final item =
        PeminjamanItem.create(
          peminjamanId: widget.peminjamanId,
          alatId: _selectedAlat!.id,
          jatuhTempo: _selectedDate,
        ).copyWith(
          alatKode: _selectedAlat!.kode,
          alatNama: _selectedAlat!.nama,
          subKategoriNama: _selectedAlat!.subKategoriNama,
          kategoriNama: _selectedAlat!.kategoriNama,
        );

    widget.onAddItem(item);

    // Reset form
    setState(() {
      _selectedAlat = null;
      _alatSearchController.clear();
      _selectedDate = DateTime.now().add(const Duration(days: 7));
      _updateJatuhTempoText();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeminjamanBloc, PeminjamanState>(
      builder: (context, state) {
        final searchResults = state.alatSearchResults;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tambah Alat',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cari Alat Tersedia',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          TextField(
                            controller: _alatSearchController,
                            decoration: InputDecoration(
                              hintText: 'Ketik kode atau nama alat...',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _selectedAlat != null
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        setState(() {
                                          _selectedAlat = null;
                                          _alatSearchController.clear();
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: _handleAlatSearch,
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
                            'Jatuh Tempo',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: AbsorbPointer(
                              child: TextFormField(
                                controller: _jatuhTempoController,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.calendar_today),
                                  suffixIcon: Icon(Icons.arrow_drop_down),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: ElevatedButton.icon(
                        onPressed: _addItem,
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah'),
                      ),
                    ),
                  ],
                ),

                if (searchResults != null &&
                    searchResults.isNotEmpty &&
                    _selectedAlat == null)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    margin: const EdgeInsets.only(top: 8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final alat = searchResults[index] as Alat;
                          final isAlreadyAdded = widget.existingAlatIds
                              .contains(alat.id);

                          return ListTile(
                            leading: const Icon(Icons.inventory),
                            title: Text(alat.nama),
                            subtitle: Text(
                              '${alat.kode} - ${alat.kategoriNama} > ${alat.subKategoriNama}',
                            ),
                            trailing: isAlreadyAdded
                                ? const Icon(Icons.check, color: Colors.green)
                                : null,
                            onTap: isAlreadyAdded
                                ? null
                                : () => _selectAlat(alat),
                            enabled: !isAlreadyAdded,
                          );
                        },
                      ),
                    ),
                  ),

                if (_selectedAlat != null)
                  Card(
                    color: Colors.green[50],
                    margin: const EdgeInsets.only(top: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedAlat!.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${_selectedAlat!.kode} - ${_selectedAlat!.kategoriNama} > ${_selectedAlat!.subKategoriNama}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _alatSearchController.dispose();
    _jatuhTempoController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }
}
