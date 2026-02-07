import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/alat/presentation/dialogs/confirm_dialog.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_state.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';
import 'package:peminjaman_alat_app/features/peminjaman/presentation/widgets/peminjaman_card.dart';
import 'package:peminjaman_alat_app/features/peminjaman/presentation/widgets/peminjaman_form_widget.dart';
import 'package:peminjaman_alat_app/features/peminjaman/presentation/dialogs/detail_dialog.dart';
import 'package:peminjaman_alat_app/features/peminjaman/presentation/widgets/status_update_dialog.dart';

class PeminjamanAdminPage extends StatefulWidget {
  const PeminjamanAdminPage({Key? key}) : super(key: key);

  @override
  _PeminjamanAdminPageState createState() => _PeminjamanAdminPageState();
}

class _PeminjamanAdminPageState extends State<PeminjamanAdminPage> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'semua';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<PeminjamanBloc>().add(const LoadPeminjamanEvent());
    context.read<PeminjamanBloc>().add(const LoadPeminjamanStatsEvent());
  }

  void _handleSearch(String query) {
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<PeminjamanBloc>().add(
        LoadPeminjamanEvent(
          filterStatus: _selectedFilter == 'semua' ? null : _selectedFilter,
          searchQuery: query.isEmpty ? null : query,
        ),
      );
    });
  }

  void _handleFilterChange(String? value) {
    if (value != null) {
      setState(() {
        _selectedFilter = value;
      });

      context.read<PeminjamanBloc>().add(
        LoadPeminjamanEvent(
          filterStatus: value == 'semua' ? null : value,
          searchQuery: _searchController.text.isEmpty
              ? null
              : _searchController.text,
        ),
      );
    }
  }

  void _showCreateForm() {
    context.read<PeminjamanBloc>().add(const SelectPeminjamanEvent(null));
  }

  void _showEditForm(String peminjamanId) {
    final state = context.read<PeminjamanBloc>().state;
    final peminjaman = state.peminjamanList.firstWhere(
      (p) => p.id == peminjamanId,
      orElse: () => throw Exception('Peminjaman tidak ditemukan'),
    );

    context.read<PeminjamanBloc>().add(SelectPeminjamanEvent(peminjaman));
  }

  void _hideForm() {
    context.read<PeminjamanBloc>().add(const SelectPeminjamanEvent(null));
  }

  void _showDeleteDialog(String id, String kodePeminjaman) {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Peminjaman',
        message:
            'Apakah Anda yakin ingin menghapus peminjaman "$kodePeminjaman"?',
        onConfirm: () {
          context.read<PeminjamanBloc>().add(DeletePeminjamanEvent(id));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Peminjaman "$kodePeminjaman" berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showDetailDialog(Peminjaman peminjaman) {
    showDialog(
      context: context,
      builder: (context) => DetailDialog(
        title: 'Detail Peminjaman',
        content: _buildDetailContent(peminjaman),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          if (peminjaman.status.canEdit)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<PeminjamanBloc>().add(
                  SelectPeminjamanEvent(peminjaman),
                );
              },
              child: const Text('Edit'),
            ),
        ],
      ),
    );
  }

  void _showStatusUpdateDialog(Peminjaman peminjaman) {
    final currentUser = context.read<AuthBloc>().state.user;
    if (currentUser == null) return;

    showDialog(
      context: context,
      builder: (context) => StatusUpdateDialog(
        currentStatus: peminjaman.status,
        onStatusSelected: (newStatus) {
          Navigator.pop(context);
          context.read<PeminjamanBloc>().add(
            UpdatePeminjamanStatusEvent(
              peminjamanId: peminjaman.id,
              newStatus: newStatus,
              userId: currentUser.id,
            ),
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Status peminjaman berhasil diubah ke ${newStatus.displayName}',
              ),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailContent(Peminjaman peminjaman) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDetailRow('Kode', peminjaman.kodePeminjaman),
          _buildDetailRow('Status', peminjaman.status.displayName),
          _buildDetailRow(
            'Peminjam',
            '${peminjaman.peminjamNama} (${peminjaman.peminjamEmail})',
          ),
          _buildDetailRow(
            'Tanggal Dibuat',
            dateFormat.format(peminjaman.createdAt),
          ),
          if (peminjaman.disetujuiOlehNama != null)
            _buildDetailRow('Disetujui Oleh', peminjaman.disetujuiOlehNama!),
          if (peminjaman.disetujuiPada != null)
            _buildDetailRow(
              'Disetujui Pada',
              dateFormat.format(peminjaman.disetujuiPada!),
            ),
          _buildDetailRow('Total Item', peminjaman.totalItems.toString()),
          _buildDetailRow('Item Dipinjam', peminjaman.itemsDipinjam.toString()),
          _buildDetailRow(
            'Item Dikembalikan',
            peminjaman.itemsDikembalikan.toString(),
          ),
          if (peminjaman.itemsTerlambat > 0)
            _buildDetailRow(
              'Item Terlambat',
              peminjaman.itemsTerlambat.toString(),
            ),

          const SizedBox(height: 16),
          const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
          ...peminjaman.items.map((item) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.alatKode} - ${item.alatNama}'),
                    Text(
                      'Kategori: ${item.kategoriNama} > ${item.subKategoriNama}',
                    ),
                    Text('Jatuh Tempo: ${dateFormat.format(item.jatuhTempo)}'),
                    Text('Status: ${item.status.displayName}'),
                    if (item.denda != null && item.denda! > 0)
                      Text('Denda: ${currencyFormat.format(item.denda)}'),
                    if (item.isOverdue)
                      Text(
                        'TERLAMBAT ${item.overdueDays} HARI',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (!authState.isAdmin && authState.isAuthenticated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Akses ditolak. Hanya admin yang dapat mengelola peminjaman.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: BlocConsumer<PeminjamanBloc, PeminjamanState>(
        listener: (context, state) {
          if (state.status == PeminjamanStatusState.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Terjadi kesalahan'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          // Cek authorization
          final authState = context.read<AuthBloc>().state;
          if (!authState.isAdmin) {
            return const Center(
              child: Text(
                'Akses ditolak. Hanya admin yang dapat mengakses halaman ini.',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
            );
          }

          if (state.status == PeminjamanStatusState.loading &&
              !state.isCreating &&
              !state.isUpdating &&
              !state.isDeleting &&
              state.peminjamanList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header dengan statistik
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kelola Data Peminjaman',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Kelola semua transaksi peminjaman alat',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      _buildStatsRow(state.stats),
                      const SizedBox(height: 16),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 600) {
                            return Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: _handleSearch,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Cari kode, nama, atau email...',
                                      prefixIcon: const Icon(Icons.search),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[50],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  width: 200,
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedFilter,
                                    decoration: const InputDecoration(
                                      labelText: 'Filter Status',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: [
                                      const DropdownMenuItem(
                                        value: 'semua',
                                        child: Text('Semua Status'),
                                      ),
                                      ...PeminjamanStatus.values.map((status) {
                                        return DropdownMenuItem(
                                          value: status.name,
                                          child: Text(status.displayName),
                                        );
                                      }).toList(),
                                    ],
                                    onChanged: _handleFilterChange,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: _searchController,
                                  onChanged: _handleSearch,
                                  decoration: InputDecoration(
                                    hintText: 'Cari kode, nama, atau email...',
                                    prefixIcon: const Icon(Icons.search),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  value: _selectedFilter,
                                  decoration: const InputDecoration(
                                    labelText: 'Filter Status',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: [
                                    const DropdownMenuItem(
                                      value: 'semua',
                                      child: Text('Semua Status'),
                                    ),
                                    ...PeminjamanStatus.values.map((status) {
                                      return DropdownMenuItem(
                                        value: status.name,
                                        child: Text(status.displayName),
                                      );
                                    }).toList(),
                                  ],
                                  onChanged: _handleFilterChange,
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Form atau List
              Expanded(
                child: state.showForm
                    ? PeminjamanFormWidget(
                        initialPeminjaman: state.selectedPeminjaman,
                        onCancel: _hideForm,
                        onSubmit: (peminjaman) {
                          if (state.selectedPeminjaman == null) {
                            // Create
                            context.read<PeminjamanBloc>().add(
                              CreatePeminjamanEvent(
                                peminjamId: peminjaman.peminjamId,
                                items: peminjaman.items,
                              ),
                            );
                          } else {
                            // Update
                            context.read<PeminjamanBloc>().add(
                              UpdatePeminjamanEvent(peminjaman),
                            );
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                state.selectedPeminjaman == null
                                    ? 'Peminjaman berhasil dibuat'
                                    : 'Peminjaman berhasil diperbarui',
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                      )
                    : PeminjamanListWidget(
                        peminjamanList: state.filteredPeminjamanList,
                        isLoading:
                            state.status == PeminjamanStatusState.loading ||
                            state.isCreating ||
                            state.isUpdating ||
                            state.isDeleting,
                        onEdit: _showEditForm,
                        onDelete: _showDeleteDialog,
                        onViewDetail: _showDetailDialog,
                        onUpdateStatus: _showStatusUpdateDialog,
                        onRefresh: _loadData,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsRow(Map<String, dynamic>? stats) {
    if (stats == null) return Container();

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildStatCard(
          'Menunggu',
          stats['menunggu'].toString(),
          Colors.orange,
          Icons.access_time,
        ),
        _buildStatCard(
          'Disetujui',
          stats['disetujui'].toString(),
          Colors.green,
          Icons.check_circle,
        ),
        _buildStatCard(
          'Ditolak',
          stats['ditolak'].toString(),
          Colors.red,
          Icons.cancel,
        ),
        _buildStatCard(
          'Dibatalkan',
          stats['dibatalkan'].toString(),
          Colors.grey,
          Icons.block,
        ),
        _buildStatCard(
          'Selesai',
          stats['selesai'].toString(),
          Colors.blue,
          Icons.done_all,
        ),
        _buildStatCard(
          'Terlambat',
          stats['keterlambatan'].toString(),
          Colors.red,
          Icons.warning,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }
}
