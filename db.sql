-- ============================================================
-- MUST EMR EMR - COMPLETE SUPABASE SCHEMA
-- Stack: PostgreSQL via Supabase
-- ============================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- for fuzzy patient search

-- ============================================================
-- ENUMS
-- ============================================================

CREATE TYPE user_role AS ENUM (
  'super_admin', 'system_admin', 'medical_director',
  'clinician', 'nurse', 'pharmacist', 'lab_scientist',
  'radiologist', 'radiographer', 'billing_officer',
  'receptionist', 'ward_clerk', 'dialysis_nurse',
  'icu_nurse', 'student', 'supervisor', 'data_manager',
  'governance_officer'
);

CREATE TYPE patient_category AS ENUM (
  'outpatient', 'inpatient', 'student', 'staff',
  'private', 'referred', 'emergency', 'research_participant'
);

CREATE TYPE sex_type AS ENUM ('male', 'female', 'intersex', 'unknown');

CREATE TYPE encounter_type AS ENUM (
  'outpatient', 'inpatient', 'emergency', 'dialysis',
  'icu', 'theatre', 'antenatal', 'postnatal'
);

CREATE TYPE encounter_status AS ENUM (
  'open', 'completed', 'cancelled', 'transferred', 'deceased'
);

CREATE TYPE appointment_status AS ENUM (
  'booked', 'confirmed', 'checked_in', 'in_progress',
  'completed', 'cancelled', 'missed', 'rescheduled'
);

CREATE TYPE queue_status AS ENUM (
  'waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked'
);

CREATE TYPE triage_category AS ENUM (
  'immediate', 'urgent', 'less_urgent', 'non_urgent', 'deceased'
);

CREATE TYPE admission_status AS ENUM (
  'pending', 'admitted', 'transferred', 'discharged', 'deceased'
);

CREATE TYPE bed_status AS ENUM (
  'available', 'occupied', 'maintenance', 'reserved'
);

CREATE TYPE lab_order_status AS ENUM (
  'ordered', 'specimen_collected', 'processing', 'resulted',
  'verified', 'reported', 'cancelled'
);

CREATE TYPE prescription_status AS ENUM (
  'draft', 'active', 'dispensed', 'partially_dispensed',
  'cancelled', 'expired'
);

CREATE TYPE dispense_status AS ENUM (
  'pending', 'dispensed', 'partial', 'returned', 'cancelled'
);

CREATE TYPE invoice_status AS ENUM (
  'draft', 'issued', 'partially_paid', 'paid', 'waived',
  'cancelled', 'overdue'
);

CREATE TYPE payment_method AS ENUM (
  'cash', 'mobile_money', 'insurance', 'bank_transfer',
  'waiver', 'nhima', 'other'
);

CREATE TYPE alert_type AS ENUM (
  'critical_lab', 'abnormal_vital', 'allergy', 'drug_interaction',
  'duplicate_patient', 'critical_imaging', 'medication_due',
  'early_warning_score', 'sepsis', 'equipment_downtime'
);

CREATE TYPE alert_severity AS ENUM ('low', 'medium', 'high', 'critical');

CREATE TYPE note_type AS ENUM (
  'history_physical', 'admission_note', 'progress_note',
  'consultation_note', 'procedure_note', 'discharge_summary',
  'nursing_note', 'handover_note', 'anesthesia_note',
  'theatre_note', 'icu_note', 'emergency_note'
);

CREATE TYPE sample_type AS ENUM (
  'blood', 'urine', 'stool', 'sputum', 'csf', 'swab',
  'tissue', 'other'
);

CREATE TYPE imaging_modality AS ENUM (
  'xray', 'ultrasound', 'ct', 'mri', 'fluoroscopy',
  'mammography', 'echocardiography', 'other'
);

CREATE TYPE imaging_status AS ENUM (
  'requested', 'scheduled', 'in_progress', 'images_acquired',
  'reported', 'verified', 'cancelled'
);

CREATE TYPE dialysis_access_type AS ENUM (
  'avf', 'avg', 'tunnelled_line', 'temporary_catheter', 'pd_catheter'
);

CREATE TYPE ckd_stage AS ENUM ('1', '2', '3a', '3b', '4', '5', '5d');

CREATE TYPE blood_product AS ENUM (
  'whole_blood', 'packed_rbc', 'ffp', 'platelets', 'cryoprecipitate', 'albumin'
);

CREATE TYPE stock_transaction_type AS ENUM (
  'receipt', 'dispensed', 'adjustment', 'expired', 'returned', 'transferred'
);

CREATE TYPE incident_status AS ENUM (
  'reported', 'under_review', 'resolved', 'closed'
);

CREATE TYPE consent_type AS ENUM (
  'care', 'teaching', 'research', 'data_use', 'photography', 'procedure'
);

CREATE TYPE gender_identity AS ENUM (
  'man', 'woman', 'non_binary', 'prefer_not_to_say', 'other'
);

-- ============================================================
-- 1. ORGANISATION / FACILITY STRUCTURE
-- ============================================================

CREATE TABLE facilities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  facility_code TEXT UNIQUE,
  address TEXT,
  district TEXT,
  region TEXT,
  phone TEXT,
  email TEXT,
  moh_facility_id TEXT, -- Ministry of Health ID
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE departments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  facility_id UUID REFERENCES facilities(id),
  name TEXT NOT NULL,
  code TEXT,
  type TEXT, -- e.g. 'outpatient','inpatient','lab','pharmacy','imaging'
  floor TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE wards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID REFERENCES departments(id),
  name TEXT NOT NULL,
  ward_code TEXT,
  capacity INTEGER DEFAULT 0,
  ward_type TEXT, -- general, icu, hdu, maternity, paediatric, dialysis
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE beds (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ward_id UUID REFERENCES wards(id),
  bed_number TEXT NOT NULL,
  status bed_status DEFAULT 'available',
  notes TEXT,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 2. USER PROFILES (extends Supabase auth.users)
-- ============================================================

CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  role user_role NOT NULL,
  department_id UUID REFERENCES departments(id),
  employee_no TEXT UNIQUE,
  phone TEXT,
  specialization TEXT,
  license_no TEXT, -- medical/nursing council number
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE user_departments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id),
  department_id UUID REFERENCES departments(id),
  is_primary BOOLEAN DEFAULT FALSE,
  UNIQUE(user_id, department_id)
);

CREATE TABLE provider_schedules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  provider_id UUID REFERENCES profiles(id),
  department_id UUID REFERENCES departments(id),
  day_of_week INTEGER, -- 0=Sun, 6=Sat
  start_time TIME,
  end_time TIME,
  max_appointments INTEGER DEFAULT 20,
  is_active BOOLEAN DEFAULT TRUE
);

-- ============================================================
-- 3. PATIENTS & MASTER PATIENT INDEX
-- ============================================================

