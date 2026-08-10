import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/theatre_repository.dart';
import 'package:mustteach_emr/data/repositories/theatre_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/theatre_model.dart';

class TheatreState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final TheatreSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastUrgency;

  TheatreState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'scheduled_date',
    this.lastOrderDir = 'desc',
    this.lastStatus,
    this.lastUrgency,
  });

  TheatreState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    TheatreSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastUrgency,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastUrgency = false,
  }) {
    return TheatreState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastUrgency: clearLastUrgency ? null : lastUrgency ?? this.lastUrgency,
    );
  }
}

class TheatreNotifier extends StateNotifier<TheatreState> {
  final TheatreRepository _repository;

  TheatreNotifier(this._repository) : super(TheatreState());

  Future<void> searchBookings({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'scheduled_date',
    String orderDir = 'desc',
    String? status,
    String? urgency,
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
        lastUrgency: urgency,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastUrgency: urgency == null,
      );
      final result = await _repository.searchBookings(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        urgency: urgency,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchBookings(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
      urgency: state.lastUrgency,
    );
  }

  Future<TheatreBookingModel> getBookingById(String bookingId) {
    return _repository.getBookingById(bookingId);
  }

  Future<bool> bookTheatre({
    required String patientId,
    String? encounterId,
    String? admissionId,
    required String procedureName,
    String? icdProcedureCode,
    required String theatreNo,
    required String scheduledDate,
    required String scheduledTime,
    int? durationMinutes,
    String urgency = 'elective',
    String? surgeonId,
    String? anaesthetistId,
    String? scrubNurseId,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.bookTheatre(
        patientId: patientId,
        encounterId: encounterId,
        admissionId: admissionId,
        procedureName: procedureName,
        icdProcedureCode: icdProcedureCode,
        theatreNo: theatreNo,
        scheduledDate: scheduledDate,
        scheduledTime: scheduledTime,
        durationMinutes: durationMinutes,
        urgency: urgency,
        surgeonId: surgeonId,
        anaesthetistId: anaesthetistId,
        scrubNurseId: scrubNurseId,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateBooking(
    String bookingId, {
    String? theatreNo,
    String? scheduledDate,
    String? scheduledTime,
    int? durationMinutes,
    String? urgency,
    String? surgeonId,
    String? anaesthetistId,
    String? scrubNurseId,
    bool? preOpChecklistDone,
    bool? consentObtained,
    bool? fastingConfirmed,
    bool? allergyChecked,
    bool? siteMarked,
    String? status,
    String? cancellationReason,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateBooking(
        bookingId,
        theatreNo: theatreNo,
        scheduledDate: scheduledDate,
        scheduledTime: scheduledTime,
        durationMinutes: durationMinutes,
        urgency: urgency,
        surgeonId: surgeonId,
        anaesthetistId: anaesthetistId,
        scrubNurseId: scrubNurseId,
        preOpChecklistDone: preOpChecklistDone,
        consentObtained: consentObtained,
        fastingConfirmed: fastingConfirmed,
        allergyChecked: allergyChecked,
        siteMarked: siteMarked,
        status: status,
        cancellationReason: cancellationReason,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> cancelBooking(String bookingId, {required String reason}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.cancelBooking(bookingId, reason: reason);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final theatreRepositoryProvider = Provider<TheatreRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TheatreRepositoryImpl(apiClient: apiClient);
});

final theatreProvider = StateNotifierProvider<TheatreNotifier, TheatreState>((ref) {
  final repo = ref.watch(theatreRepositoryProvider);
  return TheatreNotifier(repo);
});
