import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/pdf/patient_pdf_generator.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/patient_option_labels.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/data/models/allergy_model.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/data/models/vitals_model.dart';
import 'package:mustteach_emr/presentation/providers/admission_provider.dart';
import 'package:mustteach_emr/presentation/providers/allergy_provider.dart';
import 'package:mustteach_emr/presentation/providers/appointment_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/clinical_note_provider.dart';
import 'package:mustteach_emr/presentation/providers/encounter_provider.dart';
import 'package:mustteach_emr/presentation/providers/lab_order_provider.dart';
import 'package:mustteach_emr/presentation/providers/prescription_provider.dart';
import 'package:mustteach_emr/presentation/providers/vitals_provider.dart';
import 'package:mustteach_emr/presentation/screens/patient_form_screen.dart';
import 'package:mustteach_emr/presentation/widgets/allergy_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/clinical_notes_panel.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/vitals_form.dart';

/// Full-screen patient view. Replaces the previous `_showPatientDetails`
/// modal — pushed via `Navigator.push` and wrapped in [AuthenticatedShell] so
/// it matches the rest of the app (sidebar + header stay visible).
///
/// If the patient is edited from here, the screen simply refreshes itself
/// in place with the newly saved data — it no longer pops back to the list
/// on save, since the edit form now returns straight to this detail screen.
/// NOTE ON LOCALIZATION: user-facing strings here should go through
/// `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart) for
/// English/Chichewa support — please migrate any hardcoded string you touch
/// rather than adding a new one.
class PatientDetailScreen extends ConsumerStatefulWidget {
  final PatientModel patient;
  const PatientDetailScreen({super.key, required this.patient});

  @override
  ConsumerState<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends ConsumerState<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PatientModel _patient;
  // Tracks whether the patient was edited during this visit, so that if the
  // user backs out to the list afterwards, the list knows to refresh itself.
  bool _wasEdited = false;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
    _tabController = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _canEdit(dynamic user) => RolePermissions.canEditPatient(user?.role);

  Future<void> _goToEdit() async {
    final updated = await Navigator.of(context).push<PatientModel>(
      MaterialPageRoute(
        builder: (_) => PatientFormScreen(patient: _patient),
      ),
    );
    if (updated != null && mounted) {
      // Stay right here on the detail screen and just refresh it in place
      // with the freshly saved data, instead of bouncing back to the list.
      setState(() {
        _patient = updated;
        _wasEdited = true;
      });
      AppAlert.success(context, AppStrings.t(ref, 'patientUpdated'));
    }
  }

  /// Fetches a single clinical module for the PDF export and swallows any
  /// failure — one module timing out (e.g. lab orders) should never block
  /// the rest of the export, it should just show up as an empty section.
  Future<List<T>> _fetchForExport<T>(Future<List<T>> Function() call) async {
    try {
      return await call();
    } catch (_) {
      return const [];
    }
  }

  /// Builds a professional, letterhead-style PDF of this patient's
  /// *complete* record: identity, contact, next of kin, background,
  /// status & registration, plus every clinical module on file
  /// (allergies, vitals, encounters, admissions, appointments,
  /// prescriptions, lab orders, clinical notes) — and hands it straight
  /// to the OS's save/share flow via `Printing.sharePdf`, which
  /// downloads/saves the file directly instead of opening a print preview.
  Future<void> _handleDownloadPdf() async {
    if (_isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    try {
      final language = ref.read(languageProvider);
      final patientId = _patient.patientId;

      final results = await Future.wait([
        _fetchForExport<AllergyModel>(
          () => ref.read(allergyRepositoryProvider).getAllergies(patientId),
        ),
        _fetchForExport<VitalsModel>(
          () async => (await ref.read(vitalsRepositoryProvider).getPatientVitals(patientId, page: 1, limit: 200)).vitals,
        ),
        _fetchForExport<EncounterModel>(
          () async => (await ref.read(encounterRepositoryProvider).getPatientEncounters(patientId, page: 1, limit: 200)).encounters,
        ),
        _fetchForExport<AdmissionModel>(
          () async => (await ref.read(admissionRepositoryProvider).getPatientAdmissions(patientId, page: 1, limit: 200)).admissions,
        ),
        _fetchForExport<AppointmentModel>(
          () async => (await ref.read(appointmentRepositoryProvider).getPatientAppointments(patientId, page: 1, limit: 200)).appointments,
        ),
        _fetchForExport<PrescriptionModel>(
          () async => (await ref.read(prescriptionRepositoryProvider).getPatientPrescriptions(patientId, page: 1, limit: 200)).prescriptions,
        ),
        _fetchForExport<LabOrderModel>(
          () async =>
              (await ref.read(labOrderRepositoryProvider).searchLabOrders(patientId: patientId, page: 1, limit: 200)).orders,
        ),
        _fetchForExport<ClinicalNoteModel>(
          () => ref.read(clinicalNoteRepositoryProvider).getPatientNotes(patientId, page: 1, limit: 200),
        ),
      ]);

      final bytes = await PatientPdfGenerator.build(
        _patient,
        language,
        allergies: results[0] as List<AllergyModel>,
        vitals: results[1] as List<VitalsModel>,
        encounters: results[2] as List<EncounterModel>,
        admissions: results[3] as List<AdmissionModel>,
        appointments: results[4] as List<AppointmentModel>,
        prescriptions: results[5] as List<PrescriptionModel>,
        labOrders: results[6] as List<LabOrderModel>,
        clinicalNotes: results[7] as List<ClinicalNoteModel>,
      );
      if (!mounted) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'patient_${_patient.hospitalNo.isNotEmpty ? _patient.hospitalNo : _patient.patientId}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString(), title: AppStrings.t(ref, 'pdfGenerationFailed'));
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _handleRecordVitals() async {
    await showDialog<bool>(
      context: context,
      builder: (_) => VitalsForm(
        initialPatientId: _patient.patientId,
        initialPatientLabel: _patient.fullName,
        initialPatientHospitalNo: _patient.hospitalNo,
      ),
    );
    // Vitals live on their own screen, not a tab here, so there's nothing
    // on this page to refresh — unlike _goToEdit, no _wasEdited flag needed.
  }

  Widget _detailSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.inkFaint,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  /// A single read-only "field" — label on top, value underneath — sized to
  /// sit inside [_grid]. This is what replaced the old full-width
  /// label-left/value-right rows: those forced everything into one long,
  /// dense list even on wide screens, which is what made the tabs feel
  /// cramped. Tiles laid out two-per-row (via [_grid]) breathe a lot more
  /// and mirror the look of the read/write fields on the add/edit form.
  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.inkMuted,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.trim().isNotEmpty ? value : AppStrings.t(ref, 'unknown'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
        ),
      ],
    );
  }

