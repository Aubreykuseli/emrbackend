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
  // FIX (RBAC audit sync): backend's PATIENT_API_ROLES was widened —
  // it was blocking pharmacists, lab scientists, radiologists, and
  // specialist/surgical/ICU staff from opening a patient record at all,
  // which broke their own workflows (e.g. a pharmacist checking allergies
  // before dispensing). Mirrored here so those roles now see the tab.
  static bool canAccessPatients(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.surgeon, UserRoles.anesthetist, UserRoles.surgicalCoordinator,
    UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.pharmacist, UserRoles.labScientist, UserRoles.radiologist,
    UserRoles.billingOfficer, UserRoles.receptionist,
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
  // FIX (RBAC audit sync): backend ENCOUNTER_ROLES now also includes
  // clinical_officer, specialist, surgeon, icu_nurse.
  static bool canAccessEncounters(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.surgeon, UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── VITALS ────────────────────────────────────────────────────────
  // FIX (RBAC audit sync): backend VITALS_ROLES now also includes
  // clinical_officer, specialist, icu_nurse.
  static bool canRecordVitals(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── ALLERGIES ─────────────────────────────────────────────────────
  // Anyone clinical (or pharmacy — often the first to notice a drug
  // reaction) can record an allergy; every authenticated role that can
  // view a patient can *see* the allergy banner (that's a read, not
  // gated by this).
  static bool canRecordAllergy(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse, UserRoles.pharmacist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── CLINICAL NOTES ────────────────────────────────────────────────
  // FIX: previously excluded student and supervisor entirely, even
  // though the backend already has 'student'/'supervisor' as real roles
  // — a student couldn't write the note this whole feature is about.
  // canAccessClinicalNotes: everyone who can see the list/detail screens
  // (view only — a student's own drafts vs. others' submitted notes is
  // enforced by the backend, not by this flag).
  static bool canAccessClinicalNotes(String? role) => _hasRole(role, [
    UserRoles.student, UserRoles.supervisor,
    UserRoles.clinician, UserRoles.nurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // canWriteClinicalNote: who can create a draft. Same set as above —
  // writing a draft is always allowed for anyone in the workflow; it's
  // *submitting* that branches by role (student -> pending_cosign, else
  // -> final), which the backend enforces.
  static bool canWriteClinicalNote(String? role) => canAccessClinicalNotes(role);

  // canCosignClinicalNote: who can approve a student's submitted note.
  // Deliberately excludes student — you can't co-sign your own or a
  // peer's note; supervisor/clinician/medical director only.
  static bool canCosignClinicalNote(String? role) => _hasRole(role, [
    UserRoles.supervisor, UserRoles.clinician,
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

  // ADDED (pharmacy screen build-out): create/edit stock items. Same role
  // set as canAccessPharmacy — every role that can see the screen at all
  // can also manage stock on it. Delete is stricter, below.
  static bool canManageStockItems(String? role) => _hasRole(role, [
    UserRoles.pharmacist, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ADDED (pharmacy screen build-out): deleting a stock record is
  // destructive (no soft-delete on stock_items), so it's restricted
  // further than create/edit — admins only, matching canMergePatients'
  // stricter-than-canEditPatient pattern on the Patients screen.
  static bool canDeleteStockItems(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── BILLING ───────────────────────────────────────────────────────
  static bool canAccessInvoices(String? role) => _hasRole(role, [
    UserRoles.billingOfficer, UserRoles.medicalDirector,
    // FIX: admins can already open the Billing screen (canAccessBillingModule
    // includes them) but weren't allowed to see the "New Invoice" button or
    // open invoice detail — this gate was narrower than module access for
    // no reason. Added.
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canAccessPayments(String? role) => _hasRole(role, [
    UserRoles.billingOfficer, UserRoles.receptionist, UserRoles.medicalDirector,
    // FIX: admins should have every billing action — matches the
    // canAccessInvoices fix above.
    UserRoles.superAdmin, UserRoles.systemAdmin,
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

  // Named aliases for the admission detail screen's action buttons — the
  // backend's authorize() list is identical across create/update/transfer/
  // discharge routes, so these all currently delegate to the same check,
  // but naming them separately keeps call sites self-documenting and lets
  // any one of them diverge later without touching every call site.
  static bool canCreateAdmission(String? role) => canAccessAdmissions(role);
  static bool canEditAdmission(String? role) => canAccessAdmissions(role);
  static bool canTransferAdmission(String? role) => canAccessAdmissions(role);
  static bool canDischargeAdmission(String? role) => canAccessAdmissions(role);

  // ── EMERGENCY ────────────────────────────────────────────────────
  // Matches emergency.routes.js's authorize() lists exactly (see that
  // file's FIX note — it previously excluded clinical_officer/super_admin/
  // system_admin entirely, so an admin account couldn't even open the ED
  // screen).
  static bool canAccessEmergency(String? role) => _hasRole(role, [
    UserRoles.receptionist, UserRoles.nurse, UserRoles.clinician,
    UserRoles.clinicalOfficer, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // POST /emergency/triage — registering + triaging a new ED arrival.
  static bool canTriage(String? role) => canAccessEmergency(role);

  // PUT /emergency/triage/:id — updating an existing triage assessment;
  // narrower than canTriage (no receptionist — vitals/category updates are
  // a clinical action, registration alone isn't).
  static bool canUpdateTriage(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.clinician, UserRoles.clinicalOfficer,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // POST/PUT /emergency/resuscitate(/:id).
  static bool canStartResuscitation(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.nurse, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // POST /emergency/escalate — narrower still: no nurse (disposition to
  // ICU/HDU/theatre is a clinician/MD decision).
  static bool canEscalateEmergency(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── ICU / HDU ────────────────────────────────────────────────────
  // Matches icu.routes.js's ICU_WRITE_ROLES/ICU_OBSERVATION_ROLES/
  // ICU_INFUSION_ROLES exactly.
  static bool canAdmitToICU(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.specialist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRecordICUObservation(String? role) => _hasRole(role, [
    UserRoles.clinicalOfficer, UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.clinician, UserRoles.specialist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRecordInfusion(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.clinician,
    UserRoles.specialist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canDischargeFromICU(String? role) => canAdmitToICU(role);

  // GET routes accept the same broad set as observations.
  static bool canAccessICU(String? role) => canRecordICUObservation(role);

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

  // ── NURSING SCREEN (per-action, matches nursing.routes.js exactly) ──
  static bool canCreateNursingAssessment(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.clinician,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canCreateCarePlan(String? role) => canCreateNursingAssessment(role);

  // Note: unlike create, medical_director is NOT in the backend's
  // update-care-plan role list — this mirrors that deliberately narrower
  // set rather than reusing canCreateCarePlan.
  static bool canUpdateCarePlan(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.clinician,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // Note: icu_nurse is NOT in the backend's wound-care role list.
  static bool canRecordWoundCare(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.clinician, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // Note: only nurse/pharmacist administer per the backend — clinicians
  // prescribe but don't record MAR entries in this design.
  static bool canRecordMedicationAdministration(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.pharmacist, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // Note: deliberately excludes nurse/pharmacist — verification is a
  // separate clinical check on top of who administered it.
  static bool canVerifyMedicationAdministration(String? role) => _hasRole(role, [
    UserRoles.clinicalOfficer, UserRoles.clinician, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canAdministerMAR(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.pharmacist, UserRoles.superAdmin,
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
  // FIX: admins could already view the whole theatre module
  // (canAccessTheatreModule below includes superAdmin/systemAdmin) but
  // had no write access at all — book/update/cancel were clinician-only.
  // Admins need full CRUD here for corrections and operational oversight,
  // matching theatre.routes.js's authorize() lists on the backend.
  static bool canBookTheatre(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.surgicalCoordinator, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // Matches theatre.routes.js's PUT /bookings/:id role set exactly (same
  // roles as canBookTheatre, coincidentally — kept as a distinct
  // name rather than reusing canBookTheatre directly so the theatre
  // screen's update/cancel action reads clearly and doesn't silently
  // drift if the two role sets are ever split apart on the backend).
  static bool canUpdateTheatreBooking(String? role) => canBookTheatre(role);
  static bool canCancelTheatreBooking(String? role) => canBookTheatre(role);

  static bool canRecordProcedure(String? role) => _hasRole(role, [
    UserRoles.surgeon, UserRoles.clinician, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canRecordAnesthesia(String? role) => _hasRole(role, [
    UserRoles.anesthetist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── INCIDENTS ─────────────────────────────────────────────────────
  // Any authenticated user may report; only governance roles can manage.
  static bool canManageIncidents(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.medicalDirector, UserRoles.governanceOfficer,
  ]);

  // Matches incidents.routes.js's POST / role set exactly
  // (authorize(...ALL_STAFF_ROLES) — every staff role, since anyone can
  // report an incident). Kept as its own list, rather than reusing
  // canManageIncidents, because reporting and governing an incident are
  // deliberately different permission tiers on the backend.
  static bool canReportIncident(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin, UserRoles.medicalDirector,
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.surgeon, UserRoles.anesthetist, UserRoles.surgicalCoordinator,
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.pharmacist,
    UserRoles.labScientist, UserRoles.radiologist, UserRoles.radiographer,
    UserRoles.billingOfficer, UserRoles.receptionist, UserRoles.wardClerk,
    UserRoles.dialysisNurse, UserRoles.dataManager, UserRoles.governanceOfficer,
    UserRoles.student, UserRoles.supervisor,
  ]);

  static bool canViewIncidentReports(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.medicalDirector, UserRoles.governanceOfficer,
  ]);

  // ── LABORATORY (module-level, for nav visibility) ──────────────────
  // Matches lab.routes.js's LAB_ORDER_ROLES / LAB_RESULT_ROLES exactly
  // (identical sets today).
  static bool canAccessLaboratory(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.nurse, UserRoles.labScientist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── PRESCRIPTIONS (module-level) ────────────────────────────────────
  // Matches prescriptions.routes.js's PRESCRIPTION_ROLES exactly.
  static bool canAccessPrescriptionsModule(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.nurse, UserRoles.pharmacist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── IMAGING (module-level) ──────────────────────────────────────────
  // Matches imaging.routes.js's GET route role set. FIX (RBAC audit):
  // backend imaging GET routes were also missing super_admin/system_admin
  // (unlike every other clinical module) — fixed on the backend to match
  // the pattern used everywhere else, and mirrored here.
  static bool canAccessImagingModule(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.radiologist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── IMAGING (per-action, matches imaging.routes.js exactly) ─────────
  static bool canCreateImagingRequest(String? role) => canAccessImagingModule(role);

  // Note: only radiologist/medical_director/admins actually author a
  // radiology report or sign it — narrower than who can order imaging.
  static bool canCreateImagingResult(String? role) => _hasRole(role, [
    UserRoles.radiologist, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  static bool canSignImagingResult(String? role) => canCreateImagingResult(role);

  // ── BILLING (module-level) ──────────────────────────────────────────
  // Matches billing.routes.js's GET route role set. Admins (super_admin,
  // system_admin) have every billing permission below — module access,
  // invoices, payments, adjustments — same as billing_officer.
  // billing_officer/receptionist/medical_director stay role-scoped as
  // designed (e.g. receptionist: payments only, no adjustments).
  static bool canAccessBillingModule(String? role) => _hasRole(role, [
    UserRoles.billingOfficer, UserRoles.receptionist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── DIALYSIS (module-level) ─────────────────────────────────────────
  // Matches dialysis.routes.js's GET route role set.
  static bool canAccessDialysisModule(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.specialist, UserRoles.clinicalOfficer,
    UserRoles.nurse, UserRoles.medicalDirector,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── THEATRE (module-level) ──────────────────────────────────────────
  // Matches theatre.routes.js's GET /schedule and GET /bookings/:id role
  // sets (the broader of the two, since the nav item is a single entry
  // point covering both).
  static bool canAccessTheatreModule(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.surgeon, UserRoles.anesthetist,
    UserRoles.surgicalCoordinator, UserRoles.nurse, UserRoles.icuNurse,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── NURSING (module-level) ──────────────────────────────────────────
  // Matches nursing.routes.js's GET route role set (broader than
  // canAccessNursing above, which is the home_screen "isClinical||isAdmin"
  // shortcut — nursing.routes.js also allows pharmacist to read nursing
  // assessments for medication-reconciliation purposes).
  static bool canAccessNursingModule(String? role) => _hasRole(role, [
    UserRoles.nurse, UserRoles.icuNurse, UserRoles.clinician,
    UserRoles.clinicalOfficer, UserRoles.pharmacist,
    UserRoles.medicalDirector, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── INTEROP (module-level) ──────────────────────────────────────────
  // Matches interop.routes.js's FHIR_EXPORT_ROLES.
  static bool canAccessInteropModule(String? role) => _hasRole(role, [
    UserRoles.clinician, UserRoles.clinicalOfficer, UserRoles.specialist,
    UserRoles.nurse, UserRoles.medicalDirector,
    UserRoles.dataManager, UserRoles.governanceOfficer,
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

  // ── REPORTS (module-level) ──────────────────────────────────────────
  // No dedicated /reports API route exists yet in this prototype — kept
  // as the same broad set already agreed for the "who should eventually
  // see a reports/dashboard tab" policy (admin + every module owner that
  // has something to report on).
  static bool canAccessReportsModule(String? role) =>
      isAdminRole(role) || isClinicalRole(role) || isGovernanceRole(role) ||
      role == UserRoles.pharmacist || role == UserRoles.billingOfficer ||
      role == UserRoles.receptionist || role == UserRoles.labScientist ||
      role == UserRoles.radiologist || role == UserRoles.radiographer;

  // ── ADMIN ─────────────────────────────────────────────────────────
  static bool canListUsers(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin, UserRoles.medicalDirector,
  ]);

  /// FIX: super_admin AND system_admin can fully manage users — add,
  /// assign role, view, edit, and delete/deactivate. Matches the backend's
  /// authorize() lists in admin.routes.js.
  static bool canCreateUser(String? role)      => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canEditUser(String? role)        => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canChangeUserRole(String? role)  => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canDeactivateUser(String? role)  => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);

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

  /// FIX: interoperability screen full CRUD — matches interop.routes.js's
  /// INTEROP_WRITE_ROLES (create/edit) and INTEROP_DELETE_ROLES (delete).
  /// Create/edit is shared with the data_manager+admin group that already
  /// owns MoH/HL7 export generation; delete is admins-only, same as
  /// canDeactivateUser/canEditUser above.
  static bool canCreateInteropRecord(String? role) => _hasRole(role, [
    UserRoles.dataManager, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canEditInteropRecord(String? role) => _hasRole(role, [
    UserRoles.dataManager, UserRoles.superAdmin, UserRoles.systemAdmin,
  ]);
  static bool canDeleteInteropRecord(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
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

  // ── MESSAGES ──────────────────────────────────────────────────────
  // Mirrors ADMIN_ROLES in the backend's constants.js — messaging itself
  // (direct/group) has no role gate at all: every authenticated user can
  // message every other user. Broadcasting an announcement is the only
  // messaging action that's role-restricted.
  static bool canBroadcastMessages(String? role) => _hasRole(role, [
    UserRoles.superAdmin, UserRoles.systemAdmin,
    UserRoles.medicalDirector, UserRoles.governanceOfficer,
  ]);
}
