import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart' show apiClientProvider;
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/data/repositories/reports_repository.dart';
import 'package:mustteach_emr/data/repositories/reports_repository_impl.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';

class ReportsState {
  final bool isLoading;
  final String? error;
  final ReportType activeType;
  final List<UserActivityReportRow> userActivityRows;
  final List<DataModificationReportRow> dataModificationRows;
  final ComplianceSummaryReport? complianceSummary;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? filterValue;

  ReportsState({
    this.isLoading = false,
    this.error,
    this.activeType = ReportType.userActivity,
    this.userActivityRows = const [],
    this.dataModificationRows = const [],
    this.complianceSummary,
    this.fromDate,
    this.toDate,
    this.filterValue,
  });

  ReportsState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    ReportType? activeType,
    List<UserActivityReportRow>? userActivityRows,
    List<DataModificationReportRow>? dataModificationRows,
    ComplianceSummaryReport? complianceSummary,
    bool clearComplianceSummary = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    String? filterValue,
    bool clearFilterValue = false,
  }) {
    return ReportsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      activeType: activeType ?? this.activeType,
      userActivityRows: userActivityRows ?? this.userActivityRows,
      dataModificationRows: dataModificationRows ?? this.dataModificationRows,
      complianceSummary: clearComplianceSummary
          ? null
          : complianceSummary ?? this.complianceSummary,
      fromDate: clearFromDate ? null : fromDate ?? this.fromDate,
      toDate: clearToDate ? null : toDate ?? this.toDate,
      filterValue: clearFilterValue ? null : filterValue ?? this.filterValue,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportsRepository _repository;

  ReportsNotifier(this._repository) : super(ReportsState());

  Future<void> fetchReports({
    ReportType? type,
    DateTime? fromDate,
    DateTime? toDate,
    String? filterValue,
  }) async {
    final activeType = type ?? state.activeType;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      activeType: activeType,
      fromDate: fromDate ?? state.fromDate,
      toDate: toDate ?? state.toDate,
      filterValue: filterValue ?? state.filterValue,
    );

    try {
      switch (activeType) {
        case ReportType.userActivity:
          final rows = await _repository.fetchUserActivityReport(
            fromDate: state.fromDate,
            toDate: state.toDate,
            userId: state.filterValue,
          );
          state = state.copyWith(
            isLoading: false,
            userActivityRows: rows,
            dataModificationRows: const [],
            clearComplianceSummary: true,
          );
          break;
        case ReportType.dataModifications:
          final rows = await _repository.fetchDataModificationReport(
            fromDate: state.fromDate,
            toDate: state.toDate,
            tableName: state.filterValue,
          );
          state = state.copyWith(
            isLoading: false,
            dataModificationRows: rows,
            userActivityRows: const [],
            clearComplianceSummary: true,
          );
          break;
        case ReportType.complianceSummary:
          final summary = await _repository.fetchComplianceSummary(
            fromDate: state.fromDate,
            toDate: state.toDate,
          );
          state = state.copyWith(
            isLoading: false,
            complianceSummary: summary,
            userActivityRows: const [],
            dataModificationRows: const [],
          );
          break;
      }
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _readableMessage(error),
      );
    }
  }

  void updateActiveType(ReportType type) {
    state = state.copyWith(activeType: type, filterValue: null);
  }

  void updateDateRange({DateTime? fromDate, DateTime? toDate}) {
    state = state.copyWith(fromDate: fromDate, toDate: toDate);
  }

  void updateFilterValue(String? value) {
    state = state.copyWith(filterValue: value);
  }

  void clearFilters() {
    state = state.copyWith(
      fromDate: null,
      toDate: null,
      filterValue: null,
    );
  }
}

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ReportsRepositoryImpl(apiClient: apiClient);
});

final reportsProvider = StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  final repository = ref.watch(reportsRepositoryProvider);
  return ReportsNotifier(repository);
});

String _readableMessage(Object error) {
  if (error is ValidationException) {
    return error.message;
  }
  return error.toString();
}
