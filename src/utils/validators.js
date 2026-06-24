const { z } = require('zod');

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

const registerSchema = z.object({
  email: z
    .string('Email is required')
    .email('Invalid email format')
    .toLowerCase(),
  password: z
    .string('Password is required')
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
    .regex(/[0-9]/, 'Password must contain at least one number')
    .regex(/[^A-Za-z0-9]/, 'Password must contain at least one special character'),
  fullName: z
    .string('Full name is required')
    .min(2, 'Name must be at least 2 characters')
    .max(100, 'Name is too long'),
  role: z
    .enum([
      'super_admin',           // Full system control, user management, audit, configuration
      'system_admin',          // Technical config, backups, downtime management
      'medical_director',      // Clinical governance oversight, reports
      'clinician',             // Consultations, orders, prescriptions, discharge
      'nurse',                 // Triage, vitals, nursing notes, MAR, handover
      'pharmacist',            // Prescription verification, dispensing, stock
      'lab_scientist',         // Sample processing, result entry, critical alerts
      'radiologist',           // Imaging reports, critical findings
      'radiographer',          // Imaging scheduling, image capture notes
      'billing_officer',       // Invoice generation, payments, waivers
      'receptionist',          // Patient registration, appointments, check-in
      'ward_clerk',            // Admission admin, bed management support
      'dialysis_nurse',        // Dialysis sessions, fluid records
      'icu_nurse',             // Critical care charting, ventilation, infusions
      'student',               // Read-only or supervised access, teaching mode
      'supervisor',            // Student oversight, case flagging, teaching records
      'data_manager',          // Reports, exports, audit queries
      'governance_officer'     // Safety alerts, incident reports, compliance
    ])
    .default('receptionist'),
  departmentId: z.string().uuid('Invalid department ID').optional(),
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

const mfaSetupSchema = z.object({
  method: z.enum(['totp', 'sms']).default('totp'),
  phone: z.string().optional(),
});

const mfaVerifySchema = z.object({
  code: z
    .string('MFA code is required')
    .regex(/^\d{6}$/, 'MFA code must be 6 digits'),
  totpSecret: z.string().optional(),
});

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
  village: z.string().max(100).optional(),
  district: z.string().max(100).optional(),
  region: z.string().max(100).optional(),
  nok_name: z.string().max(100).optional(),
  nok_phone: z.string().optional(),
  nok_relationship: z.string().optional(),
  category: z.enum(['outpatient', 'inpatient', 'student', 'staff', 'private', 'referred', 'emergency', 'research_participant']).default('outpatient'),
});

const patientSearchSchema = z.object({
  search: z.string().min(2).max(100).optional(),
  page: z.number().int().positive().default(1),
  limit: z.number().int().min(1).max(100).default(20),
  orderBy: z.enum(['created_at', 'hospital_no', 'first_name']).default('created_at'),
});

const patientUpdateSchema = patientRegistrationSchema.partial();

const patientMergeSchema = z.object({
  sourcePatientId: z.string().uuid('Invalid source patient ID'),
  targetPatientId: z.string().uuid('Invalid target patient ID'),
  reason: z.string().min(10).max(500),
});

// ============================================================
// APPOINTMENT SCHEMAS
// ============================================================

const appointmentCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  departmentId: z.string().uuid('Invalid department ID'),
  providerId: z.string().uuid('Invalid provider ID').optional(),
  scheduledAt: z
    .string()
    .datetime('Invalid datetime format'),
  durationMinutes: z.number().int().min(15).max(480).default(30),
  appointmentType: z.enum(['new', 'follow_up', 'procedure', 'review']).default('new'),
  reason: z.string().max(500).optional(),
  isWalkIn: z.boolean().default(false),
});

const appointmentUpdateSchema = appointmentCreateSchema.partial();

const appointmentSearchSchema = z.object({
  date: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  dept: z.string().uuid().optional(),
  status: z.string().optional(),
  page: z.number().int().positive().default(1),
  limit: z.number().int().min(1).max(100).default(20),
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

const encounterSearchSchema = z.object({
  patientId: z.string().uuid().optional(),
  status: z.enum(['open', 'completed', 'cancelled', 'transferred', 'deceased']).optional(),
  page: z.number().int().positive().default(1),
  limit: z.number().int().min(1).max(100).default(20),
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

// ============================================================
// PRESCRIPTION SCHEMAS
// ============================================================

const prescriptionCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  drugId: z.string().uuid().optional(),
  drugName: z.string().min(2).max(200),
  dose: z.string().min(1).max(100),
  route: z.string().min(1).max(50),
  frequency: z.string().min(1).max(100),
  duration: z.string().max(100).optional(),
  indication: z.string().max(500).optional(),
  specialInstructions: z.string().max(500).optional(),
  quantity: z.number().int().min(1).optional(),
});

const prescriptionUpdateSchema = prescriptionCreateSchema.partial().omit({ patientId: true });

// ============================================================
// ADMISSION SCHEMAS
// ============================================================

const admissionCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  wardId: z.string().uuid('Invalid ward ID'),
  bedId: z.string().uuid().optional(),
  admissionType: z.enum(['elective', 'emergency', 'transfer']).default('elective'),
  admissionDiagnosis: z.string().max(500).optional(),
  expectedDischargeDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
});

