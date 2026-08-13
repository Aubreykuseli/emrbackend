import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/providers/appointment_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/queue/queue_entry_row.dart';
import 'package:mustteach_emr/presentation/widgets/queue/queue_filter_section.dart';
import 'package:mustteach_emr/presentation/widgets/queue/queue_state_message.dart';
import 'package:mustteach_emr/presentation/widgets/queue/queue_status_badge.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/utils/download_helper.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

// ─────────────────────────────────────────────────────────────────────────
// APPOINTMENTS & QUEUE SCREEN
// ─────────────────────────────────────────────────────────────────────────
//
// One screen, two tabs, one clear job each:
//
//   APPOINTMENTS tab — every scheduled appointment, past and future.
//     Search, status filter, pagination, export, book/edit/cancel/complete.
//     Manual refresh only — appointments don't change moment to moment.
//
//   QUEUE tab — the live, real-time view of who is physically waiting in
//     a department right now. Pick a department, optionally filter by
//     status, and the list polls automatically every few seconds. No
//     pagination — a department's queue is small by nature.
//
// These were previously split across two files (appointments_screen.dart
// and a separate queue_screen.dart). The split caused exactly the bugs
// this refactor fixes: two QueueEntry classes, two sets of lookup models,
// two different `_loadQueue` implementations, drifting status colors. The
// route table (config/routes.dart) had already stopped registering the
// standalone queue screen — queue management here is the only live queue
// UI in the app, so this rewrite makes that the single source of truth
// instead of trying to keep two parallel screens in sync.
//
// Shared building blocks now live in:
//   data/models/queue/queue_entry_model.dart      — QueueEntry, QueueStatus
//   data/models/queue/queue_lookup_models.dart    — Department/Clinician/
//                                                    Patient/AppointmentLookup
//   data/repositories/queue_repository.dart       — all queue API calls
//   presentation/providers/queue_provider.dart    — QueueNotifier + fetchers
//   presentation/widgets/queue/*                  — filter bar, row, badge,
//                                                    state messages
//   presentation/widgets/notifications/app_alert.dart — themed toasts/dialogs

// ── Role helpers ──────────────────────────────────────────────────────────
// FIX: replaced local substring-matching helpers with exact role checks
// via role_constants.dart so UI exactly mirrors backend authorize() lists.
// See the specific bug fixes called out in each helper below.
//
// CHANGES FROM OLD CODE:
//   canScheduleAppointments: REMOVED 'nurse' — backend does NOT allow nurse
//     to book (MD: receptionist, clinician, medical_director, super, system).
//   canEditAppointments: ADDED receptionist — backend allows it.
//   canCancelAppointments: already correct (nurse included).
//   canCheckInPatients: ADDED medical_director — backend allows it; also
//     added clinical_officer per MD queue check-in rules.
//   canCompleteAppointments: unchanged (clinician, medical_director, super/system).

bool _canScheduleAppointments(UserModel? u) =>
    RolePermissions.canScheduleAppointments(u?.role);

bool _canCancelAppointments(UserModel? u) =>
    RolePermissions.canCancelAppointments(u?.role);

bool _canCheckInPatients(UserModel? u) =>
    RolePermissions.canCheckInPatients(u?.role);

bool _canEditAppointments(UserModel? u) =>
    RolePermissions.canEditAppointments(u?.role);

bool _canCompleteAppointments(UserModel? u) =>
    RolePermissions.canCompleteAppointments(u?.role);

bool _canUpdateQueueStatus(UserModel? u) =>
    RolePermissions.canUpdateQueueStatus(u?.role);

// ── Main screen ───────────────────────────────────────────────────────────


