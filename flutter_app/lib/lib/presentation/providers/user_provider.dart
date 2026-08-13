import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/repositories/user_repository.dart';
import 'package:mustteach_emr/data/repositories/user_repository_impl.dart';

class UserState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final UserSearchResult? searchResult;
  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastRole;
  final bool? lastIsActive;

  UserState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 50,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastRole,
    this.lastIsActive,
  });

  UserState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    UserSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastRole,
    bool? lastIsActive,
    bool clearLastQuery = false,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastRole: lastRole ?? this.lastRole,
      lastIsActive: lastIsActive ?? this.lastIsActive,
    );
  }
}

class UserNotifier extends StateNotifier<UserState> {
  final UserRepository _repository;

  UserNotifier(this._repository) : super(UserState());

  Future<void> searchUsers({
    String? query,
    int page = 1,
    int limit = 50,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? role,
    bool? isActive,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastRole: role,
        lastIsActive: isActive,
      );
      final result = await _repository.searchUsers(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        role: role,
        isActive: isActive,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
  }

  Future<void> refreshCurrent() async {
    await searchUsers(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      role: state.lastRole,
      isActive: state.lastIsActive,
    );
  }

  Future<UserModel> getUserById(String userId) async {
    return await _repository.getUserById(userId);
  }

  /// Returns the creation result (including whether the welcome email was
  /// delivered) on success, or null on failure — check [state.error] for
  /// the failure message.
  Future<CreateUserResult?> createUser({
    required String email,
    required String fullName,
    required String role,
    String? departmentId,
    String? employeeNo,
    String? phone,
    String? specialization,
    String? licenseNo,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final result = await _repository.createUser(
        email: email,
        fullName: fullName,
        role: role,
        departmentId: departmentId,
        employeeNo: employeeNo,
        phone: phone,
        specialization: specialization,
        licenseNo: licenseNo,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return result;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return null;
    }
  }

  Future<bool> updateUser(
    String userId, {
    String? fullName,
    String? email,
    String? phone,
    String? departmentId,
    String? employeeNo,
    String? specialization,
    String? licenseNo,
    bool? isActive,
    String? role,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateUser(
        userId,
        fullName: fullName,
        email: email,
        phone: phone,
        departmentId: departmentId,
        employeeNo: employeeNo,
        specialization: specialization,
        licenseNo: licenseNo,
        isActive: isActive,
        role: role,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return false;
    }
  }

  /// Returns the reset result (including whether the notification email
  /// was delivered) on success, or null on failure — check [state.error]
  /// for the failure message. FIX: previously returned a plain bool that
  /// only reflected whether the HTTP call succeeded, not whether the
  /// email actually sent.
  Future<ResetPasswordResult?> resetPassword(String userId, String newPassword) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final result = await _repository.resetPassword(userId, newPassword);
      state = state.copyWith(isSaving: false);
      return result;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return null;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.deleteUser(userId);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return false;
    }
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return UserRepositoryImpl(apiClient: apiClient);
});

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UserNotifier(repository);
});

String _readableMessage(Object error) {
  if (error is ValidationException) {
    return error.message;
  }
  return error.toString();
}