const admissionUpdateSchema = admissionCreateSchema.partial().omit({ patientId: true, wardId: true });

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

const invoiceCreateSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  invoiceItems: z.array(z.object({
    description: z.string().min(1).max(200),
    quantity: z.number().int().min(1).optional(),
    unitPrice: z.number().positive(),
  })).optional(),
  totalAmount: z.number().positive(),
  invoiceNotes: z.string().max(500).optional(),
});

const paymentRecordSchema = z.object({
  invoiceId: z.string().uuid('Invalid invoice ID'),
  amount: z.number().positive(),
  paymentMethod: z.enum(['cash', 'card', 'cheque', 'mobile_money', 'bank_transfer']),
  transactionRef: z.string().max(100).optional(),
});

// ============================================================
// EMERGENCY SCHEMAS
// ============================================================

const emergencyTriageSchema = z.object({
  firstName: z.string().min(2).max(100),
  lastName: z.string().min(2).max(100),
  dateOfBirth: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format').optional(),
  gender: z.enum(['male', 'female', 'other']),
  phoneNumber: z.string().max(20).optional(),
  presentingComplaint: z.string().max(500),
  triageCategory: z.enum(['red', 'yellow', 'green', 'black']),
  systolicBP: z.number().int().optional(),
  diastolicBP: z.number().int().optional(),
  heartRate: z.number().int().optional(),
  respiratoryRate: z.number().int().optional(),
  temperature: z.number().optional(),
  spO2: z.number().min(0).max(100).optional(),
  consciousnessLevel: z.enum(['alert', 'confused', 'unresponsive']).optional(),
  painScore: z.number().int().min(0).max(10).optional(),
});

// ============================================================
// THEATRE SCHEMAS
// ============================================================

const theatreBookingSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  theatreRoomId: z.string().uuid('Invalid theatre room ID'),
  procedureName: z.string().min(2).max(200),
  scheduledDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format'),
  scheduledTime: z.string().regex(/^\d{2}:\d{2}$/, 'Invalid time format'),
  estimatedDuration: z.number().int().min(15).optional(),
  surgeonId: z.string().uuid().optional(),
  anesthetistId: z.string().uuid().optional(),
  procedureCategory: z.enum(['elective', 'emergency', 'urgent']),
  priorityLevel: z.enum(['routine', 'urgent', 'stat']).optional(),
  preOpChecklist: z.boolean().default(false),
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

const anesthesiaSchema = z.object({
  bookingId: z.string().uuid('Invalid booking ID'),
  anesthesiaType: z.enum(['general', 'regional', 'local', 'monitored']),
  inductionAgent: z.string().max(100).optional(),
  maintenanceAgent: z.string().max(100).optional(),
  airwayManagement: z.string().max(200).optional(),
  preOpAssessment: z.string().max(1000).optional(),
  complications: z.string().max(1000).optional(),
  totalDuration: z.number().int().min(0).optional(),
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

// ============================================================
// DIALYSIS SCHEMAS
// ============================================================

const dialysisPatientRegistrationSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  nephrologyNotes: z.string().max(1000).optional(),
  vascularAccess: z.enum(['av_fistula', 'av_graft', 'central_catheter', 'temporary_catheter']).optional(),
  vascularAccessSite: z.string().max(100).optional(),
  fluidRestriction: z.number().positive().optional(),
  dietaryRestrictions: z.string().max(500).optional(),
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

const icuAdmissionSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  admissionDiagnosis: z.string().max(500),
  admissionReason: z.string().max(1000),
  severity: z.enum(['critical', 'severe', 'moderate']),
  gcsScore: z.number().int().min(3).max(15).optional(),
  allocatedBed: z.string().uuid().optional(),
});

const icuObservationSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  observationType: z.enum(['hourly_vitals', 'fluid_balance', 'neuro_check', 'ventilation', 'other']),
  observations: z.object({
    temperature: z.number().min(32).max(42).optional(),
    bpSystolic: z.number().int().optional(),
    bpDiastolic: z.number().int().optional(),
    heartRate: z.number().int().optional(),
    respiratoryRate: z.number().int().optional(),
    spO2: z.number().min(50).max(100).optional(),
    gcsEye: z.number().int().min(1).max(4).optional(),
    gcsVerbal: z.number().int().min(1).max(5).optional(),
    gcsMotor: z.number().int().min(1).max(6).optional(),
    urinOutput: z.number().nonnegative().optional(),
    notes: z.string().max(1000).optional(),
  }).optional(),
});

const infusionSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  encounterId: z.string().uuid().optional(),
  infusionType: z.enum(['blood_product', 'crystalloid', 'colloid', 'medication', 'nutrition', 'other']),
  infusionAgent: z.string().max(200),
  volume: z.number().positive(),
  unit: z.enum(['ml', 'l', 'units', 'doses']),
  ratePerHour: z.number().positive().optional(),
  startTime: z.string().datetime('Invalid datetime format'),
  durationHours: z.number().positive().optional(),
  siteOfInfusion: z.string().max(100).optional(),
  complications: z.string().max(500).optional(),
});

// ============================================================
// QUEUE SCHEMAS
// ============================================================

const queueCheckInSchema = z.object({
  patientId: z.string().uuid('Invalid patient ID'),
  appointmentId: z.string().uuid().optional(),
  checkInTime: z.string().datetime('Invalid datetime format').optional(),
  checkedInBy: z.string().uuid().optional(),
  notes: z.string().max(500).optional(),
});

const queueStatusUpdateSchema = z.object({
  queueEntryId: z.string().uuid('Invalid queue entry ID'),
  status: z.enum(['waiting', 'called', 'in_consultation', 'completed', 'no_show', 'cancelled']),
  notes: z.string().max(500).optional(),
  updatedBy: z.string().uuid().optional(),
});

// ============================================================
// INTEROPERABILITY SCHEMAS
// ============================================================

const mohReportSchema = z.object({
  reportType: z.enum(['weekly', 'monthly', 'quarterly', 'annual']),
  reportingPeriod: z.object({
    startDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format'),
    endDate: z.string().refine((date) => !isNaN(Date.parse(date)), 'Invalid date format'),
  }),
  reportData: z.object({
    totalPatients: z.number().int().optional(),
    newCases: z.number().int().optional(),
    deaths: z.number().int().optional(),
    dataQuality: z.number().int().min(0).max(100).optional(),
  }).optional(),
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

// ============================================================
// INCIDENTS SCHEMAS
// ============================================================

const incidentSchema = z.object({
  incidentType: z.enum(['adverse_event', 'near_miss', 'medication_error', 'patient_fall', 'safety_hazard', 'other']),
  patientId: z.string().uuid().optional(),
  departmentId: z.string().uuid('Invalid department ID'),
  description: z.string().max(2000),
  severity: z.enum(['low', 'medium', 'high', 'critical']).default('medium'),
  actionsTaken: z.string().max(1000).optional(),
  reportedBy: z.string().uuid().optional(),
  immediateSuperviso: z.string().uuid().optional(),
});

// ============================================================
// PAGINATION SCHEMA
// ============================================================

const paginationSchema = z.object({
  page: z.number().int().positive().default(1).optional(),
  limit: z.number().int().min(1).max(100).default(20).optional(),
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
      if (error instanceof z.ZodError && error.errors) {
        const errors = error.errors.map(err => ({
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

module.exports = {
  // Auth schemas
  loginSchema,
  registerSchema,
  refreshTokenSchema,
  changePasswordSchema,
  mfaSetupSchema,
  mfaVerifySchema,
  // Patient schemas
  patientRegistrationSchema,
  patientSearchSchema,
  patientUpdateSchema,
  patientMergeSchema,
  // Encounter schemas
  encounterCreateSchema,
  encounterUpdateSchema,
  encounterCloseSchema,
  encounterSearchSchema,
  // Vitals
  vitalSignsCreateSchema,
  vitalSignsUpdateSchema,
  // Clinical notes
  clinicalNoteCreateSchema,
  clinicalNoteUpdateSchema,
  // Lab schemas
  labOrderCreateSchema,
  labResultCreateSchema,
  // Prescription schemas
  prescriptionCreateSchema,
  prescriptionUpdateSchema,
  // Admission schemas
  admissionCreateSchema,
  admissionUpdateSchema,
  // Imaging schemas
  imagingRequestCreateSchema,
  imagingResultCreateSchema,
  // Appointment schemas
  appointmentCreateSchema,
  appointmentUpdateSchema,
  // Billing schemas
  invoiceCreateSchema,
  paymentRecordSchema,
  // Emergency schemas
  emergencyTriageSchema,
  // Theatre schemas
  theatreBookingSchema,
  procedureNoteSchema,
  anesthesiaSchema,
  // Nursing schemas
  nursingAssessmentSchema,
  carePlanSchema,
  woundCareSchema,
  marSchema,
  // Pharmacy schemas
  checkDrugAllergiesSchema,
  stockAdjustmentSchema,
  // Dialysis schemas
  dialysisPatientRegistrationSchema,
  dialysisSessionSchema,
  dialysisPrescriptionSchema,
  // ICU schemas
  icuAdmissionSchema,
  icuObservationSchema,
  infusionSchema,
  // Queue schemas
  queueCheckInSchema,
  queueStatusUpdateSchema,
  // Interoperability schemas
  mohReportSchema,
  patientMovementSchema,
  // Incidents schemas
  incidentSchema,
  // Common
  paginationSchema,
  // Middleware
  validate,
};
