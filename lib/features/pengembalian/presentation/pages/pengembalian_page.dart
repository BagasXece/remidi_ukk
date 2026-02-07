import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/pengembalian/data/models/pengembalian_model.dart';
import 'package:peminjaman_alat_app/features/pengembalian/data/repositories/pengembalian_repository.dart';
import '../../bloc/pengembalian_bloc.dart';
import '../../bloc/pengembalian_event.dart';
import '../../bloc/pengembalian_state.dart';
import '../widgets/peminjaman_aktif_card.dart';
import '../widgets/pengembalian_dialog.dart';

class PengembalianPage extends StatefulWidget {
  const PengembalianPage({Key? key}) : super(key: key);

  @override
  _PengembalianPageState createState() => _PengembalianPageState();
}

class _PengembalianPageState extends State<PengembalianPage> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (!authState.isAuthenticated || !authState.isPetugas) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
      builder: (context, authState) {
        if (!authState.isAuthenticated || authState.user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authState.user!;

        return BlocProvider(
          create: (context) => PengembalianBloc(
            repository: PengembalianRepository(),
          )..add(const LoadPeminjamanAktifEvent())
          ..add(const LoadPengembalianStatsEvent()),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Pengembalian Alat'),
              bottom: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Peminjaman Aktif'),
                  Tab(text: 'Statistik'),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => _refreshData(context),
                ),
              ],
            ),
            body: BlocConsumer<PengembalianBloc, PengembalianState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
                if (state.successMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.successMessage!),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              builder: (context, state) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPeminjamanAktifTab(context, state, user.id),
                    _buildStatistikTab(context, state),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _refreshData(BuildContext context) {
    final bloc = context.read<PengembalianBloc>();
    bloc.add(const RefreshPengembalianDataEvent());
  }

  Widget _buildPeminjamanAktifTab(
    BuildContext context, 
    PengembalianState state,
    String petugasId,
  ) {
    if (state.status == PengembalianStatus.loading && !state.isRefreshing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.peminjamanAktif.isEmpty && 
        state.status == PengembalianStatus.success) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Tidak ada peminjaman aktif',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Semua alat sudah dikembalikan',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _refreshData(context);
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: state.peminjamanAktif.length,
        itemBuilder: (context, index) {
          final peminjaman = state.peminjamanAktif[index];
          
          return PeminjamanAktifCard(
            peminjaman: peminjaman,
            onKembalikan: (item) {
              _showPengembalianDialog(
                context, 
                item, 
                petugasId,
                peminjaman.peminjamNama,
              );
            },
            isProcessing: state.selectedItemId != null &&
                peminjaman.items.any((item) => item.id == state.selectedItemId),
          );
        },
      ),
    );
  }

  Widget _buildStatistikTab(
    BuildContext context, 
    PengembalianState state,
  ) {
    final stats = state.stats;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ringkasan Hari Ini
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Ringkasan Pengembalian Hari Ini',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _buildStatCard(
                        'Total Pengembalian',
                        stats['total_pengembalian']?.toString() ?? '0',
                        Icons.assignment_returned,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Total Denda',
                        'Rp ${stats['total_denda']?.toString() ?? '0'}',
                        Icons.money,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Terlambat',
                        stats['terlambat_count']?.toString() ?? '0',
                        Icons.timer_off,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Rusak/Hilang',
                        '${stats['rusak_count'] ?? '0'}/${stats['hilang_count'] ?? '0'}',
                        Icons.warning,
                        Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Panduan Pengembalian
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Panduan Pengembalian',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildGuideItem(
                    Icons.checklist,
                    'Langkah Pengembalian:',
                    [
                      '1. Verifikasi identitas peminjam',
                      '2. Periksa kondisi fisik alat',
                      '3. Catat tanggal pengembalian aktual',
                      '4. Tentukan kondisi alat (baik/rusak/hilang)',
                      '5. Hitung denda jika ada keterlambatan',
                      '6. Konfirmasi dengan peminjam',
                    ],
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildGuideItem(
                    Icons.calculate,
                    'Perhitungan Denda:',
                    [
                      '• Tier 1: 3 hari pertama × tarif normal',
                      '• Tier 2: hari 4-7 × tarif × 2',
                      '• Tier 3: hari ke-8+ × tarif × 3',
                      '• Rusak: 30% dari harga alat',
                      '• Hilang: 100% dari harga alat',
                      '• Maksimal denda: 150% harga alat',
                    ],
                    Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildGuideItem(
                    Icons.warning,
                    'Perhatian:',
                    [
                      '• Tidak bisa kembalikan peminjaman selesai',
                      '• Data pengembalian tidak bisa diubah',
                      '• Denda final setelah disimpan',
                      '• Pastikan alat sesuai yang dipinjam',
                    ],
                    Colors.red,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Aturan Denda
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aturan Denda',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DataTable(
                    columnSpacing: 8,
                    columns: const [
                      DataColumn(label: Text('Kondisi')),
                      DataColumn(label: Text('Denda')),
                      DataColumn(label: Text('Keterangan')),
                    ],
                    rows: [
                      _buildDendaRow('Terlambat Tier 1', '×1 tarif', 'Hari 1-3'),
                      _buildDendaRow('Terlambat Tier 2', '×2 tarif', 'Hari 4-7'),
                      _buildDendaRow('Terlambat Tier 3', '×3 tarif', 'Hari 8+'),
                      _buildDendaRow('Rusak', '30% harga', 'Kondisi rusak'),
                      _buildDendaRow('Hilang', '100% harga', 'Ganti rugi'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.yellow[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Note: Total denda maksimal 150% dari harga alat. '
                      'Tarif denda per hari berdasarkan kategori alat.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(
    IconData icon,
    String title,
    List<String> points,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...points.map((point) {
          return Padding(
            padding: const EdgeInsets.only(left: 32.0, bottom: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.arrow_right, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    point,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  DataRow _buildDendaRow(String kondisi, String denda, String keterangan) {
    return DataRow(cells: [
      DataCell(Text(kondisi)),
      DataCell(Text(denda, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Text(keterangan)),
    ]);
  }

  void _showPengembalianDialog(
    BuildContext context,
    PeminjamanItemAktif item,
    String petugasId,
    String peminjamNama,
  ) {
    showDialog(
      context: context,
      builder: (context) => PengembalianDialog(
        item: item,
        peminjamNama: peminjamNama,
        onConfirm: (kondisi, catatan) {
          Navigator.pop(context);
          _prosesPengembalian(
            context,
            item.id,
            kondisi,
            petugasId,
            catatan,
          );
        },
      ),
    );
  }

  void _prosesPengembalian(
    BuildContext context,
    String itemId,
    String kondisi,
    String petugasId,
    String catatan,
  ) {
    final bloc = context.read<PengembalianBloc>();
    bloc.add(ProsesPengembalianEvent(
      peminjamanItemId: itemId,
      kondisiKembali: kondisi,
      petugasId: petugasId,
      catatan: catatan,
    ));
  }
}