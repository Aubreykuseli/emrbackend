const { z } = require('zod');
const { USER_ROLES } = require('./constants');

/**
 * Validation Schemas
 * Using Zod for runtime type checking and validation
 */

// ============================================================
// AUTH SCHEMAS
// ============================================================

const loginSchema = z.object({
  email: z
    .string('Email is required')
    .email('Invalid email format')
    .toLowerCase(),
  password: z
    .string('Password is required')
    .min(8, 'Password must be at least 8 characters')
    .max(128, 'Password is too long'),
  mfaToken: z.string().optional(),
});

const refreshTokenSchema = z.object({
  refreshToken: z.string('Refresh token is required').min(10),
});

const changePasswordSchema = z.object({
  currentPassword: z
    .string('Current password is required')
    .min(8),
  newPassword: z
    .string('New password is required')
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
    .regex(/[0-9]/, 'Password must contain at least one number')
    .regex(/[^A-Za-z0-9]/, 'Password must contain at least one special character'),
  confirmPassword: z.string('Password confirmation required'),
}).refine((data) => data.newPassword === data.confirmPassword, {
  message: 'Passwords do not match',
  path: ['confirmPassword'],
});

const profileUpdateSchema = z.object({
  fullName: z.string().min(2).max(150),
  phone: z.string().max(30).optional(),
  // ADDED — self-editable only for clinical roles (see updateProfile's
  // CLINICAL_SELF_EDIT_ROLES guard); accepted here regardless of role so
  // validation stays purely shape-based, with the role gate enforced in
  // the controller where req.user.role is available.
  specialization: z.string().max(150).optional(),
});

// NOTE: MFA schemas (mfaVerifySchema, mfaValidateSchema, mfaDisableSchema)
// are defined further down, near the MFA controller's actual field names
// (totpToken/mfaPendingToken/backupCode) — see the "MFA schemas" section
// below. An earlier, unused pair of schemas used to live here with a
// mismatched `code` field name that the client never actually sent
// (auth_repository_impl.dart sends `totpToken`) and were never wired
// into any route; removed to avoid two conflicting definitions.

// ============================================================
// PATIENT SCHEMAS
// ============================================================

const patientRegistrationSchema = z.object({
  firstName: z
    .string('First name is required')
    .min(2)
    .max(100),
  middleName: z
    .string()
    .max(100)
    .optional(),
  lastName: z
    .string('Last name is required')
    .min(2)
    .max(100),
  dateOfBirth: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid date format')
    .optional(),
  ageYears: z
    .number()
    .min(0)
    .max(150)
    .optional(),
  sex: z.enum(['male', 'female', 'intersex', 'unknown']).optional(),
  genderIdentity: z.enum(['man', 'woman', 'non_binary', 'prefer_not_to_say', 'other']).optional(),
  nationalId: z.string().max(50).optional(),
  passportNo: z.string().max(50).optional(),
  phone: z.string().regex(/^[+]?[(]?[0-9]{1,4}[)]?[-\s.]?[(]?[0-9]{1,4}[)]?[-\s.]?[0-9]{1,9}$/, 'Invalid phone format').optional(),
  email: z.string().email().optional(),
  address: z.string().max(255).optional(),
  imageUrl: z.string().url('Invalid image URL').optional(),
  village: z.string().max(100).optional(),
  traditionalAuthority: z.string().max(100).optional(),
  district: z.string().max(100).optional(),
  region: z.string().max(100).optional(),
  country: z.string().max(100).optional(),
  occupation: z.string().max(100).optional(),
  schoolWorkplace: z.string().max(150).optional(),
  religion: z.string().max(100).optional(),
  nok_name: z.string().max(100).optional(),
  nok_phone: z.string().optional(),
  nok_relationship: z.string().optional(),
  nok_address: z.string().max(255).optional(),
  referralSource: z.string().max(150).optional(),
  referralSourceType: z.string().max(100).optional(),
  phoneAlt: z.string().optional(),
  isDeceased: z.boolean().optional(),
  dateOfDeath: z
    .string()
    .refine((date) => !date || !isNaN(Date.parse(date)), 'Invalid date format')
    .optional(),
  biometricEnrolled: z.boolean().optional(),
  biometricRef: z.string().max(255).optional(),
  category: z.enum(['outpatient', 'inpatient', 'student', 'staff', 'private', 'referred', 'emergency', 'research_participant']).default('outpatient'),
  // Offline-sync field (Phase 2): client-generated idempotency key so a
  // retried/replayed create from the outbox doesn't register the same
  // patient twice. Optional — normal online registration doesn't send one.
  mutationId: z.string().uuid().optional(),
});

const patientSearchSchema = z.object({
  // FIX: a 1-character search (e.g. user has typed only one letter so far)
  // used to throw a ZodError ("Too small: expected string to have >=2
  // characters") that bubbled up to the UI as a hard error instead of just
  // returning unfiltered/partial results. Treat anything under 2 chars the
  // same as no search term at all rather than rejecting the request.
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'hospital_no', 'first_name', 'last_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  category: z.enum(['outpatient', 'inpatient', 'student', 'staff', 'private', 'referred', 'emergency', 'research_participant']).optional(),
  sex: z.enum(['male', 'female', 'intersex', 'unknown']).optional(),
});

const patientUpdateSchema = patientRegistrationSchema.partial().extend({
  phoneAlt: z.string().optional(),
  traditionalAuthority: z.string().max(100).optional(),
  country: z.string().max(100).optional(),
  occupation: z.string().max(100).optional(),
  schoolWorkplace: z.string().max(150).optional(),
  religion: z.string().max(100).optional(),
  nokAddress: z.string().max(255).optional(),
  referralSource: z.string().max(150).optional(),
  referralSourceType: z.string().max(100).optional(),
  isDeceased: z.boolean().optional(),
  dateOfDeath: z
    .string()
    .refine((date) => !date || !isNaN(Date.parse(date)), 'Invalid date format')
    .optional(),
  biometricEnrolled: z.boolean().optional(),
  biometricRef: z.string().max(255).optional(),
  // Offline-sync fields (Phase 2). Optional so existing online-only callers
  // (e.g. web admin UI making a direct edit) keep working unchanged;
  // mutationId enables idempotent replay, baseVersion enables the
  // optimistic-concurrency check in updatePatient(). See offline sync spec.
  mutationId: z.string().uuid().optional(),
  baseVersion: z.coerce.number().int().min(1).optional(),
});

const patientChangesSchema = z.object({
  // Delta pull for the offline sync engine (Phase 2): "give me everything
  // that changed since my last successful pull". Cursor-paginated rather
  // than offset-paginated so a page boundary never shifts mid-pull if rows
  // change between requests (offset pagination can skip/duplicate rows
  // under concurrent writes; cursor on (updated_at, id) can't).
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const patientMergeSchema = z.object({
  sourcePatientId: z.string().uuid('Invalid source patient ID'),
  targetPatientId: z.string().uuid('Invalid target patient ID'),
  reason: z.string().min(10).max(500),
});

const patientConsentCreateSchema = z.object({
  id: z.string().uuid('Invalid patient ID'),
  consentType: z.enum(['care', 'teaching', 'research', 'data_use', 'photography', 'procedure']),
  given: z.boolean(),
  witnessedBy: z.string().uuid().optional(),
  notes: z.string().max(500).optional(),
});

const allergyCreateSchema = z.object({
  allergen: z.string().min(1, 'allergen is required').max(200),
  allergenType: z.enum(['drug', 'food', 'environmental', 'other']).optional(),
  reaction: z.string().max(500).optional(),
  severity: z.enum(['mild', 'moderate', 'severe', 'life_threatening']).optional(),
});

// ============================================================
// CLINICAL NOTES — comment thread + student co-sign workflow
// (clinicalNoteCreateSchema / clinicalNoteUpdateSchema already exist
// further down, with the real SOAP-note fields — these two are the only
// genuinely new pieces the co-sign/comment workflow needs.)
// ============================================================

const clinicalNoteCommentSchema = z.object({
  body: z.string().min(1, 'comment body is required').max(4000),
});

const clinicalNoteCosignSchema = z.object({
  comment: z.string().max(4000).optional(),
});

const patientConsentUpdateSchema = z.object({
  id: z.string().uuid('Invalid patient ID'),
  consentId: z.string().uuid('Invalid consent ID'),
  given: z.boolean().optional(),
  withdrawnAt: z.string().datetime('Invalid datetime format').optional(),
  notes: z.string().max(500).optional(),
});

// ============================================================
// APPOINTMENT SCHEMAS
// ============================================================

const appointmentCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  clinicId: z.string().uuid('Invalid department ID').optional(),
  providerId: z.string().uuid('Invalid provider ID').optional(),
  clinicianId: z.string().uuid('Invalid provider ID').optional(),
  scheduledAt: z.string().datetime('Invalid datetime format'),
  durationMinutes: z.number().int().min(15).max(480).default(30),
  appointmentType: z.enum(['consultation', 'new', 'follow_up', 'procedure', 'review']).default('consultation'),
  reason: z.string().max(500).optional(),
  isWalkIn: z.boolean().default(false),
  // Offline-sync field (Phase 3): see patientRegistrationSchema.mutationId.
  mutationId: z.string().uuid().optional(),
});

