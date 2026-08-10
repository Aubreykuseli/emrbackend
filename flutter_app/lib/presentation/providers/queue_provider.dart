import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/data/repositories/queue_repository.dart';
import 'package:mustteach_emr/data/repositories/queue_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

final queueRepositoryProvider = Provider<QueueRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return QueueRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

/// Immutable snapshot of "the queue for one department" plus the loading
/// state around it. Mirrors the AsyncValue-style pattern used elsewhere in
/// the app (load → success/error) instead of the scattered
/// `_loading`/`_error`/`_entries` trio that appointments_screen.dart and
/// queue_screen.dart each kept separately and inconsistently.
class QueueState {
  final List<QueueEntry> entries;
  final bool isLoading; // true only for the very first load of a department
  final bool isRefreshing; // true for silent background polls
  final String? error;
  final DateTime? lastRefreshedAt;

  const QueueState({
    this.entries = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.lastRefreshedAt,
  });

  QueueState copyWith({
    List<QueueEntry>? entries,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
    DateTime? lastRefreshedAt,
  }) {
    return QueueState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: clearError ? null : (error ?? this.error),
      lastRefreshedAt: lastRefreshedAt ?? this.lastRefreshedAt,
    );
  }
}

/// Owns the live queue for whichever single department is currently
/// selected on the Appointments & Queue screen. One notifier, one
/// department at a time — matches how the UI actually works (you pick a
/// department, then watch its queue).
class QueueNotifier extends StateNotifier<QueueState> {
  final QueueRepository _repository;
  String? _departmentId;
  String? _statusFilter;

  QueueNotifier(this._repository) : super(const QueueState());

  String? get departmentId => _departmentId;

  /// Switch to a different department (or change the status filter) and
  /// reload immediately. Resets the list so the loading state shows
  /// correctly for the new selection.
  Future<void> selectDepartment(String? departmentId, {String? statusFilter}) async {
    _departmentId = departmentId;
    _statusFilter = statusFilter;
    state = const QueueState();
    if (departmentId == null || departmentId.isEmpty) return;
    await refresh(showSpinner: true);
  }

  Future<void> setStatusFilter(String? statusFilter) async {
    _statusFilter = statusFilter;
    if (_departmentId == null || _departmentId!.isEmpty) return;
    state = state.copyWith(entries: []);
    await refresh(showSpinner: true);
  }

  /// Reload the current department's queue.
  /// [showSpinner] = true → full-screen spinner (first load / filter change)
  /// [showSpinner] = false → silent background poll (auto-refresh ticks)
  Future<void> refresh({bool showSpinner = false}) async {
    final deptId = _departmentId;
    if (deptId == null || deptId.isEmpty) return;
    if (state.isRefreshing) return; // guard against overlapping polls

    if (showSpinner) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    state = state.copyWith(isRefreshing: true);

    try {
      final entries = await _repository.getQueue(
        departmentId: deptId,
        statusFilter: _statusFilter,
      );
      state = state.copyWith(
        entries: entries,
        isLoading: false,
        isRefreshing: false,
        clearError: true,
        lastRefreshedAt: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        // Only replace the visible list with an error state when we have
        // nothing to show yet — a failed background poll shouldn't blank
        // out a queue the user can already see.
        error: state.entries.isEmpty ? _readableError(e) : null,
      );
    }
  }

  /// Returns `null` on success, or the clean backend error message on
  /// failure — e.g. "Cannot check in an appointment with status
  /// 'cancelled'." Previously this swallowed the real reason entirely and
  /// only returned `false`, leaving the UI to show a generic "check-in
  /// failed" with no indication of what actually went wrong.
  Future<String?> checkIn({required String appointmentId, String? departmentId}) async {
    try {
      await _repository.checkIn(
        appointmentId: appointmentId,
        departmentId: departmentId ?? _departmentId,
      );
      await refresh(showSpinner: state.entries.isEmpty);
      return null;
    } catch (e) {
      return _readableError(e);
    }
  }

  /// Returns `null` on success, or the clean backend error message on
  /// failure.
  Future<String?> updateStatus(String queueEntryId, String status, {String? notes}) async {
    try {
      await _repository.updateStatus(
        queueEntryId: queueEntryId,
        status: status,
        notes: notes,
      );
      await refresh();
      return null;
    } catch (e) {
      return _readableError(e);
    }
  }
}

final queueProvider = StateNotifierProvider<QueueNotifier, QueueState>((ref) {
  final repo = ref.watch(queueRepositoryProvider);
  return QueueNotifier(repo);
});