CREATE TABLE patients (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  hospital_no TEXT UNIQUE NOT NULL, -- auto-generated e.g. MUSTH-2024-00001
  national_id TEXT,
  passport_no TEXT,
  first_name TEXT NOT NULL,
  middle_name TEXT,
  last_name TEXT NOT NULL,
  date_of_birth DATE,
  age_years INTEGER, -- for when exact DOB unknown
  sex sex_type,
  gender_identity gender_identity,
  phone TEXT,
  phone_alt TEXT,
  email TEXT,
  address TEXT,
  village TEXT,
  traditional_authority TEXT,
  district TEXT,
  region TEXT,
  country TEXT DEFAULT 'Malawi',
  occupation TEXT,
  school_workplace TEXT,
  religion TEXT,
  category patient_category DEFAULT 'outpatient',
  -- Next of Kin
  nok_name TEXT,
  nok_relationship TEXT,
  nok_phone TEXT,
  nok_address TEXT,
  -- Referral
  referral_source TEXT, -- facility name
  referral_source_type TEXT, -- 'self','hospital','clinic','community'
  -- Flags
  is_deceased BOOLEAN DEFAULT FALSE,
  date_of_death DATE,
  is_merged BOOLEAN DEFAULT FALSE,
  merged_into UUID REFERENCES patients(id),
  -- Biometrics placeholder
  biometric_enrolled BOOLEAN DEFAULT FALSE,
  biometric_ref TEXT,
  -- Metadata
  registered_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_patients_hospital_no ON patients(hospital_no);
CREATE INDEX idx_patients_name ON patients USING gin(
  to_tsvector('simple', first_name || ' ' || last_name)
);
CREATE INDEX idx_patients_national_id ON patients(national_id);
CREATE INDEX idx_patients_phone ON patients(phone);

CREATE TABLE patient_consents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  consent_type consent_type NOT NULL,
  given BOOLEAN DEFAULT FALSE,
  given_at TIMESTAMPTZ,
  withdrawn_at TIMESTAMPTZ,
  witnessed_by UUID REFERENCES profiles(id),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE patient_merge_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  source_patient_id UUID REFERENCES patients(id),
  target_patient_id UUID REFERENCES patients(id),
  merged_by UUID REFERENCES profiles(id),
  reason TEXT,
  merged_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 4. APPOINTMENTS & QUEUE
-- ============================================================

CREATE TABLE appointments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  department_id UUID REFERENCES departments(id),
  provider_id UUID REFERENCES profiles(id),
  scheduled_at TIMESTAMPTZ NOT NULL,
  duration_minutes INTEGER DEFAULT 30,
  appointment_type TEXT, -- 'new','follow_up','procedure','review'
  status appointment_status DEFAULT 'booked',
  reason TEXT,
  notes TEXT,
  is_walk_in BOOLEAN DEFAULT FALSE,
  sms_reminder_sent BOOLEAN DEFAULT FALSE,
  booked_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE queue_entries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  appointment_id UUID REFERENCES appointments(id),
  department_id UUID REFERENCES departments(id),
  triage_category triage_category,
  priority INTEGER DEFAULT 5, -- 1 = highest
  queue_number TEXT,
  check_in_time TIMESTAMPTZ DEFAULT NOW(),
  called_at TIMESTAMPTZ,
  consultation_start TIMESTAMPTZ,
  consultation_end TIMESTAMPTZ,
  status queue_status DEFAULT 'waiting',
  notes TEXT,
  triaged_by UUID REFERENCES profiles(id)
);

-- ============================================================
-- 5. ENCOUNTERS
-- ============================================================

CREATE TABLE encounters (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_type encounter_type NOT NULL,
  department_id UUID REFERENCES departments(id),
  primary_clinician_id UUID REFERENCES profiles(id),
  visit_date DATE DEFAULT CURRENT_DATE,
  start_time TIMESTAMPTZ DEFAULT NOW(),
  end_time TIMESTAMPTZ,
  status encounter_status DEFAULT 'open',
  chief_complaint TEXT,
  referral_reason TEXT,
  referred_to_dept UUID REFERENCES departments(id),
  referred_from_facility TEXT,
  outcome TEXT, -- discharge, admission, referral, death, follow-up
  follow_up_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_encounters_patient ON encounters(patient_id);
CREATE INDEX idx_encounters_date ON encounters(visit_date);

-- ============================================================
-- 6. CLINICAL HISTORY
-- ============================================================

CREATE TABLE patient_histories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  -- Past Medical
  past_medical_history TEXT,
  past_surgical_history TEXT,
  -- Social
  smoking_status TEXT,
  alcohol_use TEXT,
  substance_use TEXT,
  social_history TEXT,
  -- Family
  family_history TEXT,
  -- OB/GYN (if applicable)
  gravida INTEGER,
  para INTEGER,
  lmp DATE,
  -- Recorded by
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE allergies (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  allergen TEXT NOT NULL,
  allergen_type TEXT, -- 'drug','food','environmental','contrast','latex','other'
  reaction TEXT,
  severity TEXT, -- 'mild','moderate','severe','anaphylaxis'
  status TEXT DEFAULT 'active', -- 'active','inactive','unconfirmed'
  reported_by UUID REFERENCES profiles(id),
  reported_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE current_medications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  drug_name TEXT NOT NULL,
  dose TEXT,
  route TEXT,
  frequency TEXT,
  started_date DATE,
  stopped_date DATE,
  indication TEXT,
  prescriber TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  recorded_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 7. CLINICAL NOTES
-- ============================================================

CREATE TABLE clinical_notes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  note_type note_type NOT NULL,
  -- SOAP
  subjective TEXT,
  objective TEXT,
  assessment TEXT,
  plan TEXT,
  -- Full narrative for notes that don't fit SOAP
  content TEXT,
  -- Specialty fields
  presenting_complaint TEXT,
  hpc TEXT, -- history of presenting complaint
  review_of_systems TEXT,
  examination_findings TEXT,
  differential_diagnosis TEXT,
  clinical_decision TEXT,
  -- Signatures
  authored_by UUID REFERENCES profiles(id),
  co_signed_by UUID REFERENCES profiles(id),
  signed_at TIMESTAMPTZ,
  is_amended BOOLEAN DEFAULT FALSE,
  amended_at TIMESTAMPTZ,
  amended_by UUID REFERENCES profiles(id),
  amendment_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 8. DIAGNOSES
-- ============================================================

CREATE TABLE diagnoses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  icd_code TEXT, -- ICD-10 or ICD-11 code
  icd_version TEXT DEFAULT 'ICD-10',
  description TEXT NOT NULL,
  type TEXT DEFAULT 'primary', -- 'primary','secondary','differential','comorbidity'
  status TEXT DEFAULT 'confirmed', -- 'confirmed','suspected','ruled_out','resolved'
  onset_date DATE,
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 9. VITAL SIGNS & OBSERVATIONS
-- ============================================================

CREATE TABLE vitals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  admission_id UUID, -- linked to admissions if inpatient
  temperature NUMERIC(5,2), -- Celsius
  bp_systolic INTEGER,
  bp_diastolic INTEGER,
  pulse_rate INTEGER,
  respiratory_rate INTEGER,
  oxygen_saturation NUMERIC(5,2), -- SpO2 %
  weight NUMERIC(6,2), -- kg
  height NUMERIC(5,2), -- cm
  bmi NUMERIC(5,2),
  pain_score INTEGER CHECK (pain_score BETWEEN 0 AND 10),
  blood_glucose NUMERIC(5,2), -- mmol/L
  gcs_eye INTEGER CHECK (gcs_eye BETWEEN 1 AND 4),
  gcs_verbal INTEGER CHECK (gcs_verbal BETWEEN 1 AND 5),
  gcs_motor INTEGER CHECK (gcs_motor BETWEEN 1 AND 6),
  gcs_total INTEGER GENERATED ALWAYS AS (COALESCE(gcs_eye,0) + COALESCE(gcs_verbal,0) + COALESCE(gcs_motor,0)) STORED,
  early_warning_score INTEGER,
  muac NUMERIC(5,2), -- mid-upper arm circumference (paediatric)
  head_circumference NUMERIC(5,2), -- paediatric
  pregnancy_status TEXT, -- 'not_pregnant','pregnant','postnatal','unknown'
  gestational_age_weeks INTEGER,
  position TEXT, -- sitting, lying, standing (for BP)
  notes TEXT,
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_vitals_patient ON vitals(patient_id, recorded_at DESC);

-- ============================================================
-- 10. ORDERS
-- ============================================================

CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  order_type TEXT NOT NULL, -- 'lab','imaging','pharmacy','referral','procedure','nursing'
  description TEXT,
  priority TEXT DEFAULT 'routine', -- 'routine','urgent','stat'
  status TEXT DEFAULT 'pending', -- 'pending','acknowledged','in_progress','completed','cancelled'
  ordered_by UUID REFERENCES profiles(id),
  ordered_at TIMESTAMPTZ DEFAULT NOW(),
  acknowledged_by UUID REFERENCES profiles(id),
  acknowledged_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  notes TEXT,
  linked_record_id UUID -- FK to lab_orders, imaging_requests, prescriptions etc.
);

-- ============================================================
-- 11. ADMISSIONS & WARD MANAGEMENT
-- ============================================================

CREATE TABLE admissions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  ward_id UUID REFERENCES wards(id),
  bed_id UUID REFERENCES beds(id),
  admission_type TEXT DEFAULT 'elective', -- 'elective','emergency','transfer'
  admission_diagnosis TEXT,
  admitting_clinician_id UUID REFERENCES profiles(id),
  admitting_team TEXT,
  admission_date TIMESTAMPTZ DEFAULT NOW(),
  expected_discharge_date DATE,
  actual_discharge_date TIMESTAMPTZ,
  discharge_destination TEXT, -- 'home','referral','ama','death'
  discharge_condition TEXT, -- 'stable','improved','deteriorated'
  status admission_status DEFAULT 'admitted',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE ward_transfers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  admission_id UUID REFERENCES admissions(id),
  patient_id UUID REFERENCES patients(id),
  from_ward_id UUID REFERENCES wards(id),
  from_bed_id UUID REFERENCES beds(id),
  to_ward_id UUID REFERENCES wards(id),
  to_bed_id UUID REFERENCES beds(id),
  reason TEXT,
  transferred_by UUID REFERENCES profiles(id),
  transferred_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE fluid_balance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  admission_id UUID REFERENCES admissions(id),
  patient_id UUID REFERENCES patients(id),
  record_date DATE DEFAULT CURRENT_DATE,
  record_time TIME DEFAULT NOW()::TIME,
  type TEXT NOT NULL, -- 'intake','output'
  route TEXT, -- oral, iv, ng, urine, drain, stoma, vomit
  amount_ml NUMERIC(8,2),
  description TEXT,
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE nursing_handovers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ward_id UUID REFERENCES wards(id),
  shift TEXT, -- 'morning','afternoon','night'
  handover_time TIMESTAMPTZ DEFAULT NOW(),
  outgoing_nurse UUID REFERENCES profiles(id),
  incoming_nurse UUID REFERENCES profiles(id),
  summary TEXT,
  patient_updates JSONB, -- array of {patient_id, notes}
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 12. NURSING CARE
-- ============================================================

CREATE TABLE nursing_assessments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  admission_id UUID REFERENCES admissions(id),
  assessment_date TIMESTAMPTZ DEFAULT NOW(),
  nursing_problem_list TEXT,
  fall_risk_score INTEGER,
  fall_risk_level TEXT, -- 'low','medium','high'
  pressure_sore_risk_score INTEGER, -- Braden or Waterlow
  pressure_sore_risk_level TEXT,
  nutritional_risk TEXT,
  pain_assessment TEXT,
  mobility_status TEXT,
  continence_status TEXT,
  skin_integrity TEXT,
  notes TEXT,
  assessed_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE care_plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  admission_id UUID REFERENCES admissions(id),
  goal TEXT NOT NULL,
  intervention TEXT NOT NULL,
  expected_outcome TEXT,
  evaluation TEXT,
  start_date DATE DEFAULT CURRENT_DATE,
  review_date DATE,
  status TEXT DEFAULT 'active', -- 'active','achieved','discontinued'
  created_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE wound_care_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  admission_id UUID REFERENCES admissions(id),
  wound_location TEXT NOT NULL,
  wound_type TEXT,
  wound_size TEXT,
  wound_depth TEXT,
  wound_appearance TEXT,
  exudate TEXT,
  dressing_type TEXT,
  dressing_changed_by UUID REFERENCES profiles(id),
  next_change_date DATE,
  recorded_at TIMESTAMPTZ DEFAULT NOW(),
  notes TEXT
);