const appointmentUpdateSchema = z.object({
  scheduledAt: z.string().datetime('Invalid datetime format').optional(),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  clinicId: z.string().uuid('Invalid department ID').optional(),
  providerId: z.string().uuid('Invalid provider ID').optional(),
  clinicianId: z.string().uuid('Invalid provider ID').optional(),
  reason: z.string().max(500).optional(),
  durationMinutes: z.number().int().min(15).max(480).optional(),
  notes: z.string().max(1000).optional(),
  isWalkIn: z.boolean().optional(),
  // Offline-sync fields (Phase 3): see patientUpdateSchema.
  mutationId: z.string().uuid().optional(),
  baseVersion: z.coerce.number().int().min(1).optional(),
});

const appointmentChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const appointmentSearchSchema = z.object({
  // FIX: a 1-character search (e.g. user has typed only one letter so far)
  // used to throw a ZodError ("Too small: expected string to have >=2
  // characters") that bubbled up to the UI as a hard error instead of just
  // returning unfiltered/partial results. Treat anything under 2 chars the
  // same as no search term at all rather than rejecting the request.
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['scheduled_at', 'appointment_date', 'appointment_time', 'status', 'created_at']).default('scheduled_at'),
  orderDir: z.enum(['asc', 'desc']).default('asc'),
  status: z.string().optional(),
  clinicId: z.string().uuid('Invalid clinic ID').optional(),
  // FIX: date-range filter on scheduled_at, so callers (e.g. the home
  // dashboard's "today's appointments" stat cards) can ask the backend
  // directly instead of paging through results and filtering client-side.
  dateFrom: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'dateFrom must be YYYY-MM-DD').optional(),
  dateTo: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'dateTo must be YYYY-MM-DD').optional(),
});

// ============================================================
// ADMIN / USER MANAGEMENT SCHEMAS
// ============================================================

// Every role value the system recognizes — single source of truth for the
// admin Users screen, kept in sync with USER_ROLES from constants.js.
const ALL_USER_ROLES = Object.values(USER_ROLES);

const userCreateSchema = z.object({
  email: z.string().email('Invalid email address'),
  fullName: z.string().min(2, 'Full name is required').max(150),
  // FIX (Zod v4): `errorMap` (v3) was silently not the right shape for
  // this dep's version — v4 folds message customization into a single
  // `error` param that can just return a string. Same rename applied to
  // the other two z.enum(...) calls below with a custom message.
  role: z.enum(ALL_USER_ROLES, { error: () => `Role must be one of: ${ALL_USER_ROLES.join(', ')}` }),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  employeeNo: z.string().max(50).optional(),
  phone: z.string().max(30).optional(),
  specialization: z.string().max(150).optional(),
  licenseNo: z.string().max(100).optional(),
  // No admin-supplied password field — every account is provisioned with a
  // server-generated temporary password that is emailed to the new user
  // (see admin.controller.js#createUser). Any `password` sent by an old
  // client build is silently dropped by schema.parse() since it's not
  // declared here.
});

const userUpdateSchema = z.object({
  fullName: z.string().min(2).max(150).optional(),
  email: z.string().email('Invalid email address').optional(),
  phone: z.string().max(30).optional(),
  employeeNo: z.string().max(50).optional(),
  specialization: z.string().max(150).optional(),
  licenseNo: z.string().max(100).optional(),
  isActive: z.boolean().optional(),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  // Accepted here too so updateUser's own role/email guard (super_admin only)
  // can detect an attempted role change even though role updates are
  // actually applied via the dedicated /users/:id/role endpoint.
  role: z.enum(ALL_USER_ROLES).optional(),
});

const userPasswordResetSchema = z.object({
  newPassword: z
    .string('New password is required')
    .min(8, 'Password must be at least 8 characters')
    .max(128, 'Password is too long'),
});

const userRoleUpdateSchema = z.object({
  role: z.enum(ALL_USER_ROLES, { error: () => `Role must be one of: ${ALL_USER_ROLES.join(', ')}` }),
  departmentIds: z.array(z.string().uuid('Invalid department ID')).optional(),
});

const userListQuerySchema = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(50),
  role: z.string().optional(),
  department_id: z.string().uuid('Invalid department ID').optional(),
  is_active: z
    .preprocess((v) => (v === undefined ? undefined : v === 'true' || v === true), z.boolean())
    .default(true),
  orderBy: z.enum(['created_at', 'email', 'full_name', 'role', 'last_login']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  // FIX: a 1-character search (e.g. user has typed only one letter so far)
  // used to throw a ZodError ("Too small: expected string to have >=2
  // characters") that bubbled up to the UI as a hard error instead of just
  // returning unfiltered/partial results. Treat anything under 2 chars the
  // same as no search term at all rather than rejecting the request.
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
});

const systemConfigUpdateSchema = z.object({
  value: z.union([z.string(), z.number(), z.boolean(), z.record(z.any())]),
  description: z.string().max(500).optional(),
});

const appointmentActionSchema = z.object({
  appointmentId: z.string().uuid('Invalid appointment ID'),
  // Offline-sync field (Phase 3): checkInPatient/completeAppointment are
  // both reachable offline (see QueueRepositoryImpl.checkIn, which is the
  // real client entry point for a queue check-in — not queue.controller.js's
  // own /queue/checkin, which this schema does NOT cover).
  mutationId: z.string().uuid().optional(),
});

const appointmentCancelSchema = z.object({
  cancellationReason: z.string().max(500).optional(),
});

const appointmentIdParamSchema = z.object({
  id: z.string().uuid('Invalid appointment ID'),
});

const patientIdParamSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
});

const clinicIdParamSchema = z.object({
  clinicId: z.string().uuid('Invalid clinic ID'),
});

// ============================================================
// VITALS SCHEMAS
// ============================================================

const vitalsCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  temperature: z.number().min(32).max(42).optional(),
  bpSystolic: z.number().int().min(40).max(250).optional(),
  bpDiastolic: z.number().int().min(30).max(150).optional(),
  pulseRate: z.number().int().min(30).max(200).optional(),
  respiratoryRate: z.number().int().min(8).max(60).optional(),
  oxygenSaturation: z.number().min(50).max(100).optional(),
  weight: z.number().min(0.5).max(300).optional(),
  height: z.number().min(30).max(250).optional(),
  painScore: z.number().int().min(0).max(10).optional(),
  bloodGlucose: z.number().min(1).max(50).optional(),
  notes: z.string().max(500).optional(),
});

// ============================================================
// CLINICAL NOTE SCHEMAS
// ============================================================

const clinicalNoteCreateSchema = z.object({
  encounterId: z.string().uuid('Invalid encounter ID'),
  patientId: z.string().uuid('Invalid patient ID'),
  noteType: z.enum([
    'history_physical', 'admission_note', 'progress_note',
    'consultation_note', 'procedure_note', 'discharge_summary',
    'nursing_note', 'handover_note', 'emergency_note'
  ]),
  subjective: z.string().max(5000).optional(),
  objective: z.string().max(5000).optional(),
  assessment: z.string().max(5000).optional(),
  plan: z.string().max(5000).optional(),
  presentingComplaint: z.string().max(500).optional(),
  hpc: z.string().max(5000).optional(),
  reviewOfSystems: z.string().max(5000).optional(),
  examinationFindings: z.string().max(5000).optional(),
  differentialDiagnosis: z.string().max(5000).optional(),
  content: z.string().max(10000).optional(),
});

const clinicalNoteUpdateSchema = clinicalNoteCreateSchema.partial().omit({ encounterId: true, patientId: true, noteType: true });

// ADDED alongside listNotes — same shape as vitalsSearchSchema.
const clinicalNoteListSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  status: z.enum(['draft', 'pending_cosign', 'cosigned', 'final']).optional(),
  noteType: z.enum([
    'history_physical', 'admission_note', 'progress_note',
    'consultation_note', 'procedure_note', 'discharge_summary',
    'nursing_note', 'handover_note', 'emergency_note'
  ]).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'patient_name', 'status', 'note_type']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// ============================================================
// ENCOUNTER SCHEMAS
// ============================================================

const encounterCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterType: z.enum([
    'outpatient', 'inpatient', 'emergency', 'dialysis',
    'icu', 'theatre', 'antenatal', 'postnatal'
  ]),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  chiefComplaint: z.string().max(500).optional(),
  referralReason: z.string().max(500).optional(),
  referredToDepart: z.string().uuid().optional(),
  referredFromFacility: z.string().max(200).optional(),
});

const encounterUpdateSchema = encounterCreateSchema.partial().omit({ patientId: true });

const encounterCloseSchema = z.object({
  outcome: z.string().max(100).default('follow-up'),
});

// ADDED: `search`/`orderBy`/`orderDir`/`encounterType` — was missing
// entirely, same gap admissionSearchSchema documents. The Flutter
// Encounters screen's main list calls GET /api/encounters (via
// EncounterRepositoryImpl.searchEncounters) with these query params, but
// there was no schema validating them, so `req.validated` in
// listEncounters would have thrown before this was added.
const encounterSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  patientId: z.string().uuid().optional(),
  status: z.enum(['open', 'completed', 'cancelled', 'transferred', 'deceased']).optional(),
  encounterType: z.enum([
    'outpatient', 'inpatient', 'emergency', 'dialysis',
    'icu', 'theatre', 'antenatal', 'postnatal'
  ]).optional(),
  departmentId: z.string().uuid().optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'encounter_type', 'department_name', 'patient_name', 'status']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// Delta pull for the offline sync engine — same shape as
// admissionChangesSchema/emergencyChangesSchema. Requires the
// updated_at/version columns added by
// migrations/2026080201_encounters_offline_sync.sql.
const encounterChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ============================================================
// VITALS SCHEMAS (EXTENDED)
// ============================================================

const vitalSignsCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  temperature: z.number().min(32).max(42).optional(),
  bpSystolic: z.number().int().min(40).max(250).optional(),
  bpDiastolic: z.number().int().min(30).max(150).optional(),
  pulseRate: z.number().int().min(30).max(200).optional(),
  respiratoryRate: z.number().int().min(8).max(60).optional(),
  oxygenSaturation: z.number().min(50).max(100).optional(),
  weight: z.number().min(0.5).max(300).optional(),
  height: z.number().min(30).max(250).optional(),
  painScore: z.number().int().min(0).max(10).optional(),
  bloodGlucose: z.number().min(1).max(50).optional(),
  gcsEye: z.number().int().min(1).max(4).optional(),
  gcsVerbal: z.number().int().min(1).max(5).optional(),
  gcsMotor: z.number().int().min(1).max(6).optional(),
  earlyWarningScore: z.number().int().optional(),
  position: z.string().max(50).optional(),
  notes: z.string().max(500).optional(),
});

const vitalSignsUpdateSchema = vitalSignsCreateSchema.partial().omit({ patientId: true });

// ADDED — no list-all-vitals endpoint existed at all (only per-patient/
// per-encounter lookups), same gap encounterSearchSchema documented before
// its listEncounters endpoint was added.
const vitalsSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  patientId: z.string().uuid().optional(),
  encounterId: z.string().uuid().optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['recorded_at', 'patient_name', 'early_warning_score']).default('recorded_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// Delta pull for the offline sync engine — same shape as
// encounterChangesSchema. Requires the updated_at/version columns added
// by migrations/2026080202_vitals_offline_sync.sql.
const vitalsChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ============================================================
// LAB ORDER SCHEMAS
// ============================================================

const labOrderCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  panelId: z.string().uuid().optional(),
  testName: z.string().min(2).max(200),
  clinicalIndication: z.string().max(500).optional(),
  priority: z.enum(['routine', 'urgent', 'stat']).default('routine'),
  sampleType: z.enum(['blood', 'urine', 'stool', 'sputum', 'csf', 'swab', 'tissue', 'other']).optional(),
});

// ADDED (bugfix): PUT /api/lab/orders/:id (updateLabOrder) destructures
// `status` from req.validated, but the route never had a validate()
// middleware attached — req.validated was always undefined, so every
// call (e.g. marking a specimen collected) crashed with a TypeError
// before it could even run its own "status is required" check. Mirrors
// the same status enum the controller re-validates.
const labOrderStatusUpdateSchema = z.object({
  status: z.enum(
    ['ordered', 'specimen_collected', 'processing', 'resulted', 'verified', 'reported', 'cancelled'],
    { error: () => 'Invalid status' }
  ),
});

const labResultCreateSchema = z.object({
  orderId: z.string().uuid('Invalid order ID'),
  patientId: z.string().uuid('Invalid patient ID'),
  testName: z.string().min(2).max(200),
  resultValue: z.string().max(500).optional(),
  resultNumeric: z.number().optional(),
  unit: z.string().max(50).optional(),
  referenceRange: z.string().max(200).optional(),
  interpretation: z.string().max(500).optional(),
  isAbnormal: z.boolean().default(false),
  isCritical: z.boolean().default(false),
});

// ADDED — no list-all-orders endpoint existed (only get-by-id and
// per-patient lookups), same gap encounterSearchSchema/vitalsSearchSchema
// documented before their listX endpoints were added.
const labOrderSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  patientId: z.string().uuid().optional(),
  status: z.enum(['ordered', 'specimen_collected', 'processing', 'resulted', 'verified', 'reported', 'cancelled']).optional(),
  priority: z.enum(['routine', 'urgent', 'stat']).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'priority', 'status', 'patient_name', 'test_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// Delta pull for the offline sync engine — same shape as
// vitalsChangesSchema. Requires the updated_at/version columns added by
// migrations/2026080203_lab_orders_offline_sync.sql.
const labOrderChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ADDED — no list-all-results endpoint existed (results were only ever
// viewable nested under their order), same gap as labOrderSearchSchema
// documented above.
const labResultSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  patientId: z.string().uuid().optional(),
  orderId: z.string().uuid().optional(),
  resultStatus: z.enum(['preliminary', 'verified', 'reported', 'amended']).optional(),
  isAbnormal: z.preprocess((v) => (v === undefined ? undefined : v === 'true' || v === true), z.boolean().optional()),
  isCritical: z.preprocess((v) => (v === undefined ? undefined : v === 'true' || v === true), z.boolean().optional()),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'result_status', 'patient_name', 'test_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// ============================================================
// PRESCRIPTION SCHEMAS
// ============================================================

// FIX (prescriptions screen build-out): the controller's createPrescription
// has always destructured formulation/strength/refillsAllowed from
// req.validated, but this schema never declared them — Zod strips
// unrecognized keys by default, so every prescription ever created had
// formulation: null, strength: null, refills_allowed: 0 regardless of
// what the client actually sent.
const prescriptionCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  drugId: z.string().uuid().optional(),
  drugName: z.string().min(2).max(200),
  formulation: z.string().max(100).optional(),
  strength: z.string().max(100).optional(),
  dose: z.string().min(1).max(100),
  route: z.string().min(1).max(50),
  frequency: z.string().min(1).max(100),
  duration: z.string().max(100).optional(),
  indication: z.string().max(500).optional(),
  specialInstructions: z.string().max(500).optional(),
  quantity: z.number().int().min(1).optional(),
  refillsAllowed: z.number().int().min(0).max(12).optional(),
});

const prescriptionUpdateSchema = prescriptionCreateSchema.partial().omit({ patientId: true });

// FIX (prescriptions screen build-out): POST /:id/dispense destructured
// req.validated with no validate() middleware wired into the route at
// all, so req.validated was always undefined and every dispense request
// crashed with a 500 before reaching any dispensing logic.
const prescriptionDispenseSchema = z.object({
  quantityDispensed: z.number().int().min(1, 'Quantity dispensed must be at least 1'),
  batchNo: z.string().max(100).optional(),
  expiryDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  counsellingGiven: z.boolean().optional(),
});

// FIX (prescriptions screen build-out): same bug as dispense above —
// POST /:id/cancel destructured req.validated.reason with no validate()
// middleware on the route, crashing every cancel request with a 500.
const prescriptionCancelSchema = z.object({
  reason: z.string().max(500).optional(),
});

// Mirrors labOrderSearchSchema — backs the new GET /api/prescriptions
// dispensing-queue endpoint the Prescriptions screen's main list calls.
const prescriptionSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  patientId: z.string().uuid().optional(),
  status: z.enum(['active', 'dispensed', 'partially_dispensed', 'cancelled']).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'status', 'patient_name', 'drug_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// ADDED (offline support build-out): mirrors labOrderChangesSchema.
const prescriptionChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ============================================================
// ADMISSION SCHEMAS
// ============================================================

const admissionCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  wardId: z.string().uuid('Invalid ward ID'),
  bedId: z.string().uuid().optional(),
  // FIX: was ['elective', 'emergency', 'transfer'] only, but the Admissions
  // screen's "Admission type" filter dropdown also offers 'medical' and
  // 'surgical' — selecting either of those could never match anything
  // because no admission could ever be created with that type. The
  // `admission_type` column is free text (not a DB enum), so widening this
  // is safe.
  admissionType: z.enum(['elective', 'emergency', 'transfer', 'medical', 'surgical']).default('elective'),
  admissionDiagnosis: z.string().max(500).optional(),
  expectedDischargeDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  // Offline-sync field (Phase 3): see patientRegistrationSchema.mutationId.
  mutationId: z.string().uuid().optional(),
});

const admissionUpdateSchema = admissionCreateSchema.partial().omit({ patientId: true, wardId: true }).extend({
  // Offline-sync fields (Phase 3): see patientUpdateSchema.
  mutationId: z.string().uuid().optional(),
  baseVersion: z.coerce.number().int().min(1).optional(),
});

// ADDED: transferPatient/dischargePatient controllers both destructure
// `req.validated` (toWardId/toBedId/reason and dischargeDestination/
// dischargeCondition/notes respectively), but neither route wired a
// `validate()` middleware — so req.validated was always `undefined` and
// every single Transfer/Discharge request crashed with a 500
// ("Cannot destructure property ... of req.validated as it is undefined")
// before it ever touched the database. This is why Transfer/Discharge
// looked completely broken from the Flutter app regardless of role.
const admissionTransferSchema = z.object({
  toWardId: z.string().uuid('Invalid destination ward ID'),
  toBedId: z.string().uuid('Invalid destination bed ID').optional(),
  reason: z.string().max(500).optional(),
  // Offline-sync field, kept consistent with admissionUpdateSchema even
  // though transferPatient is currently online-only on the client.
  mutationId: z.string().uuid().optional(),
});

const admissionDischargeSchema = z.object({
  // Free text on the DB (admissions.discharge_destination/condition are
  // `text`, not enums) — validated for length/shape only, not a fixed enum,
  // so new destination/condition phrasing doesn't require a migration.
  dischargeDestination: z.string().min(1).max(100).optional(),
  dischargeCondition: z.string().min(1).max(200).optional(),
  notes: z.string().max(1000).optional(),
  mutationId: z.string().uuid().optional(),
});

const admissionChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ADDED: was entirely missing — the Flutter app's Admissions screen calls
// GET /api/admissions (via AdmissionRepositoryImpl.searchAdmissions) to
// populate its main list/search/filter view, but there was no matching
// route or schema for it at all, so that request had nowhere to go and the
// screen always rendered "No admissions found" regardless of what was in
// the database.
const admissionSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'admission_date', 'ward_name', 'patient_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  status: z.enum(['pending', 'admitted', 'transferred', 'discharged', 'deceased']).optional(),
  admissionType: z.enum(['elective', 'emergency', 'transfer', 'medical', 'surgical']).optional(),
});

