/**
 * Application Constants
 */

// User Roles
const USER_ROLES = {
  SUPER_ADMIN: 'super_admin',
  SYSTEM_ADMIN: 'system_admin',
  MEDICAL_DIRECTOR: 'medical_director',
  CLINICIAN: 'clinician',
  NURSE: 'nurse',
  PHARMACIST: 'pharmacist',
  LAB_SCIENTIST: 'lab_scientist',
  RADIOLOGIST: 'radiologist',
  RADIOGRAPHER: 'radiographer',
  BILLING_OFFICER: 'billing_officer',
  RECEPTIONIST: 'receptionist',
  WARD_CLERK: 'ward_clerk',
  DIALYSIS_NURSE: 'dialysis_nurse',
  ICU_NURSE: 'icu_nurse',
  STUDENT: 'student',
  SUPERVISOR: 'supervisor',
  DATA_MANAGER: 'data_manager',
  GOVERNANCE_OFFICER: 'governance_officer',
};

// Role Hierarchy (for permission checks)
const ROLE_HIERARCHY = {
  [USER_ROLES.SUPER_ADMIN]: 100,
  [USER_ROLES.SYSTEM_ADMIN]: 90,
  [USER_ROLES.MEDICAL_DIRECTOR]: 85,
  [USER_ROLES.GOVERNANCE_OFFICER]: 80,
  [USER_ROLES.DATA_MANAGER]: 75,
  [USER_ROLES.CLINICIAN]: 70,
  [USER_ROLES.NURSE]: 60,
  [USER_ROLES.PHARMACIST]: 50,
  [USER_ROLES.LAB_SCIENTIST]: 50,
  [USER_ROLES.RADIOLOGIST]: 50,
  [USER_ROLES.RADIOGRAPHER]: 40,
  [USER_ROLES.BILLING_OFFICER]: 40,
  [USER_ROLES.RECEPTIONIST]: 30,
  [USER_ROLES.WARD_CLERK]: 30,
  [USER_ROLES.DIALYSIS_NURSE]: 60,
  [USER_ROLES.ICU_NURSE]: 60,
  [USER_ROLES.SUPERVISOR]: 75,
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