-- ============================================================
-- 13. EMERGENCY & TRIAGE
-- ============================================================

CREATE TABLE emergency_registrations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  arrival_time TIMESTAMPTZ DEFAULT NOW(),
  arrival_mode TEXT, -- 'walk_in','ambulance','police','referred','other'
  triage_category triage_category,
  triage_time TIMESTAMPTZ,
  presenting_emergency TEXT NOT NULL,
  initial_vital_signs JSONB,
  is_unidentified BOOLEAN DEFAULT FALSE,
  temp_name TEXT, -- for unknown patients
  outcome TEXT, -- 'discharged','admitted','theatre','icu','referred','deceased'
  outcome_time TIMESTAMPTZ,
  triaged_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE resuscitation_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  arrest_time TIMESTAMPTZ,
  rhythm_at_arrest TEXT,
  cpr_started TIMESTAMPTZ,
  rosc_time TIMESTAMPTZ, -- return of spontaneous circulation
  outcome TEXT, -- 'rosc','deceased'
  medications_given TEXT,
  defibrillation_count INTEGER DEFAULT 0,
  total_cpr_duration_mins INTEGER,
  notes TEXT,
  led_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 14. LABORATORY
-- ============================================================

CREATE TABLE lab_panels (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  code TEXT UNIQUE,
  department_id UUID REFERENCES departments(id),
  sample_type sample_type,
  turnaround_hours INTEGER,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE lab_tests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  panel_id UUID REFERENCES lab_panels(id),
  test_name TEXT NOT NULL,
  loinc_code TEXT,
  unit TEXT,
  reference_range_male TEXT,
  reference_range_female TEXT,
  reference_range_paediatric TEXT,
  critical_low NUMERIC,
  critical_high NUMERIC,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE lab_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  order_id UUID REFERENCES orders(id),
  panel_id UUID REFERENCES lab_panels(id),
  test_name TEXT NOT NULL,
  loinc_code TEXT,
  clinical_indication TEXT,
  priority TEXT DEFAULT 'routine', -- 'routine','urgent','stat'
  sample_type sample_type,
  specimen_label TEXT,
  barcode TEXT UNIQUE,
  status lab_order_status DEFAULT 'ordered',
  ordered_by UUID REFERENCES profiles(id),
  ordered_at TIMESTAMPTZ DEFAULT NOW(),
  -- Specimen
  specimen_collected_by UUID REFERENCES profiles(id),
  specimen_collected_at TIMESTAMPTZ,
  specimen_received_at TIMESTAMPTZ,
  specimen_received_by UUID REFERENCES profiles(id),
  specimen_condition TEXT, -- 'adequate','haemolysed','lipaemic','clotted'
  -- External lab
  sent_to_external_lab BOOLEAN DEFAULT FALSE,
  external_lab_name TEXT,
  external_lab_ref TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE lab_results (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES lab_orders(id),
  patient_id UUID REFERENCES patients(id),
  test_id UUID REFERENCES lab_tests(id),
  test_name TEXT NOT NULL,
  result_value TEXT,
  result_numeric NUMERIC,
  unit TEXT,
  reference_range TEXT,
  is_abnormal BOOLEAN DEFAULT FALSE,
  is_critical BOOLEAN DEFAULT FALSE,
  abnormal_flag TEXT, -- 'H','L','HH','LL','A'
  interpretation TEXT,
  result_status TEXT DEFAULT 'preliminary', -- 'preliminary','final','corrected','cancelled'
  resulted_by UUID REFERENCES profiles(id),
  resulted_at TIMESTAMPTZ DEFAULT NOW(),
  verified_by UUID REFERENCES profiles(id),
  verified_at TIMESTAMPTZ,
  acknowledged_by UUID REFERENCES profiles(id),
  acknowledged_at TIMESTAMPTZ
);

CREATE TABLE lab_qc_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  panel_id UUID REFERENCES lab_panels(id),
  qc_level TEXT, -- 'low','normal','high'
  result_value NUMERIC,
  expected_range TEXT,
  passed BOOLEAN,
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW(),
  notes TEXT
);

