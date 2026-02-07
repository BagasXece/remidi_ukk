import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/auth/auth_bloc.dart';
import '../bloc/report_bloc.dart';
import '../models/report_filter.dart';
import '../services/report_service.dart';
import '../widgets/filter_panel.dart';
import '../widgets/summary_cards.dart';
import '../widgets/report_table.dart';

class ReportDashboard extends StatefulWidget {
  const ReportDashboard({Key? key}) : super(key: key);

  @override
  _ReportDashboardState createState() => _ReportDashboardState();
}

class _ReportDashboardState extends State<ReportDashboard> {
  ReportType _selectedReport = ReportType.loan;
  late ReportService _reportService;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    _reportService = ReportService(
      currentUserId: authState.user?.id ?? '',
      currentUserRole: authState.user?.isAdmin == true ? 'admin' : 'petugas',
    );
  }

  Widget _buildReportTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.assessment, color: Colors.blue),
            const SizedBox(width: 8),
            const Text(
              'Jenis Laporan:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ReportType.values.map((type) {
                    final isSelected = _selectedReport == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(_getReportTypeName(type)),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedReport = type;
                          });
                        },
                        selectedColor: Colors.blue,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getReportTypeName(ReportType type) {
    switch (type) {
      case ReportType.loan:
        return 'Laporan Peminjaman';
      case ReportType.return_:
        return 'Laporan Pengembalian';
      case ReportType.fine:
        return 'Laporan Denda';
      case ReportType.activity:
        return 'Laporan Aktivitas';
    }
  }

  Widget _buildReportContent() {
    final authState = context.watch<AuthBloc>().state;

    return BlocProvider<ReportBloc>(
      create: (context) => ReportBloc(
        reportService: _reportService,
        initialFilter: ReportFilter.defaultFilter(_selectedReport),
      ),
      child: Builder(
        builder: (context) {
          return Column(
            children: [
              FilterPanel(
                initialFilter: ReportFilter.defaultFilter(_selectedReport),
                userRole: authState.user?.isAdmin == true ? 'admin' : 'petugas',
                userId: authState.user?.id,
              ),
              const SizedBox(height: 16),
              BlocBuilder<ReportBloc, ReportState>(
                builder: (context, state) {
                  if (state.status == ReportStatus.loading) {
                    return const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (state.status == ReportStatus.error) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          'Error: ${state.errorMessage}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  return Expanded(
                    child: Column(
                      children: [
                        if (state.summary != null &&
                            _selectedReport != ReportType.activity)
                          SummaryCards(
                            summary: state.summary,
                            filter: state.filter,
                          ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ReportTable(
                            data: state.data,
                            filter: state.filter,
                            onExport: () {
                              context.read<ReportBloc>().add(
                                ExportReport(state.filter, 'csv'),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    // Cek akses role
    if (authState.user?.isPeminjam == true) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Akses ditolak. Modul laporan hanya untuk Admin dan Petugas.',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Sistem'),
        actions: [
          // Role indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Chip(
              label: Text(
                authState.user?.isAdmin == true ? 'ADMIN' : 'PETUGAS',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              backgroundColor: authState.user?.isAdmin == true
                  ? Colors.red
                  : Colors.blue,
            ),
          ),
          // Export all button (admin only)
          if (authState.user?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.download_for_offline),
              onPressed: () {
                _showExportMenu(context);
              },
              tooltip: 'Export Semua Laporan',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReportTypeSelector(),
            const SizedBox(height: 16),
            Expanded(child: _buildReportContent()),
          ],
        ),
      ),
    );
  }

  void _showExportMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text('Export ke PDF'),
                onTap: () {
                  Navigator.pop(context);
                  _exportReport('pdf');
                },
              ),
              ListTile(
                leading: const Icon(Icons.table_chart, color: Colors.green),
                title: const Text('Export ke CSV'),
                onTap: () {
                  Navigator.pop(context);
                  _exportReport('csv');
                },
              ),
              ListTile(
                leading: const Icon(Icons.table_view, color: Colors.blue),
                title: const Text('Export ke Excel'),
                onTap: () {
                  Navigator.pop(context);
                  _exportReport('xlsx');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _exportReport(String format) {
    // Implement export logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memproses export ke $format...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
