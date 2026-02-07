import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:peminjaman_alat_app/core/widgets/app_button.dart';
import 'package:peminjaman_alat_app/core/widgets/app_card.dart';
import 'package:peminjaman_alat_app/core/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../features/peminjaman/bloc/peminjaman_bloc.dart';
import '../../features/peminjaman/bloc/peminjaman_state.dart';
import '../../features/peminjaman/bloc/peminjaman_event.dart';
import '../../features/peminjaman/domain/entities/peminjaman_status.dart';

class PeminjamDashboard extends StatefulWidget {
  const PeminjamDashboard({Key? key}) : super(key: key);

  @override
  State<PeminjamDashboard> createState() => _PeminjamDashboardState();
}

class _PeminjamDashboardState extends State<PeminjamDashboard> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    context.read<PeminjamanBloc>().add(
      LoadPeminjamanEvent(userId: authState.user?.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final userId = authState.user?.id ?? '';

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        // Modern Welcome Header
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${authState.user!.displayName.split(' ')[0]}! 👋',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Mau pinjam alat apa hari ini?',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const Spacer(),
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                authState.user!.displayName[0].toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Action Grid
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: MediaQuery.of(context).size.width > 1200
              ? 4
              : MediaQuery.of(context).size.width > 600
              ? 3
              : 2,
          childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.5 : 1.1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildActionCard(
              'Pinjam Alat',
              Icons.add_shopping_cart_rounded,
              AppColors.primary,
              AppColors.primaryLight,
              () => Navigator.pushNamed(context, '/peminjaman/buat'),
            ),
            _buildActionCard(
              'Alat Tersedia',
              Icons.inventory_2_outlined,
              AppColors.success,
              AppColors.successBg,
              () => Navigator.pushNamed(context, '/alat'),
            ),
            _buildActionCard(
              'Riwayat',
              Icons.history_rounded,
              AppColors.warning,
              AppColors.warningBg,
              () => Navigator.pushNamed(context, '/peminjaman/riwayat'),
            ),
            _buildActionCard(
              'Profil Saya',
              Icons.person_outline_rounded,
              const Color(0xFF8B5CF6),
              const Color(0xFFF5F3FF),
              () => _showProfileDialog(context, authState),
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Active Borrowings Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Peminjaman Aktif', style: theme.textTheme.titleLarge),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/peminjaman/riwayat'),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        BlocBuilder<PeminjamanBloc, PeminjamanState>(
          builder: (context, state) {
            if (state.status == PeminjamanStatusState.loading) {
              return _buildSkeletonList();
            }

            if (state.status == PeminjamanStatusState.failure) {
              return _buildErrorState(state.errorMessage);
            }

            return _buildActiveBorrowingsList(state, userId);
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBorrowingsList(PeminjamanState state, String userId) {
    final activePeminjaman = state.peminjamanList.where((p) {
      return p.peminjamId == userId &&
          (p.status == PeminjamanStatus.disetujui ||
              p.status == PeminjamanStatus.menunggu);
    }).toList();

    if (activePeminjaman.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          children: [
            Icon(
              Icons.inbox_rounded,
              size: 64,
              color: AppColors.textHint.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada peminjaman aktif',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Alat yang sedang Anda pinjam akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Pinjam Sekarang',
              isFullWidth: false,
              onPressed: () => Navigator.pushNamed(context, '/peminjaman/buat'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: activePeminjaman.take(3).map((peminjaman) {
        final daysRemaining = _calculateDaysRemaining(peminjaman);
        final statusInfo = _getStatusInfo(peminjaman, daysRemaining);

        return AppCard(
          padding: const EdgeInsets.all(16),
          onTap: () => Navigator.pushNamed(context, '/peminjaman/riwayat'),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusInfo.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusInfo.icon, color: statusInfo.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      peminjaman.kodePeminjaman,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusInfo.text,
                      style: TextStyle(
                        color: statusInfo.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: peminjaman.status.displayName,
                color: statusInfo.color,
                backgroundColor: statusInfo.color.withOpacity(0.1),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  int _calculateDaysRemaining(dynamic peminjaman) {
    if (peminjaman.items.isEmpty) return 0;
    final earliestDueDate = peminjaman.items
        .map((item) => item.jatuhTempo as DateTime)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    return earliestDueDate.difference(DateTime.now()).inDays;
  }

  _StatusInfo _getStatusInfo(dynamic peminjaman, int daysRemaining) {
    if (peminjaman.status == PeminjamanStatus.menunggu) {
      return _StatusInfo(
        text: 'Menunggu persetujuan petugas',
        color: AppColors.warning,
        icon: Icons.hourglass_empty_rounded,
      );
    }
    if (daysRemaining < 0) {
      return _StatusInfo(
        text: 'Terlambat ${daysRemaining.abs()} hari',
        color: AppColors.error,
        icon: Icons.warning_amber_rounded,
      );
    }
    if (daysRemaining <= 1) {
      return _StatusInfo(
        text: daysRemaining == 0 ? 'Jatuh tempo hari ini' : 'Jatuh tempo besok',
        color: AppColors.warning,
        icon: Icons.access_time_rounded,
      );
    }
    return _StatusInfo(
      text: 'Sisa waktu: $daysRemaining hari',
      color: AppColors.primary,
      icon: Icons.calendar_today_rounded,
    );
  }

  Widget _buildSkeletonList() {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 16,
                        color: Colors.grey[200],
                      ),
                      const SizedBox(height: 8),
                      Container(width: 80, height: 12, color: Colors.grey[200]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String? message) {
    return AppCard(
      color: AppColors.errorBg,
      border: const BorderSide(color: AppColors.error, width: 0.5),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message ?? 'Terjadi kesalahan saat memuat data',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.error),
            onPressed: () =>
                context.read<PeminjamanBloc>().add(const LoadPeminjamanEvent()),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context, AuthState authState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profil Saya',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildProfileItem(
              Icons.person_outline_rounded,
              'Nama Lengkap',
              authState.user?.displayName ?? '-',
            ),
            const SizedBox(height: 16),
            _buildProfileItem(
              Icons.alternate_email_rounded,
              'Email',
              authState.user?.email ?? '-',
            ),
            const SizedBox(height: 16),
            _buildProfileItem(
              Icons.verified_user_outlined,
              'Role Akun',
              authState.user?.roleString ?? '-',
            ),
            const SizedBox(height: 32),
            AppButton(
              label: 'Tutup',
              isOutlined: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textHint, fontSize: 12),
            ),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusInfo {
  final String text;
  final Color color;
  final IconData icon;
  _StatusInfo({required this.text, required this.color, required this.icon});
}