  /// Lays [children] out two-per-row on comfortably wide screens, and
  /// stacks them single-file on narrow ones — the same responsive pattern
  /// `PatientFormScreen` uses for its editable fields, kept consistent here
  /// for the read-only view.
  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children) ...[
                child,
                const SizedBox(height: 16),
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: 24),
                Expanded(
                  child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          rows.add(const SizedBox(height: 16));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        );
      },
    );
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: child,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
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
            tooltip: AppStrings.t(ref, 'backToPatients'),
            onPressed: () => Navigator.of(context).pop(_wasEdited),
          ),
          const SizedBox(width: 4),
          if (_patient.imageUrl != null && _patient.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                _patient.imageUrl!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 44,
                  height: 44,
                  color: AppTheme.accentMuted,
                  child: const Icon(
                    Icons.person_rounded,
                    size: 22,
                    color: AppTheme.inkMuted,
                  ),
                ),
              ),
            )
          else
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: AppTheme.primary,
                size: 22,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'patientsBreadcrumb')} / ${_patient.fullName}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkMuted,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _patient.fullName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Tooltip(
            message: AppStrings.t(ref, 'downloadPdf'),
            child: OutlinedButton.icon(
              onPressed: _isGeneratingPdf ? null : _handleDownloadPdf,
              icon: _isGeneratingPdf
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined, size: 16),
              label: Text(_isGeneratingPdf
                  ? AppStrings.t(ref, 'generatingPdf')
                  : (isMobile ? '' : AppStrings.t(ref, 'downloadPdf'))),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accent,
                side: const BorderSide(color: AppTheme.accent),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _handleRecordVitals,
            icon: const Icon(Icons.monitor_heart_rounded, size: 16),
            label: Text(isMobile ? '' : AppStrings.t(ref, 'recordVitalsAction')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasEdited),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToPatients')),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
            ),
          ),
          if (_canEdit(ref.read(authProvider).user)) ...[
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _goToEdit,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: Text(AppStrings.t(ref, 'editPatient')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIdentificationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'sectionIdentity')),
                const SizedBox(height: 4),
                _grid([
                  _infoTile(AppStrings.t(ref, 'fieldNationalId'), _patient.nationalId),
                  _infoTile(AppStrings.t(ref, 'fieldPassportNo'), _patient.passportNo ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldSex'), translatedPatientOption(ref, sexLabelKeys, _patient.sex)),
                  _infoTile(
                    AppStrings.t(ref, 'fieldGenderIdentity'),
                    _patient.genderIdentity != null && _patient.genderIdentity!.isNotEmpty
                        ? translatedPatientOption(ref, genderIdentityLabelKeys, _patient.genderIdentity!)
                        : '',
                  ),
                  _infoTile(AppStrings.t(ref, 'fieldAge'), _patient.ageYears?.toString() ?? ''),
                  _infoTile(
                    AppStrings.t(ref, 'fieldDateOfBirth'),
                    _patient.dateOfBirth != null
                        ? _patient.dateOfBirth!.toFormattedString('dd MMM yyyy')
                        : '',
                  ),
                  _infoTile(AppStrings.t(ref, 'fieldCategory'), translatedPatientOption(ref, categoryLabelKeys, _patient.category)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              // Split into two focused cards (Contact vs Location) instead
              // of one long card — much easier to scan at a glance.
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionContact')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'fieldPhone'), _patient.phone),
                      _infoTile(AppStrings.t(ref, 'fieldSecondaryPhone'), _patient.phoneAlt ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldEmail'), _patient.email),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionLocation')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'fieldAddress'), _patient.address),
                      _infoTile(AppStrings.t(ref, 'fieldVillage'), _patient.village ?? ''),
                      _infoTile(
                        AppStrings.t(ref, 'fieldTraditionalAuthority'),
                        _patient.traditionalAuthority ?? '',
                      ),
                      _infoTile(AppStrings.t(ref, 'fieldDistrict'), _patient.district),
                      _infoTile(AppStrings.t(ref, 'fieldRegion'), translatedPatientOption(ref, regionLabelKeys, _patient.region)),
                      _infoTile(AppStrings.t(ref, 'fieldCountry'), _patient.country ?? ''),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextOfKinTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'tabNextOfKin')),
                const SizedBox(height: 4),
                _grid([
                  _infoTile(AppStrings.t(ref, 'fieldName'), _patient.nokName ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldPhone'), _patient.nokPhone ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldRelationship'), _patient.nokRelationship ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldAddress'), _patient.nokAddress ?? ''),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'tabBackground')),
                const SizedBox(height: 4),
                _grid([
                  _infoTile(AppStrings.t(ref, 'fieldOccupation'), _patient.occupation ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldSchoolWorkplace'), _patient.schoolWorkplace ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldReligion'), _patient.religion ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldReferralSource'), _patient.referralSource ?? ''),
                  _infoTile(AppStrings.t(ref, 'fieldReferralType'), _patient.referralSourceType ?? ''),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClinicalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              // Two focused cards (Status vs Registration) rather than one
              // crowded card — mirrors the Contact/Location split above.
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionPatientStatus')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(
                        AppStrings.t(ref, 'fieldDeceased'),
                        _patient.isDeceased ? AppStrings.t(ref, 'yes') : AppStrings.t(ref, 'no'),
                      ),
                      _infoTile(
                        AppStrings.t(ref, 'fieldDateOfDeath'),
                        _patient.dateOfDeath != null
                            ? _patient.dateOfDeath!.toFormattedString('dd MMM yyyy')
                            : '',
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionRegistration')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(
                        AppStrings.t(ref, 'fieldBiometricEnrolled'),
                        _patient.biometricEnrolled ? AppStrings.t(ref, 'yes') : AppStrings.t(ref, 'no'),
                      ),
                      _infoTile(AppStrings.t(ref, 'fieldBiometricRef'), _patient.biometricRef ?? ''),
                      _infoTile(
                        AppStrings.t(ref, 'fieldRegistered'),
                        _patient.createdAt.toFormattedString('dd MMM yyyy'),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    final user = ref.watch(authProvider).user;
    if (!RolePermissions.canAccessClinicalNotes(user?.role)) {
      return Center(
        child: Text(
          AppStrings.t(ref, 'noClinicalNotesYet'),
          style: const TextStyle(color: AppTheme.inkMuted),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ClinicalNotesPanel(patientId: _patient.patientId),
        ),
      ),
    );
  }

  Widget _buildPhotoTab() {
    final hasPhoto = _patient.imageUrl != null && _patient.imageUrl!.isNotEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'tabPhoto')),
                const SizedBox(height: 4),
                if (hasPhoto)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _patient.imageUrl!,
                      width: 180,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 180,
                        height: 180,
                        color: AppTheme.accentMuted,
                        child: const Icon(
                          Icons.broken_image,
                          color: AppTheme.inkMuted,
                          size: 36,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.person_rounded,
                        color: AppTheme.primary,
                        size: 48,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  hasPhoto
                      ? AppStrings.t(ref, 'photoUploadedForPatient')
                      : AppStrings.t(ref, 'noPhotoUploadedYet'),
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'patients',
      child: Column(
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AllergyBanner(patientId: _patient.patientId),
          ),
          Material(
            color: AppTheme.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.inkMuted,
              indicatorColor: AppTheme.primary,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: AppStrings.t(ref, 'tabIdentification')),
                Tab(text: AppStrings.t(ref, 'tabContactLocation')),
                Tab(text: AppStrings.t(ref, 'tabNextOfKin')),
                Tab(text: AppStrings.t(ref, 'tabBackground')),
                Tab(text: AppStrings.t(ref, 'tabClinical')),
                Tab(text: AppStrings.t(ref, 'clinicalNotesTitle')),
                Tab(text: AppStrings.t(ref, 'tabPhoto')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildIdentificationTab(),
                _buildContactTab(),
                _buildNextOfKinTab(),
                _buildBackgroundTab(),
                _buildClinicalTab(),
                _buildNotesTab(),
                _buildPhotoTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
