import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_state.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_item.dart';

class BuatPeminjamanPage extends StatefulWidget {
  final Alat? selectedAlat;

  const BuatPeminjamanPage({Key? key, this.selectedAlat}) : super(key: key);

  @override
  _BuatPeminjamanPageState createState() => _BuatPeminjamanPageState();
}

class _BuatPeminjamanPageState extends State<BuatPeminjamanPage> {
  final _formKey = GlobalKey<FormState>();
  final List<Alat> _selectedAlatList = [];
  DateTime? _tanggalMulai;
  DateTime? _tanggalKembali;
  final TextEditingController _alasanController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedAlat != null) {
      _selectedAlatList.add(widget.selectedAlat!);
    }
    _tanggalMulai = DateTime.now();
    _tanggalKembali = DateTime.now().add(const Duration(days: 7));

    // Load available tools initially
    context.read<PeminjamanBloc>().add(const SearchAvailableAlatEvent(''));
  }

  @override
  void dispose() {
    _alasanController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String? _validateForm() {
    if (_selectedAlatList.isEmpty) {
      return 'Pilih minimal satu alat yang akan dipinjam';
    }
    if (_tanggalMulai == null) {
      return 'Pilih tanggal mulai';
    }
    if (_tanggalKembali == null) {
      return 'Pilih tanggal kembali';
    }
    if (_tanggalKembali!.isBefore(_tanggalMulai!)) {
      return 'Tanggal kembali harus setelah tanggal mulai';
    }
    if (_tanggalMulai!.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    )) {
      return 'Tanggal mulai tidak boleh di masa lalu';
    }
    return null;
  }

  void _submitForm(BuildContext context, String userId) {
    final error = _validateForm();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

    _showConfirmationDialog(context, userId);
  }

  void _showConfirmationDialog(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Peminjaman'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jumlah Alat: ${_selectedAlatList.length}'),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 150),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _selectedAlatList.length,
                itemBuilder: (context, index) => Text(
                  '- ${_selectedAlatList[index].nama}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Mulai: ${DateFormat('dd MMM yyyy').format(_tanggalMulai!)}'),
            Text(
              'Kembali: ${DateFormat('dd MMM yyyy').format(_tanggalKembali!)}',
            ),
            if (_alasanController.text.isNotEmpty)
              Text('Alasan: ${_alasanController.text}'),
            const SizedBox(height: 16),
            const Text('Apakah data sudah benar?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processPeminjaman(context, userId);
            },
            child: const Text('Ya, Ajukan'),
          ),
        ],
      ),
    );
  }

  void _processPeminjaman(BuildContext context, String userId) {
    setState(() => _isSubmitting = true);

    // Create PeminjamanItems
    final items = _selectedAlatList.map((alat) {
      return PeminjamanItem.create(
        peminjamanId: '',
        alatId: alat.id,
        jatuhTempo: _tanggalKembali!,
      );
    }).toList();

    final bloc = context.read<PeminjamanBloc>();
    bloc.add(CreatePeminjamanEvent(peminjamId: userId, items: items));
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final initialDate = isStartDate
        ? (_tanggalMulai ?? DateTime.now())
        : (_tanggalKembali ?? DateTime.now());

    final firstDate = isStartDate
        ? DateTime.now()
        : (_tanggalMulai ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _tanggalMulai = picked;
          if (_tanggalKembali != null && _tanggalKembali!.isBefore(picked)) {
            _tanggalKembali = picked.add(const Duration(days: 1));
          }
        } else {
          _tanggalKembali = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PeminjamanBloc, PeminjamanState>(
      listener: (context, state) {
        if (state.status == PeminjamanStatusState.success && _isSubmitting) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Peminjaman berhasil diajukan'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (state.status == PeminjamanStatusState.failure &&
            _isSubmitting) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ?? 'Gagal mengajukan peminjaman',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (!authState.isAuthenticated || authState.user == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final user = authState.user!;

            return Scaffold(
              appBar: AppBar(title: const Text('Buat Peminjaman Baru')),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Card Info Peminjam
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Informasi Peminjam',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.person),
                                title: Text(user.displayName),
                                subtitle: Text(user.email),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Pilih Alat
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '1. Pilih Alat',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (_selectedAlatList.isNotEmpty)
                                _buildSelectedAlatList(),
                              const SizedBox(height: 16),
                              _buildPilihAlatSection(context, state),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tanggal Peminjaman
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '2. Tentukan Tanggal',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ListTile(
                                title: const Text('Tanggal Mulai'),
                                subtitle: Text(
                                  _tanggalMulai != null
                                      ? DateFormat(
                                          'dd MMM yyyy',
                                        ).format(_tanggalMulai!)
                                      : 'Pilih tanggal',
                                ),
                                trailing: const Icon(Icons.calendar_today),
                                onTap: () => _selectDate(context, true),
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ListTile(
                                title: const Text('Tanggal Kembali'),
                                subtitle: Text(
                                  _tanggalKembali != null
                                      ? DateFormat(
                                          'dd MMM yyyy',
                                        ).format(_tanggalKembali!)
                                      : 'Pilih tanggal',
                                ),
                                trailing: const Icon(Icons.calendar_today),
                                onTap: () => _selectDate(context, false),
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (_tanggalMulai != null &&
                                  _tanggalKembali != null)
                                Text(
                                  'Durasi: ${_tanggalKembali!.difference(_tanggalMulai!).inDays + 1} hari',
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.blue,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Alasan Peminjaman
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '3. Alasan Peminjaman (Opsional)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _alasanController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  hintText:
                                      'Jelaskan alasan dan tujuan peminjaman alat...',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Submit Button
                      _isSubmitting
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: () => _submitForm(context, user.id),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: const Text(
                                'AJUKAN PEMINJAMAN',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),

                      const SizedBox(height: 16),
                      // Info
                      Card(
                        color: Colors.blue[50],
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: const Text(
                            '• Peminjaman akan diverifikasi oleh petugas\n'
                            '• Alat harus dikembalikan sesuai jadwal\n'
                            '• Keterlambatan pengembalian dikenakan denda\n'
                            '• Alat yang rusak/hilang menjadi tanggung jawab peminjam',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSelectedAlatList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Alat yang dipilih:',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        ..._selectedAlatList.map(
          (alat) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: Colors.green[50],
            child: ListTile(
              dense: true,
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
              title: Text(
                alat.nama,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Kode: ${alat.kode}',
                style: const TextStyle(fontSize: 11),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.red,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _selectedAlatList.remove(alat);
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Menghapus _buildAlatSelectedCard yang lama karena sudah diganti _buildSelectedAlatList

  Widget _buildPilihAlatSection(BuildContext context, PeminjamanState state) {
    // Cast dynamic list to List<Alat> safely
    final alatList = state.alatSearchResults?.whereType<Alat>().toList() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari alat (nama/kode)...',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                context.read<PeminjamanBloc>().add(
                  const SearchAvailableAlatEvent(''),
                );
              },
            ),
          ),
          onChanged: (value) {
            // Simple debounce can be added here if needed, sticking to direct call for now
            context.read<PeminjamanBloc>().add(SearchAvailableAlatEvent(value));
          },
        ),
        const SizedBox(height: 8),
        if (state.status == PeminjamanStatusState.loading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (alatList.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Tidak ada alat tersedia yang ditemukan.'),
          )
        else
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ListView.separated(
              itemCount: alatList.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final alat = alatList[index];
                final isSelected = _selectedAlatList.any(
                  (a) => a.id == alat.id,
                );

                return ListTile(
                  leading: Icon(
                    isSelected ? Icons.check_box : Icons.add_box_outlined,
                    color: isSelected ? Colors.green : Colors.blue,
                  ),
                  title: Text(alat.nama),
                  subtitle: Text('${alat.kode} - ${alat.statusText}'),
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedAlatList.removeWhere((a) => a.id == alat.id);
                      } else {
                        _selectedAlatList.add(alat);
                      }
                    });
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