-- ============================================================
-- 15. IMAGING / RADIOLOGY
-- ============================================================

CREATE TABLE imaging_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  order_id UUID REFERENCES orders(id),
  modality imaging_modality NOT NULL,
  body_part TEXT NOT NULL,
  clinical_indication TEXT,
  priority TEXT DEFAULT 'routine',
  -- Safety checks
  is_pregnant BOOLEAN,
  contrast_required BOOLEAN DEFAULT FALSE,
  contrast_allergy BOOLEAN DEFAULT FALSE,
  renal_function_checked BOOLEAN,
  egfr NUMERIC,
  -- Scheduling
  scheduled_at TIMESTAMPTZ,
  status imaging_status DEFAULT 'requested',
  -- Radiographer
  radiographer_id UUID REFERENCES profiles(id),
  acquisition_time TIMESTAMPTZ,
  radiographer_notes TEXT,
  -- PACS
  pacs_accession_no TEXT,
  dicom_study_uid TEXT,
  image_url TEXT,
  -- Report
  reporting_radiologist_id UUID REFERENCES profiles(id),
  report_content TEXT,
  report_impression TEXT,
  report_status TEXT, -- 'draft','verified','amended'
  report_signed_at TIMESTAMPTZ,
  is_critical_finding BOOLEAN DEFAULT FALSE,
  critical_finding_text TEXT,
  critical_notified_at TIMESTAMPTZ,
  critical_notified_by UUID REFERENCES profiles(id),
  requested_by UUID REFERENCES profiles(id),
  requested_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 16. PHARMACY & PRESCRIBING
-- ============================================================

CREATE TABLE drug_catalogue (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  generic_name TEXT NOT NULL,
  brand_name TEXT,
  formulation TEXT, -- tablet, capsule, syrup, injection, cream
  strength TEXT,
  unit TEXT,
  drug_class TEXT,
  controlled_drug BOOLEAN DEFAULT FALSE,
  controlled_schedule TEXT,
  is_on_essential_list BOOLEAN DEFAULT FALSE,
  max_paediatric_dose TEXT,
  renal_caution BOOLEAN DEFAULT FALSE,
  hepatic_caution BOOLEAN DEFAULT FALSE,
  pregnancy_category TEXT,
  breastfeeding_safe BOOLEAN,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE drug_interactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  drug_a_id UUID REFERENCES drug_catalogue(id),
  drug_b_id UUID REFERENCES drug_catalogue(id),
  severity TEXT, -- 'minor','moderate','major','contraindicated'
  description TEXT,
  management TEXT
);

CREATE TABLE prescriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  drug_id UUID REFERENCES drug_catalogue(id),
  drug_name TEXT NOT NULL, -- denormalized for display
  formulation TEXT,
  strength TEXT,
  dose TEXT NOT NULL,
  route TEXT NOT NULL,
  frequency TEXT NOT NULL,
  duration TEXT,
  quantity INTEGER,
  refills_allowed INTEGER DEFAULT 0,
  refills_used INTEGER DEFAULT 0,
  indication TEXT,
  special_instructions TEXT,
  -- Checks
  allergy_checked BOOLEAN DEFAULT FALSE,
  interaction_checked BOOLEAN DEFAULT FALSE,
  is_controlled_drug BOOLEAN DEFAULT FALSE,
  requires_approval BOOLEAN DEFAULT FALSE,
  approved_by UUID REFERENCES profiles(id),
  approved_at TIMESTAMPTZ,
  -- Status
  status prescription_status DEFAULT 'active',
  prescribed_by UUID REFERENCES profiles(id),
  prescribed_at TIMESTAMPTZ DEFAULT NOW(),
  valid_until DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE dispense_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  prescription_id UUID REFERENCES prescriptions(id),
  patient_id UUID REFERENCES patients(id),
  drug_id UUID REFERENCES drug_catalogue(id),
  batch_no TEXT,
  expiry_date DATE,
  quantity_dispensed INTEGER NOT NULL,
  unit TEXT,
  status dispense_status DEFAULT 'dispensed',
  dispensed_by UUID REFERENCES profiles(id),
  dispensed_at TIMESTAMPTZ DEFAULT NOW(),
  counselling_given BOOLEAN DEFAULT FALSE,
  notes TEXT
);

CREATE TABLE medication_administration_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  admission_id UUID REFERENCES admissions(id),
  prescription_id UUID REFERENCES prescriptions(id),
  drug_name TEXT NOT NULL,
  dose TEXT,
  route TEXT,
  scheduled_time TIMESTAMPTZ,
  administered_at TIMESTAMPTZ,
  status TEXT DEFAULT 'scheduled', -- 'scheduled','given','omitted','refused','held'
  omission_reason TEXT,
  administered_by UUID REFERENCES profiles(id),
  witness_id UUID REFERENCES profiles(id), -- for controlled drugs
  notes TEXT
);

-- ============================================================
-- 17. PHARMACY STOCK / INVENTORY
-- ============================================================

CREATE TABLE stock_locations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID REFERENCES departments(id),
  name TEXT NOT NULL, -- 'Main Pharmacy', 'Ward 3 Drug Room', etc.
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE stock_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  location_id UUID REFERENCES stock_locations(id),
  drug_id UUID REFERENCES drug_catalogue(id),
  item_name TEXT NOT NULL, -- for non-drug items
  item_type TEXT DEFAULT 'drug', -- 'drug','reagent','consumable','equipment'
  batch_no TEXT,
  expiry_date DATE,
  quantity_in_stock NUMERIC(10,2) DEFAULT 0,
  reorder_level NUMERIC(10,2),
  unit TEXT,
  unit_cost NUMERIC(10,2),
  supplier TEXT,
  received_date DATE,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE stock_transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  item_id UUID REFERENCES stock_items(id),
  location_id UUID REFERENCES stock_locations(id),
  transaction_type stock_transaction_type,
  quantity NUMERIC(10,2),
  reference TEXT, -- prescription_id, PO number, etc.
  notes TEXT,
  performed_by UUID REFERENCES profiles(id),
  performed_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 18. BILLING & REVENUE
-- ============================================================

