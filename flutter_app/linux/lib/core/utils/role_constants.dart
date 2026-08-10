/// ======================================================================
/// role_constants.dart — SINGLE SOURCE OF TRUTH for all role/permission
/// checks in the Flutter app. Mirrors the backend's corrected
/// USER_ROLES (constants.js) and the MD's 22-role permissions matrix.
///
/// HOW TO USE:
///   import 'package:must_emr/core/utils/role_constants.dart';
///
///   if (RolePermissions.canScheduleAppointments(user?.role)) { ... }
///
/// DO NOT use substring / keyword matching (.contains('pharm')) in any
/// screen. All permission checks must go through the static helpers
/// here, so drift between UI and backend is caught in one file.
/// ======================================================================

// ── 1. Role name constants ─────────────────────────────────────────────
class UserRoles {
  UserRoles._();

  // Tier 1 — Executive / Platform
  static const String superAdmin         = 'super_admin';
  static const String systemAdmin        = 'system_admin';
  static const String medicalDirector    = 'medical_director';

  // Tier 2 — Specialist clinical leadership (ADDED — were missing/undefined)
  static const String specialist         = 'specialist';
  static const String surgeon            = 'surgeon';
  static const String anesthetist        = 'anesthetist';
  static const String surgicalCoordinator= 'surgical_coordinator';

  // Tier 3 — Core clinical
  static const String clinician          = 'clinician';
  static const String clinicalOfficer    = 'clinical_officer'; // FIX: was aliased to 'clinician'
  static const String nurse              = 'nurse';
  static const String icuNurse           = 'icu_nurse';
  static const String pharmacist         = 'pharmacist';
  static const String labScientist       = 'lab_scientist';
  static const String radiologist        = 'radiologist';

  // Tier 4 — Allied / administrative clinical
  static const String billingOfficer     = 'billing_officer';
  static const String receptionist       = 'receptionist';
  static const String dataManager        = 'data_manager';
  static const String governanceOfficer  = 'governance_officer';

  // Legacy roles: present in DB/code but NOT in the MD's 22-role list.
  // Kept here so the UI role-picker can still show them while they
  // exist in the DB.  Remove once 0002 migration has run and those
  // accounts have been reassigned.
  static const String radiographer  = 'radiographer';  // legacy
  static const String wardClerk     = 'ward_clerk';    // legacy
  static const String dialysisNurse = 'dialysis_nurse';// legacy
  static const String student       = 'student';       // legacy
  static const String supervisor    = 'supervisor';    // legacy

  /// MD's canonical 22-role list (used for the "Create user" dropdown).
  static const List<String> canonicalRoles = [
    superAdmin, systemAdmin, medicalDirector,
    specialist, surgeon, anesthetist, surgicalCoordinator,
    clinician, clinicalOfficer,
    nurse, icuNurse, pharmacist, labScientist, radiologist,
    billingOfficer, receptionist,
    dataManager, governanceOfficer,
  ];

  /// All roles (canonical + legacy) — used for *filtering* existing users
  /// where legacy-role accounts may still be in the DB.
  static const List<String> allRoles = [
    ...canonicalRoles,
    radiographer, wardClerk, dialysisNurse, student, supervisor,
  ];

