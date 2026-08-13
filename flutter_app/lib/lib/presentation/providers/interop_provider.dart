import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/interop_export_model.dart';
import 'package:mustteach_emr/data/models/interop_search_result.dart';
import 'package:mustteach_emr/data/repositories/interop_repository.dart';
import 'package:mustteach_emr/data/repositories/interop_repository_impl.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart' show apiClientProvider;

class InteropState {
  final bool isLoading;
  final String? error;
  final List<InteropExportModel> exports;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  InteropState({
    this.isLoading = false,
    this.error,
    this.exports = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.total = 0,
    this.limit = 20,
  });

  InteropState copyWith({
    bool? isLoading,
    String? error,
    List<InteropExportModel>? exports,
    int? currentPage,
    int? totalPages,
    int? total,
    int? limit,
    bool clearError = false,
  }) {
    return InteropState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      exports: exports ?? this.exports,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      limit: limit ?? this.limit,
    );
  }
}

class InteropNotifier extends StateNotifier<InteropState> {
  final InteropRepository _repo;

  InteropNotifier(this._repo) : super(InteropState());

  Future<void> searchExports({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? type,
    String? status,
  }) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final result = await _repo.searchExports(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        type: type,
        status: status,
      );
      state = state.copyWith(
        isLoading: false,
        exports: result.items,
        currentPage: result.currentPage,
        totalPages: result.totalPages,
        total: result.total,
        limit: result.limit,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> exportMoh({String? query}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _repo.exportMohReport(query: query);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> exportHl7({String? query}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _repo.exportHl7(query: query);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> exportFhir({String? resource, String? id}) async {
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _repo.exportFhir(resource: resource, id: id);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final interopRepositoryProvider = Provider<InteropRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return InteropRepositoryImpl(apiClient: api);
});

final interopProvider = StateNotifierProvider<InteropNotifier, InteropState>((
  ref,
) {
  final repo = ref.watch(interopRepositoryProvider);
  return InteropNotifier(repo);
});
