import 'package:flutter/material.dart';
import '../../config/supabase_config.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      // Query untuk dashboard operasional
      final result = await SupabaseConfig.client
          .from('v_dashboard_operasional')
          .select()
          .single();

      setState(() {
        _dashboardData = result;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading dashboard: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Dashboard Admin',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Terakhir diperbarui: ${_dashboardData?['waktu_generate'] ?? 'N/A'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Statistik Alat
          const Text(
            'Statistik Alat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GridView.count(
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
                'Total Alat',
                _dashboardData?['total_alat']?.toString() ?? '0',
                Icons.inventory,
                Colors.blue,
              ),
              _buildStatCard(
                'Tersedia',
                _dashboardData?['alat_tersedia']?.toString() ?? '0',
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatCard(
                'Dipinjam',
                _dashboardData?['alat_dipinjam']?.toString() ?? '0',
                Icons.people,
                Colors.orange,
              ),
              _buildStatCard(
                'Rusak/Hilang',
                '${_dashboardData?['alat_rusak'] ?? '0'}/${_dashboardData?['alat_hilang'] ?? '0'}',
                Icons.warning,
                Colors.red,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Statistik Peminjaman
          const Text(
            'Statistik Peminjaman',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GridView.count(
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
                'Menunggu',
                _dashboardData?['peminjaman_menunggu']?.toString() ?? '0',
                Icons.access_time,
                Colors.amber,
              ),
              _buildStatCard(
                'Aktif',
                _dashboardData?['peminjaman_aktif']?.toString() ?? '0',
                Icons.play_circle_fill,
                Colors.green,
              ),
              _buildStatCard(
                'Keterlambatan',
                _dashboardData?['keterlambatan_aktif']?.toString() ?? '0',
                Icons.timer_off,
                Colors.red,
              ),
              _buildStatCard(
                'Denda 30 Hari',
                'Rp ${_dashboardData?['total_denda_30hari']?.toString() ?? '0'}',
                Icons.money_off,
                Colors.purple,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Actions
          const Text(
            'Aksi Cepat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width > 1200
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
              _buildActionCard(
                'Kelola Alat',
                Icons.inventory_2,
                Colors.blue,
                () {
                  Navigator.pushNamed(context, '/alat');
                },
              ),
              _buildActionCard('Kelola User', Icons.people, Colors.green, () {
                Navigator.pushNamed(context, '/user');
              }),
              _buildActionCard(
                'Kelola Kategori',
                Icons.category,
                Colors.orange,
                () {
                  Navigator.pushNamed(context, '/kategori');
                },
              ),
              _buildActionCard(
                'Kelola Data Peminjaman',
                Icons.list,
                Colors.purple,
                () {
                  Navigator.pushNamed(context, '/peminjaman');
                },
              ),
              _buildActionCard('Laporan', Icons.assessment, Colors.teal, () {
                Navigator.pushNamed(context, '/reports');
              }),
              _buildActionCard(
                'Kelola Denda Tarif',
                Icons.attach_money,
                Colors.orange,
                () {
                  Navigator.pushNamed(context, '/denda-tarif');
                },
              ),
              _buildActionCard(
                'Monitoring Sistem',
                Icons.monitor_heart,
                Colors.red,
                () {
                  // Navigator.pushNamed(context, '/monitoring');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fitur monitoring akan segera tersedia'),
                    ),
                  );
                },
              ),
            ],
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
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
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
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