// ============================================================
// IMAGING SCHEMAS
// ============================================================

const imagingRequestCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  modalityType: z.enum(['xray', 'ct', 'mri', 'ultrasound', 'fluoroscopy', 'nuclear', 'other']),
  bodyPart: z.string().min(2).max(100),
  clinicalIndication: z.string().max(500).optional(),
  priority: z.enum(['routine', 'urgent', 'stat']).default('routine'),
  isPregnant: z.boolean().optional(),
  contrastRequired: z.boolean().default(false),
  contrastAllergy: z.boolean().default(false),
  // ADDED (imaging safety build-out): lets a clinician proceed past a
  // server-side safety block (pregnancy + ionizing modality, or
  // contrast required + contrast allergy) with a documented reason —
  // see createImagingRequest. Without acknowledgeRisk=true the request
  // is rejected outright rather than silently accepted with a UI-only
  // warning.
  acknowledgeRisk: z.boolean().optional().default(false),
  riskAcknowledgmentReason: z.string().max(500).optional(),
});

// ADDED alongside listImagingRequests — same shape as vitalsSearchSchema.
const imagingRequestListSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  status: z.string().optional(),
  priority: z.enum(['routine', 'urgent', 'stat']).optional(),
  modality: z.enum(['xray', 'ct', 'mri', 'ultrasound', 'fluoroscopy', 'nuclear', 'other']).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['requested_at', 'patient_name', 'status', 'priority', 'modality']).default('requested_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

const imagingResultCreateSchema = z.object({
  requestId: z.string().uuid('Invalid request ID'),
  patientId: z.string().uuid('Invalid patient ID'),
  findings: z.string().max(2000).optional(),
  impressions: z.string().max(2000).optional(),
  recommendations: z.string().max(1000).optional(),
  isAbnormal: z.boolean().default(false),
  isCritical: z.boolean().default(false),
});

// ============================================================
// BILLING SCHEMAS
// ============================================================

// FIX (schema audit): totalAmount/invoiceNotes/paymentMethod values below
// were never checked against must_database.sql — totalAmount used to be
// client-supplied (now server-computed from invoiceItems so it can't be
// spoofed), invoiceNotes isn't a real column (dropped), and
// paymentMethod's enum ('card'/'cheque') didn't match the DB's actual
// payment_method enum (cash/mobile_money/insurance/bank_transfer/waiver/
// nhima/other) — renamed to `method` and corrected to match.
const invoiceCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  admissionId: z.string().uuid().optional(),
  invoiceItems: z.array(z.object({
    description: z.string().min(1).max(200),
    quantity: z.number().int().min(1).optional(),
    unitPrice: z.number().positive(),
    serviceDate: z.string().refine((d) => !d || !isNaN(Date.parse(d)), 'Invalid date').optional(),
  })).min(1, 'At least one invoice item is required'),
  discount: z.number().min(0).optional(),
  tax: z.number().min(0).optional(),
  payerType: z.enum(['self', 'insurance', 'nhima', 'sponsor']).default('self'),
  insuranceCompany: z.string().max(150).optional(),
  insurancePolicyNo: z.string().max(100).optional(),
  nhimaNo: z.string().max(100).optional(),
});

const invoiceSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  status: z.enum(['draft', 'issued', 'partially_paid', 'paid', 'waived', 'cancelled', 'overdue']).optional(),
  payerType: z.enum(['self', 'insurance', 'nhima', 'sponsor']).optional(),
  patientId: z.string().uuid().optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'invoice_date', 'invoice_no', 'total_amount', 'balance_due', 'status', 'patient_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

const serviceSearchSchema = z.object({
  search: z.string().max(100).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

const paymentRecordSchema = z.object({
  invoiceId: z.string().uuid('Invalid invoice ID'),
  amount: z.number().positive(),
  method: z.enum(['cash', 'mobile_money', 'insurance', 'bank_transfer', 'waiver', 'nhima', 'other']),
  referenceNo: z.string().max(100).optional(),
  mobileMoneyNetwork: z.string().max(50).optional(),
  notes: z.string().max(500).optional(),
});

// ADDED: POST /adjustments had no validate() call at all previously —
// unvalidated amount/adjustmentType went straight to the DB. Matches
// the billing_adjustment_type enum added by
// migrations/2026080901_billing_adjustments.sql.
const adjustmentCreateSchema = z.object({
  invoiceId: z.string().uuid('Invalid invoice ID'),
  adjustmentType: z.enum(['credit', 'debit', 'waiver']),
  amount: z.number().positive(),
  reason: z.string().max(500).optional(),
});

// ============================================================
// EMERGENCY SCHEMAS
// FIX: every schema here used to assume tables/columns that don't exist
// in must_database.sql at all (triage_records, escalation_records; a
// 'gender'/'phoneNumber'/'patient_type' shape for patients that doesn't
// match the real `sex`/`phone`/`category` columns; a 'red/yellow/green/
// black' triage scale when the DB's actual `triage_category` enum is
// 'immediate'/'urgent'/'less_urgent'/'non_urgent'/'deceased'). Every
// field below has been checked directly against must_database.sql's
// column list/enum values instead of assumed.
// ============================================================

// Registers ED arrivals against an EXISTING patient (patientId) or a
// brand-new/unidentified one in the same request — real EDs constantly
// receive both walk-ins with no prior record and known patients arriving
// by ambulance, and forcing every case through "search existing patient"
// first (like the admission form does) would block the unidentified-
// patient path the DB schema clearly supports (is_unidentified/temp_name
// columns on emergency_registrations exist for exactly this).
const emergencyTriageSchema = z
  .object({
    patientId: z.string().uuid('Invalid patient ID').optional(),
    isUnidentified: z.boolean().default(false),
    tempName: z.string().max(150).optional(),
    // New/identified-but-not-yet-registered patient fields — only
    // required when patientId isn't supplied and isUnidentified is false.
    firstName: z.string().min(2).max(100).optional(),
    lastName: z.string().min(2).max(100).optional(),
    dateOfBirth: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
    // Matches patients.sex (public.sex_type) — was 'male'/'female'/'other'
    // before, but the DB enum has no 'other' value and would reject it.
    sex: z.enum(['male', 'female', 'intersex', 'unknown']).optional(),
    phone: z.string().max(20).optional(),

    arrivalMode: z.enum(['walk-in', 'ambulance', 'police', 'referral', 'other']).default('walk-in'),
    presentingEmergency: z.string().min(2).max(500),
    // Matches public.triage_category exactly.
    triageCategory: z.enum(['immediate', 'urgent', 'less_urgent', 'non_urgent', 'deceased']),

    systolicBP: z.number().int().min(0).max(300).optional(),
    diastolicBP: z.number().int().min(0).max(200).optional(),
    heartRate: z.number().int().min(0).max(300).optional(),
    respiratoryRate: z.number().int().min(0).max(100).optional(),
    temperature: z.number().min(20).max(45).optional(),
    spO2: z.number().min(0).max(100).optional(),
    consciousnessLevel: z.enum(['alert', 'confused', 'unresponsive']).optional(),
    painScore: z.number().int().min(0).max(10).optional(),

    // Offline-sync field (Phase 3): see patientRegistrationSchema.mutationId.
    mutationId: z.string().uuid().optional(),
  })
  .refine(
    (data) => data.patientId || data.isUnidentified || (data.firstName && data.lastName),
    {
      message: 'Provide an existing patientId, mark isUnidentified, or supply firstName+lastName for a new patient',
      path: ['patientId'],
    }
  );

// PUT /api/emergency/triage/:id — updates the triage assessment already on
// an emergency_registrations row. Was entirely missing (see the matching
// FIX note in emergency.routes.js) so this endpoint's req.validated was
// always undefined.
const emergencyTriageUpdateSchema = z.object({
  triageCategory: z.enum(['immediate', 'urgent', 'less_urgent', 'non_urgent', 'deceased']).optional(),
  systolicBP: z.number().int().min(0).max(300).optional(),
  diastolicBP: z.number().int().min(0).max(200).optional(),
  heartRate: z.number().int().min(0).max(300).optional(),
  respiratoryRate: z.number().int().min(0).max(100).optional(),
  temperature: z.number().min(20).max(45).optional(),
  spO2: z.number().min(0).max(100).optional(),
  consciousnessLevel: z.enum(['alert', 'confused', 'unresponsive']).optional(),
  painScore: z.number().int().min(0).max(10).optional(),
  // Sets emergency_registrations.outcome/outcome_time directly (e.g.
  // 'admitted', 'discharged', 'referred', 'left_without_being_seen') —
  // exposed here rather than a separate endpoint since it's a single-column
  // disposition update, same spirit as admissionUpdateSchema.
  outcome: z.string().max(100).optional(),
  mutationId: z.string().uuid().optional(),
});

const emergencyQueueSchema = z.object({
  limit: z.coerce.number().int().min(1).max(200).default(50),
  // When true, includes registrations that already have an outcome
  // (discharged/admitted/etc.) instead of only the active queue.
  includeClosed: z.coerce.boolean().default(false),
});

// POST /api/emergency/resuscitate — matches resuscitation_records' real
// columns (patient_id/encounter_id/arrest_time/rhythm_at_arrest/
// cpr_started/led_by), not the invented triage_id/resuscitationTeam/
// cprStartTime/status shape the old schema had.
const resuscitationCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  emergencyRegistrationId: z.string().uuid().optional(),
  arrestTime: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  rhythmAtArrest: z.string().max(100).optional(),
  cprStarted: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  notes: z.string().max(2000).optional(),
  mutationId: z.string().uuid().optional(),
});