CREATE TABLE service_catalogue (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID REFERENCES departments(id),
  service_code TEXT UNIQUE,
  service_name TEXT NOT NULL,
  category TEXT, -- 'consultation','lab','imaging','pharmacy','procedure','theatre','bed','consumable'
  unit_price NUMERIC(12,2) NOT NULL,
  insurance_price NUMERIC(12,2),
  nhima_price NUMERIC(12,2),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  admission_id UUID REFERENCES admissions(id),
  invoice_no TEXT UNIQUE NOT NULL,
  invoice_date DATE DEFAULT CURRENT_DATE,
  subtotal NUMERIC(12,2) DEFAULT 0,
  discount NUMERIC(12,2) DEFAULT 0,
  tax NUMERIC(12,2) DEFAULT 0,
  total_amount NUMERIC(12,2) DEFAULT 0,
  amount_paid NUMERIC(12,2) DEFAULT 0,
  balance_due NUMERIC(12,2) GENERATED ALWAYS AS (total_amount - amount_paid) STORED,
  status invoice_status DEFAULT 'draft',
  payer_type TEXT DEFAULT 'self', -- 'self','insurance','nhima','institutional','waiver'
  insurance_company TEXT,
  insurance_policy_no TEXT,
  nhima_no TEXT,
  waiver_approved_by UUID REFERENCES profiles(id),
  waiver_reason TEXT,
  created_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE invoice_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id UUID REFERENCES invoices(id),
  service_id UUID REFERENCES service_catalogue(id),
  description TEXT NOT NULL,
  quantity INTEGER DEFAULT 1,
  unit_price NUMERIC(12,2),
  total_price NUMERIC(12,2),
  service_date DATE,
  linked_record_id UUID, -- lab_order_id, prescription_id, etc.
  linked_record_type TEXT
);

CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id UUID REFERENCES invoices(id),
  patient_id UUID REFERENCES patients(id),
  payment_no TEXT UNIQUE,
  amount NUMERIC(12,2) NOT NULL,
  method payment_method NOT NULL,
  reference_no TEXT, -- mobile money txn ref, bank ref
  mobile_money_network TEXT, -- 'airtel_money','tnm_mpamba'
  received_by UUID REFERENCES profiles(id),
  paid_at TIMESTAMPTZ DEFAULT NOW(),
  notes TEXT
);

-- ============================================================
-- 19. DIALYSIS & CKD
-- ============================================================

CREATE TABLE dialysis_patients (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id) UNIQUE,
  ckd_stage ckd_stage,
  dialysis_start_date DATE,
  access_type dialysis_access_type,
  access_site TEXT,
  target_weight_kg NUMERIC(6,2),
  dialysis_frequency TEXT, -- 'thrice_weekly','twice_weekly','daily'
  is_active BOOLEAN DEFAULT TRUE,
  registered_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE dialysis_prescriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  dialysis_type TEXT DEFAULT 'haemodialysis', -- 'haemodialysis','peritoneal'
  blood_flow_rate INTEGER, -- ml/min
  dialysate_flow_rate INTEGER,
  dialyzer_type TEXT,
  session_duration_hours NUMERIC(4,2),
  anticoagulant TEXT,
  anticoagulant_dose TEXT,
  fluid_removal_target_ml INTEGER,
  prescribed_by UUID REFERENCES profiles(id),
  valid_from DATE,
  valid_to DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE dialysis_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  prescription_id UUID REFERENCES dialysis_prescriptions(id),
  session_date DATE DEFAULT CURRENT_DATE,
  machine_no TEXT,
  start_time TIMESTAMPTZ,
  end_time TIMESTAMPTZ,
  pre_weight_kg NUMERIC(6,2),
  post_weight_kg NUMERIC(6,2),
  fluid_removed_ml INTEGER,
  -- Vitals during session
  pre_bp_systolic INTEGER,
  pre_bp_diastolic INTEGER,
  post_bp_systolic INTEGER,
  post_bp_diastolic INTEGER,
  -- Vascular access
  access_type dialysis_access_type,
  access_condition TEXT,
  -- Complications
  complications TEXT,
  session_outcome TEXT, -- 'completed','shortened','abandoned'
  early_termination_reason TEXT,
  -- Status
  status TEXT DEFAULT 'scheduled', -- 'scheduled','in_progress','completed','missed','cancelled'
  nurse_id UUID REFERENCES profiles(id),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 20. ICU / HDU / CRITICAL CARE
-- ============================================================

CREATE TABLE icu_admissions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  admission_id UUID REFERENCES admissions(id),
  icu_type TEXT DEFAULT 'icu', -- 'icu','hdu'
  admission_reason TEXT,
  apache_score INTEGER, -- severity scoring
  sofa_score INTEGER,
  ventilated BOOLEAN DEFAULT FALSE,
  ventilation_mode TEXT,
  fio2 NUMERIC(4,2),
  peep NUMERIC(4,1),
  on_vasopressors BOOLEAN DEFAULT FALSE,
  vasopressor_details TEXT,
  on_renal_support BOOLEAN DEFAULT FALSE,
  renal_support_details TEXT,
  sedation_score TEXT, -- RASS score
  sepsis_alert BOOLEAN DEFAULT FALSE,
  admitted_at TIMESTAMPTZ DEFAULT NOW(),
  discharged_at TIMESTAMPTZ,
  discharge_destination TEXT,
  admitted_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE icu_observations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  icu_admission_id UUID REFERENCES icu_admissions(id),
  observed_at TIMESTAMPTZ DEFAULT NOW(),
  temperature NUMERIC(5,2),
  bp_systolic INTEGER,
  bp_diastolic INTEGER,
  mean_arterial_pressure INTEGER,
  heart_rate INTEGER,
  respiratory_rate INTEGER,
  spo2 NUMERIC(5,2),
  etco2 NUMERIC(5,2),
  gcs_total INTEGER,
  rass_score INTEGER CHECK (rass_score BETWEEN -5 AND 4),
  pupil_left TEXT,
  pupil_right TEXT,
  urine_output_ml_hr NUMERIC(6,2),
  cvp INTEGER,
  icp INTEGER, -- intracranial pressure
  notes TEXT,
  recorded_by UUID REFERENCES profiles(id)
);

CREATE TABLE infusion_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  admission_id UUID REFERENCES admissions(id),
  drug_name TEXT NOT NULL,
  concentration TEXT,
  rate_ml_hr NUMERIC(6,2),
  total_volume_ml NUMERIC(8,2),
  route TEXT,
  started_at TIMESTAMPTZ,
  stopped_at TIMESTAMPTZ,
  reason TEXT,
  started_by UUID REFERENCES profiles(id),
  stopped_by UUID REFERENCES profiles(id),
  notes TEXT
);

-- ============================================================
-- 21. DISCHARGE
-- ============================================================

CREATE TABLE discharge_summaries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  admission_id UUID REFERENCES admissions(id),
  admission_date DATE,
  discharge_date DATE,
  admitting_diagnosis TEXT,
  final_diagnosis TEXT,
  procedures_performed TEXT,
  significant_findings TEXT,
  treatment_summary TEXT,
  condition_at_discharge TEXT,
  discharge_medications TEXT,
  follow_up_instructions TEXT,
  follow_up_date DATE,
  follow_up_department UUID REFERENCES departments(id),
  referral_on_discharge TEXT,
  -- Death
  is_death_summary BOOLEAN DEFAULT FALSE,
  date_of_death TIMESTAMPTZ,
  cause_of_death TEXT,
  mode_of_death TEXT,
  -- Signature
  authored_by UUID REFERENCES profiles(id),
  co_signed_by UUID REFERENCES profiles(id),
  signed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 22. BLOOD BANK
-- ============================================================

