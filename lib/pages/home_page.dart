import 'package:peminjaman_alat_app/core/widgets/responsive_layout.dart';
import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import './dashboard/admin_dashboard.dart';
import './dashboard/petugas_dashboard.dart';
import './dashboard/peminjam_dashboard.dart';
import '../features/peminjaman/presentation/pages/riwayat_peminjaman_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!state.isAuthenticated || state.user == null) {
          Future.delayed(Duration.zero, () {
            Navigator.pushReplacementNamed(context, '/login');
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = state.user!;
        final isMobile = ResponsiveLayout.isMobile(context);

        if (user.isAdmin) {
          return _buildAdminLayout(context, user);
        } else {
          return _buildUserLayout(context, user, isMobile);
        }
      },
    );
  }

  Widget _buildAdminLayout(BuildContext context, AppUser user) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: _buildAppBarActions(context, user),
      ),
      drawer: _buildDrawer(context, user),
      body: const AdminDashboard(),
    );
  }

  Widget _buildUserLayout(BuildContext context, AppUser user, bool isMobile) {
    final List<Widget> pages = [
      user.isPetugas ? const PetugasDashboard() : const PeminjamDashboard(),
      const RiwayatPeminjamanPage(),
      const Center(child: Text('Profil Pengguna')), // Placeholder
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_buildTitle(user)),
        actions: _buildAppBarActions(context, user),
      ),
      drawer: isMobile ? null : _buildDrawer(context, user),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(Icons.dashboard_rounded),
                  label: 'Beranda',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.history_outlined),
                  activeIcon: Icon(Icons.history_rounded),
                  label: 'Riwayat',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profil',
                ),
              ],
            )
          : null,
    );
  }

  String _buildTitle(AppUser user) {
    switch (_selectedIndex) {
      case 0:
        return user.isPetugas ? 'Petugas' : 'pinjamin aja';
      case 1:
        return 'Riwayat Saya';
      case 2:
        return 'Profil';
      default:
        return 'pinjamin aja';
    }
  }

  List<Widget> _buildAppBarActions(BuildContext context, AppUser user) {
    return [
      if (!ResponsiveLayout.isMobile(context))
        Center(
          child: Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Text(
              user.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      IconButton(
        icon: const Icon(Icons.logout_rounded),
        onPressed: () => _showLogoutConfirmation(context),
      ),
      const SizedBox(width: 8),
    ];
  }

  Widget _buildDrawer(BuildContext context, AppUser user) {
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(0)),
      ),
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            accountName: Text(
              user.displayName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user.displayName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  onTap: () => Navigator.pop(context),
                ),
                if (user.isAdmin || user.isPetugas) ...[
                  _buildDrawerItem(
                    icon: Icons.handyman_outlined,
                    label: 'Kelola Alat',
                    onTap: () => Navigator.pushNamed(context, '/alat'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.assignment_outlined,
                    label: 'Peminjaman',
                    onTap: () => Navigator.pushNamed(context, '/peminjaman'),
                  ),
                ],
                _buildDrawerItem(
                  icon: Icons.category_outlined,
                  label: 'Kategori',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/kategori');
                  },
                ),
                if (user.isAdmin) ...[
                  _buildDrawerItem(
                    icon: Icons.monitor_heart_outlined,
                    label: 'Monitoring',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/monitoring');
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.analytics_outlined,
                    label: 'Laporan',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/reports');
                    },
                  ),
                ],
                const Divider(indent: 16, endIndent: 16),
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Pengaturan',
                  onTap: () {},
                ),
                _buildDrawerItem(
                  icon: Icons.logout_rounded,
                  label: 'Keluar',
                  onTap: () {
                    Navigator.pop(context);
                    _showLogoutConfirmation(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textPrimary),
      title: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
