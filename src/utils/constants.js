/**
 * Application Constants
 */

// User Roles
// NOTE (role taxonomy fix): aligned to the 22-role MD "MUST EMR — Complete
// Roles & Permissions Matrix". CLINICAL_OFFICER is now a real, distinct role
// (was previously aliased to 'clinician' — that alias silently gave clinical
// officers full clinician-level access, which the MD does not grant).
// Added: SPECIALIST, SURGEON, ANESTHETIST, CLINICAL_OFFICER (de-aliased),
// SURGICAL_COORDINATOR.
// KEPT (legacy, present in code/DB but NOT in the MD's 22-role list) pending
// a product decision — see migration notes in db.sql / the audit checklist:
// RADIOGRAPHER, WARD_CLERK, DIALYSIS_NURSE, STUDENT, SUPERVISOR. These are
// left in USER_ROLES (and the DB enum) for now so existing accounts on these
// roles keep working; do NOT remove until the affected-user-count query has
// been run and a decision made (see migration 0002).
const USER_ROLES = {
  SUPER_ADMIN: 'super_admin',
  SYSTEM_ADMIN: 'system_admin',
  MEDICAL_DIRECTOR: 'medical_director',
  CLINICIAN: 'clinician',
  CLINICAL_OFFICER: 'clinical_officer', // FIX: de-aliased — now its own role, own DB enum value
  SPECIALIST: 'specialist',             // ADDED — was referenced but undefined
  SURGEON: 'surgeon',                   // ADDED — was a raw string literal only
  ANESTHETIST: 'anesthetist',           // ADDED — was a raw string literal only
  SURGICAL_COORDINATOR: 'surgical_coordinator', // ADDED — was a raw string literal only
  NURSE: 'nurse',
  PHARMACIST: 'pharmacist',
  LAB_SCIENTIST: 'lab_scientist',
  RADIOLOGIST: 'radiologist',
  RADIOGRAPHER: 'radiographer', // legacy — not in MD's 22 roles, kept pending decision
  BILLING_OFFICER: 'billing_officer',
  RECEPTIONIST: 'receptionist',
  WARD_CLERK: 'ward_clerk',         // legacy — not in MD's 22 roles, kept pending decision
  DIALYSIS_NURSE: 'dialysis_nurse', // legacy — not in MD's 22 roles, kept pending decision
  ICU_NURSE: 'icu_nurse',
  STUDENT: 'student',       // legacy — not in MD's 22 roles, kept pending decision
  SUPERVISOR: 'supervisor', // legacy — not in MD's 22 roles, kept pending decision
  DATA_MANAGER: 'data_manager',
  GOVERNANCE_OFFICER: 'governance_officer',
};

// FIX (RBAC audit): explicit list for routes that are intentionally open to
// "any authenticated staff member" (e.g. incident reporting, department/
// clinician lookups, queue viewing, drug-interaction lookups) rather than
// truly role-restricted. These previously had `authenticate` only and no
// authorize() call at all, which is functionally the same today but is
// silent about the decision and would automatically start covering any
// future non-staff role too (e.g. a Phase 10 patient-portal login) without
// anyone deciding that on purpose. Deliberately NOT derived from
// Object.values(USER_ROLES) for that reason — add a role here by hand only
// when it should genuinely have this "any staff" level of access.
const ALL_STAFF_ROLES = [
  USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN, USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST,
  USER_ROLES.SURGEON, USER_ROLES.ANESTHETIST, USER_ROLES.SURGICAL_COORDINATOR,
  USER_ROLES.NURSE, USER_ROLES.ICU_NURSE, USER_ROLES.PHARMACIST,
  USER_ROLES.LAB_SCIENTIST, USER_ROLES.RADIOLOGIST, USER_ROLES.RADIOGRAPHER,
  USER_ROLES.BILLING_OFFICER, USER_ROLES.RECEPTIONIST, USER_ROLES.WARD_CLERK,
  USER_ROLES.DIALYSIS_NURSE, USER_ROLES.DATA_MANAGER, USER_ROLES.GOVERNANCE_OFFICER,
  USER_ROLES.STUDENT, USER_ROLES.SUPERVISOR,
];