CREATE TABLE blood_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  blood_group TEXT,
  rhesus_factor TEXT,
  product_type blood_product,
  units_requested INTEGER,
  clinical_indication TEXT,
  urgency TEXT DEFAULT 'routine',
  crossmatch_status TEXT, -- 'pending','compatible','incompatible'
  units_issued INTEGER,
  status TEXT DEFAULT 'requested',
  requested_by UUID REFERENCES profiles(id),
  requested_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE transfusion_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  blood_request_id UUID REFERENCES blood_requests(id),
  product_type blood_product,
  unit_no TEXT NOT NULL,
  blood_group TEXT,
  volume_ml INTEGER,
  start_time TIMESTAMPTZ,
  end_time TIMESTAMPTZ,
  -- Observations
  pre_temp NUMERIC(5,2),
  pre_bp_systolic INTEGER,
  pre_bp_diastolic INTEGER,
  pre_pulse INTEGER,
  -- Reactions
  reaction_occurred BOOLEAN DEFAULT FALSE,
  reaction_type TEXT,
  reaction_management TEXT,
  outcome TEXT,
  transfused_by UUID REFERENCES profiles(id),
  witnessed_by UUID REFERENCES profiles(id),
  notes TEXT
);

-- ============================================================
-- 23. INFECTION CONTROL & ANTIMICROBIAL STEWARDSHIP
-- ============================================================

CREATE TABLE infection_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  infection_type TEXT,
  site TEXT,
  organism TEXT,
  is_hospital_acquired BOOLEAN DEFAULT FALSE,
  is_notifiable BOOLEAN DEFAULT FALSE,
  notification_sent BOOLEAN DEFAULT FALSE,
  isolation_required BOOLEAN DEFAULT FALSE,
  isolation_type TEXT,
  recorded_by UUID REFERENCES profiles(id),
  recorded_at TIMESTAMPTZ DEFAULT NOW(),
  notes TEXT
);

CREATE TABLE antimicrobial_reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  prescription_id UUID REFERENCES prescriptions(id),
  review_date DATE DEFAULT CURRENT_DATE,
  indication_appropriate BOOLEAN,
  culture_guided BOOLEAN DEFAULT FALSE,
  organism_isolated TEXT,
  sensitivity_result TEXT,
  recommendation TEXT,
  de_escalate BOOLEAN DEFAULT FALSE,
  reviewed_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 24. THEATRE & PROCEDURES
-- ============================================================

CREATE TABLE theatre_bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  admission_id UUID REFERENCES admissions(id),
  procedure_name TEXT NOT NULL,
  icd_procedure_code TEXT,
  theatre_no TEXT,
  scheduled_date DATE,
  scheduled_time TIME,
  duration_minutes INTEGER,
  urgency TEXT DEFAULT 'elective', -- 'elective','urgent','emergency'
  surgeon_id UUID REFERENCES profiles(id),
  anaesthetist_id UUID REFERENCES profiles(id),
  scrub_nurse_id UUID REFERENCES profiles(id),
  -- Pre-op
  pre_op_checklist_done BOOLEAN DEFAULT FALSE,
  consent_obtained BOOLEAN DEFAULT FALSE,
  fasting_confirmed BOOLEAN DEFAULT FALSE,
  allergy_checked BOOLEAN DEFAULT FALSE,
  site_marked BOOLEAN DEFAULT FALSE,
  -- Status
  status TEXT DEFAULT 'booked',
  cancellation_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE procedure_notes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  theatre_booking_id UUID REFERENCES theatre_bookings(id),
  procedure_name TEXT NOT NULL,
  procedure_date TIMESTAMPTZ,
  findings TEXT,
  technique TEXT,
  complications TEXT,
  implants_used TEXT,
  specimens_sent TEXT,
  estimated_blood_loss_ml INTEGER,
  post_op_orders TEXT,
  surgeon_id UUID REFERENCES profiles(id),
  anaesthetist_id UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE anaesthesia_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  theatre_booking_id UUID REFERENCES theatre_bookings(id),
  asa_grade TEXT, -- ASA physical status
  airway_assessment TEXT,
  type_of_anaesthesia TEXT, -- GA, spinal, epidural, regional, local
  induction_agents TEXT,
  maintenance_agents TEXT,
  intraoperative_events TEXT,
  reversal_agents TEXT,
  extubation_time TIMESTAMPTZ,
  recovery_room_notes TEXT,
  post_op_pain_score INTEGER,
  nausea_vomiting BOOLEAN DEFAULT FALSE,
  anaesthetist_id UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 25. MATERNAL & NEONATAL
-- ============================================================

CREATE TABLE antenatal_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  gravida INTEGER,
  para INTEGER,
  edd DATE, -- estimated due date by LMP
  edd_by_scan DATE,
  gestational_age_weeks INTEGER,
  booking_weight NUMERIC(6,2),
  booking_bp_systolic INTEGER,
  booking_bp_diastolic INTEGER,
  blood_group TEXT,
  rhesus_factor TEXT,
  hiv_status TEXT,
  syphilis_status TEXT,
  malaria_prophylaxis BOOLEAN DEFAULT FALSE,
  iron_folate_given BOOLEAN DEFAULT FALSE,
  tt_immunization TEXT,
  risk_factors TEXT,
  risk_level TEXT, -- 'low','medium','high'
  booked_by UUID REFERENCES profiles(id),
  visit_date DATE DEFAULT CURRENT_DATE,
  next_visit_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE delivery_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  delivery_date TIMESTAMPTZ,
  delivery_mode TEXT, -- 'svd','cs','assisted','breech'
  cs_indication TEXT,
  duration_labour_hours NUMERIC(5,2),
  birth_attendant_id UUID REFERENCES profiles(id),
  -- Neonate
  live_births INTEGER DEFAULT 0,
  stillbirths INTEGER DEFAULT 0,
  neonatal_deaths INTEGER DEFAULT 0,
  -- Maternal outcome
  maternal_outcome TEXT, -- 'alive','maternal_death'
  maternal_complications TEXT,
  blood_loss_ml INTEGER,
  postpartum_haemorrhage BOOLEAN DEFAULT FALSE,
  placenta_complete BOOLEAN DEFAULT TRUE,
  perineum_status TEXT,
  -- Postpartum
  postpartum_notes TEXT,
  postnatal_discharge_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE neonatal_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  delivery_id UUID REFERENCES delivery_records(id),
  mother_patient_id UUID REFERENCES patients(id),
  patient_id UUID REFERENCES patients(id), -- neonate's own patient record
  birth_weight_grams INTEGER,
  gestational_age_at_birth INTEGER,
  apgar_1min INTEGER,
  apgar_5min INTEGER,
  apgar_10min INTEGER,
  sex sex_type,
  resuscitation_required BOOLEAN DEFAULT FALSE,
  resuscitation_details TEXT,
  neonatal_condition TEXT,
  cord_condition TEXT,
  bcg_given BOOLEAN DEFAULT FALSE,
  opv0_given BOOLEAN DEFAULT FALSE,
  hep_b_given BOOLEAN DEFAULT FALSE,
  vitamin_k_given BOOLEAN DEFAULT FALSE,
  outcome TEXT, -- 'well','nicu','transferred','neonatal_death'
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 26. IMMUNIZATION
-- ============================================================

CREATE TABLE vaccines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  antigen TEXT,
  schedule_age TEXT, -- 'birth','6wks','10wks','14wks','9months','18months'
  doses_required INTEGER DEFAULT 1,
  route TEXT,
  site TEXT,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE immunization_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  vaccine_id UUID REFERENCES vaccines(id),
  vaccine_name TEXT NOT NULL,
  dose_number INTEGER DEFAULT 1,
  batch_no TEXT,
  expiry_date DATE,
  date_given DATE DEFAULT CURRENT_DATE,
  site TEXT,
  route TEXT,
  given_by UUID REFERENCES profiles(id),
  next_due_date DATE,
  notes TEXT
);

