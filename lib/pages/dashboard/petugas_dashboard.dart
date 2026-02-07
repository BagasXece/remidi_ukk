import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../features/persetujuan/bloc/persetujuan_bloc.dart';
import '../../features/persetujuan/bloc/persetujuan_state.dart';
import '../../features/persetujuan/bloc/persetujuan_event.dart';
import '../../features/pengembalian/bloc/pengembalian_bloc.dart';
import '../../features/pengembalian/bloc/pengembalian_state.dart';
import '../../features/pengembalian/bloc/pengembalian_event.dart';

class PetugasDashboard extends StatefulWidget {
  const PetugasDashboard({Key? key}) : super(key: key);

  @override
  State<PetugasDashboard> createState() => _PetugasDashboardState();
}

class _PetugasDashboardState extends State<PetugasDashboard> {
  @override
  void initState() {
    super.initState();
    context.read<PersetujuanBloc>().add(const LoadPeminjamanMenungguEvent());
    context.read<PersetujuanBloc>().add(const LoadApprovalStatsEvent());
    context.read<PengembalianBloc>().add(const LoadPeminjamanAktifEvent());
    context.read<PengembalianBloc>().add(const LoadPengembalianStatsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Icon(
                    Icons.assignment_ind,
                    size: 64,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Dashboard Petugas',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selamat datang, ${authState.user?.displayName ?? "Petugas"}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          BlocBuilder<PersetujuanBloc, PersetujuanState>(
            builder: (context, persetujuanState) {
              return BlocBuilder<PengembalianBloc, PengembalianState>(
                builder: (context, pengembalianState) {
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: MediaQuery.of(context).size.width > 900
                        ? 4
                        : MediaQuery.of(context).size.width > 600
                        ? 3
                        : 2,
                    childAspectRatio: MediaQuery.of(context).size.width > 600
                        ? 1.8
                        : 1.3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _buildStatCard(
                        'Menunggu Persetujuan',
                        persetujuanState.stats.totalMenunggu.toString(),
                        Icons.hourglass_empty,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Peminjaman Aktif',
                        (pengembalianState.stats['total_aktif'] ?? 0)
                            .toString(),
                        Icons.play_circle_fill,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Menunggu Pengembalian',
                        (pengembalianState
                                    .stats['total_menunggu_pengembalian'] ??
                                0)
                            .toString(),
                        Icons.assignment_return,
                        Colors.purple,
                      ),
                      _buildStatCard(
                        'Selesai Hari Ini',
                        (pengembalianState.stats['selesai_hari_ini'] ?? 0)
                            .toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width > 900
                ? 4
                : MediaQuery.of(context).size.width > 600
                ? 3
                : 2,
            childAspectRatio: MediaQuery.of(context).size.width > 600
                ? 1.5
                : 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildDashboardItem(
                'Persetujuan Peminjaman',
                Icons.check_circle,
                Colors.green,
                () => Navigator.pushNamed(context, '/persetujuan'),
              ),
              _buildDashboardItem(
                'Pengembalian',
                Icons.keyboard_return,
                Colors.orange,
                () => Navigator.pushNamed(context, '/pengembalian'),
              ),
              _buildDashboardItem(
                'Daftar Alat',
                Icons.inventory,
                Colors.blue,
                () => Navigator.pushNamed(context, '/alat'),
              ),
              _buildDashboardItem(
                'Laporan',
                Icons.assessment,
                Colors.purple,
                () => Navigator.pushNamed(context, '/reports'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          BlocBuilder<PersetujuanBloc, PersetujuanState>(
            builder: (context, persetujuanState) {
              return BlocBuilder<PengembalianBloc, PengembalianState>(
                builder: (context, pengembalianState) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aktivitas Terbaru',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (persetujuanState.status ==
                                  PersetujuanStatus.loading ||
                              pengembalianState.status ==
                                  PengembalianStatus.loading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else
                            _buildActivitiesList(
                              persetujuanState,
                              pengembalianState,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesList(
    PersetujuanState persetujuanState,
    PengembalianState pengembalianState,
  ) {
    final activities = <Widget>[];
    final menungguList = persetujuanState.peminjamanMenunggu.take(2).toList();
    for (final peminjaman in menungguList) {
      activities.add(
        ListTile(
          leading: const Icon(Icons.hourglass_empty, color: Colors.orange),
          title: Text('Persetujuan: ${peminjaman.kodePeminjaman}'),
          subtitle: Text(
            '${peminjaman.peminjam.displayName} - Menunggu persetujuan',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, '/persetujuan'),
        ),
      );
    }
    final aktifList = pengembalianState.peminjamanAktif.take(2).toList();
    for (final peminjaman in aktifList) {
      final earliestDueDate = peminjaman.items.isNotEmpty
          ? peminjaman.items
                .map((item) => item.jatuhTempo)
                .reduce((a, b) => a.isBefore(b) ? a : b)
          : null;
      final daysRemaining = earliestDueDate != null
          ? earliestDueDate.difference(DateTime.now()).inDays
          : 0;
      String subtitle;
      Color iconColor;
      if (daysRemaining < 0) {
        subtitle =
            '${peminjaman.peminjamNama} - Terlambat ${daysRemaining.abs()} hari';
        iconColor = Colors.red;
      } else if (daysRemaining == 0) {
        subtitle = '${peminjaman.peminjamNama} - Jatuh tempo hari ini';
        iconColor = Colors.orange;
      } else {
        subtitle =
            '${peminjaman.peminjamNama} - Jatuh tempo $daysRemaining hari lagi';
        iconColor = Colors.blue;
      }
      activities.add(
        ListTile(
          leading: Icon(Icons.assignment_return, color: iconColor),
          title: Text('Peminjaman: ${peminjaman.kodePeminjaman}'),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, '/pengembalian'),
        ),
      );
    }
    if (activities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.check_circle_outline, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'Tidak ada aktivitas yang perlu ditindaklanjuti',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        ...activities,
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/persetujuan'),
              icon: const Icon(Icons.check_circle),
              label: const Text('Lihat Semua Persetujuan'),
            ),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/pengembalian'),
              icon: const Icon(Icons.keyboard_return),
              label: const Text('Lihat Semua Pengembalian'),
            ),
          ],
        ),
      ],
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
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardItem(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
