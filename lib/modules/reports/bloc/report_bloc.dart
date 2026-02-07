import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/report_service.dart';
import '../models/report_data.dart';
import '../models/report_summary.dart';
import '../models/report_filter.dart';
import 'report_event.dart';
import 'report_state.dart';
export 'report_event.dart';
export 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportService _reportService;
  StreamSubscription? _filterSubscription;

  ReportBloc({
    required ReportService reportService,
    required ReportFilter initialFilter,
  }) : _reportService = reportService,
       super(ReportState.initial(initialFilter)) {
    on<LoadReport>(_onLoadReport);
    on<ChangeFilter>(_onChangeFilter);
    on<ResetFilter>(_onResetFilter);
    on<ExportReport>(_onExportReport);
    on<ClearReport>(_onClearReport);

    // Auto-load ketika filter berubah (dengan debounce)
    _setupFilterSubscription();
  }

  void _setupFilterSubscription() {
    _filterSubscription?.cancel();
    _filterSubscription = stream
        .where((state) => state.status == ReportStatus.initial)
        .distinct((prev, next) => prev.filter == next.filter)
        .listen((state) {
          add(LoadReport(state.filter));
        });
  }

  Future<void> _onLoadReport(
    LoadReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(status: ReportStatus.loading));

    try {
      List<ReportData> data = [];
      ReportSummary? summary;

      // Load data berdasarkan tipe laporan
      switch (event.filter.reportType) {
        case ReportType.loan:
          data = await _reportService.getLoanReport(event.filter);
          break;
        case ReportType.return_:
          data = await _reportService.getReturnReport(event.filter);
          break;
        case ReportType.fine:
          data = await _reportService.getFineReport(event.filter);
          break;
        case ReportType.activity:
          data = await _reportService.getActivityReport(event.filter);
          break;
      }

      // Load summary untuk semua tipe kecuali aktivitas
      if (event.filter.reportType != ReportType.activity) {
        summary = await _reportService.getSummary(event.filter);
      }

      emit(
        ReportState.success(filter: event.filter, data: data, summary: summary),
      );
    } catch (e) {
      emit(ReportState.error(filter: event.filter, errorMessage: e.toString()));
    }
  }

  Future<void> _onChangeFilter(
    ChangeFilter event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(filter: event.filter, status: ReportStatus.initial));
  }

  Future<void> _onResetFilter(
    ResetFilter event,
    Emitter<ReportState> emit,
  ) async {
    final newFilter = ReportFilter.defaultFilter(event.reportType);
    emit(state.copyWith(filter: newFilter, status: ReportStatus.initial));
  }

  Future<void> _onExportReport(
    ExportReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(status: ReportStatus.exporting));

    try {
      final exportUrl = await _reportService.exportReport(
        event.filter,
        event.format,
      );

      emit(state.copyWith(status: ReportStatus.success, exportUrl: exportUrl));
    } catch (e) {
      emit(
        state.copyWith(
          status: ReportStatus.error,
          errorMessage: 'Export gagal: $e',
        ),
      );
    }
  }

  void _onClearReport(ClearReport event, Emitter<ReportState> emit) {
    emit(ReportState.initial(state.filter));
  }

  @override
  Future<void> close() {
    _filterSubscription?.cancel();
    return super.close();
  }
}