-- ============================================================
-- 27. ALERTS & NOTIFICATIONS
-- ============================================================

CREATE TABLE alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  alert_type alert_type NOT NULL,
  severity alert_severity DEFAULT 'medium',
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  linked_record_id UUID, -- lab_result_id, vital_id, etc.
  linked_record_type TEXT,
  triggered_by UUID REFERENCES profiles(id), -- NULL if system generated
  is_system_generated BOOLEAN DEFAULT TRUE,
  acknowledged_by UUID REFERENCES profiles(id),
  acknowledged_at TIMESTAMPTZ,
  escalated_to UUID REFERENCES profiles(id),
  escalated_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  resolution_notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sms_notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  appointment_id UUID REFERENCES appointments(id),
  phone_no TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT DEFAULT 'pending', -- 'pending','sent','failed','delivered'
  sent_at TIMESTAMPTZ,
  provider_response TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 28. TEACHING & RESEARCH
-- ============================================================

CREATE TABLE teaching_cases (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  encounter_id UUID REFERENCES encounters(id),
  patient_id UUID REFERENCES patients(id),
  title TEXT,
  learning_objectives TEXT,
  clinical_summary TEXT, -- de-identified
  key_findings TEXT,
  teaching_points TEXT,
  specialty TEXT,
  flagged_by UUID REFERENCES profiles(id),
  approved_by UUID REFERENCES profiles(id),
  is_approved BOOLEAN DEFAULT FALSE,
  is_de_identified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE research_registry (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  study_title TEXT NOT NULL,
  pi_name TEXT, -- principal investigator
  study_type TEXT,
  ethics_ref TEXT,
  start_date DATE,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE research_participants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  study_id UUID REFERENCES research_registry(id),
  enrolled_at TIMESTAMPTZ DEFAULT NOW(),
  consent_date DATE,
  withdrawn_at TIMESTAMPTZ,
  withdrawal_reason TEXT,
  enrolled_by UUID REFERENCES profiles(id)
);

-- ============================================================
-- 29. AUDIT & GOVERNANCE
-- ============================================================

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id),
  action TEXT NOT NULL, -- 'INSERT','UPDATE','DELETE','LOGIN','LOGOUT','VIEW'
  table_name TEXT,
  record_id UUID,
  old_data JSONB,
  new_data JSONB,
  ip_address INET,
  user_agent TEXT,
  session_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_user ON audit_logs(user_id, created_at DESC);
CREATE INDEX idx_audit_record ON audit_logs(table_name, record_id);
CREATE INDEX idx_audit_action ON audit_logs(action, created_at DESC);

CREATE TABLE login_attempts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT,
  ip_address INET,
  success BOOLEAN,
  failure_reason TEXT,
  attempted_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE incidents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id UUID REFERENCES patients(id),
  encounter_id UUID REFERENCES encounters(id),
  incident_date TIMESTAMPTZ,
  incident_type TEXT, -- 'medication_error','fall','procedure_complication','equipment','near_miss'
  description TEXT NOT NULL,
  immediate_action TEXT,
  severity TEXT, -- 'near_miss','no_harm','minor','moderate','severe','death'
  reported_by UUID REFERENCES profiles(id),
  reported_at TIMESTAMPTZ DEFAULT NOW(),
  reviewed_by UUID REFERENCES profiles(id),
  review_notes TEXT,
  status incident_status DEFAULT 'reported',
  root_cause TEXT,
  corrective_action TEXT,
  closed_at TIMESTAMPTZ
);

CREATE TABLE downtime_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  started_at TIMESTAMPTZ NOT NULL,
  ended_at TIMESTAMPTZ,
  type TEXT, -- 'power','network','server','maintenance'
  affected_services TEXT,
  description TEXT,
  reported_by UUID REFERENCES profiles(id),
  resolved_by UUID REFERENCES profiles(id),
  duration_minutes INTEGER GENERATED ALWAYS AS (
    CASE WHEN ended_at IS NOT NULL
    THEN EXTRACT(EPOCH FROM (ended_at - started_at))::INTEGER / 60
    ELSE NULL END
  ) STORED
);

