import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/department_picker_field.dart';
import 'package:mustteach_emr/presentation/widgets/appointment_picker_field.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

String formatQueueStatus(String status, AppLanguage language) {
  switch (status.toLowerCase()) {
    case 'waiting':
      return AppStrings.of(language, 'queueStatusWaiting');
    case 'called':
      return AppStrings.of(language, 'queueStatusCalled');
    case 'in_consultation':
    case 'in_progress':
      return AppStrings.of(language, 'queueStatusInProgress');
    case 'completed':
      return AppStrings.of(language, 'queueStatusCompleted');
    case 'skipped':
      return AppStrings.of(language, 'queueStatusSkipped');
    case 'fast_tracked':
      return AppStrings.of(language, 'queueStatusFastTracked');
    default:
      return status
          .split('_')
          .map((word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}')
          .join(' ');
  }
}

/// Queue entry as returned by GET /api/queue
class QueueEntry {
  final String id; // queue_entry id — use this for status updates
  final String? appointmentId;
  final String? patientId;
  final String status;
  final String? checkInTime;
  final String? calledAt;
  final String? consultationStart;
  final int queuePosition;
  final int? waitTimeMinutes;
  final Map<String, dynamic>? patient;
  final Map<String, dynamic>? appointment;

  QueueEntry({
    required this.id,
    this.appointmentId,
    this.patientId,
    required this.status,
    this.checkInTime,
    this.calledAt,
    this.consultationStart,
    required this.queuePosition,
    this.waitTimeMinutes,
    this.patient,
    this.appointment,
  });

  factory QueueEntry.fromJson(Map<String, dynamic> json, {int position = 0}) {
    return QueueEntry(
      id: (json['id'] ?? '').toString(),
      appointmentId: json['appointment_id']?.toString(),
      patientId: json['patient_id']?.toString(),
      status: (json['status'] ?? 'waiting').toString(),
      checkInTime: json['check_in_time']?.toString(),
      calledAt: json['called_at']?.toString(),
      consultationStart: json['consultation_start']?.toString(),
      queuePosition: json['queue_position'] as int? ?? position,
      waitTimeMinutes: json['wait_time_minutes'] as int?,
      patient: json['patients'] as Map<String, dynamic>?,
      appointment: json['appointments'] as Map<String, dynamic>?,
    );
  }

  String get patientName {
    if (patient != null) {
      final first = patient!['first_name']?.toString() ?? '';
      final last = patient!['last_name']?.toString() ?? '';
      return '$first $last'.trim();
    }
    return patientId ?? '—';
  }

  String get hospitalNo => patient?['hospital_no']?.toString() ?? '—';

  String statusDisplay(AppLanguage language) {
    return formatQueueStatus(status, language);
  }

  String get checkInTimeDisplay {
    if (checkInTime == null) return '—';
    try {
      return DateFormat('HH:mm').format(DateTime.parse(checkInTime!).toLocal());
    } catch (_) {
      return checkInTime!;
    }
  }
}

/// Queue screen — pulls from /api/queue (queue_entries table) so status
/// updates use the correct queue entry UUID, not the appointment UUID.
///
/// FIX: Previous version used item.appointmentId as the queue entry ID which
/// caused all status updates to silently fail (wrong ID type / wrong table).
class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Queue list tab ---
  String? _filterDeptId;
  String? _filterDeptName;
  String? _statusFilter; // null = all active
  List<QueueEntry> _entries = [];
  bool _loading = false;
  String? _error;

  // --- Check-in tab ---
  final _checkInFormKey = GlobalKey<FormState>();
  String? _checkInAppointmentId;
  String? _checkInAppointmentLabel;
  String? _checkInDeptId;
  String? _checkInDeptName;
  bool _checkInSaving = false;

  // --- Manual update tab ---
  final _updateFormKey = GlobalKey<FormState>();
  String? _selectedQueueEntryId;
  final TextEditingController _notesController = TextEditingController();
  String _updateStatus = 'called';
  bool _updateSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── Load queue from /api/queue?dept=<id>&status=... ────────────────────────

  Future<void> _loadQueue() async {
    final deptId = _filterDeptId;
    if (deptId == null || deptId.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final params = <String, dynamic>{'dept': deptId};
      // Default to active statuses only
      params['status'] = _statusFilter ??
          'waiting,called,in_consultation,in_progress';

      final resp = await api.get(
        Endpoints.queue,
        queryParameters: params,
      );

      final raw = resp.data;
      final list = (raw is Map ? raw['data'] : null) as List<dynamic>? ?? [];
      setState(() {
        _entries = list
            .asMap()
            .entries
            .map((e) => QueueEntry.fromJson(
                  e.value as Map<String, dynamic>,
                  position: e.key + 1,
                ))
            .toList();
        _loading = false;
        // Manual update tab's queue-entry dropdown can only offer entries
        // that are actually loaded — drop any stale selection.
        if (_selectedQueueEntryId != null &&
            !_entries.any((e) => e.id == _selectedQueueEntryId)) {
          _selectedQueueEntryId = null;
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // ── Check in patient → POST /api/queue/checkin ─────────────────────────────

  Future<void> _submitCheckIn() async {
    if (!(_checkInFormKey.currentState?.validate() ?? false)) return;
    setState(() => _checkInSaving = true);
    try {
      final api = ref.read(apiClientProvider);
      final body = <String, dynamic>{
        'appointmentId': _checkInAppointmentId,
      };
      if (_checkInDeptId != null && _checkInDeptId!.isNotEmpty) {
        body['departmentId'] = _checkInDeptId;
      }

      await api.post(Endpoints.queueCheckin, data: body);

      if (!mounted) return;
      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'patientCheckedInSuccess'));
      setState(() {
        _checkInAppointmentId = null;
        _checkInAppointmentLabel = null;
        _checkInDeptId = null;
        _checkInDeptName = null;
      });
      // Reload queue if a department filter is active
      if (_filterDeptId != null && _filterDeptId!.isNotEmpty) _loadQueue();
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'checkInFailedPrefix')}: $e',
        title: AppStrings.of(ref.read(languageProvider), 'checkInFailedPrefix'),
      );
    } finally {
      if (mounted) setState(() => _checkInSaving = false);
    }
  }

  // ── Update queue entry status → PUT /api/queue/:id/status ──────────────────
  // FIX: use queue entry's own 'id', NOT appointmentId

  Future<void> _updateEntryStatus(String queueEntryId, String status,
      {String? notes}) async {
    try {
      final api = ref.read(apiClientProvider);
      await api.put(
        '${Endpoints.queue}/$queueEntryId/status',
        data: {
          'status': status,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      if (!mounted) return;
      final lang = ref.read(languageProvider);
      AppAlert.success(context, '${AppStrings.of(lang, 'statusUpdatedToPrefix')} ${formatQueueStatus(status, lang)}');
      _loadQueue();
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'failedToUpdateStatusPrefix')}: $e',
        title: AppStrings.of(ref.read(languageProvider), 'updateFailedTitle'),
      );
    }
  }

  Future<void> _submitManualUpdate() async {
    if (!(_updateFormKey.currentState?.validate() ?? false)) return;
    if (_selectedQueueEntryId == null || _selectedQueueEntryId!.isEmpty) return;
    setState(() => _updateSaving = true);
    await _updateEntryStatus(
      _selectedQueueEntryId!,
      _updateStatus,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
    setState(() => _updateSaving = false);
    if (mounted) {
      _notesController.clear();
      setState(() {
        _updateStatus = 'called';
        _selectedQueueEntryId = null;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'waiting':
        return AppTheme.warning;
      case 'called':
        return AppTheme.primary;
      case 'in_consultation':
      case 'in_progress':
        return AppTheme.accent;
      case 'completed':
        return AppTheme.success;
      case 'skipped':
      case 'fast_tracked':
        return AppTheme.inkMuted;
      default:
        return AppTheme.inkFaint;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'waiting':
        return AppStrings.t(ref, 'queueStatusWaiting');
      case 'called':
        return AppStrings.t(ref, 'queueStatusCalled');
      case 'in_consultation':
      case 'in_progress':
        return AppStrings.t(ref, 'queueStatusInProgress');
      case 'completed':
        return AppStrings.t(ref, 'queueStatusCompleted');
      case 'skipped':
        return AppStrings.t(ref, 'queueStatusSkipped');
      case 'fast_tracked':
        return AppStrings.t(ref, 'queueStatusFastTracked');
      default:
        return status
            .split('_')
            .map((word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: AppBar(
        title: Text(AppStrings.t(ref, 'queueManagementTitle')),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.ink,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.inkMuted,
          indicatorColor: AppTheme.primary,
          tabs: [
            Tab(icon: const Icon(Icons.list_alt_rounded), text: AppStrings.t(ref, 'tabQueue')),
            Tab(icon: const Icon(Icons.login_rounded), text: AppStrings.t(ref, 'tabCheckIn')),
            Tab(icon: const Icon(Icons.edit_rounded), text: AppStrings.t(ref, 'tabUpdate')),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildQueueTab(),
                  _buildCheckInTab(),
                  _buildManualUpdateTab(),
                ],
              ),
            ),
            // ADDED (system-wide footer attribution): this screen has its
            // own AppBar/Scaffold rather than going through
            // AuthenticatedShell, so it needs the footer added directly.
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Text(
                  'Developed by CyberNexus Team',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppTheme.inkFaint),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Queue list tab ──────────────────────────────────────────────────────────

  Widget _buildQueueTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DepartmentPickerField(
            label: AppStrings.t(ref, 'departmentLabelShort'),
            hint: AppStrings.t(ref, 'tapToSearchDepartments'),
            initialDepartmentId: _filterDeptId,
            initialDepartmentName: _filterDeptName,
            onSelected: (dept) {
              setState(() {
                _filterDeptId = dept?.id;
                _filterDeptName = dept?.name;
              });
              if (dept != null) _loadQueue();
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'statusLabel'),
                    isDense: true,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _statusFilter,
                      isExpanded: true,
                      isDense: true,
                      hint: Text(AppStrings.t(ref, 'activeLabel')),
                      items: [
                        DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'activeLabel'))),
                        DropdownMenuItem(value: 'waiting', child: Text(AppStrings.t(ref, 'queueStatusWaiting'))),
                        DropdownMenuItem(value: 'called', child: Text(AppStrings.t(ref, 'queueStatusCalled'))),
                        DropdownMenuItem(
                            value: 'in_consultation',
                            child: Text(AppStrings.t(ref, 'inProgressLabel'))),
                        DropdownMenuItem(
                            value: 'completed', child: Text(AppStrings.t(ref, 'queueStatusCompleted'))),
                      ],
                      onChanged: (v) {
                        setState(() => _statusFilter = v);
                        if (_filterDeptId != null && _filterDeptId!.isNotEmpty) {
                          _loadQueue();
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: (_filterDeptId != null && _filterDeptId!.isNotEmpty)
                    ? _loadQueue
                    : null,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'refresh')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.white,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(AppStrings.t(ref, 'loadingQueue')),
                    ],
                  ),
                ))
          else if (_error != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: AppTheme.error, size: 40),
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: const TextStyle(color: AppTheme.error)),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _loadQueue,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(AppStrings.t(ref, 'retry')),
                    ),
                  ],
                ),
              ),
            )
          else if (_filterDeptId == null || _filterDeptId!.isEmpty)
            Expanded(
              child: Center(
                child: Text(AppStrings.t(ref, 'selectDepartmentToViewQueue')),
              ),
            )
          else if (_entries.isEmpty)
            Expanded(
              child: Center(
                child: Text(AppStrings.t(ref, 'noPatientsInQueueForDept')),
              ),
            )
          else
            Expanded(
              child: Card(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  itemCount: _entries.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: AppTheme.border),
                  itemBuilder: (context, i) {
                    final entry = _entries[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.accentMuted,
                        child: Text(
                          '${entry.queuePosition}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        entry.patientName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${entry.hospitalNo} · ${AppStrings.t(ref, 'checkInShortLabel')}: ${entry.checkInTimeDisplay}'
                        '${entry.waitTimeMinutes != null ? ' · ${AppStrings.t(ref, 'waitShortLabel')}: ${entry.waitTimeMinutes}m' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(entry.status)
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              entry.statusDisplay(ref.read(languageProvider)),
                              style: TextStyle(
                                color: _statusColor(entry.status),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          // FIX: use entry.id (queue_entry UUID), not entry.appointmentId
                          PopupMenuButton<String>(
                            onSelected: (s) =>
                                _updateEntryStatus(entry.id, s),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                  value: 'called',
                                  child: Text(AppStrings.t(ref, 'callPatient'))),
                              PopupMenuItem(
                                  value: 'in_consultation',
                                  child: Text(AppStrings.t(ref, 'inProgressLabel'))),
                              PopupMenuItem(
                                  value: 'completed',
                                  child: Text(AppStrings.t(ref, 'queueStatusCompleted'))),
                              PopupMenuItem(
                                  value: 'skipped', child: Text(AppStrings.t(ref, 'skip'))),
                              PopupMenuItem(
                                  value: 'fast_tracked',
                                  child: Text(AppStrings.t(ref, 'fastTrack'))),
                            ],
                            icon: const Icon(Icons.more_vert_rounded),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Check-in tab ────────────────────────────────────────────────────────────

  Widget _buildCheckInTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _checkInFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.t(ref, 'checkInPatientHint'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            AppointmentPickerField(
              label: AppStrings.t(ref, 'patientAppointmentLabel'),
              hint: AppStrings.t(ref, 'tapToSearchByNameOrHospitalNo'),
              isRequired: true,
              initialAppointmentId: _checkInAppointmentId,
              initialDisplayText: _checkInAppointmentLabel,
              onSelected: (appt) {
                setState(() {
                  _checkInAppointmentId = appt?.id;
                  _checkInAppointmentLabel = appt == null
                      ? null
                      : [appt.patientName, appt.hospitalNo]
                          .where((s) => s != null && s.isNotEmpty)
                          .join(' · ');
                  // Pre-fill the department override from the appointment's
                  // own department, if it has one — still editable below.
                  if (appt?.departmentId != null && _checkInDeptId == null) {
                    _checkInDeptId = appt!.departmentId;
                  }
                });
              },
            ),
            const SizedBox(height: 12),
            DepartmentPickerField(
              label: AppStrings.t(ref, 'departmentOptionalOverride'),
              hint: AppStrings.t(ref, 'defaultsToAppointmentDept'),
              initialDepartmentId: _checkInDeptId,
              initialDepartmentName: _checkInDeptName,
              onSelected: (dept) {
                setState(() {
                  _checkInDeptId = dept?.id;
                  _checkInDeptName = dept?.name;
                });
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _checkInSaving ? null : _submitCheckIn,
              icon: _checkInSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: AppTheme.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.login_rounded),
              label: Text(AppStrings.t(ref, 'checkInPatientAction')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Manual update tab ───────────────────────────────────────────────────────

  Widget _buildManualUpdateTab() {
    final hasEntries = _entries.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _updateFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              hasEntries
                  ? AppStrings.t(ref, 'pickPatientChooseNewStatus')
                  : AppStrings.t(ref, 'loadDeptQueueFirstHint'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: hasEntries ? _selectedQueueEntryId : null,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'patientInQueue'),
                prefixIcon: const Icon(Icons.people_alt_rounded),
              ),
              isExpanded: true,
              items: _entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.id,
                      child: Text(
                        '${e.queuePosition}. ${e.patientName} — ${e.statusDisplay(ref.read(languageProvider))}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: hasEntries
                  ? (v) => setState(() => _selectedQueueEntryId = v)
                  : null,
              validator: (v) => (v == null || v.isEmpty)
                  ? AppStrings.t(ref, 'pleaseSelectPatientFromQueue')
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _updateStatus,
              decoration: InputDecoration(labelText: AppStrings.t(ref, 'newStatusLabel')),
              items: [
                DropdownMenuItem(value: 'waiting', child: Text(AppStrings.t(ref, 'queueStatusWaiting'))),
                DropdownMenuItem(value: 'called', child: Text(AppStrings.t(ref, 'queueStatusCalled'))),
                DropdownMenuItem(
                    value: 'in_consultation',
                    child: Text(AppStrings.t(ref, 'queueStatusInConsultation'))),
                DropdownMenuItem(
                    value: 'completed', child: Text(AppStrings.t(ref, 'queueStatusCompleted'))),
                DropdownMenuItem(value: 'skipped', child: Text(AppStrings.t(ref, 'queueStatusSkipped'))),
                DropdownMenuItem(
                    value: 'fast_tracked', child: Text(AppStrings.t(ref, 'queueStatusFastTracked'))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _updateStatus = v);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration:
                  InputDecoration(labelText: AppStrings.t(ref, 'notesOptionalLabel')),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_updateSaving || !hasEntries) ? null : _submitManualUpdate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
              child: _updateSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: AppTheme.white, strokeWidth: 2),
                    )
                  : Text(AppStrings.t(ref, 'updateQueueStatusAction')),
            ),
          ],
        ),
      ),
    );
  }
}
