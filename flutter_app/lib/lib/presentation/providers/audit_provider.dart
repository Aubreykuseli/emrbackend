import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/audit_model.dart';
import 'package:mustteach_emr/data/repositories/audit_repository.dart';
import 'package:mustteach_emr/data/repositories/audit_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

class AuditState {
  final bool isLoading;
  final String? error;
  final AuditLogSearchResult? searchResult;
  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastAction;
  final String? lastTableName;
  final String? lastUserId;
  final DateTime? lastFromDate;
  final DateTime? lastToDate;

  AuditState({
    this.isLoading = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastAction,
    this.lastTableName,
    this.lastUserId,
    this.lastFromDate,
    this.lastToDate,
  });

  AuditState copyWith({
    bool? isLoading,
    String? error,
    AuditLogSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    bool clearLastQuery = false,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastAction,
    bool clearLastAction = false,
    String? lastTableName,
    bool clearLastTableName = false,
    String? lastUserId,
    bool clearLastUserId = false,
    DateTime? lastFromDate,
    bool clearLastFromDate = false,
    DateTime? lastToDate,
    bool clearLastToDate = false,
  }) {
    return AuditState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastAction: clearLastAction ? null : lastAction ?? this.lastAction,
      lastTableName:
          clearLastTableName ? null : lastTableName ?? this.lastTableName,
      lastUserId: clearLastUserId ? null : lastUserId ?? this.lastUserId,
      lastFromDate:
          clearLastFromDate ? null : lastFromDate ?? this.lastFromDate,
      lastToDate: clearLastToDate ? null : lastToDate ?? this.lastToDate,
    );
  }
}

class AuditNotifier extends StateNotifier<AuditState> {
  final AuditRepository _repository;

  AuditNotifier(this._repository) : super(AuditState());

  Future<void> searchAuditLogs({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? action,
    String? tableName,
    String? userId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        clearLastQuery: query == null,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastAction: action,
        clearLastAction: action == null,
        lastTableName: tableName,
        clearLastTableName: tableName == null,
        lastUserId: userId,
        clearLastUserId: userId == null,
        lastFromDate: fromDate,
        clearLastFromDate: fromDate == null,
        lastToDate: toDate,
        clearLastToDate: toDate == null,
      );
      final result = await _repository.searchAuditLogs(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        action: action,
        tableName: tableName,
        userId: userId,
        fromDate: fromDate,
        toDate: toDate,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
  }

  Future<void> refreshCurrent() async {
    await searchAuditLogs(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      action: state.lastAction,
      tableName: state.lastTableName,
      userId: state.lastUserId,
      fromDate: state.lastFromDate,
      toDate: state.lastToDate,
    );
  }
}

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuditRepositoryImpl(apiClient: apiClient);
});

final auditProvider = StateNotifierProvider<AuditNotifier, AuditState>((ref) {
  final repository = ref.watch(auditRepositoryProvider);
  return AuditNotifier(repository);
});

String _readableMessage(Object error) {
  if (error is ValidationException) {
    return error.message;
  }
  return error.toString();
}
