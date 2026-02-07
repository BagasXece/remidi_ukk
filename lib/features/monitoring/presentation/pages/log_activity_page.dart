import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../bloc/auth/auth_bloc.dart';
import '../../../../bloc/auth/auth_state.dart';
import '../../bloc/log_bloc.dart';
import '../../bloc/log_event.dart';
import '../../bloc/log_state.dart';
import '../../data/repositories/log_repository.dart';
import '../widgets/filter_panel.dart';
import '../widgets/log_activity_table.dart';
import '../widgets/pagination_widget.dart';
import '../dialogs/log_detail_dialog.dart';

class LogActivityPage extends StatefulWidget {
  const LogActivityPage({Key? key}) : super(key: key);

  @override
  _LogActivityPageState createState() => _LogActivityPageState();
}

class _LogActivityPageState extends State<LogActivityPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  bool _showFilters = false;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      context.read<LogBloc>().add(const LoadMoreLogsEvent());
    }
  }

  void _showDateRangePicker(BuildContext context) async {
    final now = DateTime.now();
    final initialDateRange =
        _selectedDateRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: initialDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDateRange = picked);

      final bloc = context.read<LogBloc>();
      final currentFilter = bloc.state.filter;

      bloc.add(
        ApplyFilterEvent(
          filter: currentFilter.copyWith(
            startDate: picked.start,
            endDate: picked.end,
          ),
        ),
      );
    }
  }

  void _clearDateRange() {
    setState(() => _selectedDateRange = null);

    final bloc = context.read<LogBloc>();
    final currentFilter = bloc.state.filter;

    bloc.add(
      ApplyFilterEvent(
        filter: currentFilter.copyWith(startDate: null, endDate: null),
      ),
    );
  }

  String _formatDateRange() {
    if (_selectedDateRange == null) return 'Semua Waktu';

    final format = DateFormat('dd MMM yyyy');
    return '${format.format(_selectedDateRange!.start)} - ${format.format(_selectedDateRange!.end)}';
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
          create: (context) => LogBloc(repository: LogRepository()),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Log Activity'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    setState(() => _showFilters = !_showFilters);
                  },
                  tooltip: 'Filter',
                ),
                BlocBuilder<LogBloc, LogState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: state.isExporting
                          ? const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                          : const Icon(Icons.download),
                      onPressed: state.isExporting
                          ? null
                          : () {
                              context.read<LogBloc>().add(
                                ExportLogsEvent(
                                  filter: state.filter,
                                  format: 'csv',
                                ),
                              );
                            },
                      tooltip: 'Export Logs',
                    );
                  },
                ),
              ],
            ),
            body: BlocConsumer<LogBloc, LogState>(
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
                if (state.status == LogStatus.loading &&
                    !state.isLoadingOptions) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari log...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<LogBloc>().add(
                                const SearchLogsEvent(''),
                              );
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onChanged: (value) {
                          context.read<LogBloc>().add(SearchLogsEvent(value));
                        },
                      ),
                    ),

                    // Date Range Filter
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _showDateRangePicker(context),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 8),
                                  Text(_formatDateRange()),
                                ],
                              ),
                            ),
                          ),
                          if (_selectedDateRange != null)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _clearDateRange,
                              tooltip: 'Clear Date Range',
                            ),
                        ],
                      ),
                    ),

                    // Filter Panel
                    if (_showFilters) FilterPanel(state: state),

                    // Log Stats
                    if (state.logStats != null &&
                        state.logStats!['total_logs'] > 0)
                      _buildLogStats(state),

                    // Log Table
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          context.read<LogBloc>().add(
                            LoadLogsEvent(filter: state.filter),
                          );
                          await Future.delayed(const Duration(seconds: 1));
                        },
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              color: Colors.grey[100],
                              child: Row(
                                children: const [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Waktu / User',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Aksi / Tabel',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Detail',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 40), // For action button
                                ],
                              ),
                            ),

                            // Logs List
                            Expanded(
                              child: state.logs.isEmpty
                                  ? _buildEmptyState(state)
                                  : LogActivityTable(
                                      logs: state.logs,
                                      onViewDetail: (logId) {
                                        _showLogDetail(context, logId);
                                      },
                                      scrollController: _scrollController,
                                    ),
                            ),

                            // Pagination
                            PaginationWidget(
                              currentPage: state.currentPage,
                              totalPages: state.totalPages,
                              totalCount: state.totalCount,
                              hasMore: state.hasMore,
                              onPrevious: state.isFirstPage
                                  ? null
                                  : () {
                                      final newFilter = state.filter.copyWith(
                                        page: state.currentPage - 1,
                                      );
                                      context.read<LogBloc>().add(
                                        ApplyFilterEvent(filter: newFilter),
                                      );
                                    },
                              onNext: state.isLastPage
                                  ? null
                                  : () {
                                      context.read<LogBloc>().add(
                                        const LoadMoreLogsEvent(),
                                      );
                                    },
                            ),

                            // Loading More Indicator
                            if (state.status == LogStatus.loadingMore)
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                context.read<LogBloc>().add(const ResetFilterEvent());
                _searchController.clear();
                setState(() {
                  _selectedDateRange = null;
                  _showFilters = false;
                });
              },
              tooltip: 'Reset Filter',
              child: const Icon(Icons.restore),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogStats(LogState state) {
    final stats = state.logStats!;
    final totalLogs = stats['total_logs'] ?? 0;
    final byOperation = Map<String, int>.from(stats['by_operation'] ?? {});
    final byTable = Map<String, int>.from(stats['by_table'] ?? {});

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistik Log',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text('Total log: $totalLogs'),
          if (byOperation.isNotEmpty)
            Text(
              'Aksi terbanyak: ${byOperation.entries.reduce((a, b) => a.value > b.value ? a : b).key}',
            ),
          if (byTable.isNotEmpty)
            Text(
              'Tabel terbanyak: ${byTable.entries.reduce((a, b) => a.value > b.value ? a : b).key}',
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(LogState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada log activity',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          if (state.filter.hasFilters)
            Column(
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Coba sesuaikan filter pencarian',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<LogBloc>().add(const ResetFilterEvent());
                  },
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showLogDetail(BuildContext context, String logId) {
    showDialog(
      context: context,
      builder: (context) => LogDetailDialog(logId: logId),
    );
  }
}