class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late ScrollController _appointmentsScrollController;

  // Collapsible "Help & quick reference" panel — same pattern as PatientsScreen.
  bool _helpExpanded = false;

  // ── Appointments tab state ────────────────────────────────────────────
  final _appointmentSearchController = TextEditingController();
  Timer? _searchDebounce;
  int _currentPage = 1;
  static const int _pageSize = 20;
  String? _appointmentStatusFilter;
  bool _isExporting = false;

  // ── Queue tab state ───────────────────────────────────────────────────
  // Department/status selection lives here (it's UI navigation state, tied
  // to this screen); the actual queue data and loading/error state live in
  // queueProvider so check-in/status-update flows triggered from the
  // Appointments tab can update the same queue without this screen needing
  // to manually keep two copies in sync.
  String? _queueDepartmentId;
  String? _queueDepartmentName;
  String? _queueStatusFilter;
  Timer? _queueAutoRefreshTimer;
  Timer? _queueCountdownTimer;
  late AnimationController _liveIndicatorController;
  static const Duration _queueAutoRefreshInterval = Duration(seconds: 3);

  // IDs of queue entries whose position changed on the last refresh — used
  // to briefly highlight the row so staff notice the queue moved.
  final Set<String> _recentlyMovedQueueIds = {};

  // Appointment-id → queue-entry lookup, rebuilt every time the queue
  // refreshes, so the appointments table can show a live queue badge next
  // to each checked-in patient without a second network call.
  Map<String, QueueEntry> _queueEntriesByAppointmentId = {};

  int _secondsUntilNextQueueRefresh() {
    final last = ref.read(queueProvider).lastRefreshedAt;
    if (last == null) return 0;
    final next = last.add(_queueAutoRefreshInterval);
    final diff = next.difference(DateTime.now()).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  @override
  void initState() {
    super.initState();
    _appointmentsScrollController = ScrollController();
    _liveIndicatorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _appointmentSearchController.addListener(_onAppointmentSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAppointments();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _queueAutoRefreshTimer?.cancel();
    _queueCountdownTimer?.cancel();
    _liveIndicatorController.dispose();
    _appointmentSearchController.dispose();
    _appointmentsScrollController.dispose();
    super.dispose();
  }

  // ── Appointments panel logic ─────────────────────────────────────────────

  void _onAppointmentSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      setState(() => _currentPage = 1);
      _refreshAppointments();
    });
  }

  void _clearAppointmentSearch() {
    _appointmentSearchController.clear();
    setState(() => _currentPage = 1);
    _refreshAppointments();
  }

  Future<void> _refreshAppointments() async {
    await ref.read(appointmentProvider.notifier).searchAppointments(
          query: _appointmentSearchController.text.trim().isEmpty
              ? null
              : _appointmentSearchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: 'appointment_date',
          orderDir: 'asc',
          status: _appointmentStatusFilter,
        );
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _refreshAppointments();
  }

  Future<void> _cancelAppointment(AppointmentModel appt) async {
    final reason = await AppAlert.confirmWithInput(
      context,
      title: AppStrings.t(ref, 'cancelAppointmentQuestion'),
      message:
          '${AppStrings.t(ref, 'cancelAppointmentForTemplate').replaceFirst('{name}', appt.patientName ?? appt.patientId)} '
          '${AppStrings.t(ref, 'thisCannotBeUndone')}',
      confirmLabel: AppStrings.t(ref, 'yesCancelWord'),
      cancelLabel: AppStrings.t(ref, 'noKeepIt'),
      isDestructive: true,
      inputLabel: AppStrings.t(ref, 'reasonOptionalLabel'),
      inputHint: AppStrings.t(ref, 'cancelReasonExampleHint'),
    );
    if (reason == null) return; // user backed out of the dialog entirely

    final ok = await ref.read(appointmentProvider.notifier).cancelAppointment(
          appt.appointmentId,
          cancellationReason: reason.isEmpty ? null : reason,
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'appointmentCancelledSuccess'));
      _refreshQueueAfterMutation();
    } else {
      final message = ref.read(appointmentProvider).saveError;
      AppAlert.error(
        context,
        message?.isNotEmpty == true
            ? message!
            : AppStrings.t(ref, 'failedToCancelRetry'),
        title: AppStrings.t(ref, 'cancelFailedTitle'),
      );
    }
  }

  Future<void> _completeAppointment(AppointmentModel appt) async {
    final ok = await ref
        .read(appointmentProvider.notifier)
        .completeAppointment(appt.appointmentId);
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'appointmentCompletedSuccess'));
      _refreshQueueAfterMutation();
    } else {
      final message = ref.read(appointmentProvider).saveError;
      AppAlert.error(
        context,
        message?.isNotEmpty == true
            ? message!
            : AppStrings.t(ref, 'failedToCompleteRetry'),
        title: AppStrings.t(ref, 'couldNotCompleteTitle'),
      );
    }
  }

  Future<void> _viewAppointmentDetails(AppointmentModel appt) async {
    try {
      final detail = await ref
          .read(appointmentProvider.notifier)
          .getAppointmentById(appt.appointmentId);
      if (!mounted) return;
      final queueEntry = _queueEntriesByAppointmentId[detail.appointmentId];
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.t(ref, 'appointmentColumnHeader')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(AppStrings.t(ref, 'patientColumnHeader'), detail.patientName ?? detail.patientId),
                _DetailRow(AppStrings.t(ref, 'hospitalNoLabel'), detail.hospitalNo ?? '—'),
                _DetailRow(
                  AppStrings.t(ref, 'dateHeader'),
                  '${DateFormat('dd MMM yyyy').format(detail.appointmentDate)} ${detail.appointmentTime}',
                ),
                _DetailRow(AppStrings.t(ref, 'departmentLabel'), detail.clinicName ?? detail.clinicId ?? '—'),
                _DetailRow(AppStrings.t(ref, 'clinicianHeader'), detail.clinicianName ?? '—'),
                _DetailRow(AppStrings.t(ref, 'typeHeader'), detail.appointmentTypeDisplay(ref.read(languageProvider))),
                _DetailRow(AppStrings.t(ref, 'statusLabel'), detail.statusDisplay(ref.read(languageProvider))),
                if (detail.reason != null) _DetailRow(AppStrings.t(ref, 'reasonLabel'), detail.reason!),
                if (detail.checkedInAt != null)
                  _DetailRow(
                    AppStrings.t(ref, 'checkedInAtLabel'),
                    DateFormat('dd MMM HH:mm').format(detail.checkedInAt!),
                  ),
                if (detail.cancellationReason != null)
                  _DetailRow(AppStrings.t(ref, 'cancellationReasonLabel'), detail.cancellationReason!),
                if (queueEntry != null) ...[
                  const Divider(),
                  _DetailRow(AppStrings.t(ref, 'queuePositionLabel'), '#${queueEntry.queuePosition}'),
                  _DetailRow(AppStrings.t(ref, 'queueStatusLabel2'), queueEntry.statusDisplay(ref.read(languageProvider))),
                  _DetailRow(AppStrings.t(ref, 'checkInTimeLabel'), queueEntry.checkInTimeDisplay),
                  if (queueEntry.waitTimeMinutes != null)
                    _DetailRow(AppStrings.t(ref, 'waitTimeLabel'), '${queueEntry.waitTimeMinutes} ${AppStrings.t(ref, 'minutesShort')}'),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'closeButton')),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, AppStrings.t(ref, 'unableToLoadApptDetails'));
    }
  }

  Future<void> _exportAppointments() async {
    final items = ref.read(appointmentProvider).searchResult?.appointments ?? [];
    if (items.isEmpty) {
      AppAlert.warning(context, AppStrings.t(ref, 'noAppointmentsToExport'));
      return;
    }
    setState(() => _isExporting = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.get<List<int>>(
        '/appointments/export',
        queryParameters: {
          'includeQueue': 'true',
          if (_queueDepartmentId != null) 'dept': _queueDepartmentId,
          if (_queueStatusFilter != null) 'status': _queueStatusFilter,
        },
        options: Options(responseType: ResponseType.bytes),
      );
      final data = response.data;
      if (data == null || data.isEmpty) throw Exception('Empty export');
      final bytes = Uint8List.fromList(data);
      final filename =
          'appointments_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      final saved = await saveBytesAsFile(bytes, filename);
      if (!mounted) return;
      AppAlert.success(
        context,
        kIsWeb
            ? '${AppStrings.t(ref, 'exportedFileLabel')} $filename'
            : '${AppStrings.t(ref, 'savedToLabel')} $saved',
      );
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, AppStrings.t(ref, 'exportFailedRetry'));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _showNewAppointmentForm() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _AppointmentFormDialog(),
    );
    if (created == true && mounted) {
      await _refreshAppointments();
      AppAlert.success(context, AppStrings.t(ref, 'appointmentBookedSuccess'));
    }
  }

  Future<void> _showEditAppointmentForm(AppointmentModel appt) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _AppointmentEditDialog(appointment: appt),
    );
    if (updated == true && mounted) {
      await _refreshAppointments();
      AppAlert.success(context, AppStrings.t(ref, 'appointmentUpdatedSuccess'));
    }
  }

  // ── Queue panel logic ──────────────────────────────────────────────────────

  /// Switch the live queue panel to a different department and start
  /// polling it. Called from the department picker on the queue tab, and
  /// also from the check-in dialogs so checking in a patient immediately
  /// focuses their department's queue.
  Future<void> _selectQueueDepartment(String? deptId, String? deptName) async {
    if (deptId == null || deptId.isEmpty) return;
    setState(() {
      _queueDepartmentId = deptId;
      _queueDepartmentName = deptName ?? _queueDepartmentName;
    });
    await ref
        .read(queueProvider.notifier)
        .selectDepartment(deptId, statusFilter: _queueStatusFilter);
    _rebuildQueueByAppointmentMap();
    _startQueueAutoRefresh();
  }

  Future<void> _setQueueStatusFilter(String? status) async {
    setState(() => _queueStatusFilter = status);
    await ref.read(queueProvider.notifier).setStatusFilter(status);
    _rebuildQueueByAppointmentMap();
  }

  void _startQueueAutoRefresh() {
    _queueAutoRefreshTimer?.cancel();
    if (_queueDepartmentId == null || _queueDepartmentId!.isEmpty) return;

    _queueAutoRefreshTimer = Timer.periodic(_queueAutoRefreshInterval, (_) {
      if (!mounted) return;
      _refreshQueue();
    });

    try {
      _liveIndicatorController.repeat(reverse: true);
    } catch (_) {}

    _queueCountdownTimer?.cancel();
    _queueCountdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {}); // repaint just the countdown tooltip text
    });
  }

  void _stopQueueAutoRefresh() {
    _queueAutoRefreshTimer?.cancel();
    _queueAutoRefreshTimer = null;
    _queueCountdownTimer?.cancel();
    _queueCountdownTimer = null;
    try {
      _liveIndicatorController.stop();
    } catch (_) {}
  }

  /// Background poll tick — silent (no spinner), and detects which rows
  /// changed position since the last snapshot so the UI can briefly
  /// highlight them (a cheap way to make "the queue just moved" visible
  /// without the user having to stare at numbers).
  Future<void> _refreshQueue() async {
    final previousOrder = ref.read(queueProvider).entries.map((e) => e.id).toList();
    await ref.read(queueProvider.notifier).refresh();
    if (!mounted) return;

    final entries = ref.read(queueProvider).entries;
    final previousIndexById = {
      for (var i = 0; i < previousOrder.length; i++) previousOrder[i]: i,
    };
    for (var i = 0; i < entries.length; i++) {
      final id = entries[i].id;
      final previousIndex = previousIndexById[id];
      if (previousIndex != null && previousIndex != i) {
        _recentlyMovedQueueIds.add(id);
        Timer(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() => _recentlyMovedQueueIds.remove(id));
        });
      }
    }
    _rebuildQueueByAppointmentMap();
    if (mounted) setState(() {});
  }

  /// Forces a full reload regardless of the in-flight guard — used right
  /// after a mutation (check-in, cancel, complete) where we know the
  /// backend state changed and want the freshest snapshot immediately.
  Future<void> _refreshQueueAfterMutation() async {
    if (_queueDepartmentId == null || _queueDepartmentId!.isEmpty) return;
    await _refreshQueue();
  }

  void _rebuildQueueByAppointmentMap() {
    final map = <String, QueueEntry>{};
    for (final entry in ref.read(queueProvider).entries) {
      if (entry.appointmentId != null && entry.appointmentId!.isNotEmpty) {
        map[entry.appointmentId!] = entry;
      }
    }
    _queueEntriesByAppointmentId = map;
  }

  Future<void> _updateQueueEntryStatus(String queueEntryId, String status) async {
    final error =
        await ref.read(queueProvider.notifier).updateStatus(queueEntryId, status);
    if (!mounted) return;
    if (error == null) {
      AppAlert.success(context, '${AppStrings.t(ref, 'metricPatientsToday').isEmpty ? '' : ''}${_statusUpdatedMessage(status)}');
      _rebuildQueueByAppointmentMap();
    } else {
      AppAlert.error(context, error, title: AppStrings.t(ref, 'statusUpdateFailedTitle'));
    }
  }

  String _statusUpdatedMessage(String status) {
    final lang = ref.read(languageProvider);
    return '${AppStrings.of(lang, 'statusUpdatedToPrefix')} ${formatQueueStatus(status, lang)}';
  }

  /// Check in a patient who already has a booked/confirmed appointment
  /// (launched from the appointment row's "Check in" action).
  Future<void> _showCheckInDialogForAppointment(AppointmentModel appt) async {
    final api = ref.read(apiClientProvider);
    String? deptId = appt.clinicId;
    String? deptName = appt.clinicName;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) {
        return Dialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.t(ref, 'checkInPatientAction'), style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${AppStrings.t(ref, 'patientColumnHeader')}: ${appt.patientName ?? appt.patientId}',
                    style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  SearchableSelectField<DepartmentLookup>(
                    label: AppStrings.t(ref, 'departmentLabel'),
                    hint: AppStrings.t(ref, 'searchOrSelectDepartment'),
                    prefixIcon: Icons.local_hospital_rounded,
                    initialId: deptId,
                    initialLabel: deptName,
                    fetchOptions: (q) => fetchDepartments(api, q),
                    onSelected: (opt) => setDialogState(() {
                      deptId = opt?.id;
                      deptName = opt?.label;
                    }),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(AppStrings.t(ref, 'cancel')),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                setDialogState(() => isSaving = true);
                                final error = await ref.read(queueProvider.notifier).checkIn(
                                      appointmentId: appt.appointmentId,
                                      departmentId: deptId,
                                    );
                                if (!mounted) return;
                                if (error == null) {
                                  Navigator.of(ctx).pop();
                                  await _selectQueueDepartment(deptId, deptName);
                                  await _refreshAppointments();
                                  AppAlert.success(context, AppStrings.t(ref, 'appointmentCheckedInSuccess'));
                                } else {
                                  setDialogState(() => isSaving = false);
                                  AppAlert.error(context, error, title: AppStrings.t(ref, 'checkInFailedTitle'));
                                }
                              },
                        icon: isSaving
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppTheme.white),
                              )
                            : const Icon(Icons.login_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'checkInTooltip')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: AppTheme.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  /// Walk-in check-in: find the appointment by patient/hospital number
  /// search, rather than starting from an already-visible appointment row.
  /// Launched from the queue tab's "New check-in" action.
  Future<void> _showWalkInCheckInDialog() async {
    final api = ref.read(apiClientProvider);
    final formKey = GlobalKey<FormState>();
    String? appointmentId;
    String? deptId = _queueDepartmentId;
    String? deptName = _queueDepartmentName;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) {
        return Dialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppStrings.t(ref, 'checkInPatientAction'), style: Theme.of(ctx).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.t(ref, 'liveSearchBodyAppt'),
                      style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                    ),
                    const SizedBox(height: 16),
                    SearchableSelectField<AppointmentLookup>(
                      label: AppStrings.t(ref, 'patientAppointmentLabel'),
                      hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                      prefixIcon: Icons.event_available_rounded,
                      isRequired: true,
                      fetchOptions: (q) => fetchCheckableAppointments(api, q),
                      onSelected: (opt) => setDialogState(() {
                        appointmentId = opt?.id;
                        if (opt?.data?.departmentId != null && deptId == null) {
                          deptId = opt!.data!.departmentId;
                        }
                      }),
                    ),
                    const SizedBox(height: 12),
                    SearchableSelectField<DepartmentLookup>(
                      label: AppStrings.t(ref, 'departmentOptionalOverride'),
                      hint: AppStrings.t(ref, 'defaultsToAppointmentDept'),
                      prefixIcon: Icons.local_hospital_rounded,
                      initialId: deptId,
                      initialLabel: deptName,
                      fetchOptions: (q) => fetchDepartments(api, q),
                      onSelected: (opt) => setDialogState(() {
                        deptId = opt?.id;
                        deptName = opt?.label;
                      }),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(AppStrings.t(ref, 'cancel')),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!(formKey.currentState?.validate() ?? false)) return;
                                  if (appointmentId == null) return;
                                  setDialogState(() => isSaving = true);
                                  final error = await ref.read(queueProvider.notifier).checkIn(
                                        appointmentId: appointmentId!,
                                        departmentId: deptId,
                                      );
                                  if (!mounted) return;
                                  if (error == null) {
                                    Navigator.of(ctx).pop();
                                    await _selectQueueDepartment(deptId, deptName);
                                    await _refreshAppointments();
                                    AppAlert.success(context, AppStrings.t(ref, 'appointmentCheckedInSuccess'));
                                  } else {
                                    setDialogState(() => isSaving = false);
                                    AppAlert.error(context, error, title: AppStrings.t(ref, 'checkInFailedTitle'));
                                  }
                                },
                          icon: isSaving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: AppTheme.white),
                                )
                              : const Icon(Icons.login_rounded, size: 16),
                          label: Text(AppStrings.t(ref, 'checkInTooltip')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final appointmentState = ref.watch(appointmentProvider);
    final items = appointmentState.searchResult?.appointments ?? [];
    final totalPages = appointmentState.searchResult?.totalPages ?? 1;
    final total = appointmentState.searchResult?.total ?? 0;
    final isMobile = MediaQuery.of(context).size.width < 760;

    return AuthenticatedShell(
      activeNav: 'appointments',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: AppStrings.t(ref, 'refresh'),
                  onPressed: () {
                    _refreshAppointments();
                    if (_queueDepartmentId != null) _refreshQueue();
                  },
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: _isExporting ? null : _exportAppointments,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download_rounded, size: 16),
                  label: Text(MediaQuery.of(context).size.width < 760 ? AppStrings.t(ref, 'exportLabel') : AppStrings.t(ref, 'exportCsvLabel')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.inkMuted,
                    side: const BorderSide(color: AppTheme.border),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                const SizedBox(width: 6),
                if (_canScheduleAppointments(authState.user))
                  ElevatedButton.icon(
                    onPressed: _showNewAppointmentForm,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(MediaQuery.of(context).size.width < 760 ? AppStrings.t(ref, 'newLabel') : AppStrings.t(ref, 'newAppointmentButton')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: isMobile || MediaQuery.of(context).size.width < 900
                  ? Column(
                      children: [
                        Expanded(
                          child: _buildAppointmentsPanel(
                              items, totalPages, total, appointmentState, authState),
                        ),
                        const Divider(height: 1, color: AppTheme.border),
                        Expanded(child: _buildQueuePanel(authState)),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildAppointmentsPanel(
                              items, totalPages, total, appointmentState, authState),
                        ),
                        const VerticalDivider(width: 1, color: AppTheme.border),
                        Expanded(
                          flex: 2,
                          child: _buildQueuePanel(authState),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Appointments panel UI ────────────────────────────────────────────────

  Widget _buildAppointmentsPanel(
    List<AppointmentModel> items,
    int totalPages,
    int total,
    AppointmentState state,
    dynamic authState,
  ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _appointmentSearchController,
                      decoration: InputDecoration(
                        hintText: AppStrings.t(ref, 'searchAppointmentsHint'),
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _appointmentSearchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: _clearAppointmentSearch,
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _refreshAppointments(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 180,
                    child: InputDecorator(
                      decoration:
                          InputDecoration(labelText: AppStrings.t(ref, 'statusLabel'), isDense: true),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _appointmentStatusFilter,
                          isDense: true,
                          isExpanded: true,
                          onChanged: (v) {
                            setState(() {
                              _appointmentStatusFilter = v;
                              _currentPage = 1;
                            });
                            _refreshAppointments();
                          },
                          items: [
                            DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'allWord'))),
                            DropdownMenuItem(value: 'booked', child: Text(AppStrings.t(ref, 'statusBooked'))),
                            DropdownMenuItem(
                                value: 'confirmed', child: Text(AppStrings.t(ref, 'statusConfirmed'))),
                            DropdownMenuItem(
                                value: 'checked_in', child: Text(AppStrings.t(ref, 'statusCheckedIn'))),
                            DropdownMenuItem(
                                value: 'in_progress', child: Text(AppStrings.t(ref, 'statusInProgress'))),
                            DropdownMenuItem(
                                value: 'completed', child: Text(AppStrings.t(ref, 'statusCompleted'))),
                            DropdownMenuItem(
                                value: 'cancelled', child: Text(AppStrings.t(ref, 'statusCancelled'))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Collapsable help section (same pattern as PatientsScreen) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _helpExpanded = !_helpExpanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              size: 15,
                              color: AppTheme.inkMuted,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.t(ref, 'helpQuickReference'),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.inkMuted,
                                  ),
                            ),
                            const Spacer(),
                            AnimatedRotation(
                              turns: _helpExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 220),
                              child: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppTheme.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox(width: double.infinity),
                      secondChild: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 260),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                _HelpTip(
                                  icon: Icons.search_rounded,
                                  title: AppStrings.t(ref, 'liveSearchTitle'),
                                  body: AppStrings.t(ref, 'liveSearchBodyApptFull'),
                                ),
                                _HelpTip(
                                  icon: Icons.filter_alt_outlined,
                                  title: AppStrings.t(ref, 'statusFilterTitle'),
                                  body: AppStrings.t(ref, 'statusFilterBodyAppt'),
                                ),
                                _HelpTip(
                                  icon: Icons.remove_red_eye_outlined,
                                  title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                  body: AppStrings.t(ref, 'viewingDetailsBodyAppt'),
                                ),
                                _HelpTip(
                                  icon: Icons.edit_outlined,
                                  title: AppStrings.t(ref, 'editingTitle'),
                                  body: AppStrings.t(ref, 'editingBody'),
                                ),
                                _HelpTip(
                                  icon: Icons.check_circle_outline,
                                  title: AppStrings.t(ref, 'checkInAndCompleteTitle'),
                                  body: AppStrings.t(ref, 'checkInCompleteBody'),
                                ),
                                _HelpTip(
                                  icon: Icons.people_alt_outlined,
                                  title: AppStrings.t(ref, 'tabLiveQueue'),
                                  body: AppStrings.t(ref, 'liveQueueBody'),
                                ),
                                _HelpTip(
                                  icon: Icons.download_rounded,
                                  title: AppStrings.t(ref, 'exportingTitle'),
                                  body: AppStrings.t(ref, 'exportingBodyAppt'),
                                ),
                                _HelpTip(
                                  icon: Icons.cancel_outlined,
                                  title: AppStrings.t(ref, 'cancellingTitle'),
                                  body: AppStrings.t(ref, 'cancellingBodyAppt'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryMuted,
                                borderRadius: BorderRadius.circular(0),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.keyboard_rounded,
                                    size: 14,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      AppStrings.t(ref, 'tipPressEnterAppt'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(color: AppTheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          ),
                        ),
                      ),
                      crossFadeState: _helpExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 220),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1, color: AppTheme.border),
            if (state.isLoading)
              Expanded(child: QueueStateMessage.loading(AppStrings.t(ref, 'loadingAppointmentsEllipsis')))
            else if (state.error != null)
              Expanded(
                child: QueueStateMessage.error(
                  AppStrings.t(ref, 'unableToLoadAppointmentsTemplate').replaceFirst('{error}', '${state.error}'),
                  onRetry: _refreshAppointments,
                ),
              )
            else if (items.isEmpty)
              Expanded(
                child: QueueStateMessage.empty(
                  _appointmentSearchController.text.isNotEmpty ||
                          _appointmentStatusFilter != null
                      ? AppStrings.t(ref, 'noAppointmentsMatch')
                      : AppStrings.t(ref, 'noAppointmentsYet'),
                  hint: _appointmentSearchController.text.isNotEmpty ||
                          _appointmentStatusFilter != null
                      ? AppStrings.t(ref, 'statusFilterBody')
                      : (_canScheduleAppointments(authState.user)
                          ? AppStrings.t(ref, 'tapNewAppointmentHint')
                          : null),
                ),
              )
            else
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Scrollbar(
                      controller: _appointmentsScrollController,
                      child: SingleChildScrollView(
                        controller: _appointmentsScrollController,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: constraints.maxWidth),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: constraints.maxWidth,
                              child: _AppointmentsTable(
                                appointments: items,
                                queueByApptId: _queueEntriesByAppointmentId,
                                onView: _viewAppointmentDetails,
                                onCancel: _cancelAppointment,
                                onCheckIn: _showCheckInDialogForAppointment,
                                onComplete: _completeAppointment,
                                onEdit: (a) => _showEditAppointmentForm(a),
                                onQueueAction: (apptId, status) {
                                  final entry = _queueEntriesByAppointmentId[apptId];
                                  if (entry != null) {
                                    _updateQueueEntryStatus(entry.id, status);
                                  }
                                },
                                canEdit: _canEditAppointments(authState.user),
                      canCancel: _canCancelAppointments(authState.user),
                      canCheckIn: _canCheckInPatients(authState.user),
                      canComplete: _canCompleteAppointments(authState.user),
                      canUpdateStatus: _canUpdateQueueStatus(authState.user),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.t(ref, 'showingOfAppointmentsTemplate')
                            .replaceFirst('{shown}', '${items.length}')
                            .replaceFirst('{total}', '$total'),
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          onPressed:
                              _currentPage > 1 ? () => _goToPage(_currentPage - 1) : null,
                        ),
                        Text('$_currentPage / $totalPages',
                            style: Theme.of(context).textTheme.bodySmall),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios_rounded),
                          onPressed: _currentPage < totalPages
                              ? () => _goToPage(_currentPage + 1)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Queue panel UI ──────────────────────────────────────────────────────────

  Widget _buildQueuePanel(dynamic authState) {
    final api = ref.read(apiClientProvider);
    final queueState = ref.watch(queueProvider);
    final canUpdateQueueStatus = _canUpdateQueueStatus(authState.user);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'tabLiveQueue'), style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (_canCheckInPatients(authState.user))
                OutlinedButton.icon(
                  onPressed: _showWalkInCheckInDialog,
                  icon: const Icon(Icons.person_add_rounded, size: 15),
                  label: Text(AppStrings.t(ref, 'newCheckInTitle')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          QueueFilterSection(
            api: api,
            departmentId: _queueDepartmentId,
            departmentName: _queueDepartmentName,
            statusFilter: _queueStatusFilter,
            onDepartmentSelected: (dept) =>
                _selectQueueDepartment(dept?.id, dept?.name),
            onStatusChanged: _setQueueStatusFilter,
            onRefresh: _refreshQueue,
            isAutoRefreshing: _queueAutoRefreshTimer != null,
            secondsToNextRefresh: _secondsUntilNextQueueRefresh(),
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildQueueListArea(queueState, canUpdateQueueStatus)),
        ],
      ),
    );
  }

  Widget _buildQueueListArea(QueueState queueState, bool canUpdateQueueStatus) {
    final lang = ref.read(languageProvider);
    if (_queueDepartmentId == null) {
      return QueueStateMessage.prompt(
        AppStrings.t(ref, 'selectDeptToLoadQueue'),
      );
    }
    if (queueState.isLoading) {
      return QueueStateMessage.loading(AppStrings.t(ref, 'loadingQueueEllipsis'));
    }
    if (queueState.error != null) {
      return QueueStateMessage.error(queueState.error!, onRetry: _refreshQueue);
    }
    if (queueState.entries.isEmpty) {
      final isFiltered = _queueStatusFilter != null;
      return QueueStateMessage.empty(
        isFiltered
            ? AppStrings.t(ref, 'noPatientsWithStatusTemplate').replaceFirst('{status}', formatQueueStatus(_queueStatusFilter!, lang))
            : AppStrings.t(ref, 'noPatientsInDeptQueue'),
        hint: isFiltered
            ? AppStrings.t(ref, 'openStatusDropdownHint')
            : null,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (queueState.lastRefreshedAt != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.update, size: 14, color: AppTheme.inkMuted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AppStrings.t(ref, 'lastRefreshedTemplate').replaceFirst(
                        '{time}',
                        DateFormat('HH:mm:ss').format(queueState.lastRefreshedAt!.toLocal()),
                      ),
                      style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          const QueueEntryHeader(),
          Expanded(
            child: ListView.separated(
              itemCount: queueState.entries.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border),
              itemBuilder: (context, i) {
                final entry = queueState.entries[i];
                return QueueEntryRow(
                  entry: entry,
                  highlighted: _recentlyMovedQueueIds.contains(entry.id),
                  onStatusSelected: (status) => _updateQueueEntryStatus(entry.id, status),
                  canUpdateStatus: canUpdateQueueStatus,
                );
              },
            ),
          ),
          Container(
            color: AppTheme.canvas,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              AppStrings.t(ref, 'patientsInQueueTemplate').replaceFirst('{n}', '${queueState.entries.length}'),
              style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Appointment table with inline queue badge ──────────────────────────────

class _AppointmentsTable extends ConsumerWidget {
  final List<AppointmentModel> appointments;
  final Map<String, QueueEntry> queueByApptId;
  final ValueChanged<AppointmentModel> onView;
  final ValueChanged<AppointmentModel> onCancel;
  final ValueChanged<AppointmentModel> onCheckIn;
  final ValueChanged<AppointmentModel> onComplete;
  final ValueChanged<AppointmentModel>? onEdit;
  final void Function(String apptId, String status) onQueueAction;
  final bool canEdit;
  final bool canCancel;
  final bool canCheckIn;
  final bool canComplete;
  final bool canUpdateStatus;

  const _AppointmentsTable({
    required this.appointments,
    required this.queueByApptId,
    required this.onView,
    required this.onCancel,
    required this.onCheckIn,
    required this.onComplete,
    this.onEdit,
    required this.onQueueAction,
    this.canEdit = false,
    this.canCancel = true,
    this.canCheckIn = true,
    this.canComplete = false,
    this.canUpdateStatus = false,
  });

  static const _headerStyle =
      TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.ink);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Expanded(flex: 4, child: Text(AppStrings.t(ref, 'patientColumnHeader'), style: _headerStyle)),
              Expanded(flex: 3, child: Text(AppStrings.t(ref, 'clinicianHeader'), style: _headerStyle)),
              Expanded(flex: 2, child: Text(AppStrings.t(ref, 'statusLabel'), style: _headerStyle)),
              Expanded(flex: 3, child: Text(AppStrings.t(ref, 'tabLiveQueue'), style: _headerStyle)),
              Expanded(
                  flex: 4,
                  child: Text(AppStrings.t(ref, 'actionsHeader'), textAlign: TextAlign.right, style: _headerStyle)),
            ],
          ),
        ),
        ...appointments.map((a) => _buildRow(context, ref, a)),
      ],
    );
  }

  String _queueActionLabel(WidgetRef ref, String status) {
    switch (status) {
      case QueueStatus.called:
        return AppStrings.t(ref, 'callPatientTooltip');
      case QueueStatus.inConsultation:
        return AppStrings.t(ref, 'queueStatusInConsultation');
      case QueueStatus.completed:
        return AppStrings.t(ref, 'queueStatusCompleted');
      case QueueStatus.skipped:
        return AppStrings.t(ref, 'skipWord');
      case QueueStatus.fastTracked:
        return AppStrings.t(ref, 'fastTrackWord');
      default:
        return formatQueueStatus(status, ref.read(languageProvider));
    }
  }

  Widget _buildRow(BuildContext context, WidgetRef ref, AppointmentModel a) {
    final queueEntry = queueByApptId[a.appointmentId];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.patientName ?? a.patientId,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(a.hospitalNo ?? '—',
                    style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted)),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.clinicianName ?? '—', style: const TextStyle(fontSize: 13)),
                if (a.clinicName != null && a.clinicName!.isNotEmpty)
                  Text(a.clinicName!,
                      style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted)),
              ],
            ),
          ),
          Expanded(
              flex: 2,
              child: Text(a.statusDisplay(ref.read(languageProvider)), style: const TextStyle(fontSize: 13))),
          Expanded(
            flex: 3,
            child: queueEntry != null
                ? (QueueStatus.isTerminal(queueEntry.status) || !canUpdateStatus
                    ? QueueStatusBadge(
                        status: queueEntry.status,
                        prefixText: '#${queueEntry.queuePosition}')
                    : PopupMenuButton<String>(
                        tooltip: AppStrings.t(ref, 'queueActionsTooltip'),
                        onSelected: (s) => onQueueAction(queueEntry.id, s),
                        itemBuilder: (_) => [
                          for (final next
                              in QueueStatus.nextStatusesFor(queueEntry.status))
                            PopupMenuItem(
                              value: next,
                              child: Text(_queueActionLabel(ref, next)),
                            ),
                        ],
                        child: QueueStatusBadge(
                            status: queueEntry.status,
                            prefixText: '#${queueEntry.queuePosition}'),
                      ))
                : const SizedBox.shrink(),
          ),
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_red_eye_outlined, size: 17),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    onPressed: () => onView(a),
                  ),
                  if (canEdit)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      onPressed: onEdit == null ? null : () => onEdit!(a),
                    ),
                  if (a.isScheduled)
                    IconButton(
                      icon: const Icon(Icons.check_circle_outline, size: 17),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      tooltip: AppStrings.t(ref, 'checkInTooltip'),
                      onPressed: canCheckIn ? () => onCheckIn(a) : null,
                    ),
                  if (a.isCheckedIn)
                    IconButton(
                      icon: const Icon(Icons.done_all_outlined,
                          size: 17, color: AppTheme.success),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      tooltip: AppStrings.t(ref, 'completeTooltip'),
                      onPressed: canComplete ? () => onComplete(a) : null,
                    ),
                  if (!a.isCancelled)
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined, size: 17, color: AppTheme.error),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      tooltip: AppStrings.t(ref, 'cancelTooltip'),
                      onPressed: canCancel ? () => onCancel(a) : null,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Detail row helper ────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text('$label:',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.inkMuted)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.ink)),
          ),
        ],
      ),
    );
  }
}