/// Extracts a clean, user-facing message from any error thrown by the
/// network layer rather than dumping `e.toString()` (which for
/// NetworkException looks like "NetworkException: Not found (Code: 404)").
/// Extracts the clean backend message from a thrown exception instead of
/// dumping `e.toString()` (which for NetworkException looks like
/// "NetworkException: message (Code: 404)"), and surfaces field-level
/// validation errors when present so nothing the backend told us gets
/// lost on the way to the screen.
String _readableError(Object e) {
  if (e is ValidationException && e.errors != null && e.errors!.isNotEmpty) {
    return e.errors!.entries.map((entry) => '${entry.value}').join(' ');
  }
  if (e is NetworkException) {
    return e.message;
  }
  return e.toString();
}

// ── Shared lookup fetchers ──────────────────────────────────────────────
//
// Single home for every "fetch options for a SearchableSelectField" helper.
// Previously fetchDepartments/fetchClinicians/fetchPatients/
// fetchCheckableAppointments were all defined at the top of
// appointments_screen.dart; nothing else could reuse them without copying
// the code (which is exactly what happened on the picker widgets).

Future<List<SelectOption<DepartmentLookup>>> fetchDepartments(
    ApiClient api, String query) async {
  final resp = await api.get(
    Endpoints.lookupDepartments,
    queryParameters: {'search': query, 'limit': 30},
  );
  final data = resp.data as Map<String, dynamic>?;
  final items = (data?['data'] as List<dynamic>?) ?? [];
  return items.map((e) {
    final d = DepartmentLookup.fromJson(e as Map<String, dynamic>);
    return SelectOption<DepartmentLookup>(
      id: d.id,
      label: d.name,
      subtitle: d.subtitle.isEmpty ? null : d.subtitle,
      data: d,
    );
  }).toList();
}

Future<List<SelectOption<ClinicianLookup>>> fetchClinicians(
    ApiClient api, String query) async {
  final resp = await api.get(
    Endpoints.lookupClinicians,
    queryParameters: {'search': query, 'limit': 30},
  );
  final data = resp.data as Map<String, dynamic>?;
  final items = (data?['data'] as List<dynamic>?) ?? [];
  return items.map((e) {
    final c = ClinicianLookup.fromJson(e as Map<String, dynamic>);
    return SelectOption<ClinicianLookup>(id: c.id, label: c.fullName, data: c);
  }).toList();
}

/// Same as [fetchClinicians] but for an arbitrary staff role (surgeon,
/// anesthetist, etc.) — backs the surgeon/anaesthetist pickers on the
/// theatre booking form. See lookups.controller.js's searchClinicians,
/// which now accepts an optional `role` query param for this.
Future<List<SelectOption<ClinicianLookup>>> fetchStaffByRole(
    ApiClient api, String query, String role) async {
  final resp = await api.get(
    Endpoints.lookupClinicians,
    queryParameters: {'search': query, 'role': role, 'limit': 30},
  );
  final data = resp.data as Map<String, dynamic>?;
  final items = (data?['data'] as List<dynamic>?) ?? [];
  return items.map((e) {
    final c = ClinicianLookup.fromJson(e as Map<String, dynamic>);
    return SelectOption<ClinicianLookup>(id: c.id, label: c.fullName, data: c);
  }).toList();
}

Future<List<SelectOption<PatientLookup>>> fetchPatients(
    ApiClient api, String query) async {
  final resp = await api.get(
    Endpoints.patients,
    queryParameters: {
      if (query.trim().isNotEmpty) 'search': query.trim(),
      'limit': 20,
    },
  );
  final data = resp.data as Map<String, dynamic>?;
  final items = (data?['data'] as List<dynamic>?) ?? [];
  return items.map((e) {
    final p = PatientLookup.fromJson(e as Map<String, dynamic>);
    return SelectOption<PatientLookup>(id: p.id, label: p.fullName, subtitle: p.hospitalNo, data: p);
  }).toList();
}

/// Appointments that can actually be checked in (booked/confirmed only) —
/// used by the check-in pickers, distinct from the general appointments
/// search used by the main list.
Future<List<SelectOption<AppointmentLookup>>> fetchCheckableAppointments(
    ApiClient api, String query) async {
  final resp = await api.get(
    Endpoints.appointments,
    queryParameters: {
      if (query.trim().isNotEmpty) 'search': query.trim(),
      'limit': 20,
      'status': 'booked,confirmed',
    },
  );
  final data = resp.data as Map<String, dynamic>?;
  final items = (data?['data'] as List<dynamic>?) ?? [];
  return items.map((e) {
    final a = AppointmentLookup.fromJson(e as Map<String, dynamic>);
    return SelectOption<AppointmentLookup>(
      id: a.id,
      label: a.label,
      subtitle: a.subLabel.isEmpty ? null : a.subLabel,
      data: a,
    );
  }).toList();
}