// PUT /api/emergency/resuscitate/:id — records the outcome of a
// resuscitation already in progress (ROSC time, medications, defib count,
// duration). Didn't exist before at all — a resuscitation could be
// started but never completed/documented.
const resuscitationUpdateSchema = z.object({
  roscTime: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  outcome: z.enum(['rosc_achieved', 'deceased', 'transferred_to_icu', 'ongoing']).optional(),
  medicationsGiven: z.string().max(1000).optional(),
  defibrillationCount: z.number().int().min(0).max(50).optional(),
  totalCprDurationMins: z.number().int().min(0).max(600).optional(),
  notes: z.string().max(2000).optional(),
  mutationId: z.string().uuid().optional(),
});

// POST /api/emergency/escalate — there's no escalation_records table in
// must_database.sql, so this now records the disposition directly on
// emergency_registrations (outcome/outcome_time) plus an audit log entry,
// instead of inserting into a table that never existed. Creating the
// actual ICU/HDU bed admission itself is a separate, deliberate action via
// the Admissions screen (ward/bed/diagnosis need picking there) — this
// just flags the referral and closes out the ED encounter.
// GET /api/emergency/changes — delta-sync pull, same shape as
// admissionChangesSchema. Requires the updated_at/version columns added by
// migrations/2026071601_emergency_offline_sync.sql.
const emergencyChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const emergencyEscalationSchema = z.object({
  emergencyRegistrationId: z.string().uuid('Invalid emergency registration ID'),
  escalationType: z.enum(['icu', 'hdu', 'theatre', 'specialist_referral']),
  reason: z.string().min(2).max(500),
  mutationId: z.string().uuid().optional(),
});

// ============================================================
// THEATRE SCHEMAS
//
// FIX (theatre screen build-out): these previously described a
// theatre_room_id / theatre_rooms join, procedure_category,
// priority_level, preOpChecklist-as-a-single-flag, anesthetistId, and a
// post-op-diagnosis/follow_up/closed_at close step — NONE of which exist
// on the real `theatre_bookings` table (see migrations/must_database.sql).
// The real table has: theatre_no (plain text, no theatre_rooms table),
// urgency (single field, not category+priority), five discrete pre-op
// safety-checklist booleans (pre_op_checklist_done, consent_obtained,
// fasting_confirmed, allergy_checked, site_marked), anaesthetist_id
// (British spelling — matches the DB column and profiles role name),
// and status/cancellation_reason for closing out a case (no separate
// "close" endpoint/columns). Rewritten to match the real schema, and a
// search schema + update schema added since neither existed.
// ============================================================

const theatreBookingSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  admissionId: z.string().uuid().optional(),
  procedureName: z.string().min(2).max(200),
  icdProcedureCode: z.string().max(50).optional(),
  theatreNo: z.string().min(1).max(50),
  scheduledDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format'),
  scheduledTime: z.string().regex(/^\d{2}:\d{2}$/, 'Invalid time format'),
  durationMinutes: z.number().int().min(15).max(1440).optional(),
  urgency: z.enum(['elective', 'urgent', 'emergency']).default('elective'),
  surgeonId: z.string().uuid().optional(),
  anaesthetistId: z.string().uuid().optional(),
  scrubNurseId: z.string().uuid().optional(),
  preOpChecklistDone: z.boolean().default(false),
  consentObtained: z.boolean().default(false),
  fastingConfirmed: z.boolean().default(false),
  allergyChecked: z.boolean().default(false),
  siteMarked: z.boolean().default(false),
  mutationId: z.string().uuid().optional(),
});

// PUT /api/theatre/bookings/:id — reschedule, assign staff, complete the
// pre-op checklist, or transition status (including cancel, which is why
// cancellationReason is here rather than a separate endpoint).
const theatreBookingUpdateSchema = z.object({
  theatreNo: z.string().min(1).max(50).optional(),
  scheduledDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  scheduledTime: z.string().regex(/^\d{2}:\d{2}$/, 'Invalid time format').optional(),
  durationMinutes: z.number().int().min(15).max(1440).optional(),
  urgency: z.enum(['elective', 'urgent', 'emergency']).optional(),
  surgeonId: z.string().uuid().optional(),
  anaesthetistId: z.string().uuid().optional(),
  scrubNurseId: z.string().uuid().optional(),
  preOpChecklistDone: z.boolean().optional(),
  consentObtained: z.boolean().optional(),
  fastingConfirmed: z.boolean().optional(),
  allergyChecked: z.boolean().optional(),
  siteMarked: z.boolean().optional(),
  status: z.enum(['booked', 'in_progress', 'completed', 'cancelled']).optional(),
  cancellationReason: z.string().max(500).optional(),
});

const theatreSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'scheduled_date', 'procedure_name', 'theatre_no']).default('scheduled_date'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  status: z.enum(['booked', 'in_progress', 'completed', 'cancelled']).optional(),
  urgency: z.enum(['elective', 'urgent', 'emergency']).optional(),
});

// FIX: the /close route previously had no `validate()` middleware at all,
// so closeTheatreCase's `req.validated` destructure would throw on every
// call (TypeError: Cannot destructure property of undefined). Added here
// and wired into theatre.routes.js.
const theatreCloseSchema = z.object({
  bookingId: z.string().uuid('Invalid booking ID'),
  followUpNotes: z.string().max(1000).optional(),
});

const procedureNoteSchema = z.object({
  bookingId: z.string().uuid('Invalid booking ID'),
  incisionType: z.string().max(100).optional(),
  findings: z.string().max(2000),
  procedurePerformed: z.string().max(2000),
  complications: z.string().max(1000).optional(),
  estimatedBloodLoss: z.number().int().nonnegative().optional(),
  swabsCount: z.number().int().nonnegative(),
  instrumentsCount: z.number().int().nonnegative(),
  closureType: z.string().max(100).optional(),
  postOpInstructions: z.string().max(1000).optional(),
});

// FIX: field names/enum brought in line with the real `anaesthesia_records`
// table (asa_grade, airway_assessment, type_of_anaesthesia, induction_agents,
// maintenance_agents, intraoperative_events, reversal_agents, extubation_time,
// recovery_room_notes, post_op_pain_score, nausea_vomiting) — previously this
// described a completely different set of columns (anesthesia_type,
// induction_agent, maintenance_agent, airway_management, pre_op_assessment,
// total_duration) that don't exist on that table.
const anesthesiaSchema = z.object({
  bookingId: z.string().uuid('Invalid booking ID'),
  asaGrade: z.string().max(20).optional(),
  airwayAssessment: z.string().max(500).optional(),
  typeOfAnaesthesia: z.enum(['general', 'regional', 'local', 'monitored']),
  inductionAgents: z.string().max(200).optional(),
  maintenanceAgents: z.string().max(200).optional(),
  intraoperativeEvents: z.string().max(2000).optional(),
  reversalAgents: z.string().max(200).optional(),
  extubationTime: z.string().refine((v) => !isNaN(Date.parse(v)), 'Invalid datetime format').optional(),
  recoveryRoomNotes: z.string().max(1000).optional(),
  postOpPainScore: z.number().int().min(0).max(10).optional(),
  nauseaVomiting: z.boolean().default(false),
});

// ============================================================
// NURSING SCHEMAS
// ============================================================

const nursingAssessmentSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  assessmentType: z.enum(['initial', 'follow_up', 'discharge', 'screening']).default('initial'),
  data: z.object({
    consciousnessLevel: z.string().optional(),
    mobilityStatus: z.string().optional(),
    nutritionalStatus: z.string().optional(),
    skinIntegrity: z.string().optional(),
    painLevel: z.number().int().min(0).max(10).optional(),
    notes: z.string().max(2000).optional(),
  }).optional(),
});

const carePlanSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  diagnosis: z.string().max(500).optional(),
  interventions: z.string().max(2000),
  expectedOutcomes: z.string().max(1000),
  status: z.enum(['active', 'completed', 'on_hold', 'cancelled']).default('active'),
  reviewDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
});

const woundCareSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  woundLocation: z.string().max(200),
  woundType: z.enum(['surgical', 'pressure', 'diabetic', 'traumatic', 'burn', 'other']),
  woundSize: z.object({
    length: z.number().positive().optional(),
    width: z.number().positive().optional(),
    depth: z.number().positive().optional(),
  }).optional(),
  woundColor: z.string().max(100).optional(),
  drainage: z.string().max(200).optional(),
  painScore: z.number().int().min(0).max(10).optional(),
  treatmentProvided: z.string().max(1000),
  nextReviewDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
});

const marSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  prescriptionId: z.string().uuid().optional(),
  drugName: z.string().min(2).max(200),
  dose: z.string().min(1).max(50),
  route: z.enum(['oral', 'iv', 'im', 'subcutaneous', 'topical', 'inhalation', 'rectal', 'other']),
  timeAdministered: z.string().datetime('Invalid datetime format'),
  administeredBy: z.string().uuid().optional(),
  notes: z.string().max(500).optional(),
});

// ADDED alongside listAllNursingRecords — unified cross-patient,
// cross-record-type feed backing the Nursing screen's single table.
const nursingListSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  recordType: z.enum(['assessment', 'care_plan', 'wound_care', 'mar']).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
});

// ============================================================
// PHARMACY SCHEMAS
// ============================================================

const checkDrugAllergiesSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  drugName: z.string().min(2).max(200).optional(),
  drugId: z.string().uuid().optional(),
});

