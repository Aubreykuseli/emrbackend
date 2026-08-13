import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/repositories/appointment_repository.dart';
import 'package:mustteach_emr/data/repositories/appointment_repository_impl.dart';

class AppointmentState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? saveError;
  final AppointmentSearchResult? searchResult;

  // Cache last search params so background refreshes preserve the current view
  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastClinicId;

  AppointmentState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.saveError,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'appointment_date',
    this.lastOrderDir = 'asc',
    this.lastStatus,
    this.lastClinicId,
  });

  AppointmentState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? saveError,
    AppointmentSearchResult? searchResult,
    bool clearError = false,
    bool clearSaveError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastClinicId,
    bool clearLastStatus = false,
    bool clearLastQuery = false,
  }) {
    return AppointmentState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      saveError: clearSaveError ? null : saveError ?? this.saveError,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastClinicId: lastClinicId ?? this.lastClinicId,
    );
  }
}

class AppointmentNotifier extends StateNotifier<AppointmentState> {
  final AppointmentRepository _repository;

  AppointmentNotifier(this._repository) : super(AppointmentState());

  /// Full search — call this from the screen's _refresh() with all current params.
  Future<void> searchAppointments({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'appointment_date',
    String orderDir = 'asc',
    String? status,
    String? clinicId,
    String? dateFrom,
    String? dateTo,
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
        lastStatus: status,
        lastClinicId: clinicId,
        clearLastStatus: status == null,
        clearLastQuery: query == null,
      );
      final result = await _repository.searchAppointments(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        clinicId: clinicId,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
  }

  /// Silent refresh — re-runs the last search exactly, preserving filters/page.
  Future<void> refreshCurrent() async {
    await searchAppointments(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
      clinicId: state.lastClinicId,
    );
  }

  Future<AppointmentModel> getAppointmentById(String appointmentId) async {
    return await _repository.getAppointmentById(appointmentId);
  }

  Future<bool> bookAppointment({
    required String patientId,
    String? clinicId,
    String? clinicianId,
    required String appointmentDate,
    required String appointmentTime,
    String? reason,
    String? appointmentType,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.createAppointment(
        patientId: patientId,
        clinicId: clinicId,
        clinicianId: clinicianId,
        appointmentDate: appointmentDate,
        appointmentTime: appointmentTime,
        reason: reason,
        appointmentType: appointmentType,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }

  Future<bool> updateAppointment(
    String appointmentId, {
    String? appointmentDate,
    String? appointmentTime,
    String? reason,
    String? clinicianId,
    String? clinicId,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.updateAppointment(
        appointmentId,
        appointmentDate: appointmentDate,
        appointmentTime: appointmentTime,
        reason: reason,
        clinicianId: clinicianId,
        clinicId: clinicId,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }

  Future<bool> cancelAppointment(
    String appointmentId, {
    String? cancellationReason,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.cancelAppointment(
        appointmentId,
        cancellationReason: cancellationReason,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }

  Future<bool> checkIn(String appointmentId) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.checkInPatient(appointmentId);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }

  Future<bool> completeAppointment(String appointmentId) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.completeAppointment(appointmentId);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }

  Future<bool> updateQueueStatus(String queueId, String status,
      {String? notes}) async {
    try {
      state = state.copyWith(isSaving: true, clearSaveError: true);
      await _repository.updateQueueStatus(queueId, status, notes: notes);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: _readableMessage(e));
      return false;
    }
  }
}

/// Extracts the clean, user-facing message the backend sent (e.g.
/// "Cannot cancel an appointment with status 'completed'. Only booked,
/// confirmed, or checked-in appointments can be cancelled.") instead of
/// the raw exception text, which previously buried that message behind a
/// class-name prefix (`ValidationException: ...`) or, for validation
/// errors, an unhelpful generic fallback — leaving the UI to show a
/// useless "failed, try again" with no indication of what to actually do
/// differently.
String _readableMessage(Object error) {
  if (error is ValidationException &&
      error.errors != null &&
      error.errors!.isNotEmpty) {
    // Field-level validation errors (e.g. {"appointmentDate": "Appointment
    // date cannot be in the past"}) — surface every field's message so
    // nothing silently disappears, even if more than one field failed.
    return error.errors!.entries
        .map((e) => '${e.value}')
        .join(' ');
  }
  if (error is NetworkException) {
    return error.message;
  }
  return error.toString();
}

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return AppointmentRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final appointmentProvider =
    StateNotifierProvider<AppointmentNotifier, AppointmentState>((ref) {
  final repo = ref.watch(appointmentRepositoryProvider);
  return AppointmentNotifier(repo);
});