// ADDED (notifications): the governance/admin role group used repeatedly
// (identically) across incidents.routes.js's authorize() calls — pulled
// out here so notification-role targeting (e.g. "tell admins about a
// severe incident") stays in sync with who can actually review one,
// instead of a second hand-typed copy of the same four roles.
const ADMIN_ROLES = [
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.GOVERNANCE_OFFICER,
];

// Role Hierarchy (for permission checks)
// Tiers follow the MD's Tier 1-5 grouping: Tier1=executive/admin,
// Tier2=specialist/clinical leadership, Tier3=core clinical, Tier4=allied
// clinical/support, Tier5=administrative/clerical.
const ROLE_HIERARCHY = {
  [USER_ROLES.SUPER_ADMIN]: 100,
  [USER_ROLES.SYSTEM_ADMIN]: 90,
  [USER_ROLES.MEDICAL_DIRECTOR]: 85,
  [USER_ROLES.GOVERNANCE_OFFICER]: 80,
  [USER_ROLES.DATA_MANAGER]: 75,
  [USER_ROLES.SUPERVISOR]: 75,
  [USER_ROLES.SURGEON]: 72,           // ADDED
  [USER_ROLES.ANESTHETIST]: 72,       // ADDED
  [USER_ROLES.SPECIALIST]: 72,        // ADDED
  [USER_ROLES.SURGICAL_COORDINATOR]: 71, // ADDED
  [USER_ROLES.CLINICIAN]: 70,
  [USER_ROLES.NURSE]: 60,
  [USER_ROLES.ICU_NURSE]: 60,
  [USER_ROLES.DIALYSIS_NURSE]: 60,
  [USER_ROLES.PHARMACIST]: 50,
  [USER_ROLES.LAB_SCIENTIST]: 50,
  [USER_ROLES.RADIOLOGIST]: 50,
  [USER_ROLES.CLINICAL_OFFICER]: 45,  // ADDED — deliberately below CLINICIAN: narrower scope per MD
  [USER_ROLES.RADIOGRAPHER]: 40,
  [USER_ROLES.BILLING_OFFICER]: 40,
  [USER_ROLES.RECEPTIONIST]: 30,
  [USER_ROLES.WARD_CLERK]: 30,
  [USER_ROLES.STUDENT]: 10,
};

// Patient Categories
const PATIENT_CATEGORIES = {
  OUTPATIENT: 'outpatient',
  INPATIENT: 'inpatient',
  STUDENT: 'student',
  STAFF: 'staff',
  PRIVATE: 'private',
  REFERRED: 'referred',
  EMERGENCY: 'emergency',
  RESEARCH: 'research_participant',
};

// Encounter Types
const ENCOUNTER_TYPES = {
  OUTPATIENT: 'outpatient',
  INPATIENT: 'inpatient',
  EMERGENCY: 'emergency',
  DIALYSIS: 'dialysis',
  ICU: 'icu',
  THEATRE: 'theatre',
  ANTENATAL: 'antenatal',
  POSTNATAL: 'postnatal',
};

// Encounter Status
const ENCOUNTER_STATUS = {
  OPEN: 'open',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
  TRANSFERRED: 'transferred',
  DECEASED: 'deceased',
};

// Appointment Status
const APPOINTMENT_STATUS = {
  BOOKED: 'booked',
  CONFIRMED: 'confirmed',
  CHECKED_IN: 'checked_in',
  IN_PROGRESS: 'in_progress',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
  MISSED: 'missed',
  RESCHEDULED: 'rescheduled',
};

// Triage Categories
const TRIAGE_CATEGORIES = {
  IMMEDIATE: 'immediate',
  URGENT: 'urgent',
  LESS_URGENT: 'less_urgent',
  NON_URGENT: 'non_urgent',
  DECEASED: 'deceased',
};

