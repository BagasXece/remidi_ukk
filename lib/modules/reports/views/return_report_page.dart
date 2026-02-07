import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/auth/auth_bloc.dart';
import '../bloc/report_bloc.dart';
import '../models/report_filter.dart';
import '../services/report_service.dart';
import '../widgets/filter_panel.dart';
import '../widgets/summary_cards.dart';
import '../widgets/report_table.dart';

class ReturnReportPage extends StatelessWidget {
  const ReturnReportPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;

    return BlocProvider(
      create: (context) => ReportBloc(
        reportService: ReportService(
          currentUserId: authState.user?.id ?? '',
          currentUserRole: authState.user?.isAdmin == true
              ? 'admin'
              : 'petugas',
        ),
        initialFilter: ReportFilter.defaultFilter(ReportType.return_),
      ),
      child: const _ReturnReportView(),
    );
  }
}

class _ReturnReportView extends StatelessWidget {
  const _ReturnReportView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Pengembalian')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            FilterPanel(
              initialFilter: ReportFilter.defaultFilter(ReportType.return_),
              userRole: authState.user?.isAdmin == true ? 'admin' : 'petugas',
              userId: authState.user?.id,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<ReportBloc, ReportState>(
                builder: (context, state) {
                  if (state.status == ReportStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == ReportStatus.error) {
                    return Center(child: Text('Error: ${state.errorMessage}'));
                  }

                  return Column(
                    children: [
                      if (state.summary != null)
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