const stockAdjustmentSchema = z.object({
  drugId: z.string().uuid('Invalid drug ID'),
  locationId: z.string().uuid('Invalid location ID'),
  adjustmentQuantity: z.number().int(),
  reason: z.enum(['stock_correction', 'damage', 'expiry', 'usage', 'received', 'adjustment']),
  notes: z.string().max(500).optional(),
});

// ADDED (pharmacy screen build-out): backs the GET /api/pharmacy/stock-items
// list endpoint the Pharmacy screen's main table calls. Mirrors
// prescriptionSearchSchema's shape (search/page/limit/orderBy/orderDir)
// with pharmacy-specific filters instead of status.
const stockItemSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['item_name', 'quantity_in_stock', 'expiry_date', 'updated_at', 'unit_cost']).default('item_name'),
  orderDir: z.enum(['asc', 'desc']).default('asc'),
  locationId: z.string().uuid().optional(),
  itemType: z.enum(['drug', 'consumable', 'equipment']).optional(),
  lowStock: z.coerce.boolean().optional(),
  expired: z.coerce.boolean().optional(),
});

const stockItemCreateSchema = z.object({
  locationId: z.string().uuid('Invalid location ID').optional(),
  drugId: z.string().uuid().optional(),
  itemName: z.string().min(2, 'Item name is required').max(200),
  itemType: z.enum(['drug', 'consumable', 'equipment']).default('drug'),
  batchNo: z.string().max(100).optional(),
  expiryDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid expiry date').optional(),
  quantityInStock: z.number().min(0).default(0),
  reorderLevel: z.number().min(0).optional(),
  unit: z.string().max(50).optional(),
  unitCost: z.number().min(0).optional(),
  supplier: z.string().max(200).optional(),
  receivedDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid received date').optional(),
});

// Deliberately NOT `stockItemCreateSchema.partial()` — itemType carries a
// `.default('drug')` on the create schema, and .partial() only wraps each
// field in .optional() around the existing type. A ZodDefault still fires
// on an absent key even when wrapped in .optional(), so a partial() of the
// create schema would silently reset itemType to 'drug' on every edit that
// didn't touch it. Defined as its own schema with no defaults instead.
const stockItemUpdateSchema = z.object({
  locationId: z.string().uuid('Invalid location ID').optional(),
  drugId: z.string().uuid().optional(),
  itemName: z.string().min(2).max(200).optional(),
  itemType: z.enum(['drug', 'consumable', 'equipment']).optional(),
  batchNo: z.string().max(100).optional(),
  expiryDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid expiry date').optional(),
  quantityInStock: z.number().min(0).optional(),
  reorderLevel: z.number().min(0).optional(),
  unit: z.string().max(50).optional(),
  unitCost: z.number().min(0).optional(),
  supplier: z.string().max(200).optional(),
  receivedDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid received date').optional(),
});

// ============================================================
// DIALYSIS SCHEMAS
// ============================================================

// FIX: this schema previously used fields (nephrologyNotes, vascularAccess,
// vascularAccessSite, fluidRestriction, dietaryRestrictions) that don't
// match any column on the real `dialysis_patients` table (see
// must_database.sql — the table has ckd_stage/dialysis_start_date/
// access_type/access_site/target_weight_kg/dialysis_frequency/is_active).
// The controller's insert also hardcoded a default of 'stage_5' for
// ckd_stage, which isn't a valid value of the public.ckd_stage enum
// ('1'|'2'|'3a'|'3b'|'4'|'5'|'5d') — every registration would have failed
// at the database. Rewritten to match the actual schema so registration
// (used by the new Dialysis screen's "New patient" action) actually works.
const dialysisPatientRegistrationSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  ckdStage: z.enum(['1', '2', '3a', '3b', '4', '5', '5d']).default('5'),
  dialysisStartDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  accessType: z.enum(['avf', 'avg', 'tunnelled_line', 'temporary_catheter', 'pd_catheter']).optional(),
  accessSite: z.string().max(100).optional(),
  targetWeightKg: z.number().positive().max(500).optional(),
  dialysisFrequency: z.string().max(100).optional(),
});

// Used by both the update endpoint and the registration endpoint's optional
// fields — kept as a distinct partial schema so PUT doesn't require every
// field to be resent.
const dialysisPatientUpdateSchema = z.object({
  ckdStage: z.enum(['1', '2', '3a', '3b', '4', '5', '5d']).optional(),
  dialysisStartDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  accessType: z.enum(['avf', 'avg', 'tunnelled_line', 'temporary_catheter', 'pd_catheter']).optional(),
  accessSite: z.string().max(100).optional(),
  targetWeightKg: z.number().positive().max(500).optional(),
  dialysisFrequency: z.string().max(100).optional(),
});

// ADDED: the Dialysis screen's main list (search/filter/sort/paginate,
// mirroring PatientsScreen/AdmissionsScreen) calls GET /api/dialysis/patients
// with these query params — there was no schema validating them and no list
// endpoint at all.
const dialysisPatientSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length < 2 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(2).max(100).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'dialysis_start_date', 'ckd_stage', 'patient_name']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  ckdStage: z.enum(['1', '2', '3a', '3b', '4', '5', '5d']).optional(),
  accessType: z.enum(['avf', 'avg', 'tunnelled_line', 'temporary_catheter', 'pd_catheter']).optional(),
  isActive: z.coerce.boolean().optional(),
});

// ADDED: the dialysis_patients table has no `status` text column (only a
// boolean `is_active`) — this replaces the old free-text status enum body
// that didn't map to any real column.
const dialysisPatientStatusSchema = z.object({
  isActive: z.boolean(),
});

const dialysisSessionSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  sessionDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format'),
  sessionTime: z.string().regex(/^\d{2}:\d{2}$/, 'Invalid time format'),
  durationMinutes: z.number().int().min(60).max(300),
  flowRate: z.number().positive().optional(),
  bloodPressurePre: z.object({
    systolic: z.number().int().optional(),
    diastolic: z.number().int().optional(),
  }).optional(),
  bloodPressurePost: z.object({
    systolic: z.number().int().optional(),
    diastolic: z.number().int().optional(),
  }).optional(),
  weight: z.number().positive().optional(),
  weightGain: z.number().optional(),
  complications: z.string().max(500).optional(),
  nurseNotes: z.string().max(1000).optional(),
});

const dialysisPrescriptionSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  dialysateType: z.enum(['standard', 'low_sodium', 'low_potassium', 'custom']).optional(),
  dialysateFlow: z.number().positive().optional(),
  bloodFlow: z.number().positive().optional(),
  durationMinutes: z.number().int().min(60).max(300),
  frequencyPerWeek: z.number().int().min(1).max(7),
  anticoagulation: z.string().max(200).optional(),
  notes: z.string().max(1000).optional(),
});

// ============================================================
// ICU SCHEMAS
// ============================================================

// ============================================================
// ICU SCHEMAS
// FIX: rewritten to match icu_admissions/icu_observations/
// infusion_records' real columns. The previous schemas (patientId +
// admissionDiagnosis/admissionReason/severity/gcsScore/allocatedBed for
// admission; patientId + observationType/observations{} for observations;
// patientId + infusionType/infusionAgent/volume/unit for infusions) shared
// almost no field names with what icu.controller.js actually destructured
// from req.validated (unitType/acuityLevel/indication;
// icuAdmissionId/observationData; icuAdmissionId/drugName/concentration/
// rate/route) — so every one of those fields came back `undefined` after
// validation and the controller's own required-field checks always threw,
// regardless of what was actually sent.
// ============================================================

const icuAdmissionSchema = z.object({
  // icu_admissions.admission_id (NOT NULL in practice, though the column
  // itself allows null) — an ICU stay extends an existing ward admission
  // rather than being a parallel admission workflow; ward/bed assignment
  // is already handled by the Admissions module via this link, so ICU
  // doesn't need (and this schema doesn't have) its own bed fields.
  admissionId: z.string().uuid('Invalid admission ID'),
  patientId: z.string().uuid('Invalid patient ID'),
  icuType: z.enum(['icu', 'hdu']).default('icu'),
  admissionReason: z.string().min(2).max(1000),
  apacheScore: z.number().int().min(0).max(71).optional(),
  sofaScore: z.number().int().min(0).max(24).optional(),
  ventilated: z.boolean().default(false),
  ventilationMode: z.string().max(100).optional(),
  fio2: z.number().min(21).max(100).optional(),
  peep: z.number().min(0).max(30).optional(),
  onVasopressors: z.boolean().default(false),
  vasopressorDetails: z.string().max(500).optional(),
  onRenalSupport: z.boolean().default(false),
  renalSupportDetails: z.string().max(500).optional(),
  sedationScore: z.string().max(100).optional(),
  sepsisAlert: z.boolean().default(false),
  // Offline-sync field (Phase 3): see patientRegistrationSchema.mutationId.
  mutationId: z.string().uuid().optional(),
});

// GET /api/icu/admissions/changes — delta-sync pull for the ICU census,
// same shape as admissionChangesSchema/emergencyChangesSchema. Requires
// migrations/2026072001_icu_offline_sync.sql.
const icuAdmissionChangesSchema = z.object({
  since: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp').optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const icuObservationSchema = z.object({
  icuAdmissionId: z.string().uuid('Invalid ICU admission ID'),
  temperature: z.number().min(25).max(45).optional(),
  bpSystolic: z.number().int().min(0).max(300).optional(),
  bpDiastolic: z.number().int().min(0).max(200).optional(),
  meanArterialPressure: z.number().int().min(0).max(250).optional(),
  heartRate: z.number().int().min(0).max(300).optional(),
  respiratoryRate: z.number().int().min(0).max(100).optional(),
  spo2: z.number().min(0).max(100).optional(),
  etco2: z.number().min(0).max(100).optional(),
  gcsTotal: z.number().int().min(3).max(15).optional(),
  // Matches icu_observations_rass_score_check exactly.
  rassScore: z.number().int().min(-5).max(4).optional(),
  pupilLeft: z.string().max(50).optional(),
  pupilRight: z.string().max(50).optional(),
  urineOutputMlHr: z.number().min(0).optional(),
  cvp: z.number().int().optional(),
  icp: z.number().int().optional(),
  notes: z.string().max(1000).optional(),
  mutationId: z.string().uuid().optional(),
});

