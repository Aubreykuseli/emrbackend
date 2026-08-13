import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/data/repositories/reports_repository.dart';
import 'package:mustteach_emr/data/repositories/reports_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart' show apiClientProvider;

class ReportsState {
  final bool isLoading;
  final String? error;
  final SystemOverviewReport? report;

  ReportsState({this.isLoading = false, this.error, this.report});

  ReportsState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    SystemOverviewReport? report,
  }) {
    return ReportsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      report: report ?? this.report,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportsRepository _repository;

  ReportsNotifier(this._repository) : super(ReportsState());

  Future<void> loadSystemOverview() async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final report = await _repository.fetchSystemOverview();
      state = state.copyWith(isLoading: false, report: report);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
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
