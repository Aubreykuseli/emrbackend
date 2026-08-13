import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/dashboard_model.dart';
import 'package:mustteach_emr/data/repositories/dashboard_repository.dart';
import 'package:mustteach_emr/data/repositories/dashboard_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

class DashboardState {
  final bool isLoading;
  final String? error;
  final DashboardSummary? summary;

  DashboardState({this.isLoading = false, this.error, this.summary});

  DashboardState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    DashboardSummary? summary,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      summary: summary ?? this.summary,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardRepository _repository;

  DashboardNotifier(this._repository) : super(DashboardState());

  Future<void> loadSummary() async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final summary = await _repository.getSummary();
      state = state.copyWith(isLoading: false, summary: summary);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DashboardRepositoryImpl(apiClient: apiClient);
});

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return DashboardNotifier(repository);
});

String _readableMessage(Object error) {
  if (error is ValidationException) {
    return error.message;
  }
  return error.toString();
}