// GET /api/icu/observations/changes — delta-sync pull across all
// admissions (as opposed to GET /icu/observations/:admissionId, which is
// scoped to one admission and used for the on-screen flowsheet).
const icuObservationChangesSchema = z.object({
  since: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp').optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const infusionSchema = z.object({
  // infusion_records.admission_id references the general `admissions`
  // table (same as icu_admissions.admission_id) — infusions aren't
  // ICU-exclusive on this schema, so this deliberately isn't
  // icuAdmissionId.
  admissionId: z.string().uuid('Invalid admission ID'),
  patientId: z.string().uuid('Invalid patient ID'),
  drugName: z.string().min(1).max(200),
  concentration: z.string().max(100).optional(),
  rateMlHr: z.number().nonnegative().optional(),
  totalVolumeMl: z.number().nonnegative().optional(),
  route: z.string().max(50).default('IV'),
  reason: z.string().max(500).optional(),
  mutationId: z.string().uuid().optional(),
});

const infusionStopSchema = z.object({
  reason: z.string().max(500).optional(),
  mutationId: z.string().uuid().optional(),
});

// GET /api/icu/infusions/changes — delta-sync pull across all admissions.
const infusionChangesSchema = z.object({
  since: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp').optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

const icuDischargeSchema = z.object({
  icuAdmissionId: z.string().uuid('Invalid ICU admission ID'),
  // Free text on the DB (discharge_destination is `text`, not an enum).
  dischargeDestination: z.string().max(100).optional(),
  mutationId: z.string().uuid().optional(),
});

// ============================================================
// QUEUE SCHEMAS
// ============================================================

// FIX: appointmentId is required for queue check-in (controller requires it and crashes without it)
// departmentId is optional (can be inferred from appointment)
const queueCheckInSchema = z.object({
  appointmentId: z.string().uuid('Invalid appointment ID'),
  departmentId: z.string().uuid('Invalid department ID').optional(),
  notes: z.string().max(500).optional(),
  // Offline-sync field (Phase 3): idempotent replay, same reasoning as
  // patientRegistrationSchema.mutationId.
  mutationId: z.string().uuid().optional(),
});

const queueStatusUpdateSchema = z.object({
  status: z.enum(['waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked']),
  notes: z.string().max(500).optional(),
  // Offline-sync fields (Phase 3) — see patientUpdateSchema for the
  // identical pattern. baseVersion is the queue_entries.version the
  // client last saw before queuing this status change offline.
  mutationId: z.string().uuid().optional(),
  baseVersion: z.coerce.number().int().min(1).optional(),
});

const queueChangesSchema = z.object({
  since: z
    .string()
    .refine((date) => !isNaN(Date.parse(date)), 'Invalid since timestamp')
    .optional(),
  cursor: z.string().uuid().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

// ============================================================
// INTEROPERABILITY SCHEMAS
// ============================================================

// FIX: this schema previously validated reportType/reportingPeriod/
// reportData, but generateMoHReport (interop.controller.js) has only ever
// read req.validated.fromDate/toDate/facilityId - the mismatch meant
// fromDate/toDate were always undefined and the controller's own
// `if (!fromDate || !toDate) throw new AppError(...)` fired on every single
// request, so MoH report generation was 100% broken. Aligned the schema to
// what the controller actually consumes.
const mohReportSchema = z.object({
  fromDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid fromDate format'),
  toDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid toDate format'),
  facilityId: z.string().uuid('Invalid facility ID').optional(),
  query: z.string().max(200).optional(),
  notes: z.string().max(2000).optional(),
});

const patientMovementSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  movementType: z.enum(['admission', 'transfer', 'discharge', 'readmission']),
  fromFacility: z.string().max(200).optional(),
  toFacility: z.string().max(200).optional(),
  reason: z.string().max(500).optional(),
  timestamp: z.string().datetime('Invalid datetime format').optional(),
});

// ADDED: backs the interoperability screen's full CRUD (list/create/update)
// over the new interop_exports table - same shape/conventions as
// stockItemSearchSchema/stockItemCreateSchema/stockItemUpdateSchema above.
const interopExportSearchSchema = z.object({
  search: z.preprocess(
    (value) => {
      if (typeof value === 'string') {
        const trimmed = value.trim();
        return trimmed.length === 0 ? undefined : trimmed;
      }
      return value;
    },
    z.string().min(1).max(200).optional()
  ),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['type', 'status', 'created_at', 'updated_at']).default('created_at'),
  orderDir: z.enum(['asc', 'desc']).default('desc'),
  type: z.enum(['moh', 'hl7', 'fhir']).optional(),
  status: z.enum(['pending', 'completed', 'failed']).optional(),
});

const interopExportCreateSchema = z.object({
  type: z.enum(['moh', 'hl7', 'fhir'], { error: () => 'type must be moh, hl7, or fhir' }),
  status: z.enum(['pending', 'completed', 'failed']).default('completed'),
  notes: z.string().max(2000).optional(),
  query: z.string().max(200).optional(),
  patientId: z.string().uuid('Invalid patient ID').optional(),
});

const interopExportUpdateSchema = z.object({
  status: z.enum(['pending', 'completed', 'failed']).optional(),
  notes: z.string().max(2000).optional(),
  query: z.string().max(200).optional(),
}).refine((data) => Object.keys(data).length > 0, {
  message: 'At least one field (status, notes, query) must be provided',
});

// FIX: exportHL7 (interop.controller.js) previously had no validate()
// middleware wired up at all in interop.routes.js, so req.validated was
// always undefined and the handler's destructure threw a 500 on every
// call. patientId is optional here because the interoperability screen's
// generic "Export HL7" button isn't scoped to one patient - see the
// controller for how the no-patientId case is now handled.
const hl7ExportSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID').optional(),
  query: z.string().max(200).optional(),
});

// ============================================================
// INCIDENTS SCHEMAS
// ============================================================

// FIX (incidents screen build-out): this schema previously had a totally
// different shape (departmentId required, actionsTaken/reportedBy/
// immediateSuperviso fields, a generic low/medium/high/critical severity
// scale) than what incidents.controller.js's reportIncident actually
// reads and inserts (patientId, encounterId, incidentDate, incidentType,
// description, immediateAction, severity on the clinical-harm scale).
// Aligned to the controller's own validTypes/validSeverities lists so
// the two stay in lockstep. Also — incidents.routes.js never actually
// ran validate(incidentSchema) on the POST route, so this schema was
// dead code and req.validated was always undefined; that's fixed in
// incidents.routes.js alongside this.
const incidentSchema = z.object({
  patientId: z.string().uuid().optional(),
  encounterId: z.string().uuid().optional(),
  incidentDate: z.string().datetime('Invalid datetime format').optional(),
  incidentType: z.enum([
    'medication_error',
    'fall',
    'procedure_complication',
    'equipment',
    'near_miss',
    'patient_safety',
    'infection_control',
    'other',
  ]),
  description: z.string().min(1, 'Description is required').max(2000),
  immediateAction: z.string().max(1000).optional(),
  severity: z.enum(['near_miss', 'no_harm', 'minor', 'moderate', 'severe', 'death']).default('no_harm'),
});

// ADDED (incidents screen build-out): PUT /api/incidents/:id/review had no
// validate() middleware at all, so req.validated was undefined and the
// destructure in reviewIncident crashed unconditionally.
const incidentReviewSchema = z.object({
  status: z.enum(['reported', 'under_review', 'resolved', 'closed']).optional(),
  reviewNotes: z.string().max(2000).optional(),
  rootCause: z.string().max(2000).optional(),
  correctiveAction: z.string().max(2000).optional(),
});

// ADDED (incidents screen build-out): same missing-validate() bug as
// incidentReviewSchema above, on PUT /api/incidents/:id/close.
const incidentCloseSchema = z.object({
  resolutionNotes: z.string().max(2000).optional(),
  correctiveActions: z.string().max(2000).optional(),
});

// ============================================================
// PAGINATION SCHEMA
// ============================================================

const paginationSchema = z.object({
  page: z.coerce.number().int().positive().default(1).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20).optional(),
  offset: z.number().int().nonnegative().optional(),
});

// ============================================================
// Validation Middleware
// ============================================================

const validate = (schema) => {
  return (req, res, next) => {
    try {
      const data = schema.parse({
        ...req.body,
        ...req.params,
        ...req.query,
      });
      req.validated = data;
      next();
    } catch (error) {
      // FIX (Zod v4): same root cause as patients.controller.js's CSV
      // import crash — this project is on Zod v4, which dropped the v3
      // `.errors` alias on ZodError (only `.issues` remains). That made
      // `error.errors` always undefined here, so this branch never ran
      // for ANY validate()-guarded route in the app: every failed
      // request-body validation was falling through to next(error) and
      // coming back as a generic 500 "unexpected error" instead of the
      // intended 400 VALIDATION_ERROR with field-level details.
      if (error instanceof z.ZodError && error.issues) {
        const errors = error.issues.map(err => ({
          field: err.path.join('.') || 'unknown',
          message: err.message,
        }));
        return res.status(400).json({
          success: false,
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Validation failed',
            details: errors,
          },
        });
      }
      // Pass other errors to error handler
      next(error);
    }
  };
};

