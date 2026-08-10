import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/theatre_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/theatre_provider.dart';
import 'package:mustteach_emr/presentation/widgets/allergy_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/theatre_action_dialogs.dart';

/// Full-screen theatre booking view. Mirrors [AdmissionDetailScreen]:
/// pushed via Navigator.push, wrapped in [AuthenticatedShell] so the
/// sidebar/header stay visible, and pops `true` if anything changed so
/// the list screen knows to refresh its rows. Kept to a single page
/// rather than AdmissionDetailScreen's 4-tab layout — a theatre booking
/// has one flat set of fields (no ward/clinical/discharge sub-histories),
/// so tabs would be empty scaffolding rather than real content.
class TheatreDetailScreen extends ConsumerStatefulWidget {
  final TheatreBookingModel booking;
  const TheatreDetailScreen({super.key, required this.booking});

  @override
  ConsumerState<TheatreDetailScreen> createState() => _TheatreDetailScreenState();
}

class _TheatreDetailScreenState extends ConsumerState<TheatreDetailScreen> {
  late TheatreBookingModel _booking;
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  bool get _isActive => _booking.status.toLowerCase() == 'booked' || _booking.status.toLowerCase() == 'in_progress';

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(theatreProvider.notifier).getBookingById(_booking.bookingId);
      if (mounted) setState(() => _booking = fresh);
    } catch (_) {
      // Keep showing the last-known copy if a refresh fails.
    }
  }

  Future<void> _handleCancel() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => TheatreCancelDialog(booking: _booking),
    );
    if (reason == null || _isBusy) return;

    setState(() => _isBusy = true);
    final success = await ref.read(theatreProvider.notifier).cancelBooking(_booking.bookingId, reason: reason);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'bookingCancelledSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(theatreProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _toggleChecklistItem(String field, bool value) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final success = await ref.read(theatreProvider.notifier).updateBooking(
          _booking.bookingId,
          preOpChecklistDone: field == 'preOpChecklistDone' ? value : null,
          consentObtained: field == 'consentObtained' ? value : null,
          fastingConfirmed: field == 'fastingConfirmed' ? value : null,
          allergyChecked: field == 'allergyChecked' ? value : null,
          siteMarked: field == 'siteMarked' ? value : null,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
    } else {
      AppAlert.error(
        context,
        ref.read(theatreProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13.5, color: AppTheme.ink))),
        ],
      ),
    );
  }

  Widget _checklistRow(String label, bool value, String field, bool canEdit) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(label, style: const TextStyle(fontSize: 13.5)),
      value: value,
      onChanged: (canEdit && _isActive && !_isBusy) ? (v) => _toggleChecklistItem(field, v ?? false) : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final user = ref.read(authProvider).user;
    final canUpdate = RolePermissions.canUpdateTheatreBooking(user?.role);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToTheatre'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.primaryMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.local_hospital_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'theatreBreadcrumb')} / ${_booking.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted, letterSpacing: 0.2),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _booking.procedureName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TheatreStatusBadge(status: _booking.status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (canUpdate && _isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleCancel,
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'cancelBookingAction')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.read(authProvider).user;
    final canUpdate = RolePermissions.canUpdateTheatreBooking(user?.role);

    return AuthenticatedShell(
      activeNav: 'theatre',
      child: Column(
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AllergyBanner(patientId: _booking.patientId),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.white, border: Border.all(color: AppTheme.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.t(ref, 'procedureDetailsTitle'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const Divider(height: 20),
                        _infoRow(AppStrings.t(ref, 'patientLabel'), _booking.patientName ?? AppStrings.t(ref, 'unknown')),
                        _infoRow(AppStrings.t(ref, 'hospitalNoLabel'), _booking.hospitalNo ?? '—'),
                        _infoRow(AppStrings.t(ref, 'procedureNameLabel'), _booking.procedureName),
                        if (_booking.icdProcedureCode != null && _booking.icdProcedureCode!.isNotEmpty)
                          _infoRow(AppStrings.t(ref, 'icdProcedureCodeOptional'), _booking.icdProcedureCode!),
                        _infoRow(AppStrings.t(ref, 'theatreNoLabel'), _booking.theatreNo),
                        _infoRow(
                          AppStrings.t(ref, 'scheduledDateLabel'),
                          '${_booking.scheduledDate.toLocal().toString().split(' ').first} ${_booking.scheduledTime ?? ''}',
                        ),
                        if (_booking.durationMinutes != null)
                          _infoRow(AppStrings.t(ref, 'durationMinutesOptional'), '${_booking.durationMinutes} min'),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 150,
                                child: Text(AppStrings.t(ref, 'urgencyLabel'),
                                    style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
                              ),
                              TheatreUrgencyBadge(urgency: _booking.urgency),
                            ],
                          ),
                        ),
                        _infoRow(AppStrings.t(ref, 'surgeonOptionalLabel'), _booking.surgeonName ?? '—'),
                        _infoRow(AppStrings.t(ref, 'anaesthetistOptionalLabel'), _booking.anaesthetistName ?? '—'),
                        if (_booking.status.toLowerCase() == 'cancelled' && (_booking.cancellationReason ?? '').isNotEmpty)
                          _infoRow(AppStrings.t(ref, 'cancellationReasonLabel'), _booking.cancellationReason!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.white, border: Border.all(color: AppTheme.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.t(ref, 'preOpChecklistTitle'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const Divider(height: 20),
                        _checklistRow(AppStrings.t(ref, 'checklistPreOpDone'), _booking.preOpChecklistDone, 'preOpChecklistDone', canUpdate),
                        _checklistRow(AppStrings.t(ref, 'checklistConsentObtained'), _booking.consentObtained, 'consentObtained', canUpdate),
                        _checklistRow(AppStrings.t(ref, 'checklistFastingConfirmed'), _booking.fastingConfirmed, 'fastingConfirmed', canUpdate),
                        _checklistRow(AppStrings.t(ref, 'checklistAllergyChecked'), _booking.allergyChecked, 'allergyChecked', canUpdate),
                        _checklistRow(AppStrings.t(ref, 'checklistSiteMarked'), _booking.siteMarked, 'siteMarked', canUpdate),
                      ],
                    ),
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
