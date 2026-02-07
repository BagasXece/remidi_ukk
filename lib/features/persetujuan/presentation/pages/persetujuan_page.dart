import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/persetujuan/data/models/persetujuan_model.dart';
import 'package:peminjaman_alat_app/features/persetujuan/data/repositories/persetujuan_repository.dart';

import '../../bloc/persetujuan_bloc.dart';
import '../../bloc/persetujuan_event.dart';
import '../../bloc/persetujuan_state.dart';
import '../widgets/peminjaman_detail_card.dart';
import '../widgets/persetujuan_dialog.dart';
import '../widgets/status_badge.dart';

class PersetujuanPage extends StatefulWidget {
  const PersetujuanPage({Key? key}) : super(key: key);

  @override
  _PersetujuanPageState createState() => _PersetujuanPageState();
}

class _PersetujuanPageState extends State<PersetujuanPage>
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
          create: (context) =>
              PersetujuanBloc(repository: PersetujuanRepository())
                ..add(const LoadPeminjamanMenungguEvent())
                ..add(const LoadApprovalStatsEvent()),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Persetujuan Peminjaman'),
              bottom: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Menunggu Persetujuan'),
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
            body: BlocConsumer<PersetujuanBloc, PersetujuanState>(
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
                    _buildMenungguTab(context, state, user.id),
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
    final bloc = context.read<PersetujuanBloc>();
    bloc.add(const RefreshPeminjamanListEvent());
  }

  Widget _buildMenungguTab(
    BuildContext context,
    PersetujuanState state,
    String petugasId,
  ) {
    if (state.status == PersetujuanStatus.loading && !state.isRefreshing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.peminjamanMenunggu.isEmpty &&
        state.status == PersetujuanStatus.success) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Tidak ada peminjaman yang menunggu persetujuan',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Semua peminjaman sudah diproses',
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
        itemCount: state.peminjamanMenunggu.length,
        itemBuilder: (context, index) {
          final peminjaman = state.peminjamanMenunggu[index];

          // Cek apakah sedang diproses
          final isProcessing =
              state.selectedPeminjamanId == peminjaman.id &&
              (state.isApproving || state.isRejecting);

          return PeminjamanDetailCard(
            peminjaman: peminjaman,
            isProcessing: isProcessing,
            onApprove: () => _showApproveDialog(context, peminjaman, petugasId),
            onReject: () => _showRejectDialog(context, peminjaman, petugasId),
            onCheckAvailability: () => _checkAlatAvailability(
              context,
              peminjaman.items.map((item) => item.alatId).toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatistikTab(BuildContext context, PersetujuanState state) {
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Ringkasan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Ringkasan Hari Ini',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                        'Menunggu',
                        stats.totalMenunggu.toString(),
                        Icons.access_time,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Disetujui',
                        stats.totalDisetujui.toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Ditolak',
                        stats.totalDitolak.toString(),
                        Icons.cancel,
                        Colors.red,
                      ),
                      _buildStatCard(
                        'Selesai',
                        stats.totalSelesai.toString(),
                        Icons.done_all,
                        Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: stats.total > 0
                        ? (stats.totalDisetujui + stats.totalDitolak) /
                              stats.total
                        : 0,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Progress: ${((stats.total > 0 ? (stats.totalDisetujui + stats.totalDitolak) / stats.total : 0) * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Card Panduan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Panduan Persetujuan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildGuideItem(
                    Icons.check_circle,
                    'Setujui peminjaman jika:',
                    [
                      'Alat tersedia dan dalam kondisi baik',
                      'Peminjam memiliki status aktif',
                      'Jadwal peminjaman tidak bentrok',
                      'Durasi peminjaman wajar',
                    ],
                    Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildGuideItem(Icons.cancel, 'Tolak peminjaman jika:', [
                    'Alat sedang dalam perbaikan/hilang',
                    'Peminjam memiliki riwayat buruk',
                    'Jadwal peminjaman bentrok',
                    'Permintaan tidak wajar',
                  ], Colors.red),
                  const SizedBox(height: 12),
                  _buildGuideItem(Icons.warning, 'Perhatian:', [
                    'Setujui/tolak dalam 24 jam',
                    'Periksa ketersediaan alat terlebih dahulu',
                    'Pastikan alasan penolakan jelas',
                    'Log semua aktivitas persetujuan',
                  ], Colors.orange),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Card Aktivitas Terbaru
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aturan Persetujuan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.rule, color: Colors.blue),
                    title: const Text('Validasi Status Alat'),
                    subtitle: const Text(
                      'Pastikan alat tidak sedang dipinjam atau dipesan sebelum menyetujui',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.rule, color: Colors.blue),
                    title: const Text('Validasi Peminjam'),
                    subtitle: const Text(
                      'Cek status dan riwayat peminjaman peminjam',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.rule, color: Colors.blue),
                    title: const Text('Batas Waktu'),
                    subtitle: const Text(
                      'Peminjaman yang menunggu >24 jam otomatis dibatalkan',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.rule, color: Colors.blue),
                    title: const Text('Audit Trail'),
                    subtitle: const Text(
                      'Semua keputusan dicatat untuk keperluan audit',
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

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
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
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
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
                const Icon(Icons.circle, size: 8),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(point, style: const TextStyle(fontSize: 14)),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  void _showApproveDialog(
    BuildContext context,
    PeminjamanDetail peminjaman,
    String petugasId,
  ) {
    showDialog(
      context: context,
      builder: (context) => PersetujuanDialog(
        type: PersetujuanType.approve,
        peminjaman: peminjaman,
        onConfirm: (_) {
          Navigator.pop(context);
          context.read<PersetujuanBloc>().add(
            ApprovePeminjamanEvent(
              peminjamanId: peminjaman.id,
              petugasId: petugasId,
            ),
          );
        },
      ),
    );
  }

  void _showRejectDialog(
    BuildContext context,
    PeminjamanDetail peminjaman,
    String petugasId,
  ) {
    showDialog(
      context: context,
      builder: (context) => PersetujuanDialog(
        type: PersetujuanType.reject,
        peminjaman: peminjaman,
        onConfirm: (alasan) {
          Navigator.pop(context);
          context.read<PersetujuanBloc>().add(
            RejectPeminjamanEvent(
              peminjamanId: peminjaman.id,
              petugasId: petugasId,
              alasan: alasan,
            ),
          );
        },
      ),
    );
  }

  void _checkAlatAvailability(BuildContext context, List<String> alatIds) {
    final bloc = context.read<PersetujuanBloc>();
    bloc.add(CheckAlatAvailabilityEvent(alatIds));

    Future.delayed(const Duration(seconds: 1), () {
      final state = bloc.state;
      if (state.availabilityCheck != null) {
        _showAvailabilityResult(context, state.availabilityCheck!);
      }
    });
  }

  void _showAvailabilityResult(
    BuildContext context,
    Map<String, dynamic> result,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hasil Pemeriksaan Alat'),
        content: result['allAvailable'] == true
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Semua alat tersedia dan siap dipinjam',
                    textAlign: TextAlign.center,
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning, color: Colors.orange, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Beberapa alat tidak tersedia:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...(result['unavailableAlat'] as List).map((alat) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.inventory, size: 16),
                      title: Text('${alat['kode']} - ${alat['nama']}'),
                      subtitle: Text('Status: ${alat['status']}'),
                    );
                  }).toList(),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }
}