// ── MFA schemas ──────────────────────────────────────────────────────────
// ADDED (2FA build-out) — these routes previously had no validate()
// middleware wired in at all, so req.validated was always undefined and
// every one of these endpoints crashed before reaching any real logic.
const mfaVerifySchema = z.object({
  totpToken: z.string().regex(/^\d{6}$/, 'Code must be 6 digits'),
});

const mfaValidateSchema = z.object({
  mfaPendingToken: z.string().min(1, 'mfaPendingToken is required'),
  totpToken: z.string().regex(/^\d{6}$/).optional(),
  backupCode: z.string().min(1).optional(),
}).refine((data) => data.totpToken || data.backupCode, {
  message: 'Provide either totpToken or backupCode',
});

const mfaDisableSchema = z.object({
  password: z.string().min(1, 'Password is required to disable MFA'),
});

// ============================================================
// FORGOT PASSWORD (email OTP) SCHEMAS
// ADDED: backs the new self-service "forgot password" flow — verified the
// same way login's MFA step verifies a code (see mfaValidateSchema above).
// ============================================================

const forgotPasswordSchema = z.object({
  email: z.string('Email is required').email('Invalid email format').toLowerCase(),
});

const verifyForgotPasswordOtpSchema = z.object({
  email: z.string('Email is required').email('Invalid email format').toLowerCase(),
  otp: z.string().regex(/^\d{6}$/, 'Code must be 6 digits'),
});

const resetPasswordWithOtpSchema = z.object({
  resetToken: z.string().min(1, 'resetToken is required'),
  newPassword: z
    .string('New password is required')
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
    .regex(/[0-9]/, 'Password must contain at least one number')
    .regex(/[^A-Za-z0-9]/, 'Password must contain at least one special character'),
  confirmPassword: z.string('Password confirmation required'),
}).refine((data) => data.newPassword === data.confirmPassword, {
  message: 'Passwords do not match',
  path: ['confirmPassword'],
});

// ============================================================
// MESSAGES SCHEMAS
// ADDED (internal messaging feature): backs POST /api/messages/* —
// direct/group conversations any authenticated staff member can start,
// plus admin broadcasts. See messages.controller.js.
// ============================================================

const messageDirectorySchema = z.object({
  search: z.string().trim().max(120).optional(),
  role: z.string().optional(),
  limit: z.coerce.number().int().min(1).max(200).optional(),
});

const messageConversationCreateSchema = z
  .object({
    type: z.enum(['direct', 'group']).default('direct'),
    participantIds: z
      .array(z.string().uuid('Each participant id must be a valid id'))
      .min(1, 'Select at least one other person to message'),
    title: z.string().trim().min(1).max(120).optional(),
  })
  .refine((data) => data.type !== 'direct' || data.participantIds.length === 1, {
    message: 'A direct message needs exactly one other participant',
    path: ['participantIds'],
  })
  .refine((data) => data.type !== 'group' || data.participantIds.length >= 2, {
    message: 'A group conversation needs at least two other participants',
    path: ['participantIds'],
  })
  .refine((data) => data.type !== 'group' || !!data.title, {
    message: 'A group conversation needs a title',
    path: ['title'],
  });

const messageConversationParticipantsAddSchema = z.object({
  participantIds: z.array(z.string().uuid()).min(1, 'Select at least one person to add'),
});

const messageSendSchema = z.object({
  body: z
    .string('Message cannot be empty')
    .trim()
    .min(1, 'Message cannot be empty')
    .max(4000, 'Message is too long (4000 characters max)'),
});

const messageListQuerySchema = z.object({
  page: z.coerce.number().int().positive().optional(),
  limit: z.coerce.number().int().min(1).max(100).optional(),
});

const messageBroadcastAudienceSchema = z
  .object({
    type: z.enum(['all', 'roles', 'department']),
    roles: z.array(z.string()).optional(),
    departmentId: z.string().uuid().optional(),
  })
  .refine((data) => data.type !== 'roles' || (data.roles && data.roles.length > 0), {
    message: 'Select at least one role',
    path: ['roles'],
  })
  .refine((data) => data.type !== 'department' || !!data.departmentId, {
    message: 'Select a department',
    path: ['departmentId'],
  });

const messageBroadcastCreateSchema = z.object({
  audience: messageBroadcastAudienceSchema,
  title: z.string().trim().min(1, 'Title is required').max(150, 'Title is too long'),
  body: z
    .string('Message cannot be empty')
    .trim()
    .min(1, 'Message cannot be empty')
    .max(4000, 'Message is too long (4000 characters max)'),
});

module.exports = {
  // Auth schemas
  loginSchema,
  refreshTokenSchema,
  changePasswordSchema,
  // Patient schemas
  patientRegistrationSchema,
  patientSearchSchema,
  patientUpdateSchema,
  patientChangesSchema,
  patientMergeSchema,
  patientConsentCreateSchema,
  patientConsentUpdateSchema,
  allergyCreateSchema,
  clinicalNoteCreateSchema,
  clinicalNoteUpdateSchema,
  clinicalNoteListSchema,
  clinicalNoteCommentSchema,
  clinicalNoteCosignSchema,
  // Encounter schemas
  encounterCreateSchema,
  encounterUpdateSchema,
  encounterCloseSchema,
  encounterSearchSchema,
  encounterChangesSchema,
  // Vitals
  vitalSignsCreateSchema,
  vitalSignsUpdateSchema,
  vitalsSearchSchema,
  vitalsChangesSchema,
  // Lab schemas
  labOrderCreateSchema,
  labOrderStatusUpdateSchema,
  labResultCreateSchema,
  labOrderSearchSchema,
  labResultSearchSchema,
  labOrderChangesSchema,
  // Prescription schemas
  prescriptionCreateSchema,
  prescriptionUpdateSchema,
  prescriptionDispenseSchema,
  prescriptionCancelSchema,
  prescriptionSearchSchema,
  prescriptionChangesSchema,
  // Admission schemas
  admissionCreateSchema,
  admissionUpdateSchema,
  admissionSearchSchema,
  admissionChangesSchema,
  admissionTransferSchema,
  admissionDischargeSchema,
  // Imaging schemas
  imagingRequestCreateSchema,
  imagingRequestListSchema,
  imagingResultCreateSchema,
  // Appointment schemas
  appointmentCreateSchema,
  appointmentUpdateSchema,
  appointmentSearchSchema,
  appointmentChangesSchema,
  appointmentActionSchema,
  appointmentCancelSchema,
  appointmentIdParamSchema,
  patientIdParamSchema,
  clinicIdParamSchema,
  // Admin / user management schemas
  userCreateSchema,
  userUpdateSchema,
  userRoleUpdateSchema,
  userListQuerySchema,
  userPasswordResetSchema,
  profileUpdateSchema,
  systemConfigUpdateSchema,
  // Billing schemas
  invoiceCreateSchema,
  invoiceSearchSchema,
  serviceSearchSchema,
  paymentRecordSchema,
  adjustmentCreateSchema,
  // Emergency schemas
  emergencyTriageSchema,
  emergencyTriageUpdateSchema,
  emergencyQueueSchema,
  emergencyChangesSchema,
  resuscitationCreateSchema,
  resuscitationUpdateSchema,
  emergencyEscalationSchema,
  // Theatre schemas
  theatreBookingSchema,
  theatreBookingUpdateSchema,
  theatreSearchSchema,
  theatreCloseSchema,
  procedureNoteSchema,
  anesthesiaSchema,
  // Nursing schemas
  nursingAssessmentSchema,
  carePlanSchema,
  woundCareSchema,
  marSchema,
  nursingListSchema,
  // Pharmacy schemas
  checkDrugAllergiesSchema,
  stockAdjustmentSchema,
  stockItemSearchSchema,
  stockItemCreateSchema,
  stockItemUpdateSchema,
  // Dialysis schemas
  dialysisPatientRegistrationSchema,
  dialysisPatientUpdateSchema,
  dialysisPatientSearchSchema,
  dialysisPatientStatusSchema,
  dialysisSessionSchema,
  // Messages schemas
  messageDirectorySchema,
  messageConversationCreateSchema,
  messageConversationParticipantsAddSchema,
  messageSendSchema,
  messageListQuerySchema,
  messageBroadcastCreateSchema,
  dialysisPrescriptionSchema,
  // ICU schemas
  icuAdmissionSchema,
  icuAdmissionChangesSchema,
  icuObservationSchema,
  icuObservationChangesSchema,
  infusionSchema,
  infusionStopSchema,
  infusionChangesSchema,
  icuDischargeSchema,
  // Queue schemas
  queueCheckInSchema,
  queueStatusUpdateSchema,
  queueChangesSchema,
  // Interoperability schemas
  mohReportSchema,
  patientMovementSchema,
  interopExportSearchSchema,
  interopExportCreateSchema,
  interopExportUpdateSchema,
  hl7ExportSchema,
  // Incidents schemas
  incidentSchema,
  incidentReviewSchema,
  incidentCloseSchema,
  // Common
  paginationSchema,
  // MFA schemas
  mfaVerifySchema,
  mfaValidateSchema,
  mfaDisableSchema,
  // Forgot-password OTP schemas
  forgotPasswordSchema,
  verifyForgotPasswordOtpSchema,
  resetPasswordWithOtpSchema,
  // Middleware
  validate,
};