// Admission Status
const ADMISSION_STATUS = {
  PENDING: 'pending',
  ADMITTED: 'admitted',
  TRANSFERRED: 'transferred',
  DISCHARGED: 'discharged',
  DECEASED: 'deceased',
};

// Lab Order Status
const LAB_ORDER_STATUS = {
  ORDERED: 'ordered',
  SPECIMEN_COLLECTED: 'specimen_collected',
  PROCESSING: 'processing',
  RESULTED: 'resulted',
  VERIFIED: 'verified',
  REPORTED: 'reported',
  CANCELLED: 'cancelled',
};

// Prescription Status
const PRESCRIPTION_STATUS = {
  DRAFT: 'draft',
  ACTIVE: 'active',
  DISPENSED: 'dispensed',
  PARTIALLY_DISPENSED: 'partially_dispensed',
  CANCELLED: 'cancelled',
  EXPIRED: 'expired',
};

// Invoice Status
const INVOICE_STATUS = {
  DRAFT: 'draft',
  ISSUED: 'issued',
  PARTIALLY_PAID: 'partially_paid',
  PAID: 'paid',
  WAIVED: 'waived',
  CANCELLED: 'cancelled',
  OVERDUE: 'overdue',
};

// Payment Methods
const PAYMENT_METHODS = {
  CASH: 'cash',
  MOBILE_MONEY: 'mobile_money',
  INSURANCE: 'insurance',
  BANK_TRANSFER: 'bank_transfer',
  WAIVER: 'waiver',
  NHIMA: 'nhima',
  OTHER: 'other',
};

// Alert Types
const ALERT_TYPES = {
  CRITICAL_LAB: 'critical_lab',
  ABNORMAL_VITAL: 'abnormal_vital',
  ALLERGY: 'allergy',
  DRUG_INTERACTION: 'drug_interaction',
  DUPLICATE_PATIENT: 'duplicate_patient',
  CRITICAL_IMAGING: 'critical_imaging',
  MEDICATION_DUE: 'medication_due',
  EWS: 'early_warning_score',
  SEPSIS: 'sepsis',
  EQUIPMENT_DOWNTIME: 'equipment_downtime',
};

// Alert Severity
const ALERT_SEVERITY = {
  LOW: 'low',
  MEDIUM: 'medium',
  HIGH: 'high',
  CRITICAL: 'critical',
};

// HTTP Status Codes
const HTTP_STATUS = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  UNPROCESSABLE: 422,
  TOO_MANY_REQUESTS: 429,
  INTERNAL_ERROR: 500,
  SERVICE_UNAVAILABLE: 503,
};

// Pagination Defaults
const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_LIMIT: 20,
  MAX_LIMIT: 100,
  MIN_LIMIT: 1,
};

// Audit Actions
const AUDIT_ACTIONS = {
  INSERT: 'INSERT',
  UPDATE: 'UPDATE',
  DELETE: 'DELETE',
  LOGIN: 'LOGIN',
  LOGOUT: 'LOGOUT',
  VIEW: 'VIEW',
  EXPORT: 'EXPORT',
  IMPORT: 'IMPORT',
  APPROVE: 'APPROVE',
  REJECT: 'REJECT',
};

module.exports = {
  USER_ROLES,
  ALL_STAFF_ROLES,
  ADMIN_ROLES,
  ROLE_HIERARCHY,
  PATIENT_CATEGORIES,
  ENCOUNTER_TYPES,
  ENCOUNTER_STATUS,
  APPOINTMENT_STATUS,
  TRIAGE_CATEGORIES,
  ADMISSION_STATUS,
  LAB_ORDER_STATUS,
  PRESCRIPTION_STATUS,
  INVOICE_STATUS,
  PAYMENT_METHODS,
  ALERT_TYPES,
  ALERT_SEVERITY,
  HTTP_STATUS,
  PAGINATION,
  AUDIT_ACTIONS,
};