  /// Human-readable label for a role string.
  static String label(String role) {
    return role
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

// ── 2. Per-module permission helpers ──────────────────────────────────
// Each helper matches the backend authorize() list for that route group
// exactly. Update here and nowhere else when the MD changes.

/// Helper so callers don't need to handle null.
bool _hasRole(String? role, List<String> allowed) =>
    role != null && allowed.contains(role);

class RolePermissions {
  RolePermissions._();

  // ── PATIENTS (/api/patients all endpoints) ─────────────────────────
  static bool canAccessPatients(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse, UserRoles.receptionist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRegisterPatient(String? role) => canAccessPatients(role);
  static bool canEditPatient(String? role)     => canAccessPatients(role);

  static bool canMergePatients(String? role) => _hasRole(role, [
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── APPOINTMENTS ──────────────────────────────────────────────────
  /// View/search appointments, view a single appointment, or view a
  /// patient's appointment history.
  /// ADDED: backend's GET / , GET /:id, and GET /patient/:patientId were
  /// missing authorize() entirely (any authenticated role could read all
  /// appointment data) — now fixed on the backend to this same role set,
  /// so the Flutter UI must gate on it too.
  static bool canViewAppointments(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  /// MD: Book appointment — receptionist, clinician, medical_director,
  /// super_admin, system_admin.
  /// FIX: 'nurse' was wrongly included in Flutter but NOT in backend.
  static bool canScheduleAppointments(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  /// MD: Update appointment — receptionist, clinician, medical_director,
  /// super_admin, system_admin.
  /// FIX: Flutter was omitting receptionist & nurse (cancel). Backend
  /// allows receptionist (and nurse for cancel).
  static bool canEditAppointments(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  /// Cancel — same as edit (nurse added for cancel route per backend).
  static bool canCancelAppointments(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.nurse, UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canCompleteAppointments(String? role) => _hasRole(role, [
    UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  /// Check-in — receptionist, clinical_officer, nurse, clinician,
  /// medical_director (MD adds medical_director which Flutter was missing).
  static bool canCheckInPatients(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinicalOfficer, UserRoles.nurse,
    UserRoles.clinician, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── ENCOUNTERS ────────────────────────────────────────────────────
  static bool canAccessEncounters(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── VITALS ────────────────────────────────────────────────────────
  static bool canRecordVitals(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── CLINICAL NOTES ────────────────────────────────────────────────
  static bool canAccessClinicalNotes(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── LAB ───────────────────────────────────────────────────────────
  static bool canOrderLab(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canEnterLabResults(String? role) => _hasRole(role, [
    UserRoles.labScientist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── PRESCRIPTIONS ─────────────────────────────────────────────────
  static bool canCreatePrescription(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canDispensePrescription(String? role) => _hasRole(role, [
    UserRoles.pharmacist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── PHARMACY ──────────────────────────────────────────────────────
  static bool canAccessPharmacy(String? role) => _hasRole(role, [
    UserRoles.pharmacist, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── BILLING ───────────────────────────────────────────────────────
  static bool canAccessInvoices(String? role) => _hasRole(role, [
    UserRoles.billingOfficer, UserRoles.medicalDirector,
  ]);

  static bool canAccessPayments(String? role) => _hasRole(role, [
    UserRoles.billingOfficer, UserRoles.receptionist, UserRoles.medicalDirector,
  ]);

  // ── QUEUE ─────────────────────────────────────────────────────────
  static bool canCheckInQueue(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinicalOfficer, UserRoles.nurse,
    UserRoles.clinician, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canCallQueue(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.clinicalOfficer, UserRoles.nurse,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canUpdateQueueStatus(String? role) => _hasRole(role, [
    UserRoles.clinicalOfficer, UserRoles.nurse, UserRoles.clinician,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── ADMISSIONS ───────────────────────────────────────────────────
  static bool canAccessAdmissions(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── EMERGENCY ────────────────────────────────────────────────────
  static bool canTriage(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.nurse,
    UserRoles.clinician, UserRoles.medicalDirector,
  ]);

  static bool canResuscitateOrEscalate(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.medicalDirector,
  ]);

  // ── IMAGING ───────────────────────────────────────────────────────
  static bool canRequestImaging(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.radiologist, UserRoles.medicalDirector,
  ]);

  static bool canReportImaging(String? role) => _hasRole(role, [
    UserRoles.radiologist, UserRoles.medicalDirector,
  ]);

  // ── NURSING ───────────────────────────────────────────────────────
  static bool canAccessNursing(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin,
  ]);

  static bool canAdministerMAR(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.pharmacist, UserRoles.superAdmin,
  ]);

  // ── ICU ───────────────────────────────────────────────────────────
  static bool canAdmitToICU(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.specialist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRecordICUObservation(String? role) => _hasRole(role, [
    UserRoles.clinicalOfficer, UserRoles.nurse,
    UserRoles.clinician, UserRoles.superAdmin,
  ]);

  static bool canManageInfusions(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.clinician,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── DIALYSIS ──────────────────────────────────────────────────────
  static bool canManageDialysisPatients(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.specialist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRecordDialysisSession(String? role) => _hasRole(role, [
    UserRoles.clinicalOfficer, UserRoles.nurse,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── THEATRE ───────────────────────────────────────────────────────
  static bool canBookTheatre(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.surgicalCoordinator, UserRoles.medicalDirector,
  ]);

  static bool canRecordProcedure(String? role) => _hasRole(role, [
    UserRoles.surgeon, UserRoles.clinician, UserRoles.medicalDirector,
  ]);

  static bool canRecordAnesthesia(String? role) => _hasRole(role, [
    UserRoles.anesthetist, UserRoles.medicalDirector,
  ]);

  // ── INCIDENTS ─────────────────────────────────────────────────────
  // Any authenticated user may report; only governance roles can manage.
  static bool canManageIncidents(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.medicalDirector, UserRoles.governanceOfficer,
  ]);

  static bool canViewIncidentReports(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.governanceOfficer, UserRoles.dataManager,
  ]);

  // ── ADMIN ─────────────────────────────────────────────────────────
  static bool canListUsers(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin, UserRoles.medicalDirector,
  ]);

  /// FIX: MD = create/role-change/deactivate is super_admin ONLY.
  static bool canCreateUser(String? role)      => role == UserRoles.superAdmin;
  static bool canChangeUserRole(String? role)  => role == UserRoles.superAdmin;
  static bool canDeactivateUser(String? role)  => role == UserRoles.superAdmin;

  static bool canReadSystemConfig(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canWriteSystemConfig(String? role) => role == UserRoles.superAdmin;

  // ── AUDIT ─────────────────────────────────────────────────────────
  static bool canAccessAudit(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.medicalDirector, UserRoles.governanceOfficer, UserRoles.dataManager,
  ]);

  // ── INTEROP ───────────────────────────────────────────────────────
  static bool canExportMohHl7(String? role) => _hasRole(role, [
    UserRoles.dataManager, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── HOME SCREEN module-access shortcuts ──────────────────────────
  // Used by home_screen.dart to build the nav sidebar.

  static bool isClinicalRole(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.surgeon, UserRoles.anesthetist, UserRoles.surgicalCoordinator,
    UserRoles.medicalDirector,
  ]);

  static bool isAdminRole(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin, UserRoles.medicalDirector,
  ]);

  static bool isGovernanceRole(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.governanceOfficer, UserRoles.dataManager,
    UserRoles.medicalDirector,
  ]);
}