CREATE TABLE system_config (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  key TEXT UNIQUE NOT NULL,
  value TEXT,
  description TEXT,
  updated_by UUID REFERENCES profiles(id),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 30. OFFLINE SYNC SUPPORT
-- ============================================================

CREATE TABLE sync_queue (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  device_id TEXT NOT NULL,
  user_id UUID REFERENCES profiles(id),
  table_name TEXT NOT NULL,
  record_id UUID,
  operation TEXT, -- 'INSERT','UPDATE','DELETE'
  payload JSONB NOT NULL,
  status TEXT DEFAULT 'pending', -- 'pending','synced','conflict','failed'
  conflict_details JSONB,
  created_offline_at TIMESTAMPTZ,
  synced_at TIMESTAMPTZ,
  attempts INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sync_devices (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  device_id TEXT UNIQUE NOT NULL,
  user_id UUID REFERENCES profiles(id),
  device_name TEXT,
  last_sync_at TIMESTAMPTZ,
  registered_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================

-- Profiles: DISABLE RLS entirely (system-managed, not user-facing)
-- Service role must be able to insert freely during signup
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;

ALTER TABLE patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE encounters ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinical_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE prescriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE lab_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

-- Clinicians can see all patients in their department
CREATE POLICY "Clinicians read patients" ON patients
  FOR SELECT USING (
    auth.uid() IN (
      SELECT id FROM profiles WHERE role IN (
        'clinician','nurse','pharmacist','lab_scientist',
        'radiologist','billing_officer','receptionist',
        'medical_director','super_admin','system_admin'
      )
    )
  );

-- Only admins can delete
CREATE POLICY "Only admins delete patients" ON patients
  FOR DELETE USING (
    auth.uid() IN (
      SELECT id FROM profiles WHERE role IN ('super_admin','medical_director')
    )
  );

-- Students see limited encounter data only (teaching mode)
CREATE POLICY "Students see approved teaching cases only" ON clinical_notes
  FOR SELECT USING (
    auth.uid() NOT IN (
      SELECT id FROM profiles WHERE role = 'student'
    )
    OR
    encounter_id IN (
      SELECT encounter_id FROM teaching_cases WHERE is_approved = TRUE AND is_de_identified = TRUE
    )
  );

-- Audit logs: only admins and governance officers
CREATE POLICY "Audit log access" ON audit_logs
  FOR SELECT USING (
    auth.uid() IN (
      SELECT id FROM profiles WHERE role IN (
        'super_admin','system_admin','medical_director','governance_officer','data_manager'
      )
    )
  );

-- ============================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================

-- Auto-generate hospital number
CREATE SEQUENCE hospital_no_seq START 1;
CREATE OR REPLACE FUNCTION generate_hospital_no()
RETURNS TRIGGER AS $$
BEGIN
  NEW.hospital_no := 'MUSTH-' || TO_CHAR(NOW(), 'YYYY') || '-' ||
    LPAD(nextval('hospital_no_seq')::TEXT, 6, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_hospital_no
  BEFORE INSERT ON patients
  FOR EACH ROW
  WHEN (NEW.hospital_no IS NULL)
  EXECUTE FUNCTION generate_hospital_no();

-- Auto-generate invoice number
CREATE SEQUENCE invoice_no_seq START 1;
CREATE OR REPLACE FUNCTION generate_invoice_no()
RETURNS TRIGGER AS $$
BEGIN
  NEW.invoice_no := 'INV-' || TO_CHAR(NOW(), 'YYYYMM') || '-' ||
    LPAD(nextval('invoice_no_seq')::TEXT, 5, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_invoice_no
  BEFORE INSERT ON invoices
  FOR EACH ROW
  WHEN (NEW.invoice_no IS NULL)
  EXECUTE FUNCTION generate_invoice_no();

-- Audit trigger function
CREATE OR REPLACE FUNCTION fn_audit_trigger()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO audit_logs (user_id, action, table_name, record_id, old_data, new_data)
  VALUES (
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    COALESCE(NEW.id, OLD.id),
    CASE WHEN TG_OP = 'DELETE' THEN row_to_json(OLD)::JSONB ELSE NULL END,
    CASE WHEN TG_OP IN ('INSERT','UPDATE') THEN row_to_json(NEW)::JSONB ELSE NULL END
  );
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Apply audit trigger to key tables
CREATE TRIGGER audit_patients AFTER INSERT OR UPDATE OR DELETE ON patients
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_clinical_notes AFTER INSERT OR UPDATE OR DELETE ON clinical_notes
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_prescriptions AFTER INSERT OR UPDATE OR DELETE ON prescriptions
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_dispense_records AFTER INSERT OR UPDATE OR DELETE ON dispense_records
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_diagnoses AFTER INSERT OR UPDATE OR DELETE ON diagnoses
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_lab_results AFTER INSERT OR UPDATE OR DELETE ON lab_results
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_invoices AFTER INSERT OR UPDATE OR DELETE ON invoices
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();
CREATE TRIGGER audit_payments AFTER INSERT OR UPDATE OR DELETE ON payments
  FOR EACH ROW EXECUTE FUNCTION fn_audit_trigger();

-- Critical lab result alert trigger
CREATE OR REPLACE FUNCTION fn_critical_lab_alert()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.is_critical = TRUE THEN
    INSERT INTO alerts (patient_id, alert_type, severity, title, message, linked_record_id, linked_record_type, is_system_generated)
    SELECT
      lo.patient_id,
      'critical_lab',
      'critical',
      'CRITICAL LAB RESULT: ' || NEW.test_name,
      'Critical result: ' || NEW.result_value || ' ' || COALESCE(NEW.unit, '') || '. Reference: ' || COALESCE(NEW.reference_range, 'N/A'),
      NEW.id,
      'lab_result',
      TRUE
    FROM lab_orders lo WHERE lo.id = NEW.order_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_critical_lab_alert
  AFTER INSERT OR UPDATE ON lab_results
  FOR EACH ROW EXECUTE FUNCTION fn_critical_lab_alert();

-- EWS alert trigger on vitals
CREATE OR REPLACE FUNCTION fn_ews_alert()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.early_warning_score >= 5 THEN
    INSERT INTO alerts (patient_id, encounter_id, alert_type, severity, title, message, linked_record_id, linked_record_type, is_system_generated)
    VALUES (
      NEW.patient_id,
      NEW.encounter_id,
      'early_warning_score',
      CASE WHEN NEW.early_warning_score >= 7 THEN 'critical' ELSE 'high' END,
      'HIGH EARLY WARNING SCORE',
      'EWS score: ' || NEW.early_warning_score || '. Immediate clinical review required.',
      NEW.id,
      'vitals',
      TRUE
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ews_alert
  AFTER INSERT ON vitals
  FOR EACH ROW EXECUTE FUNCTION fn_ews_alert();

-- Update invoice totals when items change
CREATE OR REPLACE FUNCTION fn_update_invoice_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE invoices SET
    subtotal = (SELECT COALESCE(SUM(total_price), 0) FROM invoice_items WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id)),
    total_amount = (SELECT COALESCE(SUM(total_price), 0) FROM invoice_items WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id)) - COALESCE(discount, 0) + COALESCE(tax, 0),
    updated_at = NOW()
  WHERE id = COALESCE(NEW.invoice_id, OLD.invoice_id);
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_invoice_total
  AFTER INSERT OR UPDATE OR DELETE ON invoice_items
  FOR EACH ROW EXECUTE FUNCTION fn_update_invoice_total();

-- Update bed status on admission
CREATE OR REPLACE FUNCTION fn_bed_status_on_admission()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.bed_id IS NOT NULL THEN
    UPDATE beds SET status = 'occupied', updated_at = NOW() WHERE id = NEW.bed_id;
  ELSIF TG_OP = 'UPDATE' AND NEW.status IN ('discharged','deceased','transferred') AND OLD.bed_id IS NOT NULL THEN
    UPDATE beds SET status = 'available', updated_at = NOW() WHERE id = OLD.bed_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bed_status
  AFTER INSERT OR UPDATE ON admissions
  FOR EACH ROW EXECUTE FUNCTION fn_bed_status_on_admission();

-- Update payment status on invoice
CREATE OR REPLACE FUNCTION fn_update_invoice_payment_status()
RETURNS TRIGGER AS $$
DECLARE
  v_total NUMERIC;
  v_paid NUMERIC;
BEGIN
  SELECT total_amount, COALESCE(SUM(p.amount), 0)
  INTO v_total, v_paid
  FROM invoices i
  LEFT JOIN payments p ON p.invoice_id = i.id
  WHERE i.id = NEW.invoice_id
  GROUP BY i.total_amount;

  UPDATE invoices SET
    amount_paid = v_paid,
    status = CASE
      WHEN v_paid >= v_total THEN 'paid'
      WHEN v_paid > 0 THEN 'partially_paid'
      ELSE status
    END,
    updated_at = NOW()
  WHERE id = NEW.invoice_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_invoice_payment_status
  AFTER INSERT ON payments
  FOR EACH ROW EXECUTE FUNCTION fn_update_invoice_payment_status();

-- updated_at auto-update
CREATE OR REPLACE FUNCTION fn_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_patients_updated BEFORE UPDATE ON patients
  FOR EACH ROW EXECUTE FUNCTION fn_updated_at();
CREATE TRIGGER trg_admissions_updated BEFORE UPDATE ON admissions
  FOR EACH ROW EXECUTE FUNCTION fn_updated_at();
CREATE TRIGGER trg_encounters_updated BEFORE UPDATE ON encounters
  FOR EACH ROW EXECUTE FUNCTION fn_updated_at();
CREATE TRIGGER trg_invoices_updated BEFORE UPDATE ON invoices
  FOR EACH ROW EXECUTE FUNCTION fn_updated_at();
CREATE TRIGGER trg_care_plans_updated BEFORE UPDATE ON care_plans
  FOR EACH ROW EXECUTE FUNCTION fn_updated_at();

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO facilities (name, facility_code, district, region) VALUES
  ('MUST EMR', 'MUSTH', 'Thyolo', 'Southern');

INSERT INTO system_config (key, value, description) VALUES
  ('hospital_name', 'MUST EMR', 'Facility display name'),
  ('session_timeout_minutes', '30', 'Auto logout after inactivity'),
  ('max_login_attempts', '5', 'Lock account after N failed attempts'),
  ('ews_alert_threshold', '5', 'EWS score to trigger alert'),
  ('low_stock_threshold_percent', '20', 'Alert when stock below X% of reorder level'),
  ('sync_interval_minutes', '5', 'Offline sync frequency');

