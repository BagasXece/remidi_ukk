import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/report_bloc.dart';
import '../models/report_filter.dart';

class FilterPanel extends StatefulWidget {
  final ReportFilter initialFilter;
  final String userRole;
  final String? userId;

  const FilterPanel({
    Key? key,
    required this.initialFilter,
    required this.userRole,
    this.userId,
  }) : super(key: key);

  @override
  _FilterPanelState createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late ReportFilter _filter;
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  List<String> _selectedStatuses = [];

  // Status options based on report type
  final Map<ReportType, List<String>> _statusOptions = {
    ReportType.loan: [
      'menunggu',
      'disetujui',
      'selesai',
      'ditolak',
      'dibatalkan',
    ],
    ReportType.return_: ['tepat_waktu', 'terlambat'],
    ReportType.fine: ['dibayar', 'belum_dibayar'],
    ReportType.activity: ['INSERT', 'UPDATE', 'DELETE'],
  };

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _selectedStatuses = _filter.statuses ?? [];
  }

  void _applyFilter() {
    context.read<ReportBloc>().add(
      ChangeFilter(
        _filter.copyWith(
          statuses: _selectedStatuses.isNotEmpty ? _selectedStatuses : null,
        ),
      ),
    );
  }

  void _resetFilter() {
    setState(() {
      _filter = ReportFilter.defaultFilter(_filter.reportType);
      _selectedStatuses = [];
    });
    context.read<ReportBloc>().add(ResetFilter(_filter.reportType));
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      currentDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _filter.startDate,
        end: _filter.endDate,
      ),
    );

    if (picked != null) {
      setState(() {
        _filter = _filter.copyWith(
          startDate: picked.start,
          endDate: picked.end,
        );
      });
      _applyFilter();
    }
  }

  Widget _buildRoleIndicator() {
    return Chip(
      label: Text(
        widget.userRole.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: widget.userRole == 'admin' ? Colors.red : Colors.blue,
    );
  }

  Widget _buildDateRangeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20),
            const SizedBox(width: 8),
            Text(
              '${_dateFormat.format(_filter.startDate)} - ${_dateFormat.format(_filter.endDate)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _selectDateRange(context),
              tooltip: 'Ubah Rentang Tanggal',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    final statuses = _statusOptions[_filter.reportType] ?? [];

    if (statuses.isEmpty) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Status:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: statuses.map((status) {
                final isSelected = _selectedStatuses.contains(status);
                return FilterChip(
                  label: Text(_formatStatus(status)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedStatuses.add(status);
                      } else {
                        _selectedStatuses.remove(status);
                      }
                    });
                    _applyFilter();
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetugasFilter() {
    // Hanya admin yang bisa filter petugas
    if (widget.userRole != 'admin') return const SizedBox();

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchPetugasList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CircularProgressIndicator();
        }

        final petugasList = snapshot.data ?? [];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: DropdownButtonFormField<String>(
              value: _filter.petugasId,
              decoration: const InputDecoration(
                labelText: 'Petugas',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Semua Petugas'),
                ),
                ...petugasList.map((petugas) {
                  return DropdownMenuItem(
                    value: petugas['id_user'],
                    child: Text(petugas['display_name'] ?? petugas['email']),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _filter = _filter.copyWith(petugasId: value);
                });
                _applyFilter();
              },
            ),
          ),
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _fetchPetugasList() async {
    // Implement fetch petugas logic here if needed

    // Ini adalah placeholder, implementasi sebenarnya
    return [
      {
        'id_user': '1',
        'display_name': 'Petugas 1',
        'email': 'petugas1@email.com',
      },
      {
        'id_user': '2',
        'display_name': 'Petugas 2',
        'email': 'petugas2@email.com',
      },
    ];
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'disetujui':
        return 'Disetujui';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      case 'dibatalkan':
        return 'Dibatalkan';
      case 'tepat_waktu':
        return 'Tepat Waktu';
      case 'terlambat':
        return 'Terlambat';
      case 'dibayar':
        return 'Dibayar';
      case 'belum_dibayar':
        return 'Belum Dibayar';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.filter_list, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Filter Laporan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                _buildRoleIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            _buildDateRangeSelector(),
            const SizedBox(height: 12),
            _buildStatusFilter(),
            const SizedBox(height: 12),
            _buildPetugasFilter(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 500) {
                  return Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _applyFilter,
                          icon: const Icon(Icons.search),
                          label: const Text('TERAPKAN FILTER'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _resetFilter,
                        icon: const Icon(Icons.refresh),
                        label: const Text('RESET'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _applyFilter,
                        icon: const Icon(Icons.search),
                        label: const Text('TERAPKAN FILTER'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _resetFilter,
                        icon: const Icon(Icons.refresh),
                        label: const Text('RESET'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
