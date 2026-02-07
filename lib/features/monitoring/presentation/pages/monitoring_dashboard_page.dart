import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../bloc/auth/auth_bloc.dart';
import '../../../../bloc/auth/auth_state.dart';
import '../../bloc/monitoring_bloc.dart';
import '../../bloc/monitoring_event.dart';
import '../../bloc/monitoring_state.dart';
import '../../data/repositories/monitoring_repository.dart';
import '../widgets/system_status_card.dart';

class MonitoringDashboardPage extends StatefulWidget {
  const MonitoringDashboardPage({Key? key}) : super(key: key);

  @override
  _MonitoringDashboardPageState createState() =>
      _MonitoringDashboardPageState();
}

class _MonitoringDashboardPageState extends State<MonitoringDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _scrollController = ScrollController();
  bool _isAutoRefresh = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Start auto-refresh if enabled
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<MonitoringBloc>();
      if (_isAutoRefresh) {
        bloc.startAutoRefresh();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    final bloc = context.read<MonitoringBloc>();
    bloc.stopAutoRefresh();
    super.dispose();
  }

  void _toggleAutoRefresh(bool value) {
    setState(() => _isAutoRefresh = value);

    final bloc = context.read<MonitoringBloc>();
    if (value) {
      bloc.startAutoRefresh();
    } else {
      bloc.stopAutoRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (!authState.isAuthenticated || !authState.isAdmin) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      },
      builder: (context, authState) {
        if (!authState.isAuthenticated || !authState.isAdmin) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return BlocProvider(
          create: (context) =>
              MonitoringBloc(repository: MonitoringRepository()),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Monitoring Sistem'),
              bottom: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Status Sistem'),
                  Tab(text: 'Health Check'),
                  Tab(text: 'Metrics'),
                ],
              ),
              actions: [
                // Auto Refresh Toggle
                BlocBuilder<MonitoringBloc, MonitoringState>(
                  builder: (context, state) {
                    return Row(
                      children: [
                        const Text('Auto Refresh'),
                        Switch(
                          value: _isAutoRefresh,
                          onChanged: _toggleAutoRefresh,
                          activeColor: Colors.green,
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: () {
                            context.read<MonitoringBloc>().add(
                              const RefreshMonitoringDataEvent(),
                            );
                          },
                          tooltip: 'Refresh Data',
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            body: BlocConsumer<MonitoringBloc, MonitoringState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                if (state.successMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.successMessage!),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state.status == MonitoringStatus.loading &&
                    !state.isAutoRefresh) {
                  return const Center(child: CircularProgressIndicator());
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStatusTab(context, state),
                    _buildHealthCheckTab(context, state),
                    _buildMetricsTab(context, state),
                  ],
                );
              },
            ),
            floatingActionButton: BlocBuilder<MonitoringBloc, MonitoringState>(
              builder: (context, state) {
                if (state.status == MonitoringStatus.exporting) {
                  return FloatingActionButton(
                    onPressed: null,
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  );
                }

                return FloatingActionButton.extended(
                  onPressed: () {
                    context.read<MonitoringBloc>().add(
                      const ExportMonitoringReportEvent(format: 'pdf'),
                    );
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Export'),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusTab(BuildContext context, MonitoringState state) {
    if (state.systemStatus == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final status = state.systemStatus!;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MonitoringBloc>().add(const RefreshMonitoringDataEvent());
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // System Health Overview
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.health_and_safety,
                          size: 24,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Status Sistem',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Terakhir update: ${status.formattedWaktuGenerate}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(
                            '${status.systemHealthScore.toStringAsFixed(1)}%',
                          ),
                          backgroundColor: status.healthColor.withOpacity(0.1),
                          labelStyle: TextStyle(
                            color: status.healthColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: status.systemHealthScore / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        status.healthColor,
                      ),
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      status.healthStatus,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: status.healthColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Alat Status Cards
            const Text(
              'Status Alat',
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
                SystemStatusCard(
                  title: 'Total Alat',
                  value: status.totalAlat.toString(),
                  icon: Icons.inventory,
                  color: Colors.blue,
                  subtitle: '${status.alatTersedia} tersedia',
                ),
                SystemStatusCard(
                  title: 'Alat Dipinjam',
                  value: status.alatDipinjam.toString(),
                  icon: Icons.people,
                  color: Colors.orange,
                  subtitle: '${status.alatDipesan} dipesan',
                  trend: status.alatDipinjam > 0 ? '↑' : null,
                ),
                SystemStatusCard(
                  title: 'Alat Rusak',
                  value: status.alatRusak.toString(),
                  icon: Icons.warning,
                  color: Colors.red,
                  subtitle: '${status.alatHilang} hilang',
                  trend: status.alatRusak > 0 ? '⚠️' : null,
                ),
                SystemStatusCard(
                  title: 'Utilization',
                  value: '${status.alatUtilizationRate.toStringAsFixed(1)}%',
                  icon: Icons.trending_up,
                  color: Colors.green,
                  subtitle:
                      '${status.alatDipinjam + status.alatDipesan}/${status.totalAlat}',
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Peminjaman Status Cards
            const Text(
              'Status Peminjaman',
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
                SystemStatusCard(
                  title: 'Peminjaman Aktif',
                  value: status.peminjamanAktif.toString(),
                  icon: Icons.play_circle_fill,
                  color: Colors.green,
                  subtitle: '${status.peminjamanMenunggu} menunggu',
                ),
                SystemStatusCard(
                  title: 'Keterlambatan',
                  value: status.keterlambatanAktif.toString(),
                  icon: Icons.timer_off,
                  color: Colors.red,
                  subtitle: 'Perlu tindakan',
                  trend: status.keterlambatanAktif > 0 ? '❗' : null,
                ),
                SystemStatusCard(
                  title: 'Approval Rate',
                  value: '${status.peminjamanApprovalRate.toStringAsFixed(1)}%',
                  icon: Icons.thumb_up,
                  color: Colors.blue,
                  subtitle: '${status.peminjamanDitolak30hari} ditolak',
                ),
                SystemStatusCard(
                  title: 'Denda 30 Hari',
                  value:
                      'Rp ${NumberFormat('#,###').format(status.totalDenda30hari)}',
                  icon: Icons.money,
                  color: Colors.purple,
                  subtitle: 'Total pendapatan',
                ),
              ],
            ),

            const SizedBox(height: 24),

            // User Status Cards
            const Text(
              'Status Pengguna',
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
                SystemStatusCard(
                  title: 'User Aktif',
                  value: status.userAktif.toString(),
                  icon: Icons.person,
                  color: Colors.green,
                  subtitle: '${status.userTergantung} tergantung',
                ),
                SystemStatusCard(
                  title: 'User Nonaktif',
                  value: status.userNonaktif.toString(),
                  icon: Icons.person_off,
                  color: Colors.red,
                  subtitle: 'Perlu review',
                  trend: status.userNonaktif > 0 ? '⚠️' : null,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // System Configuration
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Konfigurasi Sistem',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tier 1 Denda',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '${status.configTier1Hari} hari',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Max Perpanjangan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '${status.configMaxPerpanjangan} kali',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Counter Peminjaman',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '#${status.seqPeminjamanCounter}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthCheckTab(BuildContext context, MonitoringState state) {
    final healthCheck = state.healthCheck;

    if (healthCheck == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final checks = List<Map<String, dynamic>>.from(healthCheck['checks'] ?? []);
    final criticalCount = healthCheck['critical_count'] ?? 0;
    final warningCount = healthCheck['warning_count'] ?? 0;
    final healthyCount = healthCheck['healthy_count'] ?? 0;
    final totalChecks = healthCheck['total_checks'] ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Health Summary
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.medical_services,
                        size: 24,
                        color: Colors.blue,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'System Health Check',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildHealthIndicator(
                        'Kritis',
                        criticalCount,
                        Colors.red,
                      ),
                      _buildHealthIndicator(
                        'Peringatan',
                        warningCount,
                        Colors.orange,
                      ),
                      _buildHealthIndicator(
                        'Sehat',
                        healthyCount,
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: healthyCount / totalChecks,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.green,
                    ),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${((healthyCount / totalChecks) * 100).toStringAsFixed(1)}% sistem dalam kondisi baik',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Health Checks List
          const Text(
            'Detail Pengecekan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          ...checks.map((check) {
            final category = check['category'] as String? ?? '';
            final subcategory = check['subcategory'] as String? ?? '';
            final status = check['status'] as String? ?? '';
            final message = check['message'] as String? ?? '';
            final severity = check['severity'] as String? ?? 'LOW';

            Color statusColor;
            IconData statusIcon;

            switch (status) {
              case 'OK':
                statusColor = Colors.green;
                statusIcon = Icons.check_circle;
                break;
              case 'MISSING':
              case 'INCONSISTENT':
                statusColor = Colors.red;
                statusIcon = Icons.error;
                break;
              default:
                statusColor = Colors.orange;
                statusIcon = Icons.warning;
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 8.0),
              color: severity == 'CRITICAL'
                  ? Colors.red[50]
                  : severity == 'HIGH'
                  ? Colors.orange[50]
                  : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$category: $subcategory',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(message, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text(status),
                      backgroundColor: statusColor.withOpacity(0.1),
                      labelStyle: TextStyle(color: statusColor),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHealthIndicator(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }

  Widget _buildMetricsTab(BuildContext context, MonitoringState state) {
    final realTimeMetrics = state.realTimeMetrics;
    final metricsTrend = state.metricsTrend;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Real-time Alat Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.timeline, size: 24, color: Colors.blue),
                      SizedBox(width: 12),
                      Text(
                        'Status Alat Real-time',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (realTimeMetrics?['alat_status'] != null)
                    ..._buildAlatStatusCharts(realTimeMetrics!['alat_status']),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Active Delinquencies
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning, size: 24, color: Colors.red),
                      SizedBox(width: 12),
                      Text(
                        'Keterlambatan Aktif',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (realTimeMetrics?['delinquencies'] != null)
                    ..._buildDelinquencyList(realTimeMetrics!['delinquencies']),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Recent High-value Activities
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.history, size: 24, color: Colors.green),
                      SizedBox(width: 12),
                      Text(
                        'Aktivitas Penting (24 jam)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (realTimeMetrics?['recent_activities'] != null)
                    ..._buildRecentActivities(
                      realTimeMetrics!['recent_activities'],
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<Widget> _buildAlatStatusCharts(List<dynamic> alatStatus) {
    final statusMap = <String, Map<String, int>>{};

    for (final item in alatStatus) {
      final status = item['status'] as String;
      final kondisi = item['kondisi'] as String;
      final count = item['count'] as int;

      if (!statusMap.containsKey(status)) {
        statusMap[status] = {};
      }
      statusMap[status]![kondisi] = count;
    }

    return statusMap.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${entry.key}:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            ...entry.value.entries.map((condition) {
              return Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  '  ${condition.key}: ${condition.value} alat',
                  style: TextStyle(
                    color: condition.key == 'baik' ? Colors.green : Colors.red,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildDelinquencyList(List<dynamic> delinquencies) {
    if (delinquencies.isEmpty) {
      return [
        const Text(
          'Tidak ada keterlambatan',
          style: TextStyle(color: Colors.green),
        ),
      ];
    }

    return delinquencies.map((item) {
      final alatNama = item['nama_alat'] ?? 'Alat';
      final hariTerlambat = item['hari_terlambat'] ?? 0;
      final peminjam = item['nama_peminjam'] ?? 'User';

      return ListTile(
        leading: const Icon(Icons.timer_off, color: Colors.red),
        title: Text(alatNama),
        subtitle: Text('$hariTerlambat hari terlambat • $peminjam'),
        trailing: Chip(
          label: Text('$hariTerlambat hari'),
          backgroundColor: Colors.red.withOpacity(0.1),
          labelStyle: const TextStyle(color: Colors.red),
        ),
      );
    }).toList();
  }

  List<Widget> _buildRecentActivities(List<dynamic> activities) {
    return activities.take(5).map((activity) {
      final tableName = activity['table_name'] ?? '';
      final operation = activity['operation'] ?? '';
      final eventTime = activity['event_time'] != null
          ? DateTime.parse(activity['event_time'])
          : DateTime.now();

      return ListTile(
        leading: Icon(
          _getOperationIcon(operation),
          color: _getOperationColor(operation),
        ),
        title: Text('$operation pada $tableName'),
        subtitle: Text(DateFormat('HH:mm').format(eventTime)),
        trailing: Text(DateFormat('dd/MM').format(eventTime)),
      );
    }).toList();
  }

  IconData _getOperationIcon(String operation) {
    switch (operation) {
      case 'INSERT':
        return Icons.add;
      case 'UPDATE':
        return Icons.edit;
      case 'DELETE':
        return Icons.delete;
      default:
        return Icons.info;
    }
  }

  Color _getOperationColor(String operation) {
    switch (operation) {
      case 'INSERT':
        return Colors.green;
      case 'UPDATE':
        return Colors.blue;
      case 'DELETE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