// ── New appointment dialog ────────────────────────────────────────────────────

class _AppointmentFormDialog extends ConsumerStatefulWidget {
  const _AppointmentFormDialog({Key? key}) : super(key: key);

  @override
  ConsumerState<_AppointmentFormDialog> createState() => _AppointmentFormDialogState();
}

class _AppointmentFormDialogState extends ConsumerState<_AppointmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _reasonController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _appointmentType = 'consultation';
  bool _isSaving = false;

  String? _patientId;
  String? _clinicianId;
  String? _departmentId;

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final ok = await ref.read(appointmentProvider.notifier).bookAppointment(
          patientId: _patientId ?? '',
          clinicId: _departmentId,
          clinicianId: _clinicianId,
          appointmentDate: _dateController.text.trim(),
          appointmentTime:
              _selectedTime != null ? _formatTimeOfDay(_selectedTime!) : '09:00',
          reason: _reasonController.text.trim().isEmpty
              ? null
              : _reasonController.text.trim(),
          appointmentType: _appointmentType,
        );
    setState(() => _isSaving = false);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final message = ref.read(appointmentProvider).saveError;
      AppAlert.error(
        context,
        message?.isNotEmpty == true
            ? message!
            : AppStrings.t(ref, 'failedToBookRetry'),
        title: AppStrings.t(ref, 'bookingFailedTitle'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    final screenSize = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(ref, 'newAppointmentButton'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    SearchableSelectField<PatientLookup>(
                      label: AppStrings.t(ref, 'patientColumnHeader'),
                      hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                      prefixIcon: Icons.person_rounded,
                      isRequired: true,
                      fetchOptions: (q) => fetchPatients(api, q),
                      onSelected: (opt) => setState(() => _patientId = opt?.id),
                    ),
                    const SizedBox(height: 10),
                    SearchableSelectField<DepartmentLookup>(
                      label: AppStrings.t(ref, 'departmentLabel'),
                      hint: AppStrings.t(ref, 'searchDepartmentPlaceholder'),
                      prefixIcon: Icons.local_hospital_rounded,
                      isRequired: true,
                      fetchOptions: (q) => fetchDepartments(api, q),
                      onSelected: (opt) => setState(() => _departmentId = opt?.id),
                    ),
                    const SizedBox(height: 10),
                    SearchableSelectField<ClinicianLookup>(
                      label: AppStrings.t(ref, 'clinicianOptionalLabel'),
                      hint: AppStrings.t(ref, 'searchCliniciansHint'),
                      prefixIcon: Icons.medical_services_rounded,
                      fetchOptions: (q) => fetchClinicians(api, q),
                      onSelected: (opt) => setState(() => _clinicianId = opt?.id),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dateController,
                            readOnly: true,
                            decoration: InputDecoration(labelText: AppStrings.t(ref, 'dateHeader')),
                            onTap: _pickDate,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? AppStrings.t(ref, 'pleasePickDate')
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _timeController,
                            readOnly: true,
                            decoration: InputDecoration(labelText: AppStrings.t(ref, 'timeLabel')),
                            onTap: _pickTime,
                            validator: (_) =>
                                _selectedTime == null ? AppStrings.t(ref, 'pleasePickTime') : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _appointmentType,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'typeHeader')),
                      items: [
                        DropdownMenuItem(
                            value: 'consultation', child: Text(AppStrings.t(ref, 'typeConsultation'))),
                        DropdownMenuItem(value: 'follow_up', child: Text(AppStrings.t(ref, 'typeFollowUp'))),
                        DropdownMenuItem(value: 'procedure', child: Text(AppStrings.t(ref, 'typeProcedure'))),
                        DropdownMenuItem(value: 'emergency', child: Text(AppStrings.t(ref, 'typeEmergency'))),
                      ],
                      onChanged: (v) =>
                          setState(() => _appointmentType = v ?? 'consultation'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _reasonController,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'reasonOptionalLabel')),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(AppStrings.t(ref, 'cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(AppStrings.t(ref, 'saveWord')),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

// ── Edit appointment dialog ───────────────────────────────────────────────────

class _AppointmentEditDialog extends ConsumerStatefulWidget {
  final AppointmentModel appointment;
  const _AppointmentEditDialog({Key? key, required this.appointment}) : super(key: key);

  @override
  ConsumerState<_AppointmentEditDialog> createState() => _AppointmentEditDialogState();
}

class _AppointmentEditDialogState extends ConsumerState<_AppointmentEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _reasonController;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  String? _clinicianId;
  String? _clinicianName;
  String? _departmentId;
  String? _departmentName;

  @override
  void initState() {
    super.initState();
    final appt = widget.appointment;
    _dateController =
        TextEditingController(text: DateFormat('yyyy-MM-dd').format(appt.appointmentDate));
    _timeController = TextEditingController(text: appt.appointmentTime);
    _reasonController = TextEditingController(text: appt.reason ?? '');
    _selectedTime = _parseTimeOfDay(appt.appointmentTime);
    _clinicianId = appt.clinicianId;
    _clinicianName = appt.clinicianName;
    _departmentId = appt.clinicId;
    _departmentName = appt.clinicName;
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate:
          widget.appointment.appointmentDate.isAfter(today) ? widget.appointment.appointmentDate : today,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  TimeOfDay? _parseTimeOfDay(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final ok = await ref.read(appointmentProvider.notifier).updateAppointment(
          widget.appointment.appointmentId,
          appointmentDate: _dateController.text.trim(),
          appointmentTime: _selectedTime != null
              ? _formatTimeOfDay(_selectedTime!)
              : _timeController.text.trim(),
          reason:
              _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
          clinicianId: _clinicianId,
          clinicId: _departmentId,
        );
    setState(() => _isSaving = false);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final message = ref.read(appointmentProvider).saveError;
      AppAlert.error(
        context,
        message?.isNotEmpty == true
            ? message!
            : AppStrings.t(ref, 'failedToUpdateRetry'),
        title: AppStrings.t(ref, 'updateFailedTitle'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    final screenSize = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(ref, 'editAppointmentTitle'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    SearchableSelectField<DepartmentLookup>(
                      label: AppStrings.t(ref, 'departmentLabel'),
                      hint: AppStrings.t(ref, 'searchDepartmentPlaceholder'),
                      prefixIcon: Icons.local_hospital_rounded,
                      initialId: _departmentId,
                      initialLabel: _departmentName,
                      fetchOptions: (q) => fetchDepartments(api, q),
                      onSelected: (opt) => setState(() {
                        _departmentId = opt?.id;
                        _departmentName = opt?.label;
                      }),
                    ),
                    const SizedBox(height: 10),
                    SearchableSelectField<ClinicianLookup>(
                      label: AppStrings.t(ref, 'clinicianOptionalLabel'),
                      hint: AppStrings.t(ref, 'searchCliniciansHint'),
                      prefixIcon: Icons.medical_services_rounded,
                      initialId: _clinicianId,
                      initialLabel: _clinicianName,
                      fetchOptions: (q) => fetchClinicians(api, q),
                      onSelected: (opt) => setState(() {
                        _clinicianId = opt?.id;
                        _clinicianName = opt?.label;
                      }),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dateController,
                            readOnly: true,
                            decoration: InputDecoration(labelText: AppStrings.t(ref, 'dateHeader')),
                            onTap: _pickDate,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? AppStrings.t(ref, 'pleasePickDate')
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _timeController,
                            readOnly: true,
                            decoration: InputDecoration(labelText: AppStrings.t(ref, 'timeLabel')),
                            onTap: _pickTime,
                            validator: (_) =>
                                _selectedTime == null ? AppStrings.t(ref, 'pleasePickTime') : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _reasonController,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'reasonOptionalLabel')),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(AppStrings.t(ref, 'cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(AppStrings.t(ref, 'saveWord')),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}





/// Small help-tip card used inside the collapsible "Help & quick reference"
/// panel — identical pattern to PatientsScreen's _HelpTip.
class _HelpTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _HelpTip({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 180),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              borderRadius: BorderRadius.circular(0),
            ),
            child: Icon(icon, size: 14, color: AppTheme.primary),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.inkMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}