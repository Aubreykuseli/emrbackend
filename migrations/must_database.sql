--
-- PostgreSQL database dump
--

\restrict Q6aDpsOoaztMZhs0BjuUnPVKJ8g1DYnsSJfm6ObLVjiniwr2cDme7OBOsS68ME0

-- Dumped from database version 17.6
-- Dumped by pg_dump version 18.2

-- Started on 2026-07-15 15:42:08

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 106 (class 2615 OID 40759)
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO postgres;

--
-- TOC entry 1356 (class 1247 OID 40984)
-- Name: admission_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.admission_status AS ENUM (
    'pending',
    'admitted',
    'transferred',
    'discharged',
    'deceased'
);


ALTER TYPE public.admission_status OWNER TO postgres;

--
-- TOC entry 1380 (class 1247 OID 41102)
-- Name: alert_severity; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.alert_severity AS ENUM (
    'low',
    'medium',
    'high',
    'critical'
);


ALTER TYPE public.alert_severity OWNER TO postgres;

--
-- TOC entry 1377 (class 1247 OID 41080)
-- Name: alert_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.alert_type AS ENUM (
    'critical_lab',
    'abnormal_vital',
    'allergy',
    'drug_interaction',
    'duplicate_patient',
    'critical_imaging',
    'medication_due',
    'early_warning_score',
    'sepsis',
    'equipment_downtime'
);


ALTER TYPE public.alert_type OWNER TO postgres;

--
-- TOC entry 1347 (class 1247 OID 40940)
-- Name: appointment_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.appointment_status AS ENUM (
    'booked',
    'confirmed',
    'checked_in',
    'in_progress',
    'completed',
    'cancelled',
    'missed',
    'rescheduled'
);


ALTER TYPE public.appointment_status OWNER TO postgres;

--
-- TOC entry 1359 (class 1247 OID 40996)
-- Name: bed_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.bed_status AS ENUM (
    'available',
    'occupied',
    'maintenance',
    'reserved'
);


ALTER TYPE public.bed_status OWNER TO postgres;

--
-- TOC entry 1403 (class 1247 OID 41218)
-- Name: blood_product; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.blood_product AS ENUM (
    'whole_blood',
    'packed_rbc',
    'ffp',
    'platelets',
    'cryoprecipitate',
    'albumin'
);


ALTER TYPE public.blood_product OWNER TO postgres;

--
-- TOC entry 1400 (class 1247 OID 41202)
-- Name: ckd_stage; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.ckd_stage AS ENUM (
    '1',
    '2',
    '3a',
    '3b',
    '4',
    '5',
    '5d'
);


ALTER TYPE public.ckd_stage OWNER TO postgres;

--
-- TOC entry 1412 (class 1247 OID 41256)
-- Name: consent_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.consent_type AS ENUM (
    'care',
    'teaching',
    'research',
    'data_use',
    'photography',
    'procedure'
);


ALTER TYPE public.consent_type OWNER TO postgres;

--
-- TOC entry 1397 (class 1247 OID 41190)
-- Name: dialysis_access_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.dialysis_access_type AS ENUM (
    'avf',
    'avg',
    'tunnelled_line',
    'temporary_catheter',
    'pd_catheter'
);


ALTER TYPE public.dialysis_access_type OWNER TO postgres;

--
-- TOC entry 1368 (class 1247 OID 41036)
-- Name: dispense_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.dispense_status AS ENUM (
    'pending',
    'dispensed',
    'partial',
    'returned',
    'cancelled'
);


ALTER TYPE public.dispense_status OWNER TO postgres;

--
-- TOC entry 1344 (class 1247 OID 40928)
-- Name: encounter_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.encounter_status AS ENUM (
    'open',
    'completed',
    'cancelled',
    'transferred',
    'deceased'
);


ALTER TYPE public.encounter_status OWNER TO postgres;

--
-- TOC entry 1341 (class 1247 OID 40910)
-- Name: encounter_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.encounter_type AS ENUM (
    'outpatient',
    'inpatient',
    'emergency',
    'dialysis',
    'icu',
    'theatre',
    'antenatal',
    'postnatal'
);


ALTER TYPE public.encounter_type OWNER TO postgres;

--
-- TOC entry 1415 (class 1247 OID 41270)
-- Name: gender_identity; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.gender_identity AS ENUM (
    'man',
    'woman',
    'non_binary',
    'prefer_not_to_say',
    'other'
);


ALTER TYPE public.gender_identity OWNER TO postgres;

--
-- TOC entry 1389 (class 1247 OID 41156)
-- Name: imaging_modality; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.imaging_modality AS ENUM (
    'xray',
    'ultrasound',
    'ct',
    'mri',
    'fluoroscopy',
    'mammography',
    'echocardiography',
    'other'
);


ALTER TYPE public.imaging_modality OWNER TO postgres;

--
-- TOC entry 1392 (class 1247 OID 41174)
-- Name: imaging_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.imaging_status AS ENUM (
    'requested',
    'scheduled',
    'in_progress',
    'images_acquired',
    'reported',
    'verified',
    'cancelled'
);


ALTER TYPE public.imaging_status OWNER TO postgres;

--
-- TOC entry 1409 (class 1247 OID 41246)
-- Name: incident_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.incident_status AS ENUM (
    'reported',
    'under_review',
    'resolved',
    'closed'
);


ALTER TYPE public.incident_status OWNER TO postgres;

--
-- TOC entry 1371 (class 1247 OID 41048)
-- Name: invoice_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.invoice_status AS ENUM (
    'draft',
    'issued',
    'partially_paid',
    'paid',
    'waived',
    'cancelled',
    'overdue'
);


ALTER TYPE public.invoice_status OWNER TO postgres;

--
-- TOC entry 1362 (class 1247 OID 41006)
-- Name: lab_order_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.lab_order_status AS ENUM (
    'ordered',
    'specimen_collected',
    'processing',
    'resulted',
    'verified',
    'reported',
    'cancelled'
);


ALTER TYPE public.lab_order_status OWNER TO postgres;

--
-- TOC entry 1383 (class 1247 OID 41112)
-- Name: note_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.note_type AS ENUM (
    'history_physical',
    'admission_note',
    'progress_note',
    'consultation_note',
    'procedure_note',
    'discharge_summary',
    'nursing_note',
    'handover_note',
    'anesthesia_note',
    'theatre_note',
    'icu_note',
    'emergency_note'
);


ALTER TYPE public.note_type OWNER TO postgres;

--
-- TOC entry 1335 (class 1247 OID 40882)
-- Name: patient_category; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.patient_category AS ENUM (
    'outpatient',
    'inpatient',
    'student',
    'staff',
    'private',
    'referred',
    'emergency',
    'research_participant'
);


ALTER TYPE public.patient_category OWNER TO postgres;

--
-- TOC entry 1374 (class 1247 OID 41064)
-- Name: payment_method; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.payment_method AS ENUM (
    'cash',
    'mobile_money',
    'insurance',
    'bank_transfer',
    'waiver',
    'nhima',
    'other'
);


ALTER TYPE public.payment_method OWNER TO postgres;

--
-- TOC entry 1365 (class 1247 OID 41022)
-- Name: prescription_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.prescription_status AS ENUM (
    'draft',
    'active',
    'dispensed',
    'partially_dispensed',
    'cancelled',
    'expired'
);


ALTER TYPE public.prescription_status OWNER TO postgres;

--
-- TOC entry 1350 (class 1247 OID 40958)
-- Name: queue_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.queue_status AS ENUM (
    'waiting',
    'called',
    'in_consultation',
    'completed',
    'skipped',
    'fast_tracked'
);


ALTER TYPE public.queue_status OWNER TO postgres;

--
-- TOC entry 1386 (class 1247 OID 41138)
-- Name: sample_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.sample_type AS ENUM (
    'blood',
    'urine',
    'stool',
    'sputum',
    'csf',
    'swab',
    'tissue',
    'other'
);


ALTER TYPE public.sample_type OWNER TO postgres;

--
-- TOC entry 1338 (class 1247 OID 40900)
-- Name: sex_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.sex_type AS ENUM (
    'male',
    'female',
    'intersex',
    'unknown'
);


ALTER TYPE public.sex_type OWNER TO postgres;

--
-- TOC entry 1406 (class 1247 OID 41232)
-- Name: stock_transaction_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.stock_transaction_type AS ENUM (
    'receipt',
    'dispensed',
    'adjustment',
    'expired',
    'returned',
    'transferred'
);


ALTER TYPE public.stock_transaction_type OWNER TO postgres;

--
-- TOC entry 1353 (class 1247 OID 40972)
-- Name: triage_category; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.triage_category AS ENUM (
    'immediate',
    'urgent',
    'less_urgent',
    'non_urgent',
    'deceased'
);


ALTER TYPE public.triage_category OWNER TO postgres;

--
-- TOC entry 1332 (class 1247 OID 40844)
-- Name: user_role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_role AS ENUM (
    'super_admin',
    'system_admin',
    'medical_director',
    'clinician',
    'nurse',
    'pharmacist',
    'lab_scientist',
    'radiologist',
    'radiographer',
    'billing_officer',
    'receptionist',
    'ward_clerk',
    'dialysis_nurse',
    'icu_nurse',
    'student',
    'supervisor',
    'data_manager',
    'governance_officer',
    'clinical_officer',
    'specialist',
    'surgeon',
    'anesthetist',
    'surgical_coordinator'
);


ALTER TYPE public.user_role OWNER TO postgres;

--
-- TOC entry 596 (class 1255 OID 43305)
-- Name: fn_audit_trigger(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_audit_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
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
$$;


ALTER FUNCTION public.fn_audit_trigger() OWNER TO postgres;

--
-- TOC entry 600 (class 1255 OID 43320)
-- Name: fn_bed_status_on_admission(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_bed_status_on_admission() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.bed_id IS NOT NULL THEN
    UPDATE beds SET status = 'occupied', updated_at = NOW() WHERE id = NEW.bed_id;
  ELSIF TG_OP = 'UPDATE' AND NEW.status IN ('discharged','deceased','transferred') AND OLD.bed_id IS NOT NULL THEN
    UPDATE beds SET status = 'available', updated_at = NOW() WHERE id = OLD.bed_id;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_bed_status_on_admission() OWNER TO postgres;

--
-- TOC entry 597 (class 1255 OID 43314)
-- Name: fn_critical_lab_alert(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_critical_lab_alert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


ALTER FUNCTION public.fn_critical_lab_alert() OWNER TO postgres;

--
-- TOC entry 598 (class 1255 OID 43316)
-- Name: fn_ews_alert(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_ews_alert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


ALTER FUNCTION public.fn_ews_alert() OWNER TO postgres;

--
-- TOC entry 601 (class 1255 OID 43322)
-- Name: fn_update_invoice_payment_status(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_update_invoice_payment_status() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


ALTER FUNCTION public.fn_update_invoice_payment_status() OWNER TO postgres;

--
-- TOC entry 599 (class 1255 OID 43318)
-- Name: fn_update_invoice_total(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_update_invoice_total() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  UPDATE invoices SET
    subtotal = (SELECT COALESCE(SUM(total_price), 0) FROM invoice_items WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id)),
    total_amount = (SELECT COALESCE(SUM(total_price), 0) FROM invoice_items WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id)) - COALESCE(discount, 0) + COALESCE(tax, 0),
    updated_at = NOW()
  WHERE id = COALESCE(NEW.invoice_id, OLD.invoice_id);
  RETURN COALESCE(NEW, OLD);
END;
$$;


ALTER FUNCTION public.fn_update_invoice_total() OWNER TO postgres;

--
-- TOC entry 602 (class 1255 OID 43324)
-- Name: fn_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = NOW();
  NEW.version = COALESCE(OLD.version, 0) + 1;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_updated_at() OWNER TO postgres;

--
-- TOC entry 594 (class 1255 OID 43300)
-- Name: generate_hospital_no(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.generate_hospital_no() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.hospital_no := 'MUSTH-' || TO_CHAR(NOW(), 'YYYY') || '-' ||
    LPAD(nextval('hospital_no_seq')::TEXT, 6, '0');
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.generate_hospital_no() OWNER TO postgres;

--
-- TOC entry 595 (class 1255 OID 43303)
-- Name: generate_invoice_no(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.generate_invoice_no() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.invoice_no := 'INV-' || TO_CHAR(NOW(), 'YYYYMM') || '-' ||
    LPAD(nextval('invoice_no_seq')::TEXT, 5, '0');
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.generate_invoice_no() OWNER TO postgres;

--
-- TOC entry 603 (class 1255 OID 43793)
-- Name: handle_new_auth_user(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.handle_new_auth_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role, is_active)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NULLIF(NEW.raw_user_meta_data->>'full_name', ''), split_part(NEW.email, '@', 1)),
    -- Default new/orphaned signups to the lowest-privilege role.
    -- An admin must assign the correct role from the Users screen
    -- (PUT /api/admin/users/:id/role) — this default is only a safety net
    -- so the account is never left completely broken.
    COALESCE(NULLIF(NEW.raw_user_meta_data->>'role', ''), 'receptionist')::public.user_role,
    true
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;


ALTER FUNCTION public.handle_new_auth_user() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 393 (class 1259 OID 41758)
-- Name: admissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.admissions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    ward_id uuid,
    bed_id uuid,
    admission_type text DEFAULT 'elective'::text,
    admission_diagnosis text,
    admitting_clinician_id uuid,
    admitting_team text,
    admission_date timestamp with time zone DEFAULT now(),
    expected_discharge_date date,
    actual_discharge_date timestamp with time zone,
    discharge_destination text,
    discharge_condition text,
    status public.admission_status DEFAULT 'admitted'::public.admission_status,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 1 NOT NULL,
    updated_by uuid
);


ALTER TABLE public.admissions OWNER TO postgres;

--
-- TOC entry 5106 (class 0 OID 0)
-- Dependencies: 393
-- Name: COLUMN admissions.version; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.admissions.version IS 'See public.patients.version.';


--
-- TOC entry 439 (class 1259 OID 43051)
-- Name: alerts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alerts (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    alert_type public.alert_type NOT NULL,
    severity public.alert_severity DEFAULT 'medium'::public.alert_severity,
    title text NOT NULL,
    message text NOT NULL,
    linked_record_id uuid,
    linked_record_type text,
    triggered_by uuid,
    is_system_generated boolean DEFAULT true,
    acknowledged_by uuid,
    acknowledged_at timestamp with time zone,
    escalated_to uuid,
    escalated_at timestamp with time zone,
    resolved_at timestamp with time zone,
    resolution_notes text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.alerts OWNER TO postgres;

--
-- TOC entry 387 (class 1259 OID 41595)
-- Name: allergies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.allergies (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    allergen text NOT NULL,
    allergen_type text,
    reaction text,
    severity text,
    status text DEFAULT 'active'::text,
    reported_by uuid,
    reported_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.allergies OWNER TO postgres;

--
-- TOC entry 433 (class 1259 OID 42901)
-- Name: anaesthesia_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.anaesthesia_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    theatre_booking_id uuid,
    asa_grade text,
    airway_assessment text,
    type_of_anaesthesia text,
    induction_agents text,
    maintenance_agents text,
    intraoperative_events text,
    reversal_agents text,
    extubation_time timestamp with time zone,
    recovery_room_notes text,
    post_op_pain_score integer,
    nausea_vomiting boolean DEFAULT false,
    anaesthetist_id uuid,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.anaesthesia_records OWNER TO postgres;

--
-- TOC entry 434 (class 1259 OID 42926)
-- Name: antenatal_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.antenatal_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    gravida integer,
    para integer,
    edd date,
    edd_by_scan date,
    gestational_age_weeks integer,
    booking_weight numeric(6,2),
    booking_bp_systolic integer,
    booking_bp_diastolic integer,
    blood_group text,
    rhesus_factor text,
    hiv_status text,
    syphilis_status text,
    malaria_prophylaxis boolean DEFAULT false,
    iron_folate_given boolean DEFAULT false,
    tt_immunization text,
    risk_factors text,
    risk_level text,
    booked_by uuid,
    visit_date date DEFAULT CURRENT_DATE,
    next_visit_date date,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.antenatal_records OWNER TO postgres;

--
-- TOC entry 430 (class 1259 OID 42794)
-- Name: antimicrobial_reviews; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.antimicrobial_reviews (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    prescription_id uuid,
    review_date date DEFAULT CURRENT_DATE,
    indication_appropriate boolean,
    culture_guided boolean DEFAULT false,
    organism_isolated text,
    sensitivity_result text,
    recommendation text,
    de_escalate boolean DEFAULT false,
    reviewed_by uuid,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.antimicrobial_reviews OWNER TO postgres;

--
-- TOC entry 453 (class 1259 OID 43869)
-- Name: applied_mutations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.applied_mutations (
    mutation_id uuid NOT NULL,
    entity_type text NOT NULL,
    entity_id uuid,
    operation text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_by uuid,
    result_status text DEFAULT 'applied'::text NOT NULL,
    device_id text,
    CONSTRAINT applied_mutations_operation_check CHECK ((operation = ANY (ARRAY['create'::text, 'update'::text, 'delete'::text]))),
    CONSTRAINT applied_mutations_result_status_check CHECK ((result_status = ANY (ARRAY['applied'::text, 'conflict'::text, 'rejected'::text])))
);


ALTER TABLE public.applied_mutations OWNER TO postgres;

--
-- TOC entry 5113 (class 0 OID 0)
-- Dependencies: 453
-- Name: TABLE applied_mutations; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.applied_mutations IS 'Idempotent-replay ledger for the offline outbox. Backend upserts here first (mutation_id unique, PK) before applying an entity write; a repeat POST with the same mutation_id is dropped as a duplicate, never reapplied.';


--
-- TOC entry 383 (class 1259 OID 41475)
-- Name: appointments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    department_id uuid,
    provider_id uuid,
    scheduled_at timestamp with time zone NOT NULL,
    duration_minutes integer DEFAULT 30,
    appointment_type text,
    status public.appointment_status DEFAULT 'booked'::public.appointment_status,
    reason text,
    notes text,
    is_walk_in boolean DEFAULT false,
    sms_reminder_sent boolean DEFAULT false,
    booked_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 1 NOT NULL,
    updated_by uuid
);


ALTER TABLE public.appointments OWNER TO postgres;

--
-- TOC entry 5115 (class 0 OID 0)
-- Dependencies: 383
-- Name: COLUMN appointments.version; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.appointments.version IS 'See public.patients.version.';


--
-- TOC entry 444 (class 1259 OID 43172)
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_logs (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    user_id uuid,
    action text NOT NULL,
    table_name text,
    record_id uuid,
    old_data jsonb,
    new_data jsonb,
    ip_address inet,
    user_agent text,
    session_id text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.audit_logs OWNER TO postgres;

--
-- TOC entry 376 (class 1259 OID 41324)
-- Name: beds; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.beds (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    ward_id uuid,
    bed_number text NOT NULL,
    status public.bed_status DEFAULT 'available'::public.bed_status,
    notes text,
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.beds OWNER TO postgres;

--
-- TOC entry 427 (class 1259 OID 42711)
-- Name: blood_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.blood_requests (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    blood_group text,
    rhesus_factor text,
    product_type public.blood_product,
    units_requested integer,
    clinical_indication text,
    urgency text DEFAULT 'routine'::text,
    crossmatch_status text,
    units_issued integer,
    status text DEFAULT 'requested'::text,
    requested_by uuid,
    requested_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.blood_requests OWNER TO postgres;

--
-- TOC entry 398 (class 1259 OID 41921)
-- Name: care_plans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.care_plans (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    admission_id uuid,
    goal text NOT NULL,
    intervention text NOT NULL,
    expected_outcome text,
    evaluation text,
    start_date date DEFAULT CURRENT_DATE,
    review_date date,
    status text DEFAULT 'active'::text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.care_plans OWNER TO postgres;

--
-- TOC entry 389 (class 1259 OID 41635)
-- Name: clinical_notes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clinical_notes (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    note_type public.note_type NOT NULL,
    subjective text,
    objective text,
    assessment text,
    plan text,
    content text,
    presenting_complaint text,
    hpc text,
    review_of_systems text,
    examination_findings text,
    differential_diagnosis text,
    clinical_decision text,
    authored_by uuid,
    co_signed_by uuid,
    signed_at timestamp with time zone,
    is_amended boolean DEFAULT false,
    amended_at timestamp with time zone,
    amended_by uuid,
    amendment_reason text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.clinical_notes OWNER TO postgres;

--
-- TOC entry 388 (class 1259 OID 41615)
-- Name: current_medications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.current_medications (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    drug_name text NOT NULL,
    dose text,
    route text,
    frequency text,
    started_date date,
    stopped_date date,
    indication text,
    prescriber text,
    is_active boolean DEFAULT true,
    recorded_by uuid,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.current_medications OWNER TO postgres;

--
-- TOC entry 435 (class 1259 OID 42953)
-- Name: delivery_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.delivery_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    delivery_date timestamp with time zone,
    delivery_mode text,
    cs_indication text,
    duration_labour_hours numeric(5,2),
    birth_attendant_id uuid,
    live_births integer DEFAULT 0,
    stillbirths integer DEFAULT 0,
    neonatal_deaths integer DEFAULT 0,
    maternal_outcome text,
    maternal_complications text,
    blood_loss_ml integer,
    postpartum_haemorrhage boolean DEFAULT false,
    placenta_complete boolean DEFAULT true,
    perineum_status text,
    postpartum_notes text,
    postnatal_discharge_date date,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.delivery_records OWNER TO postgres;

--
-- TOC entry 374 (class 1259 OID 41293)
-- Name: departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.departments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    facility_id uuid,
    name text NOT NULL,
    code text,
    type text,
    floor text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.departments OWNER TO postgres;

--
-- TOC entry 390 (class 1259 OID 41670)
-- Name: diagnoses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.diagnoses (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    icd_code text,
    icd_version text DEFAULT 'ICD-10'::text,
    description text NOT NULL,
    type text DEFAULT 'primary'::text,
    status text DEFAULT 'confirmed'::text,
    onset_date date,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.diagnoses OWNER TO postgres;

--
-- TOC entry 420 (class 1259 OID 42519)
-- Name: dialysis_patients; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dialysis_patients (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    ckd_stage public.ckd_stage,
    dialysis_start_date date,
    access_type public.dialysis_access_type,
    access_site text,
    target_weight_kg numeric(6,2),
    dialysis_frequency text,
    is_active boolean DEFAULT true,
    registered_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.dialysis_patients OWNER TO postgres;

--
-- TOC entry 421 (class 1259 OID 42542)
-- Name: dialysis_prescriptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dialysis_prescriptions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    dialysis_type text DEFAULT 'haemodialysis'::text,
    blood_flow_rate integer,
    dialysate_flow_rate integer,
    dialyzer_type text,
    session_duration_hours numeric(4,2),
    anticoagulant text,
    anticoagulant_dose text,
    fluid_removal_target_ml integer,
    prescribed_by uuid,
    valid_from date,
    valid_to date,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.dialysis_prescriptions OWNER TO postgres;

--
-- TOC entry 422 (class 1259 OID 42562)
-- Name: dialysis_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dialysis_sessions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    prescription_id uuid,
    session_date date DEFAULT CURRENT_DATE,
    machine_no text,
    start_time timestamp with time zone,
    end_time timestamp with time zone,
    pre_weight_kg numeric(6,2),
    post_weight_kg numeric(6,2),
    fluid_removed_ml integer,
    pre_bp_systolic integer,
    pre_bp_diastolic integer,
    post_bp_systolic integer,
    post_bp_diastolic integer,
    access_type public.dialysis_access_type,
    access_condition text,
    complications text,
    session_outcome text,
    early_termination_reason text,
    status text DEFAULT 'scheduled'::text,
    nurse_id uuid,
    notes text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.dialysis_sessions OWNER TO postgres;

--
-- TOC entry 426 (class 1259 OID 42671)
-- Name: discharge_summaries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.discharge_summaries (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    admission_id uuid,
    admission_date date,
    discharge_date date,
    admitting_diagnosis text,
    final_diagnosis text,
    procedures_performed text,
    significant_findings text,
    treatment_summary text,
    condition_at_discharge text,
    discharge_medications text,
    follow_up_instructions text,
    follow_up_date date,
    follow_up_department uuid,
    referral_on_discharge text,
    is_death_summary boolean DEFAULT false,
    date_of_death timestamp with time zone,
    cause_of_death text,
    mode_of_death text,
    authored_by uuid,
    co_signed_by uuid,
    signed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.discharge_summaries OWNER TO postgres;

--
-- TOC entry 411 (class 1259 OID 42287)
-- Name: dispense_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dispense_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    prescription_id uuid,
    patient_id uuid,
    drug_id uuid,
    batch_no text,
    expiry_date date,
    quantity_dispensed integer NOT NULL,
    unit text,
    status public.dispense_status DEFAULT 'dispensed'::public.dispense_status,
    dispensed_by uuid,
    dispensed_at timestamp with time zone DEFAULT now(),
    counselling_given boolean DEFAULT false,
    notes text
);


ALTER TABLE public.dispense_records OWNER TO postgres;

--
-- TOC entry 447 (class 1259 OID 43228)
-- Name: downtime_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.downtime_logs (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    started_at timestamp with time zone NOT NULL,
    ended_at timestamp with time zone,
    type text,
    affected_services text,
    description text,
    reported_by uuid,
    resolved_by uuid,
    duration_minutes integer GENERATED ALWAYS AS (
CASE
    WHEN (ended_at IS NOT NULL) THEN ((EXTRACT(epoch FROM (ended_at - started_at)))::integer / 60)
    ELSE NULL::integer
END) STORED
);


ALTER TABLE public.downtime_logs OWNER TO postgres;

--
-- TOC entry 408 (class 1259 OID 42213)
-- Name: drug_catalogue; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.drug_catalogue (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    generic_name text NOT NULL,
    brand_name text,
    formulation text,
    strength text,
    unit text,
    drug_class text,
    controlled_drug boolean DEFAULT false,
    controlled_schedule text,
    is_on_essential_list boolean DEFAULT false,
    max_paediatric_dose text,
    renal_caution boolean DEFAULT false,
    hepatic_caution boolean DEFAULT false,
    pregnancy_category text,
    breastfeeding_safe boolean,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.drug_catalogue OWNER TO postgres;

--
-- TOC entry 409 (class 1259 OID 42227)
-- Name: drug_interactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.drug_interactions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    drug_a_id uuid,
    drug_b_id uuid,
    severity text,
    description text,
    management text
);


ALTER TABLE public.drug_interactions OWNER TO postgres;

--
-- TOC entry 400 (class 1259 OID 41972)
-- Name: emergency_registrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.emergency_registrations (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    arrival_time timestamp with time zone DEFAULT now(),
    arrival_mode text,
    triage_category public.triage_category,
    triage_time timestamp with time zone,
    presenting_emergency text NOT NULL,
    initial_vital_signs jsonb,
    is_unidentified boolean DEFAULT false,
    temp_name text,
    outcome text,
    outcome_time timestamp with time zone,
    triaged_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    -- ADDED (see migrations/2026071601_emergency_offline_sync.sql): needed
    -- for the Flutter offline sync engine's delta-pull
    -- (GET /emergency/changes orders/filters by updated_at, same pattern
    -- as admissions/appointments) and for optimistic-concurrency checks
    -- (baseVersion) on updateTriageScore. Without these, emergencies had
    -- no way to participate in offline sync the way admissions/patients/
    -- appointments/queue entries already do.
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 0
);


ALTER TABLE public.emergency_registrations OWNER TO postgres;

--
-- TOC entry 385 (class 1259 OID 41540)
-- Name: encounters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.encounters (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_type public.encounter_type NOT NULL,
    department_id uuid,
    primary_clinician_id uuid,
    visit_date date DEFAULT CURRENT_DATE,
    start_time timestamp with time zone DEFAULT now(),
    end_time timestamp with time zone,
    status public.encounter_status DEFAULT 'open'::public.encounter_status,
    chief_complaint text,
    referral_reason text,
    referred_to_dept uuid,
    referred_from_facility text,
    outcome text,
    follow_up_date date,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.encounters OWNER TO postgres;

--
-- TOC entry 373 (class 1259 OID 41281)
-- Name: facilities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.facilities (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    name text NOT NULL,
    facility_code text,
    address text,
    district text,
    region text,
    phone text,
    email text,
    moh_facility_id text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.facilities OWNER TO postgres;

--
-- TOC entry 395 (class 1259 OID 41840)
-- Name: fluid_balance; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fluid_balance (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    admission_id uuid,
    patient_id uuid,
    record_date date DEFAULT CURRENT_DATE,
    record_time time without time zone DEFAULT (now())::time without time zone,
    type text NOT NULL,
    route text,
    amount_ml numeric(8,2),
    description text,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.fluid_balance OWNER TO postgres;

--
-- TOC entry 451 (class 1259 OID 43299)
-- Name: hospital_no_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.hospital_no_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.hospital_no_seq OWNER TO postgres;

--
-- TOC entry 423 (class 1259 OID 42588)
-- Name: icu_admissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.icu_admissions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    admission_id uuid,
    icu_type text DEFAULT 'icu'::text,
    admission_reason text,
    apache_score integer,
    sofa_score integer,
    ventilated boolean DEFAULT false,
    ventilation_mode text,
    fio2 numeric(4,2),
    peep numeric(4,1),
    on_vasopressors boolean DEFAULT false,
    vasopressor_details text,
    on_renal_support boolean DEFAULT false,
    renal_support_details text,
    sedation_score text,
    sepsis_alert boolean DEFAULT false,
    admitted_at timestamp with time zone DEFAULT now(),
    discharged_at timestamp with time zone,
    discharge_destination text,
    admitted_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    -- ADDED (see migrations/2026072001_icu_offline_sync.sql): needed for
    -- the Flutter offline sync engine's delta-pull and optimistic
    -- concurrency, same pattern as admissions/emergency_registrations.
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 0
);


ALTER TABLE public.icu_admissions OWNER TO postgres;

--
-- TOC entry 424 (class 1259 OID 42618)
-- Name: icu_observations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.icu_observations (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    icu_admission_id uuid,
    observed_at timestamp with time zone DEFAULT now(),
    temperature numeric(5,2),
    bp_systolic integer,
    bp_diastolic integer,
    mean_arterial_pressure integer,
    heart_rate integer,
    respiratory_rate integer,
    spo2 numeric(5,2),
    etco2 numeric(5,2),
    gcs_total integer,
    rass_score integer,
    pupil_left text,
    pupil_right text,
    urine_output_ml_hr numeric(6,2),
    cvp integer,
    icp integer,
    notes text,
    recorded_by uuid,
    -- ADDED (see migrations/2026072001_icu_offline_sync.sql)
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 0,
    CONSTRAINT icu_observations_rass_score_check CHECK (((rass_score >= '-5'::integer) AND (rass_score <= 4)))
);


ALTER TABLE public.icu_observations OWNER TO postgres;

--
-- TOC entry 407 (class 1259 OID 42164)
-- Name: imaging_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.imaging_requests (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    order_id uuid,
    modality public.imaging_modality NOT NULL,
    body_part text NOT NULL,
    clinical_indication text,
    priority text DEFAULT 'routine'::text,
    is_pregnant boolean,
    contrast_required boolean DEFAULT false,
    contrast_allergy boolean DEFAULT false,
    renal_function_checked boolean,
    egfr numeric,
    scheduled_at timestamp with time zone,
    status public.imaging_status DEFAULT 'requested'::public.imaging_status,
    radiographer_id uuid,
    acquisition_time timestamp with time zone,
    radiographer_notes text,
    pacs_accession_no text,
    dicom_study_uid text,
    image_url text,
    reporting_radiologist_id uuid,
    report_content text,
    report_impression text,
    report_status text,
    report_signed_at timestamp with time zone,
    is_critical_finding boolean DEFAULT false,
    critical_finding_text text,
    critical_notified_at timestamp with time zone,
    critical_notified_by uuid,
    requested_by uuid,
    requested_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.imaging_requests OWNER TO postgres;

--
-- TOC entry 438 (class 1259 OID 43021)
-- Name: immunization_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.immunization_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    vaccine_id uuid,
    vaccine_name text NOT NULL,
    dose_number integer DEFAULT 1,
    batch_no text,
    expiry_date date,
    date_given date DEFAULT CURRENT_DATE,
    site text,
    route text,
    given_by uuid,
    next_due_date date,
    notes text
);


ALTER TABLE public.immunization_records OWNER TO postgres;

--
-- TOC entry 446 (class 1259 OID 43198)
-- Name: incidents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incidents (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    incident_date timestamp with time zone,
    incident_type text,
    description text NOT NULL,
    immediate_action text,
    severity text,
    reported_by uuid,
    reported_at timestamp with time zone DEFAULT now(),
    reviewed_by uuid,
    review_notes text,
    status public.incident_status DEFAULT 'reported'::public.incident_status,
    root_cause text,
    corrective_action text,
    closed_at timestamp with time zone
);


ALTER TABLE public.incidents OWNER TO postgres;

--
-- TOC entry 429 (class 1259 OID 42766)
-- Name: infection_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.infection_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    infection_type text,
    site text,
    organism text,
    is_hospital_acquired boolean DEFAULT false,
    is_notifiable boolean DEFAULT false,
    notification_sent boolean DEFAULT false,
    isolation_required boolean DEFAULT false,
    isolation_type text,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now(),
    notes text
);


ALTER TABLE public.infection_records OWNER TO postgres;

--
-- TOC entry 425 (class 1259 OID 42643)
-- Name: infusion_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.infusion_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    admission_id uuid,
    drug_name text NOT NULL,
    concentration text,
    rate_ml_hr numeric(6,2),
    total_volume_ml numeric(8,2),
    route text,
    started_at timestamp with time zone,
    stopped_at timestamp with time zone,
    reason text,
    started_by uuid,
    stopped_by uuid,
    notes text,
    -- ADDED (see migrations/2026072001_icu_offline_sync.sql)
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    version integer DEFAULT 0
);


ALTER TABLE public.infusion_records OWNER TO postgres;

--
-- TOC entry 418 (class 1259 OID 42474)
-- Name: invoice_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.invoice_items (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    invoice_id uuid,
    service_id uuid,
    description text NOT NULL,
    quantity integer DEFAULT 1,
    unit_price numeric(12,2),
    total_price numeric(12,2),
    service_date date,
    linked_record_id uuid,
    linked_record_type text
);


ALTER TABLE public.invoice_items OWNER TO postgres;

--
-- TOC entry 452 (class 1259 OID 43302)
-- Name: invoice_no_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.invoice_no_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.invoice_no_seq OWNER TO postgres;

--
-- TOC entry 417 (class 1259 OID 42428)
-- Name: invoices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.invoices (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    admission_id uuid,
    invoice_no text NOT NULL,
    invoice_date date DEFAULT CURRENT_DATE,
    subtotal numeric(12,2) DEFAULT 0,
    discount numeric(12,2) DEFAULT 0,
    tax numeric(12,2) DEFAULT 0,
    total_amount numeric(12,2) DEFAULT 0,
    amount_paid numeric(12,2) DEFAULT 0,
    balance_due numeric(12,2) GENERATED ALWAYS AS ((total_amount - amount_paid)) STORED,
    status public.invoice_status DEFAULT 'draft'::public.invoice_status,
    payer_type text DEFAULT 'self'::text,
    insurance_company text,
    insurance_policy_no text,
    nhima_no text,
    waiver_approved_by uuid,
    waiver_reason text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.invoices OWNER TO postgres;

--
-- TOC entry 404 (class 1259 OID 42053)
-- Name: lab_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_orders (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    order_id uuid,
    panel_id uuid,
    test_name text NOT NULL,
    loinc_code text,
    clinical_indication text,
    priority text DEFAULT 'routine'::text,
    sample_type public.sample_type,
    specimen_label text,
    barcode text,
    status public.lab_order_status DEFAULT 'ordered'::public.lab_order_status,
    ordered_by uuid,
    ordered_at timestamp with time zone DEFAULT now(),
    specimen_collected_by uuid,
    specimen_collected_at timestamp with time zone,
    specimen_received_at timestamp with time zone,
    specimen_received_by uuid,
    specimen_condition text,
    sent_to_external_lab boolean DEFAULT false,
    external_lab_name text,
    external_lab_ref text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.lab_orders OWNER TO postgres;

--
-- TOC entry 402 (class 1259 OID 42023)
-- Name: lab_panels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_panels (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    name text NOT NULL,
    code text,
    department_id uuid,
    sample_type public.sample_type,
    turnaround_hours integer,
    is_active boolean DEFAULT true
);


ALTER TABLE public.lab_panels OWNER TO postgres;

--
-- TOC entry 406 (class 1259 OID 42145)
-- Name: lab_qc_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_qc_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    panel_id uuid,
    qc_level text,
    result_value numeric,
    expected_range text,
    passed boolean,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now(),
    notes text
);


ALTER TABLE public.lab_qc_records OWNER TO postgres;

--
-- TOC entry 405 (class 1259 OID 42103)
-- Name: lab_results; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_results (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    order_id uuid,
    patient_id uuid,
    test_id uuid,
    test_name text NOT NULL,
    result_value text,
    result_numeric numeric,
    unit text,
    reference_range text,
    is_abnormal boolean DEFAULT false,
    is_critical boolean DEFAULT false,
    abnormal_flag text,
    interpretation text,
    result_status text DEFAULT 'preliminary'::text,
    resulted_by uuid,
    resulted_at timestamp with time zone DEFAULT now(),
    verified_by uuid,
    verified_at timestamp with time zone,
    acknowledged_by uuid,
    acknowledged_at timestamp with time zone
);


ALTER TABLE public.lab_results OWNER TO postgres;

--
-- TOC entry 403 (class 1259 OID 42039)
-- Name: lab_tests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_tests (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    panel_id uuid,
    test_name text NOT NULL,
    loinc_code text,
    unit text,
    reference_range_male text,
    reference_range_female text,
    reference_range_paediatric text,
    critical_low numeric,
    critical_high numeric,
    is_active boolean DEFAULT true
);


ALTER TABLE public.lab_tests OWNER TO postgres;

--
-- TOC entry 445 (class 1259 OID 43189)
-- Name: login_attempts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.login_attempts (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    email text,
    ip_address inet,
    success boolean,
    failure_reason text,
    attempted_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.login_attempts OWNER TO postgres;

--
-- TOC entry 412 (class 1259 OID 42318)
-- Name: medication_administration_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medication_administration_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    admission_id uuid,
    prescription_id uuid,
    drug_name text NOT NULL,
    dose text,
    route text,
    scheduled_time timestamp with time zone,
    administered_at timestamp with time zone,
    status text DEFAULT 'scheduled'::text,
    omission_reason text,
    administered_by uuid,
    witness_id uuid,
    notes text
);


ALTER TABLE public.medication_administration_records OWNER TO postgres;

--
-- TOC entry 436 (class 1259 OID 42982)
-- Name: neonatal_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.neonatal_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    delivery_id uuid,
    mother_patient_id uuid,
    patient_id uuid,
    birth_weight_grams integer,
    gestational_age_at_birth integer,
    apgar_1min integer,
    apgar_5min integer,
    apgar_10min integer,
    sex public.sex_type,
    resuscitation_required boolean DEFAULT false,
    resuscitation_details text,
    neonatal_condition text,
    cord_condition text,
    bcg_given boolean DEFAULT false,
    opv0_given boolean DEFAULT false,
    hep_b_given boolean DEFAULT false,
    vitamin_k_given boolean DEFAULT false,
    outcome text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.neonatal_records OWNER TO postgres;

--
-- TOC entry 397 (class 1259 OID 41891)
-- Name: nursing_assessments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nursing_assessments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    admission_id uuid,
    assessment_date timestamp with time zone DEFAULT now(),
    nursing_problem_list text,
    fall_risk_score integer,
    fall_risk_level text,
    pressure_sore_risk_score integer,
    pressure_sore_risk_level text,
    nutritional_risk text,
    pain_assessment text,
    mobility_status text,
    continence_status text,
    skin_integrity text,
    notes text,
    assessed_by uuid,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.nursing_assessments OWNER TO postgres;

--
-- TOC entry 396 (class 1259 OID 41866)
-- Name: nursing_handovers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nursing_handovers (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    ward_id uuid,
    shift text,
    handover_time timestamp with time zone DEFAULT now(),
    outgoing_nurse uuid,
    incoming_nurse uuid,
    summary text,
    patient_updates jsonb,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.nursing_handovers OWNER TO postgres;

--
-- TOC entry 392 (class 1259 OID 41727)
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    order_type text NOT NULL,
    description text,
    priority text DEFAULT 'routine'::text,
    status text DEFAULT 'pending'::text,
    ordered_by uuid,
    ordered_at timestamp with time zone DEFAULT now(),
    acknowledged_by uuid,
    acknowledged_at timestamp with time zone,
    completed_at timestamp with time zone,
    notes text,
    linked_record_id uuid
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- TOC entry 381 (class 1259 OID 41431)
-- Name: patient_consents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_consents (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    consent_type public.consent_type NOT NULL,
    given boolean DEFAULT false,
    given_at timestamp with time zone,
    withdrawn_at timestamp with time zone,
    witnessed_by uuid,
    notes text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.patient_consents OWNER TO postgres;

--
-- TOC entry 386 (class 1259 OID 41575)
-- Name: patient_histories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_histories (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    past_medical_history text,
    past_surgical_history text,
    smoking_status text,
    alcohol_use text,
    substance_use text,
    social_history text,
    family_history text,
    gravida integer,
    para integer,
    lmp date,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.patient_histories OWNER TO postgres;

--
-- TOC entry 382 (class 1259 OID 41451)
-- Name: patient_merge_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_merge_log (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    source_patient_id uuid,
    target_patient_id uuid,
    merged_by uuid,
    reason text,
    merged_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.patient_merge_log OWNER TO postgres;

--
-- TOC entry 380 (class 1259 OID 41400)
-- Name: patients; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patients (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    hospital_no text NOT NULL,
    national_id text,
    passport_no text,
    first_name text NOT NULL,
    middle_name text,
    last_name text NOT NULL,
    date_of_birth date,
    age_years integer,
    sex public.sex_type,
    gender_identity public.gender_identity,
    phone text,
    phone_alt text,
    email text,
    address text,
    village text,
    traditional_authority text,
    district text,
    region text,
    country text DEFAULT 'Malawi'::text,
    occupation text,
    school_workplace text,
    religion text,
    category public.patient_category DEFAULT 'outpatient'::public.patient_category,
    nok_name text,
    nok_relationship text,
    nok_phone text,
    nok_address text,
    referral_source text,
    referral_source_type text,
    is_deceased boolean DEFAULT false,
    date_of_death date,
    is_merged boolean DEFAULT false,
    merged_into uuid,
    biometric_enrolled boolean DEFAULT false,
    biometric_ref text,
    registered_by uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    image_url text,
    version integer DEFAULT 1 NOT NULL,
    updated_by uuid
);


ALTER TABLE public.patients OWNER TO postgres;

--
-- TOC entry 5163 (class 0 OID 0)
-- Dependencies: 380
-- Name: COLUMN patients.version; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.patients.version IS 'Optimistic concurrency counter. Clients must send the version they last read; a mismatch on UPDATE is a conflict, not an auto-merge. Incremented by trg_*_updated / fn_updated_at().';


--
-- TOC entry 419 (class 1259 OID 42493)
-- Name: payments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    invoice_id uuid,
    patient_id uuid,
    payment_no text,
    amount numeric(12,2) NOT NULL,
    method public.payment_method NOT NULL,
    reference_no text,
    mobile_money_network text,
    received_by uuid,
    paid_at timestamp with time zone DEFAULT now(),
    notes text
);


ALTER TABLE public.payments OWNER TO postgres;

--
-- TOC entry 410 (class 1259 OID 42245)
-- Name: prescriptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prescriptions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    drug_id uuid,
    drug_name text NOT NULL,
    formulation text,
    strength text,
    dose text NOT NULL,
    route text NOT NULL,
    frequency text NOT NULL,
    duration text,
    quantity integer,
    refills_allowed integer DEFAULT 0,
    refills_used integer DEFAULT 0,
    indication text,
    special_instructions text,
    allergy_checked boolean DEFAULT false,
    interaction_checked boolean DEFAULT false,
    is_controlled_drug boolean DEFAULT false,
    requires_approval boolean DEFAULT false,
    approved_by uuid,
    approved_at timestamp with time zone,
    status public.prescription_status DEFAULT 'active'::public.prescription_status,
    prescribed_by uuid,
    prescribed_at timestamp with time zone DEFAULT now(),
    valid_until date,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.prescriptions OWNER TO postgres;

--
-- TOC entry 432 (class 1259 OID 42867)
-- Name: procedure_notes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.procedure_notes (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    theatre_booking_id uuid,
    procedure_name text NOT NULL,
    procedure_date timestamp with time zone,
    findings text,
    technique text,
    complications text,
    implants_used text,
    specimens_sent text,
    estimated_blood_loss_ml integer,
    post_op_orders text,
    surgeon_id uuid,
    anaesthetist_id uuid,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.procedure_notes OWNER TO postgres;

--
-- TOC entry 377 (class 1259 OID 41339)
-- Name: profiles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    email text NOT NULL,
    full_name text NOT NULL,
    role public.user_role NOT NULL,
    department_id uuid,
    employee_no text,
    phone text,
    specialization text,
    license_no text,
    is_active boolean DEFAULT true,
    last_login timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.profiles OWNER TO postgres;

--
-- TOC entry 379 (class 1259 OID 41382)
-- Name: provider_schedules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provider_schedules (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    provider_id uuid,
    department_id uuid,
    day_of_week integer,
    start_time time without time zone,
    end_time time without time zone,
    max_appointments integer DEFAULT 20,
    is_active boolean DEFAULT true
);


ALTER TABLE public.provider_schedules OWNER TO postgres;

--
-- TOC entry 384 (class 1259 OID 41509)
-- Name: queue_entries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.queue_entries (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    appointment_id uuid,
    department_id uuid,
    triage_category public.triage_category,
    priority integer DEFAULT 5,
    queue_number text,
    check_in_time timestamp with time zone DEFAULT now(),
    called_at timestamp with time zone,
    consultation_start timestamp with time zone,
    consultation_end timestamp with time zone,
    status public.queue_status DEFAULT 'waiting'::public.queue_status,
    notes text,
    triaged_by uuid,
    version integer DEFAULT 1 NOT NULL,
    updated_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.queue_entries OWNER TO postgres;

--
-- TOC entry 5170 (class 0 OID 0)
-- Dependencies: 384
-- Name: COLUMN queue_entries.version; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.queue_entries.version IS 'See public.patients.version.';


--
-- TOC entry 443 (class 1259 OID 43148)
-- Name: research_participants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.research_participants (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    study_id uuid,
    enrolled_at timestamp with time zone DEFAULT now(),
    consent_date date,
    withdrawn_at timestamp with time zone,
    withdrawal_reason text,
    enrolled_by uuid
);


ALTER TABLE public.research_participants OWNER TO postgres;

--
-- TOC entry 442 (class 1259 OID 43138)
-- Name: research_registry; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.research_registry (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    study_title text NOT NULL,
    pi_name text,
    study_type text,
    ethics_ref text,
    start_date date,
    end_date date,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.research_registry OWNER TO postgres;

--
-- TOC entry 401 (class 1259 OID 41998)
-- Name: resuscitation_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resuscitation_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    arrest_time timestamp with time zone,
    rhythm_at_arrest text,
    cpr_started timestamp with time zone,
    rosc_time timestamp with time zone,
    outcome text,
    medications_given text,
    defibrillation_count integer DEFAULT 0,
    total_cpr_duration_mins integer,
    notes text,
    led_by uuid,
    recorded_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.resuscitation_records OWNER TO postgres;

--
-- TOC entry 416 (class 1259 OID 42411)
-- Name: service_catalogue; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_catalogue (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    department_id uuid,
    service_code text,
    service_name text NOT NULL,
    category text,
    unit_price numeric(12,2) NOT NULL,
    insurance_price numeric(12,2),
    nhima_price numeric(12,2),
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.service_catalogue OWNER TO postgres;

--
-- TOC entry 440 (class 1259 OID 43087)
-- Name: sms_notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sms_notifications (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    appointment_id uuid,
    phone_no text NOT NULL,
    message text NOT NULL,
    status text DEFAULT 'pending'::text,
    sent_at timestamp with time zone,
    provider_response text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.sms_notifications OWNER TO postgres;

--
-- TOC entry 414 (class 1259 OID 42366)
-- Name: stock_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_items (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    location_id uuid,
    drug_id uuid,
    item_name text NOT NULL,
    item_type text DEFAULT 'drug'::text,
    batch_no text,
    expiry_date date,
    quantity_in_stock numeric(10,2) DEFAULT 0,
    reorder_level numeric(10,2),
    unit text,
    unit_cost numeric(10,2),
    supplier text,
    received_date date,
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.stock_items OWNER TO postgres;

--
-- TOC entry 413 (class 1259 OID 42352)
-- Name: stock_locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_locations (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    department_id uuid,
    name text NOT NULL,
    is_active boolean DEFAULT true
);


ALTER TABLE public.stock_locations OWNER TO postgres;

--
-- TOC entry 415 (class 1259 OID 42387)
-- Name: stock_transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_transactions (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    item_id uuid,
    location_id uuid,
    transaction_type public.stock_transaction_type,
    quantity numeric(10,2),
    reference text,
    notes text,
    performed_by uuid,
    performed_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.stock_transactions OWNER TO postgres;

--
-- TOC entry 450 (class 1259 OID 43279)
-- Name: sync_devices_deprecated; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sync_devices_deprecated (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    device_id text NOT NULL,
    user_id uuid,
    device_name text,
    last_sync_at timestamp with time zone,
    registered_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.sync_devices_deprecated OWNER TO postgres;

--
-- TOC entry 5180 (class 0 OID 0)
-- Dependencies: 450
-- Name: TABLE sync_devices_deprecated; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.sync_devices_deprecated IS 'Deprecated — superseded by device tracking inside the sync engine / last_sync_time per device. See sync_queue_deprecated comment.';


--
-- TOC entry 449 (class 1259 OID 43263)
-- Name: sync_queue_deprecated; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sync_queue_deprecated (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    device_id text NOT NULL,
    user_id uuid,
    table_name text NOT NULL,
    record_id uuid,
    operation text,
    payload jsonb NOT NULL,
    status text DEFAULT 'pending'::text,
    conflict_details jsonb,
    created_offline_at timestamp with time zone,
    synced_at timestamp with time zone,
    attempts integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.sync_queue_deprecated OWNER TO postgres;

--
-- TOC entry 5182 (class 0 OID 0)
-- Dependencies: 449
-- Name: TABLE sync_queue_deprecated; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.sync_queue_deprecated IS 'Deprecated — superseded by applied_mutations + the pending_mutations client-side outbox (see offline sync spec). Not referenced anywhere in src/. Safe to drop after a deploy cycle with no errors referencing it.';


--
-- TOC entry 448 (class 1259 OID 43247)
-- Name: system_config; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_config (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    key text NOT NULL,
    value text,
    description text,
    updated_by uuid,
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.system_config OWNER TO postgres;

--
-- TOC entry 441 (class 1259 OID 43107)
-- Name: teaching_cases; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.teaching_cases (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    encounter_id uuid,
    patient_id uuid,
    title text,
    learning_objectives text,
    clinical_summary text,
    key_findings text,
    teaching_points text,
    specialty text,
    flagged_by uuid,
    approved_by uuid,
    is_approved boolean DEFAULT false,
    is_de_identified boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.teaching_cases OWNER TO postgres;

--
-- TOC entry 431 (class 1259 OID 42821)
-- Name: theatre_bookings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.theatre_bookings (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    admission_id uuid,
    procedure_name text NOT NULL,
    icd_procedure_code text,
    theatre_no text,
    scheduled_date date,
    scheduled_time time without time zone,
    duration_minutes integer,
    urgency text DEFAULT 'elective'::text,
    surgeon_id uuid,
    anaesthetist_id uuid,
    scrub_nurse_id uuid,
    pre_op_checklist_done boolean DEFAULT false,
    consent_obtained boolean DEFAULT false,
    fasting_confirmed boolean DEFAULT false,
    allergy_checked boolean DEFAULT false,
    site_marked boolean DEFAULT false,
    status text DEFAULT 'booked'::text,
    cancellation_reason text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.theatre_bookings OWNER TO postgres;

--
-- TOC entry 428 (class 1259 OID 42737)
-- Name: transfusion_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transfusion_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    blood_request_id uuid,
    product_type public.blood_product,
    unit_no text NOT NULL,
    blood_group text,
    volume_ml integer,
    start_time timestamp with time zone,
    end_time timestamp with time zone,
    pre_temp numeric(5,2),
    pre_bp_systolic integer,
    pre_bp_diastolic integer,
    pre_pulse integer,
    reaction_occurred boolean DEFAULT false,
    reaction_type text,
    reaction_management text,
    outcome text,
    transfused_by uuid,
    witnessed_by uuid,
    notes text
);


ALTER TABLE public.transfusion_records OWNER TO postgres;

--
-- TOC entry 378 (class 1259 OID 41363)
-- Name: user_departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_departments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    user_id uuid,
    department_id uuid,
    is_primary boolean DEFAULT false
);


ALTER TABLE public.user_departments OWNER TO postgres;

--
-- TOC entry 437 (class 1259 OID 43011)
-- Name: vaccines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaccines (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    name text NOT NULL,
    antigen text,
    schedule_age text,
    doses_required integer DEFAULT 1,
    route text,
    site text,
    is_active boolean DEFAULT true
);


ALTER TABLE public.vaccines OWNER TO postgres;

--
-- TOC entry 391 (class 1259 OID 41697)
-- Name: vitals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vitals (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    encounter_id uuid,
    admission_id uuid,
    temperature numeric(5,2),
    bp_systolic integer,
    bp_diastolic integer,
    pulse_rate integer,
    respiratory_rate integer,
    oxygen_saturation numeric(5,2),
    weight numeric(6,2),
    height numeric(5,2),
    bmi numeric(5,2),
    pain_score integer,
    blood_glucose numeric(5,2),
    gcs_eye integer,
    gcs_verbal integer,
    gcs_motor integer,
    gcs_total integer GENERATED ALWAYS AS (((COALESCE(gcs_eye, 0) + COALESCE(gcs_verbal, 0)) + COALESCE(gcs_motor, 0))) STORED,
    early_warning_score integer,
    muac numeric(5,2),
    head_circumference numeric(5,2),
    pregnancy_status text,
    gestational_age_weeks integer,
    "position" text,
    notes text,
    recorded_by uuid,
    recorded_at timestamp with time zone DEFAULT now(),
    CONSTRAINT vitals_gcs_eye_check CHECK (((gcs_eye >= 1) AND (gcs_eye <= 4))),
    CONSTRAINT vitals_gcs_motor_check CHECK (((gcs_motor >= 1) AND (gcs_motor <= 6))),
    CONSTRAINT vitals_gcs_verbal_check CHECK (((gcs_verbal >= 1) AND (gcs_verbal <= 5))),
    CONSTRAINT vitals_pain_score_check CHECK (((pain_score >= 0) AND (pain_score <= 10)))
);


ALTER TABLE public.vitals OWNER TO postgres;

--
-- TOC entry 394 (class 1259 OID 41796)
-- Name: ward_transfers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ward_transfers (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    admission_id uuid,
    patient_id uuid,
    from_ward_id uuid,
    from_bed_id uuid,
    to_ward_id uuid,
    to_bed_id uuid,
    reason text,
    transferred_by uuid,
    transferred_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.ward_transfers OWNER TO postgres;

--
-- TOC entry 375 (class 1259 OID 41308)
-- Name: wards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.wards (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    department_id uuid,
    name text NOT NULL,
    ward_code text,
    capacity integer DEFAULT 0,
    ward_type text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.wards OWNER TO postgres;

--
-- TOC entry 399 (class 1259 OID 41948)
-- Name: wound_care_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.wound_care_records (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    patient_id uuid,
    admission_id uuid,
    wound_location text NOT NULL,
    wound_type text,
    wound_size text,
    wound_depth text,
    wound_appearance text,
    exudate text,
    dressing_type text,
    dressing_changed_by uuid,
    next_change_date date,
    recorded_at timestamp with time zone DEFAULT now(),
    notes text
);


ALTER TABLE public.wound_care_records OWNER TO postgres;

--
-- TOC entry 5029 (class 0 OID 41758)
-- Dependencies: 393
-- Data for Name: admissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.admissions (id, patient_id, encounter_id, ward_id, bed_id, admission_type, admission_diagnosis, admitting_clinician_id, admitting_team, admission_date, expected_discharge_date, actual_discharge_date, discharge_destination, discharge_condition, status, created_at, updated_at, version, updated_by) FROM stdin;
5360fbdc-8a25-4ef8-bada-47afec030ce6	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	a1b2c3d4-0000-4000-8000-000000000001	\N	elective	\N	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	2026-07-04 09:31:48.140043+00	\N	\N	\N	\N	admitted	2026-07-04 09:31:48.140043+00	2026-07-04 09:31:48.140043+00	1	\N
288b124f-8a47-4dda-adcb-810012ea9281	a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4	\N	a1b2c3d4-0000-4000-8000-000000000001	927cb862-c903-48cb-9f6d-1fdcb2a2ea9b	elective	\N	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	2026-07-04 09:56:31.71013+00	\N	\N	\N	\N	admitted	2026-07-04 09:56:31.71013+00	2026-07-04 09:56:31.71013+00	1	\N
f544f413-612b-4b96-8679-d6a23745db88	a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4	\N	a1b2c3d4-0000-4000-8000-000000000001	d32b2a9d-5aac-4482-b07a-99c1ee41e33c	transfer	\N	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	2026-07-04 09:57:46.472733+00	\N	\N	\N	\N	admitted	2026-07-04 09:57:46.472733+00	2026-07-04 09:57:46.472733+00	1	\N
\.


--
-- TOC entry 5075 (class 0 OID 43051)
-- Dependencies: 439
-- Data for Name: alerts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alerts (id, patient_id, encounter_id, alert_type, severity, title, message, linked_record_id, linked_record_type, triggered_by, is_system_generated, acknowledged_by, acknowledged_at, escalated_to, escalated_at, resolved_at, resolution_notes, created_at) FROM stdin;
\.


--
-- TOC entry 5023 (class 0 OID 41595)
-- Dependencies: 387
-- Data for Name: allergies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.allergies (id, patient_id, allergen, allergen_type, reaction, severity, status, reported_by, reported_at) FROM stdin;
\.


--
-- TOC entry 5069 (class 0 OID 42901)
-- Dependencies: 433
-- Data for Name: anaesthesia_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.anaesthesia_records (id, patient_id, theatre_booking_id, asa_grade, airway_assessment, type_of_anaesthesia, induction_agents, maintenance_agents, intraoperative_events, reversal_agents, extubation_time, recovery_room_notes, post_op_pain_score, nausea_vomiting, anaesthetist_id, created_at) FROM stdin;
\.


--
-- TOC entry 5070 (class 0 OID 42926)
-- Dependencies: 434
-- Data for Name: antenatal_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.antenatal_records (id, patient_id, encounter_id, gravida, para, edd, edd_by_scan, gestational_age_weeks, booking_weight, booking_bp_systolic, booking_bp_diastolic, blood_group, rhesus_factor, hiv_status, syphilis_status, malaria_prophylaxis, iron_folate_given, tt_immunization, risk_factors, risk_level, booked_by, visit_date, next_visit_date, created_at) FROM stdin;
\.


--
-- TOC entry 5066 (class 0 OID 42794)
-- Dependencies: 430
-- Data for Name: antimicrobial_reviews; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.antimicrobial_reviews (id, patient_id, prescription_id, review_date, indication_appropriate, culture_guided, organism_isolated, sensitivity_result, recommendation, de_escalate, reviewed_by, created_at) FROM stdin;
\.


--
-- TOC entry 5089 (class 0 OID 43869)
-- Dependencies: 453
-- Data for Name: applied_mutations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.applied_mutations (mutation_id, entity_type, entity_id, operation, applied_at, applied_by, result_status, device_id) FROM stdin;
b283d13d-277e-4e64-9f71-82194be272fc	patient	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	update	2026-07-09 06:36:16.770776+00	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	applied	\N
dea2a3f6-a9e0-4578-8e57-14193eaacd83	patient	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	update	2026-07-10 03:03:18.876445+00	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	applied	\N
181bf2f0-c1ad-453e-85b9-f5d026261a9e	patient	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	update	2026-07-10 11:45:51.937939+00	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	applied	\N
\.


--
-- TOC entry 5019 (class 0 OID 41475)
-- Dependencies: 383
-- Data for Name: appointments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.appointments (id, patient_id, department_id, provider_id, scheduled_at, duration_minutes, appointment_type, status, reason, notes, is_walk_in, sms_reminder_sent, booked_by, created_at, updated_at, version, updated_by) FROM stdin;
bde57555-c870-4663-b371-42622d8dd388	7d132ced-2c12-44c6-89e6-0dfbf56bc934	75c86035-5af8-4a1a-bd5f-952330ac6218	\N	2026-07-23 07:00:00+00	30	consultation	checked_in	He has contracted zindoko kukonda ma plain	\N	f	f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	2026-07-01 10:21:12.356702+00	2026-07-01 10:21:12.356702+00	1	\N
\.


--
-- TOC entry 5080 (class 0 OID 43172)
-- Dependencies: 444
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_logs (id, user_id, action, table_name, record_id, old_data, new_data, ip_address, user_agent, session_id, created_at) FROM stdin;
cc0eb59c-ebaa-4e88-a188-70b1926c239f	\N	INSERT	patients	594d02a8-7e15-4d15-847a-57019a336c84	\N	{"id": "594d02a8-7e15-4d15-847a-57019a336c84", "sex": "male", "email": null, "phone": "0987654321", "region": null, "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": null, "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-22T15:29:56.773469+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-22T15:29:56.773469+00:00", "hospital_no": "MUSTH-2026-000001", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-05-15", "date_of_death": null, "registered_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-22 15:29:56.773469+00
5741bef0-2e7e-4d15-8a25-1fa31eff9f81	f8acd6a9-5f93-479e-8620-8f1332a503ec	INSERT	patients	594d02a8-7e15-4d15-847a-57019a336c84	\N	{"id": "594d02a8-7e15-4d15-847a-57019a336c84", "sex": "male", "email": null, "phone": "0987654321", "region": null, "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": null, "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-22T15:29:56.773469+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-22T15:29:56.773469+00:00", "hospital_no": "MUSTH-2026-000001", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-05-15", "date_of_death": null, "registered_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	curl/8.18.0	\N	2026-06-22 15:29:57.515399+00
fb8cf957-c64e-4680-a9a2-3be9af36859a	f8acd6a9-5f93-479e-8620-8f1332a503ec	LOGIN	profiles	f8acd6a9-5f93-479e-8620-8f1332a503ec	\N	\N	::1	curl/8.18.0	\N	2026-06-22 15:42:25.009551+00
705bb25c-eba6-4538-a46b-6fb7b06feb77	f8acd6a9-5f93-479e-8620-8f1332a503ec	INSERT	encounters	0db88762-be87-478b-88e2-e83ff1b311a7	\N	{"id": "0db88762-be87-478b-88e2-e83ff1b311a7", "status": "open", "outcome": null, "end_time": null, "created_at": "2026-06-22T15:42:50.718595+00:00", "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "start_time": "2026-06-22T15:42:50.718595+00:00", "updated_at": "2026-06-22T15:42:50.718595+00:00", "visit_date": "2026-06-22", "department_id": null, "encounter_type": "outpatient", "follow_up_date": null, "chief_complaint": "Fever and cough", "referral_reason": null, "referred_to_dept": null, "primary_clinician_id": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "referred_from_facility": null}	::1	curl/8.18.0	\N	2026-06-22 15:42:51.316861+00
81ac0486-2748-49b7-93f5-8b902782a894	f8acd6a9-5f93-479e-8620-8f1332a503ec	INSERT	vitals	11202ebd-d403-453c-9787-01f5577e027c	\N	{"id": "11202ebd-d403-453c-9787-01f5577e027c", "bmi": 22.86, "muac": null, "notes": null, "height": 175, "weight": 70, "gcs_eye": null, "position": null, "gcs_motor": null, "gcs_total": 0, "gcs_verbal": null, "pain_score": null, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "pulse_rate": 90, "bp_systolic": 120, "recorded_at": "2026-06-22T15:43:21.994062+00:00", "recorded_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "temperature": 38.5, "admission_id": null, "bp_diastolic": 80, "encounter_id": "0db88762-be87-478b-88e2-e83ff1b311a7", "blood_glucose": null, "pregnancy_status": null, "respiratory_rate": 20, "oxygen_saturation": 98, "head_circumference": null, "early_warning_score": null, "gestational_age_weeks": null}	::1	\N	\N	2026-06-22 15:43:22.613863+00
34d5a5d6-b573-4e1c-931a-02c720399733	\N	INSERT	clinical_notes	4c3ccfb8-316d-4e19-bc5b-c952f2dea57d	\N	{"id": "4c3ccfb8-316d-4e19-bc5b-c952f2dea57d", "hpc": null, "plan": "Start antibiotics, review in 48 hours", "content": null, "note_type": "progress_note", "objective": "Temperature 38.5C, BP 120/80, appears unwell", "signed_at": null, "amended_at": null, "amended_by": null, "assessment": "Suspected upper respiratory infection", "created_at": "2026-06-22T15:43:32.694136+00:00", "is_amended": false, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "subjective": "Patient reports fever for 3 days and persistent cough", "authored_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "co_signed_by": null, "encounter_id": "0db88762-be87-478b-88e2-e83ff1b311a7", "amendment_reason": null, "clinical_decision": null, "review_of_systems": null, "examination_findings": null, "presenting_complaint": null, "differential_diagnosis": null}	\N	\N	\N	2026-06-22 15:43:32.694136+00
1b983afa-38a5-42ec-8d81-1e7653e5547c	f8acd6a9-5f93-479e-8620-8f1332a503ec	INSERT	clinical_notes	4c3ccfb8-316d-4e19-bc5b-c952f2dea57d	\N	{"id": "4c3ccfb8-316d-4e19-bc5b-c952f2dea57d", "hpc": null, "plan": "Start antibiotics, review in 48 hours", "content": null, "note_type": "progress_note", "objective": "Temperature 38.5C, BP 120/80, appears unwell", "signed_at": null, "amended_at": null, "amended_by": null, "assessment": "Suspected upper respiratory infection", "created_at": "2026-06-22T15:43:32.694136+00:00", "is_amended": false, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "subjective": "Patient reports fever for 3 days and persistent cough", "authored_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "co_signed_by": null, "encounter_id": "0db88762-be87-478b-88e2-e83ff1b311a7", "amendment_reason": null, "clinical_decision": null, "review_of_systems": null, "examination_findings": null, "presenting_complaint": null, "differential_diagnosis": null}	::1	\N	\N	2026-06-22 15:43:33.290543+00
d046f8c9-4a97-46ec-9b45-085622ffa049	f04f776d-938f-4ac9-945e-3d06ed6d5a17	INSERT	profiles	f04f776d-938f-4ac9-945e-3d06ed6d5a17	\N	\N	::1	curl/8.18.0	\N	2026-06-22 15:51:11.460757+00
82950189-ef36-44ae-9bf2-1c0ea582f1b1	f04f776d-938f-4ac9-945e-3d06ed6d5a17	LOGIN	profiles	f04f776d-938f-4ac9-945e-3d06ed6d5a17	\N	\N	::1	curl/8.18.0	\N	2026-06-22 15:51:42.227827+00
6d0cfefe-bad6-484e-bfa8-03b70ab234f5	f04f776d-938f-4ac9-945e-3d06ed6d5a17	LOGIN	profiles	f04f776d-938f-4ac9-945e-3d06ed6d5a17	\N	\N	::1	curl/8.18.0	\N	2026-06-22 15:54:34.753006+00
73a5232c-6e40-4ba1-9659-1459eb97dcf4	f04f776d-938f-4ac9-945e-3d06ed6d5a17	INSERT	lab_orders	12888799-bbf0-4a05-b3ef-a3441bda611a	\N	{"id": "12888799-bbf0-4a05-b3ef-a3441bda611a", "status": "ordered", "barcode": null, "order_id": null, "panel_id": null, "priority": "routine", "test_name": "CBC", "created_at": "2026-06-22T15:55:03.121991+00:00", "loinc_code": null, "ordered_at": "2026-06-22T15:55:03.121991+00:00", "ordered_by": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "sample_type": "blood", "encounter_id": null, "specimen_label": null, "external_lab_ref": null, "external_lab_name": null, "specimen_condition": null, "clinical_indication": null, "sent_to_external_lab": false, "specimen_received_at": null, "specimen_received_by": null, "specimen_collected_at": null, "specimen_collected_by": null}	::1	\N	\N	2026-06-22 15:55:03.754195+00
a82e520b-2ace-48b7-916e-35ec24d2b426	\N	INSERT	prescriptions	9406a9ed-ebd5-44c3-9a29-d199abddf38d	\N	{"id": "9406a9ed-ebd5-44c3-9a29-d199abddf38d", "dose": "500mg", "route": "oral", "status": "active", "drug_id": null, "duration": null, "quantity": 30, "strength": null, "drug_name": "Paracetamol", "frequency": "6 hourly", "created_at": "2026-06-22T15:55:30.742248+00:00", "indication": null, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "approved_at": null, "approved_by": null, "formulation": null, "valid_until": "2026-09-20", "encounter_id": null, "refills_used": 0, "prescribed_at": "2026-06-22T15:55:30.742248+00:00", "prescribed_by": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "allergy_checked": false, "refills_allowed": 0, "requires_approval": false, "is_controlled_drug": false, "interaction_checked": false, "special_instructions": null}	\N	\N	\N	2026-06-22 15:55:30.742248+00
9d85c0c6-66bd-4571-9c85-13cc804a8fe2	f04f776d-938f-4ac9-945e-3d06ed6d5a17	INSERT	prescriptions	9406a9ed-ebd5-44c3-9a29-d199abddf38d	\N	{"id": "9406a9ed-ebd5-44c3-9a29-d199abddf38d", "dose": "500mg", "route": "oral", "status": "active", "drug_id": null, "duration": null, "quantity": 30, "strength": null, "drug_name": "Paracetamol", "frequency": "6 hourly", "created_at": "2026-06-22T15:55:30.742248+00:00", "indication": null, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "approved_at": null, "approved_by": null, "formulation": null, "valid_until": "2026-09-20", "encounter_id": null, "refills_used": 0, "prescribed_at": "2026-06-22T15:55:30.742248+00:00", "prescribed_by": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "allergy_checked": false, "refills_allowed": 0, "requires_approval": false, "is_controlled_drug": false, "interaction_checked": false, "special_instructions": null}	::1	\N	\N	2026-06-22 15:55:31.352158+00
acdd1c22-5fa0-4e85-92d6-8c4b13a0a749	f04f776d-938f-4ac9-945e-3d06ed6d5a17	INSERT	admissions	e41d610a-d89c-4bd2-a45a-c50599e1ddc9	\N	{"id": "e41d610a-d89c-4bd2-a45a-c50599e1ddc9", "bed_id": null, "status": "admitted", "ward_id": "12345678-abcd-1000-8abc-123456789abc", "created_at": "2026-06-22T16:02:36.336226+00:00", "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "updated_at": "2026-06-22T16:02:36.336226+00:00", "encounter_id": null, "admission_date": "2026-06-22T16:02:36.336226+00:00", "admission_type": "emergency", "admitting_team": null, "admission_diagnosis": "Acute fever", "discharge_condition": null, "actual_discharge_date": null, "discharge_destination": null, "admitting_clinician_id": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "expected_discharge_date": null}	::1	\N	\N	2026-06-22 16:02:36.983767+00
6f5962b3-df0f-44a2-b1e3-6f0889b78ad8	f04f776d-938f-4ac9-945e-3d06ed6d5a17	LOGIN	profiles	f04f776d-938f-4ac9-945e-3d06ed6d5a17	\N	\N	::1	curl/8.18.0	\N	2026-06-22 16:08:34.441795+00
1fea923d-49a9-4583-aff9-4b26bb133547	e6531727-dc9d-435c-bfec-c7a1363b7242	INSERT	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:16:16.912676+00
ef6a728b-a2e1-4a1b-8efb-a48c272a4ca9	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:16:42.389099+00
fe9ba74c-0d10-4d6d-995a-0a5b19c8a311	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:22:12.318405+00
73454f90-ce2d-47dc-9a79-153ebb2c7452	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:34:50.594551+00
8084bc40-d548-406b-9fb1-a16ed0249dbb	\N	INSERT	patients	ed7688aa-5455-4f61-bdd6-b36fafbb248a	\N	{"id": "ed7688aa-5455-4f61-bdd6-b36fafbb248a", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:35:05.091164+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:35:05.091164+00:00", "hospital_no": "MUSTH-2026-000002", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 04:35:05.091164+00
8ee1f11d-f3d6-4ccd-ab88-e5f77837cb1e	e6531727-dc9d-435c-bfec-c7a1363b7242	INSERT	patients	ed7688aa-5455-4f61-bdd6-b36fafbb248a	\N	{"id": "ed7688aa-5455-4f61-bdd6-b36fafbb248a", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:35:05.091164+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:35:05.091164+00:00", "hospital_no": "MUSTH-2026-000002", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 04:35:05.707962+00
3dc6d60f-d1ce-40ae-b9ad-4788aa39f29b	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:36:13.339431+00
2621a7ee-44de-4f22-9a9b-f09276af95a2	7b161543-af59-4d25-8e81-0fd94d3e7294	INSERT	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:18.583145+00
739b9021-54f8-4a02-9ec1-8f5813467091	93a16910-58d2-410d-9db4-41b725af71d9	INSERT	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:22.801147+00
297f6e71-7bf6-4535-bf3f-1d708d2bb213	7510a985-250a-4b05-b94e-fb5bb34ed35d	INSERT	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:26.962539+00
3393ceee-07a1-4d81-913d-b5f8393fc318	\N	INSERT	patients	0ee02057-9203-4bd2-a40c-a716ff7f2c51	\N	{"id": "0ee02057-9203-4bd2-a40c-a716ff7f2c51", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:36:27.667801+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:36:27.667801+00:00", "hospital_no": "MUSTH-2026-000003", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 04:36:27.667801+00
0a4a25e8-29c6-4ef8-8c29-b275a44a6a5d	e6531727-dc9d-435c-bfec-c7a1363b7242	INSERT	patients	0ee02057-9203-4bd2-a40c-a716ff7f2c51	\N	{"id": "0ee02057-9203-4bd2-a40c-a716ff7f2c51", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:36:27.667801+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:36:27.667801+00:00", "hospital_no": "MUSTH-2026-000003", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 04:36:28.247219+00
40fb6226-bb38-4903-8e9d-fde52167e16b	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 04:55:47.205027+00
7fcf24d2-53c1-4068-8739-268cc6039c83	\N	INSERT	patients	c36a9d92-1e12-4ff1-bf14-77e3b15a0e11	\N	{"id": "c36a9d92-1e12-4ff1-bf14-77e3b15a0e11", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:56:02.095682+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:56:02.095682+00:00", "hospital_no": "MUSTH-2026-000004", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 04:56:02.095682+00
013196ce-42be-44c2-a833-47f43b932656	e6531727-dc9d-435c-bfec-c7a1363b7242	INSERT	patients	c36a9d92-1e12-4ff1-bf14-77e3b15a0e11	\N	{"id": "c36a9d92-1e12-4ff1-bf14-77e3b15a0e11", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T04:56:02.095682+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T04:56:02.095682+00:00", "hospital_no": "MUSTH-2026-000004", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 04:56:02.703909+00
d2db9ed5-7fba-4244-891d-d1a093e87c42	e6531727-dc9d-435c-bfec-c7a1363b7242	LOGIN	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:01:43.723306+00
8d81876e-c9b5-4852-af93-02199c3bd0a6	\N	INSERT	patients	029bc863-7552-4704-834d-9c81b5350f71	\N	{"id": "029bc863-7552-4704-834d-9c81b5350f71", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:01:58.794785+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:01:58.794785+00:00", "hospital_no": "MUSTH-2026-000005", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 05:01:58.794785+00
367ba001-a987-470e-858c-c4c2a452f4b8	e6531727-dc9d-435c-bfec-c7a1363b7242	INSERT	patients	029bc863-7552-4704-834d-9c81b5350f71	\N	{"id": "029bc863-7552-4704-834d-9c81b5350f71", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:01:58.794785+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:01:58.794785+00:00", "hospital_no": "MUSTH-2026-000005", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 05:01:59.386346+00
e5dec2f9-f433-4a3a-80fd-78bafa5aef55	d844a64d-95a3-4a18-988c-785cf30c0f28	INSERT	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:31.861834+00
bd358df1-6538-405a-890e-72709d3cc906	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	INSERT	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:36.151393+00
788ab2ed-836f-40c4-8c53-545dc1cd92ee	5b00fddb-5641-4f75-b889-7c10b444f63b	INSERT	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:40.291608+00
a58c3071-ad9e-4fa2-bf23-23756f9f5084	453236d4-8477-43ce-8919-d79f782acb29	INSERT	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:44.501891+00
9c059a66-8961-4c73-a89d-1ef8171730b2	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	INSERT	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:48.514033+00
e9aad1ef-bed4-4263-b499-5fb17e41c881	e182768b-5f23-4705-b13b-7104b0cb4308	INSERT	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:52.542767+00
c04ff54b-9e5b-4ef3-81f0-8148c838cd3d	369278f7-8427-44dd-bc14-7c3c7ca296f4	INSERT	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:11:56.911666+00
a2be401c-c8e5-4138-b6b9-91dcf0525d6e	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:01.381508+00
4ee39b2f-710b-43f1-b935-593e1123e313	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:03.838921+00
52206eb3-c7f2-4109-987d-2f9551129087	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:06.261536+00
6c2faac3-83b4-4933-b942-ea9b0409f444	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:08.689466+00
15b9ef64-b434-49d5-8807-5bb54b5b9027	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:11.099587+00
cf2fa4b1-25b9-45f5-9720-bceb9ff62948	9b2e889f-a548-4a06-9d9c-fcfc7109d032	LOGIN	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:13.491601+00
0f5488a8-52e1-4314-9a75-fd8ef9a59084	302ff17e-74f8-47ab-9376-66893cbaa860	LOGIN	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:15.899547+00
76da64e2-6477-4d47-88e7-c20c546841cb	7b161543-af59-4d25-8e81-0fd94d3e7294	LOGIN	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:18.299889+00
c92dbd19-2c21-463d-8088-80b90a1c422c	93a16910-58d2-410d-9db4-41b725af71d9	LOGIN	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:20.701291+00
b7af591c-40d1-4dcb-bd92-47eb390737d5	7510a985-250a-4b05-b94e-fb5bb34ed35d	LOGIN	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:23.090053+00
6b3a2027-bc2b-438e-9aba-f5144f75c3ef	206a7d67-e315-469e-aff2-c2c37ae1a135	LOGIN	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:25.489827+00
1757d61b-f22a-4ae0-afe4-e6a44fac2483	d844a64d-95a3-4a18-988c-785cf30c0f28	LOGIN	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:27.950208+00
a9f45e58-aaff-4cb4-900e-e7228c3baf08	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	LOGIN	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:30.609586+00
aa73f60a-ac43-4b4c-8407-699c413385a1	5b00fddb-5641-4f75-b889-7c10b444f63b	LOGIN	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:33.201545+00
815de975-3f7a-404d-854a-c40af0cc5925	453236d4-8477-43ce-8919-d79f782acb29	LOGIN	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:35.609544+00
835d8f23-f651-4bb1-9707-39bbf1045dad	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	LOGIN	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:38.009628+00
a6b7c853-6cb8-438e-adea-0ff6f41f25ca	e182768b-5f23-4705-b13b-7104b0cb4308	LOGIN	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:40.433167+00
8b52d743-1d44-4683-bcf1-963279fd96bb	369278f7-8427-44dd-bc14-7c3c7ca296f4	LOGIN	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:12:42.857581+00
1e37ed24-2924-4fad-a417-51497441a9aa	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:33.73769+00
38a2edc5-7a9f-47e4-bcdc-a53e289c348f	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:36.119581+00
e933e64e-ed08-49f1-8c8b-286debd9c29c	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:38.529612+00
2c2fba76-beda-44f9-9ca6-5006f717f221	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:40.912137+00
9de257d4-42bf-4253-b038-0fd44fd1a123	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:43.300543+00
a1a35f20-3f8e-461b-9ee3-68c939fff563	9b2e889f-a548-4a06-9d9c-fcfc7109d032	LOGIN	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:45.689438+00
21b39399-e5d4-4d37-be42-ee58dbb7e18b	302ff17e-74f8-47ab-9376-66893cbaa860	LOGIN	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:48.073111+00
b5ed173d-9bdb-4262-996b-901c580abc76	7b161543-af59-4d25-8e81-0fd94d3e7294	LOGIN	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:50.493046+00
016d18e0-f2e7-46c6-bea8-b70532a5365b	93a16910-58d2-410d-9db4-41b725af71d9	LOGIN	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:53.011709+00
9ddc2754-16ba-48f1-b711-1afd7db6f811	7510a985-250a-4b05-b94e-fb5bb34ed35d	LOGIN	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:55.452072+00
965521cb-3c07-4dd6-8055-0beee2ceddda	206a7d67-e315-469e-aff2-c2c37ae1a135	LOGIN	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:13:57.840027+00
4e621395-0261-4040-818d-58ae8425e4d4	d844a64d-95a3-4a18-988c-785cf30c0f28	LOGIN	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:00.260038+00
4b876ad1-815e-4254-b1b0-30c71e4886ea	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	LOGIN	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:02.667584+00
66170090-29ef-4e3e-a463-94a55c0a20e8	5b00fddb-5641-4f75-b889-7c10b444f63b	LOGIN	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:05.074772+00
12402eea-f941-41cf-b5b5-0c524516bd2b	453236d4-8477-43ce-8919-d79f782acb29	LOGIN	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:07.477617+00
3c2be494-3f36-483d-b2b1-0e75c8e723fb	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	LOGIN	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:09.893981+00
40b477cb-8ff2-4b32-81c8-edc8a5972cbc	e182768b-5f23-4705-b13b-7104b0cb4308	LOGIN	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:12.330983+00
4a48fc3b-897c-4643-9830-afc5f01031ae	369278f7-8427-44dd-bc14-7c3c7ca296f4	LOGIN	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:14:14.719251+00
f9076c8a-d901-4ee4-bd1c-d3b43cdca7a2	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:15:30.610997+00
c19645d8-3c0d-43a0-aad9-2d20caf420d9	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:15:33.12652+00
31f911dc-8a15-4f07-bc29-1851a151a06a	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:15:34.977641+00
05de0beb-50d5-4e18-8006-3d59a70ce62c	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:15:36.848233+00
29ed050d-9d3d-4cfc-ae60-137556f0ed68	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:15:38.696608+00
9ac390db-5fb2-4090-828b-d4ba34295d14	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:45.119551+00
625f80a2-066e-4a43-9f68-60fa764553ba	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:47.822608+00
890e906a-cf54-4b6b-9972-346d08812114	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:50.493704+00
6e89041d-d565-45ed-9a9c-aa8a57927bee	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:53.151941+00
30a0eb10-ad5d-4282-af65-f0b9876051ab	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:55.843599+00
66479b6e-3f30-4c11-9a01-f53c93533410	9b2e889f-a548-4a06-9d9c-fcfc7109d032	LOGIN	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:17:58.610748+00
d7d335e4-645b-42c0-b31e-0d7e1e3ac614	302ff17e-74f8-47ab-9376-66893cbaa860	LOGIN	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:01.336541+00
801a411d-1daa-4964-9d8e-ff58804fc295	7b161543-af59-4d25-8e81-0fd94d3e7294	LOGIN	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:04.013108+00
88fdef6e-498f-4a86-bf04-d0ea3072b7ac	93a16910-58d2-410d-9db4-41b725af71d9	LOGIN	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:06.707064+00
422edc29-1602-4890-9981-c5c11b9a784e	7510a985-250a-4b05-b94e-fb5bb34ed35d	LOGIN	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:09.412688+00
5730aa0b-fe83-44db-b9c7-ccdab1934078	206a7d67-e315-469e-aff2-c2c37ae1a135	LOGIN	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:12.08718+00
88438dcf-4501-4771-82f1-c663c4813607	d844a64d-95a3-4a18-988c-785cf30c0f28	LOGIN	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:14.761854+00
58ec0bd0-e394-4dc6-9ad3-f0b8c0951d69	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	LOGIN	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:17.425655+00
1e4b330c-4e10-423c-b0d5-b60b9a86da3a	5b00fddb-5641-4f75-b889-7c10b444f63b	LOGIN	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:20.112144+00
3db58627-9f23-45f1-8795-2cd99d43fc74	453236d4-8477-43ce-8919-d79f782acb29	LOGIN	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:22.797669+00
802d4bcb-5e1c-4221-829f-df219212b928	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	LOGIN	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:25.502544+00
dfebdfe2-704a-4165-967f-cc3a64887eec	e182768b-5f23-4705-b13b-7104b0cb4308	LOGIN	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:28.207233+00
33d489e2-ec55-43fe-96b5-a274a23ee1a9	369278f7-8427-44dd-bc14-7c3c7ca296f4	LOGIN	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:18:30.871047+00
556289e6-bec7-4f37-9f6f-28554b461e78	\N	INSERT	patients	121d7b5e-56bb-4a49-8dbf-5ffb373c39a6	\N	{"id": "121d7b5e-56bb-4a49-8dbf-5ffb373c39a6", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:18:34.844626+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:18:34.844626+00:00", "hospital_no": "MUSTH-2026-000006", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 05:18:34.844626+00
bc5e34e4-8edb-40ce-aba5-6d6a494999f8	6c969134-bdd6-4661-8502-26c38ba7999a	INSERT	patients	121d7b5e-56bb-4a49-8dbf-5ffb373c39a6	\N	{"id": "121d7b5e-56bb-4a49-8dbf-5ffb373c39a6", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:18:34.844626+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:18:34.844626+00:00", "hospital_no": "MUSTH-2026-000006", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 05:18:35.478412+00
f939a366-3eeb-4f73-b0b5-0e19d9aaf136	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:21:47.125059+00
d0089cb2-1745-4823-aef8-d57e536e2ee7	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:21:49.84053+00
88c02ee9-5386-4f70-9a0d-a13e85596dad	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:21:52.489541+00
d3e9a9b4-78a3-43be-b7d1-a693770c0490	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:21:55.18805+00
574adb7c-b32f-404d-b921-346450f4cf2d	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:21:57.928388+00
179a459e-f347-4768-abb8-20ae603840bc	9b2e889f-a548-4a06-9d9c-fcfc7109d032	LOGIN	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:00.607767+00
f9c0ba49-ca1d-4bff-8ee8-87fdcb502aff	302ff17e-74f8-47ab-9376-66893cbaa860	LOGIN	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:03.279575+00
dcb46df1-f8fe-4534-b1f5-ac1ee60a94c0	7b161543-af59-4d25-8e81-0fd94d3e7294	LOGIN	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:06.056427+00
84952964-bef0-4ef3-b732-b06ba9432295	93a16910-58d2-410d-9db4-41b725af71d9	LOGIN	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:08.738745+00
3d19b1a3-c39a-4e22-b6c9-268e48ab9bb6	7510a985-250a-4b05-b94e-fb5bb34ed35d	LOGIN	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:11.466922+00
656265ad-f56a-4439-a258-18beb084ef70	206a7d67-e315-469e-aff2-c2c37ae1a135	LOGIN	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:14.149588+00
a93df37a-d205-41a5-9101-ef939b722d02	d844a64d-95a3-4a18-988c-785cf30c0f28	LOGIN	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:16.885879+00
87b20fa8-26aa-4f7d-a31d-e32904b6a8ea	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	LOGIN	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:19.758009+00
74752fba-670a-4d2a-bd9a-f6e9e91a02ea	5b00fddb-5641-4f75-b889-7c10b444f63b	LOGIN	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:22.478423+00
8f4d4e0f-adb7-4f38-b532-3143e2e637ed	453236d4-8477-43ce-8919-d79f782acb29	LOGIN	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:25.242286+00
c6d176a1-c70b-4fee-ab9a-f01e435af806	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	LOGIN	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:27.939287+00
76ce5498-755c-40ba-b8ac-9e97a8611cce	e182768b-5f23-4705-b13b-7104b0cb4308	LOGIN	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:30.67769+00
ac8cd566-7aaf-4343-912d-7b7056c7cb47	369278f7-8427-44dd-bc14-7c3c7ca296f4	LOGIN	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 05:22:33.357621+00
44d9675c-500a-4e55-ba35-3bf7968a6c16	\N	INSERT	patients	2107f2c7-718b-4813-9b64-61db5dded142	\N	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:22:37.350712+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 05:22:37.350712+00
68b397c7-be74-48e0-af39-01ff46cd67f6	6c969134-bdd6-4661-8502-26c38ba7999a	INSERT	patients	2107f2c7-718b-4813-9b64-61db5dded142	\N	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:22:37.350712+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 05:22:37.972408+00
9dbc9738-8cce-47c7-9b93-18e13a6efeb8	6c969134-bdd6-4661-8502-26c38ba7999a	LOGIN	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:13.31583+00
95f83983-d6c5-4620-88dc-0d0b4ec5563d	b7849748-11ba-4230-aa9b-b91e40ef6396	LOGIN	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:15.725025+00
75e57c83-adc7-46b2-85c0-d885b2556b2f	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	LOGIN	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:18.127479+00
023ada7c-7d60-4b14-838d-6a3d30013a09	8248250d-7db3-48df-b614-ba5dec46021d	LOGIN	profiles	8248250d-7db3-48df-b614-ba5dec46021d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:20.505951+00
36f93398-90e3-43f8-a850-daad92b98643	6927a76b-509d-484b-9d8f-fe747200ab8c	LOGIN	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:22.885106+00
2268e6a4-da33-427f-a241-f2b232dd6be9	9b2e889f-a548-4a06-9d9c-fcfc7109d032	LOGIN	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:25.287944+00
21a57fdb-ba0c-4a48-9400-d84b03480e0d	302ff17e-74f8-47ab-9376-66893cbaa860	LOGIN	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:27.675685+00
ccf333cd-644b-4b39-bff9-649a5763e938	7b161543-af59-4d25-8e81-0fd94d3e7294	LOGIN	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:30.065744+00
53cd5623-8f7e-4896-9411-edcd09328d5a	93a16910-58d2-410d-9db4-41b725af71d9	LOGIN	profiles	93a16910-58d2-410d-9db4-41b725af71d9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:32.437665+00
f3af4d29-3dff-4bda-81d2-9379906647ef	7510a985-250a-4b05-b94e-fb5bb34ed35d	LOGIN	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:34.883172+00
74390935-a91e-4c39-a255-f11dc034b5a1	206a7d67-e315-469e-aff2-c2c37ae1a135	LOGIN	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:37.265043+00
20370718-1ac2-4a29-ac69-0aec97297259	d844a64d-95a3-4a18-988c-785cf30c0f28	LOGIN	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:39.657119+00
870a923b-fe4f-4806-a384-93612e102dae	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	LOGIN	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:42.109604+00
ebfd5341-d608-4832-99ea-c0e426ea57c3	5b00fddb-5641-4f75-b889-7c10b444f63b	LOGIN	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:44.474855+00
03914bfb-1d81-4ef2-a2bf-661e2b7ba651	453236d4-8477-43ce-8919-d79f782acb29	LOGIN	profiles	453236d4-8477-43ce-8919-d79f782acb29	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:46.947681+00
2cff03d4-8791-4e50-bbe5-b3358b5a34c9	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	LOGIN	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:49.415722+00
b713de85-0aef-48e0-9fc9-78b2688a9df1	e182768b-5f23-4705-b13b-7104b0cb4308	LOGIN	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:51.913991+00
6ca076f8-c662-4d87-97ff-39a0b7fca0c8	369278f7-8427-44dd-bc14-7c3c7ca296f4	LOGIN	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	\N	\N	::1	axios/1.18.1	\N	2026-06-23 06:05:54.47743+00
57730bbd-55b6-4111-9386-815f0e65847a	\N	INSERT	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T06:05:58.237991+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-23 06:05:58.237991+00
f23f3c06-5e85-4b99-89aa-0cc416081981	6c969134-bdd6-4661-8502-26c38ba7999a	INSERT	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T06:05:58.237991+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	axios/1.18.1	\N	2026-06-23 06:05:58.845256+00
695972cc-a74d-4fe2-9206-1d7f763666f1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:11:57.399865+00
578fc138-5594-47ca-9e7d-51e333c322e6	df3e7b0d-89cf-4720-9a63-55a6116fb344	INSERT	profiles	df3e7b0d-89cf-4720-9a63-55a6116fb344	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:17:25.126564+00
9298d813-27ef-4eb5-bf1b-bc72f97d02d6	1f087793-2371-4523-a553-e1b22ca191ba	INSERT	profiles	1f087793-2371-4523-a553-e1b22ca191ba	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:20:16.884224+00
21a10aaa-f877-4fee-9ce0-5c7892106a46	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:31:30.155785+00
387a7e0d-29ab-471c-a145-a3b40bda0eec	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:39:15.022786+00
6ecc761c-d8b0-4a68-895e-742a34b2d226	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:46:24.817248+00
1641b3d1-304b-417a-819a-c2d4b3b50c41	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:57:06.190526+00
39128521-665e-4b0d-8d52-cc3db1fd1ae1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:57:23.958695+00
e85daa3b-e76d-453c-a965-96cf443b7040	55b366e2-8742-4aad-a7c0-a62ffdfc179e	INSERT	profiles	55b366e2-8742-4aad-a7c0-a62ffdfc179e	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:58:34.075771+00
0e5d2ad8-3d13-428d-8e94-233bc3cb922a	55b366e2-8742-4aad-a7c0-a62ffdfc179e	LOGIN	profiles	55b366e2-8742-4aad-a7c0-a62ffdfc179e	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 14:58:52.833066+00
65a75b57-d597-49ff-89ab-82df1fe3686e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:33:59.185815+00
9905eecb-a93b-4993-bc73-ce4fe86a637e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:43:00.60961+00
2dde4ba4-5dbe-4621-9aba-6cb7f8fee4b6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:48:31.815464+00
3804d134-5e14-4d40-9b22-afe65f19ae7d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:52:57.444191+00
001b99ac-2803-4807-bdf1-8637bcb94c69	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:56:24.26996+00
7512bd85-221b-4109-9799-da524fbe590d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 15:59:52.014562+00
b8610768-1c6d-48d0-8f2e-57c6bb511ca3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 16:04:35.191869+00
5d69e340-b462-4a6e-ba60-a886e560ce71	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 16:22:06.714279+00
97658fba-b698-48ab-8b62-4a9483935ca7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 16:28:29.788919+00
c0a742de-cea3-461b-a5a3-a34bb2c48b6e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 17:48:38.70061+00
94a39287-c993-4cbc-9c45-6a037ff5fdb6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-28 23:59:19.797102+00
4fcdfe89-a61a-4852-b78b-330863fd5dd0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 00:11:17.051574+00
2ccdbef3-65ae-4137-bf81-32d4fae48dbe	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 00:19:08.27474+00
68382c1a-7873-4649-b9cf-afeee8e30bc8	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 00:53:26.601217+00
3254f9e7-18f8-4a72-ae9c-5f9b746089ae	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 01:03:39.770021+00
53cce783-1da6-4c21-a45a-a1dce359f72e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 01:15:40.16677+00
f695ec49-5878-42e3-bb93-9af7f58e747e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 01:36:32.102188+00
ebf15e32-31bd-48d5-91a2-38e92d1a32c4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 01:51:11.400136+00
6ee430ce-4961-4ce9-acd7-97cc58892d1d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 01:57:47.915964+00
899b5eac-f121-4ebd-90a4-3bde99f8c0d3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 02:45:34.305675+00
690fce33-55ab-4ade-9826-38d3b9eb3649	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Chitipa", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T02:46:05.425665+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 02:46:05.425665+00
021f3e78-0963-4540-a06d-81c07c18e6a1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T06:05:58.237991+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Chitipa", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T02:46:05.425665+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 02:46:05.816192+00
f9a41a8c-8e86-42dc-aa31-02d04cf0f1e3	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T02:46:32.413737+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 02:46:32.413737+00
c10b0747-52ef-4beb-b1df-cb0c1575b9ca	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 17:44:10.776606+00
98548905-2282-4418-bce6-ecf2f6eee53e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 19:36:01.934479+00
a9ad00f3-4dc9-4a89-bc07-bc8b76fffbbf	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159198745.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 10:02:07.423137+00
c74cf3cd-c9d0-4805-9208-9631a6db463f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Chitipa", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T02:46:05.425665+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T02:46:32.413737+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 02:46:32.813757+00
7de541a8-5f64-4e02-bc24-89b110797b2d	\N	INSERT	patients	ba7e8d1c-36e4-435d-a181-7ea1f56426de	\N	{"id": "ba7e8d1c-36e4-435d-a181-7ea1f56426de", "sex": "female", "email": null, "phone": null, "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Kasungu", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "jumbe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-29T02:48:38.923532+00:00", "first_name": "mary", "occupation": null, "updated_at": "2026-06-29T02:48:38.923532+00:00", "hospital_no": "MUSTH-2026-000009", "is_deceased": false, "merged_into": null, "middle_name": "sarah", "national_id": "09nnhj", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-11", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 02:48:38.923532+00
430c058b-106f-4afa-b1b6-64c243dee204	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	patients	ba7e8d1c-36e4-435d-a181-7ea1f56426de	\N	{"id": "ba7e8d1c-36e4-435d-a181-7ea1f56426de", "sex": "female", "email": null, "phone": null, "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Kasungu", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "jumbe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-29T02:48:38.923532+00:00", "first_name": "mary", "occupation": null, "updated_at": "2026-06-29T02:48:38.923532+00:00", "hospital_no": "MUSTH-2026-000009", "is_deceased": false, "merged_into": null, "middle_name": "sarah", "national_id": "09nnhj", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-11", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 02:48:40.655703+00
6bf97034-deca-4256-a2a0-9d1b388121ad	\N	DELETE	patients	ba7e8d1c-36e4-435d-a181-7ea1f56426de	{"id": "ba7e8d1c-36e4-435d-a181-7ea1f56426de", "sex": "female", "email": null, "phone": null, "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Kasungu", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "jumbe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-29T02:48:38.923532+00:00", "first_name": "mary", "occupation": null, "updated_at": "2026-06-29T02:48:38.923532+00:00", "hospital_no": "MUSTH-2026-000009", "is_deceased": false, "merged_into": null, "middle_name": "sarah", "national_id": "09nnhj", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-11", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	\N	2026-06-29 02:49:11.007109+00
bc517656-3270-4fdd-a6c0-1b588b9f7db3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DELETE	patients	ba7e8d1c-36e4-435d-a181-7ea1f56426de	{"id": "ba7e8d1c-36e4-435d-a181-7ea1f56426de", "sex": "female", "email": null, "phone": null, "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Kasungu", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "jumbe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-29T02:48:38.923532+00:00", "first_name": "mary", "occupation": null, "updated_at": "2026-06-29T02:48:38.923532+00:00", "hospital_no": "MUSTH-2026-000009", "is_deceased": false, "merged_into": null, "middle_name": "sarah", "national_id": "09nnhj", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-11", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 02:49:24.545953+00
6c2238e5-d14d-4f5d-aefb-fddcaf9db111	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:08:27.059586+00
757b80ba-23db-4e06-aa91-e7e1b6414e1d	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "hhjhjhjh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999779090", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:09:17.642795+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "uuhhjhjh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 03:09:17.642795+00
c9d4b4cd-84b4-4999-9059-45e77107a078	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 18:29:46.152191+00
63918a7d-b625-4c54-8ece-aebc493be7ab	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 06:38:34.030452+00
c724948b-d8e1-4605-b1fe-adf5b1e010d9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T02:46:32.413737+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "hhjhjhjh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999779090", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:09:17.642795+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "uuhhjhjh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:09:18.279719+00
2af4c2fe-f65f-4332-b6a6-81410a44667d	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:04.963122+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 03:15:04.963122+00
a3ae06d1-43c3-4d31-ae65-6e82429f9d34	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "hhjhjhjh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999779090", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:09:17.642795+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "uuhhjhjh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:04.963122+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:15:05.365006+00
bdc7bc89-461c-4868-be46-25f724344d52	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:05.748912+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 03:15:05.748912+00
418324de-03d8-4fbf-afe2-8b8b1bb6ba67	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:04.963122+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:05.748912+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:15:06.351926+00
3a7b8be1-89dc-4f5c-944f-86242abc4f88	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:16:15.745804+00
3ac83e59-70b0-49ff-b95e-30d4af5b46a5	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubreygg", "occupation": null, "updated_at": "2026-06-29T03:17:09.331439+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 03:17:09.331439+00
a28c2d6b-9783-492a-a786-e18ce3225a85	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 18:37:19.111149+00
4e1e199e-aa71-4908-b9d7-1028b99a924c	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 16:14:52.266715+00
d0db42d8-1ea6-4315-87df-0a9196bb92e6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 02:39:46.926874+00
3253ee94-5792-4427-9f54-29477187184b	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "ghghgh", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubrey", "occupation": null, "updated_at": "2026-06-29T03:15:05.748912+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubreygg", "occupation": null, "updated_at": "2026-06-29T03:17:09.331439+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:17:09.994393+00
bbd92e56-f598-4f2f-a3cd-56b81b2fde35	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:42:17.243671+00
45590f6b-d3b9-47e7-b448-17fbf971c27e	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYO", "occupation": null, "updated_at": "2026-06-29T03:43:32.011866+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 03:43:32.011866+00
f11b02ae-b251-4b33-b1da-6eb6a7bba5e6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "aubreygg", "occupation": null, "updated_at": "2026-06-29T03:17:09.331439+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYO", "occupation": null, "updated_at": "2026-06-29T03:43:32.011866+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:43:32.724786+00
fab2265d-03f6-4cfb-8bb0-e2c834e938c5	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 03:47:58.297763+00
53f88cd6-0495-48ce-979f-a2f9156af2e3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:00:57.558166+00
3ee86f76-1d0d-483b-a8c2-f669604553ed	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:05:00.870597+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:05:00.870597+00
45d4e55d-4e54-41c4-8f6a-2edb6e560dd1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYO", "occupation": null, "updated_at": "2026-06-29T03:43:32.011866+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:05:00.870597+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:05:01.309229+00
7932dd37-fd2e-4b29-bb8b-c5a4d4f99170	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:06:51.915792+00
323dbb8d-6125-49e2-a971-ee35645cc7c8	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:07:17.44513+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:07:17.44513+00
64608a66-4474-4105-86c7-91628e1a8cae	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:05:00.870597+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:07:17.44513+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:07:18.096723+00
0b4c041a-d688-42e7-8627-dd5a0ab6af18	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:25:54.51387+00
256a46bc-5282-4e96-9eaf-c9ddc102a671	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:43:12.723944+00
40f905d6-4606-44d9-987f-cc9a00dede60	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:22.831781+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:44:22.831781+00
f8eedbb3-ccae-4493-9d4b-6b38d94ef1a2	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:07:17.44513+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:22.831781+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:44:23.223954+00
c9cfe0f7-7b42-4dd9-9a73-1810617b62e1	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:52.234316+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:44:52.234316+00
05fc745f-588f-4d09-8f0c-d72a3b87bab0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:22.831781+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:52.234316+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:44:52.600884+00
96e43f49-97f6-49d6-8dd0-826e37a33cf8	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:45:28.669571+00
542a2323-01ef-47bc-a1c0-5b1fd308408a	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:46:39.969806+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:46:39.969806+00
a19c42be-91b2-4526-9c5a-3c81cb56fc9d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:44:52.234316+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:46:39.969806+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:46:40.611404+00
2ab3932a-0f46-4748-9f53-32662979bd44	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:47:44.707562+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "123456", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 04:47:44.707562+00
8820d138-bf96-4658-90e7-be61173351b0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:46:39.969806+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "ffgf", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:47:44.707562+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "123456", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 04:47:45.418903+00
61c1687c-6fde-41fd-8197-9e2092cc9e5a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 05:08:28.323854+00
b21e4508-cc9b-4846-9e4f-4c2266ca1c50	\N	UPDATE	patients	2107f2c7-718b-4813-9b64-61db5dded142	\N	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T05:09:36.602327+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": "12345", "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 05:09:36.602327+00
fe7d0a2a-bb86-4f35-a9cb-8574156eae46	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	2107f2c7-718b-4813-9b64-61db5dded142	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:22:37.350712+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T05:09:36.602327+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": "12345", "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 05:09:37.299772+00
3c64d115-c2e3-4c12-8f2f-d3a888789920	\N	DELETE	patients	2107f2c7-718b-4813-9b64-61db5dded142	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T05:09:36.602327+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": "12345", "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	\N	2026-06-29 05:09:57.854429+00
6bffd21e-97b0-46d0-bf4e-9d2da73b0928	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 19:30:14.045784+00
f1cb4f12-5bd9-41ff-be25-ffe424a6b261	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 19:31:23.163227+00
23492057-eb83-4349-858d-b2b7294208bc	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 02:45:36.517778+00
259bf960-70ae-47a5-8d31-473f9b6a2d4a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DELETE	patients	2107f2c7-718b-4813-9b64-61db5dded142	{"id": "2107f2c7-718b-4813-9b64-61db5dded142", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:22:37.350712+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-29T05:09:36.602327+00:00", "hospital_no": "MUSTH-2026-000007", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": "12345", "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 05:09:58.579346+00
eb904d85-7aab-4dcc-a617-a3723e71ca4f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 05:44:11.256323+00
b6590587-b661-41fc-95b1-4d3889a33287	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 05:56:52.05668+00
5977a40d-ebff-4e43-99a4-b1bcb13cd7b3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 06:11:19.68729+00
66c05503-891d-40f9-a1c9-1d257f4c0c00	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 06:36:31.80987+00
5fbbd29c-0f5b-4fc9-b0d1-e968f9673d47	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 06:43:34.472839+00
91925d09-9c57-4834-a159-1d3e722f4a72	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 07:54:15.210769+00
103d6443-54b1-413c-bcaf-2fa326767f0f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 08:31:07.905794+00
6f806e98-86f5-432c-ae27-f75f36b7a43a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 08:36:16.428306+00
30669412-687b-46a0-9bc1-de886328ce95	72d9dd3a-a9d9-4113-addd-2733e66cf435	INSERT	profiles	72d9dd3a-a9d9-4113-addd-2733e66cf435	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 08:38:10.022649+00
235aaa47-7dcf-461e-9284-22df7b88efe7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 08:47:40.065986+00
6644a594-160d-417a-96b0-2afe846078d6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 09:00:45.991745+00
e9a94d13-1069-4423-ae70-3141a18c5d62	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 09:25:22.767905+00
218b000b-08d9-4250-9ec1-3ef48a6837e7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 09:42:43.655724+00
90020dc8-fa1f-4faa-9239-d3376c2b2384	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 09:49:45.661149+00
9ca28242-f5d1-4634-b55a-f2634fef7cfe	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 10:20:20.034415+00
11517489-0014-41dd-a229-82473199373e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 10:36:46.305037+00
fb7a0e88-23e2-429f-a0b4-fcbbcdeec44e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 10:59:43.671981+00
d87cddfb-d5f4-4086-8850-7e7a4f652907	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 13:09:41.730159+00
761580c9-c7bc-4c95-9b83-742ee1195ba9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 15:48:04.252805+00
da4ffebb-6d0f-44fc-88b3-fd893a12d3a4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:09:51.407664+00
79614f6f-35cf-4045-97e2-b15b3f336207	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:15:14.583955+00
06b26b6a-bfd7-4065-bda4-1f3be41f41de	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:21:27.57069+00
888899bd-1ad8-4bd3-9499-28b7163c6ba6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:28:53.800723+00
b931c441-45fe-47c7-aa9e-37df22ef6327	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:31:30.983472+00
6a95d99d-71cf-400a-9e06-75680cc9c839	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 16:37:48.022252+00
1a55b83d-16de-4a43-8033-7b785fe8d31a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 17:07:05.204783+00
9fa612ac-65a7-46a8-8bfe-31f0e6983194	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 17:11:59.198263+00
d4708e0c-e620-4297-b23e-ecb25b1fd9bd	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 17:17:42.657302+00
99e15b78-6363-4076-a71b-8eb56e9def78	\N	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	\N	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "judith", "occupation": null, "updated_at": "2026-06-29T19:44:19.189054+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "123456", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-06-29 19:44:19.189054+00
96350b26-9b30-482d-a159-7298cad29fcb	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	8a4f65d9-f1f1-4283-aa48-fb449937a393	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-06-29T04:47:44.707562+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "123456", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "8a4f65d9-f1f1-4283-aa48-fb449937a393", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": 45, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-06-23T06:05:58.237991+00:00", "first_name": "judith", "occupation": null, "updated_at": "2026-06-29T19:44:19.189054+00:00", "hospital_no": "MUSTH-2026-000008", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": "545454gfgf", "nok_address": null, "passport_no": "123456", "biometric_ref": null, "date_of_birth": "1996-06-20", "date_of_death": null, "registered_by": "6c969134-bdd6-4661-8502-26c38ba7999a", "gender_identity": "man", "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-29 19:44:19.736722+00
cc98badd-5340-4bcd-929d-b9e25edd8d52	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 04:05:31.108937+00
1e7040b0-6ad1-4223-98b3-5ba81b243e17	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 04:21:03.079798+00
932baf33-040c-44c3-9bd3-d953196144b0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 04:37:01.904892+00
0cf8267b-3e85-4009-a384-7b8ea5c1fc6f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 04:59:19.593151+00
1bc8ba8c-d61d-4686-9f12-79f772ebbd94	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 05:08:41.205679+00
24b416a6-7bf8-48e7-85c2-5da456d83c73	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 06:44:31.189079+00
0557e277-5e80-4197-b40d-e741015c4797	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 06:48:59.696779+00
4c69e749-aa33-4b11-a7fd-b63118358aa1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 07:19:01.265231+00
9f4032fc-7cf6-4643-a2e7-a71f6e9843f2	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 07:29:54.712978+00
1af6a698-9502-412f-8f87-0991d104acd0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	453236d4-8477-43ce-8919-d79f782acb29	{"id": "453236d4-8477-43ce-8919-d79f782acb29", "role": "student", "email": "student@musth.mw", "phone": null, "full_name": "student", "is_active": true, "created_at": "2026-06-23T05:11:43.941807+00:00", "last_login": "2026-06-23T06:03:34.723+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:43.941807+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "453236d4-8477-43ce-8919-d79f782acb29", "role": "student", "email": "student@musth.mw", "phone": null, "full_name": "student", "is_active": false, "created_at": "2026-06-23T05:11:43.941807+00:00", "last_login": "2026-06-23T06:03:34.723+00:00", "license_no": null, "updated_at": "2026-06-30T07:28:24.359+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 07:30:33.700753+00
03fc65b2-2b7e-4042-88b1-ae581dcdc0e4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	9b2e889f-a548-4a06-9d9c-fcfc7109d032	{"id": "9b2e889f-a548-4a06-9d9c-fcfc7109d032", "role": "pharmacist", "email": "pharmacist@musth.mw", "phone": null, "full_name": "pharmacist", "is_active": true, "created_at": "2026-06-23T04:16:35.495088+00:00", "last_login": "2026-06-23T06:03:13.086+00:00", "license_no": null, "updated_at": "2026-06-23T04:16:35.495088+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "9b2e889f-a548-4a06-9d9c-fcfc7109d032", "role": "pharmacist", "email": "pharmacist@musth.mw", "phone": null, "full_name": "pharmacist", "is_active": false, "created_at": "2026-06-23T04:16:35.495088+00:00", "last_login": "2026-06-23T06:03:13.086+00:00", "license_no": null, "updated_at": "2026-06-30T07:31:01.889+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 07:33:11.220597+00
b0bf16b3-07a4-4835-9b57-fa486d4c6c34	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE_USER	profiles	72d9dd3a-a9d9-4113-addd-2733e66cf435	{"id": "72d9dd3a-a9d9-4113-addd-2733e66cf435", "role": "receptionist", "email": "prise@gmail.com", "phone": null, "full_name": "praise kuseli", "is_active": true, "created_at": "2026-06-29T08:38:09.65321+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-29T08:38:09.65321+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "72d9dd3a-a9d9-4113-addd-2733e66cf435", "role": "receptionist", "email": "prise@gmail.com", "phone": null, "full_name": "praise kuseli", "is_active": true, "created_at": "2026-06-29T08:38:09.65321+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-30T07:32:40.603+00:00", "employee_no": null, "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 07:34:50.64995+00
d826efa8-710b-4ef1-889c-c5dfee3d2db9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:01:31.264865+00
c59af7b1-c30d-4b4e-a136-1d5b533f528e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE_USER	profiles	72d9dd3a-a9d9-4113-addd-2733e66cf435	{"id": "72d9dd3a-a9d9-4113-addd-2733e66cf435", "role": "receptionist", "email": "prise@gmail.com", "phone": null, "full_name": "praise kuseli", "is_active": true, "created_at": "2026-06-29T08:38:09.65321+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-30T07:32:40.603+00:00", "employee_no": null, "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": null}	{"id": "72d9dd3a-a9d9-4113-addd-2733e66cf435", "role": "receptionist", "email": "prise@gmail.com", "phone": null, "full_name": "praise kuseli", "is_active": false, "created_at": "2026-06-29T08:38:09.65321+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-30T08:03:27.52+00:00", "employee_no": null, "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:05:38.45562+00
de60a401-2695-472a-8849-c206bd3241d8	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:13:25.691185+00
a880d6b2-7266-419e-8200-fce84260691d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE_USER	profiles	55b366e2-8742-4aad-a7c0-a62ffdfc179e	{"id": "55b366e2-8742-4aad-a7c0-a62ffdfc179e", "role": "super_admin", "email": "mac@gmail.com", "phone": null, "full_name": "kuseli kuselig", "is_active": true, "created_at": "2026-06-28T14:58:33.449393+00:00", "last_login": "2026-06-28T14:56:39.717+00:00", "license_no": null, "updated_at": "2026-06-28T14:58:33.449393+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "55b366e2-8742-4aad-a7c0-a62ffdfc179e", "role": "super_admin", "email": "mac@gmail.com", "phone": null, "full_name": "kuseli kuselig", "is_active": true, "created_at": "2026-06-28T14:58:33.449393+00:00", "last_login": "2026-06-28T14:56:39.717+00:00", "license_no": null, "updated_at": "2026-06-30T08:14:47.698+00:00", "employee_no": null, "department_id": "a0213f21-e371-4511-bf75-b3f0ba683f9e", "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:16:57.925104+00
76863c5a-15e2-49d8-af72-63ef36234e9f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:21:30.721794+00
3c3d0ba9-a71b-4a38-b224-e92a8b7d96d0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	55b366e2-8742-4aad-a7c0-a62ffdfc179e	{"id": "55b366e2-8742-4aad-a7c0-a62ffdfc179e", "role": "super_admin", "email": "mac@gmail.com", "phone": null, "full_name": "kuseli kuselig", "is_active": true, "created_at": "2026-06-28T14:58:33.449393+00:00", "last_login": "2026-06-28T14:56:39.717+00:00", "license_no": null, "updated_at": "2026-06-30T08:14:47.698+00:00", "employee_no": null, "department_id": "a0213f21-e371-4511-bf75-b3f0ba683f9e", "specialization": null}	{"id": "55b366e2-8742-4aad-a7c0-a62ffdfc179e", "role": "super_admin", "email": "mac@gmail.com", "phone": null, "full_name": "kuseli kuselig", "is_active": false, "created_at": "2026-06-28T14:58:33.449393+00:00", "last_login": "2026-06-28T14:56:39.717+00:00", "license_no": null, "updated_at": "2026-06-30T08:19:54.955+00:00", "employee_no": null, "department_id": "a0213f21-e371-4511-bf75-b3f0ba683f9e", "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:22:04.369237+00
d60f1cb9-0f3a-4947-8633-a2188d7488a3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	1f087793-2371-4523-a553-e1b22ca191ba	{"id": "1f087793-2371-4523-a553-e1b22ca191ba", "role": "system_admin", "email": "kk@yahoo.com", "phone": null, "full_name": "GGGF HGGHGHG", "is_active": true, "created_at": "2026-06-28T14:20:16.484826+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-28T14:20:16.484826+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "1f087793-2371-4523-a553-e1b22ca191ba", "role": "system_admin", "email": "kk@yahoo.com", "phone": null, "full_name": "GGGF HGGHGHG", "is_active": false, "created_at": "2026-06-28T14:20:16.484826+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-30T08:20:01.633+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:22:11.073908+00
b29e75d5-62bf-45cf-b754-07fe830b9bd1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	df3e7b0d-89cf-4720-9a63-55a6116fb344	{"id": "df3e7b0d-89cf-4720-9a63-55a6116fb344", "role": "system_admin", "email": "chiso@gmail.com", "phone": null, "full_name": "FFFFFFG FGFG", "is_active": true, "created_at": "2026-06-28T14:17:24.712681+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-28T14:17:24.712681+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "df3e7b0d-89cf-4720-9a63-55a6116fb344", "role": "system_admin", "email": "chiso@gmail.com", "phone": null, "full_name": "FFFFFFG FGFG", "is_active": false, "created_at": "2026-06-28T14:17:24.712681+00:00", "last_login": null, "license_no": null, "updated_at": "2026-06-30T08:20:21.925+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:22:31.343117+00
4eaefcd9-7cc6-4688-8912-f83bb432cd6d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	369278f7-8427-44dd-bc14-7c3c7ca296f4	{"id": "369278f7-8427-44dd-bc14-7c3c7ca296f4", "role": "governance_officer", "email": "governance_officer@musth.mw", "phone": null, "full_name": "governance_officer", "is_active": true, "created_at": "2026-06-23T05:11:56.333349+00:00", "last_login": "2026-06-23T06:03:42.281+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:56.333349+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "369278f7-8427-44dd-bc14-7c3c7ca296f4", "role": "governance_officer", "email": "governance_officer@musth.mw", "phone": null, "full_name": "governance_officer", "is_active": false, "created_at": "2026-06-23T05:11:56.333349+00:00", "last_login": "2026-06-23T06:03:42.281+00:00", "license_no": null, "updated_at": "2026-06-30T08:20:27.226+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:22:36.622283+00
22d69bca-89f9-45ab-82c0-7707afb48733	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	e182768b-5f23-4705-b13b-7104b0cb4308	{"id": "e182768b-5f23-4705-b13b-7104b0cb4308", "role": "data_manager", "email": "data_manager@musth.mw", "phone": null, "full_name": "data_manager", "is_active": true, "created_at": "2026-06-23T05:11:51.982038+00:00", "last_login": "2026-06-23T06:03:39.735+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:51.982038+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "e182768b-5f23-4705-b13b-7104b0cb4308", "role": "data_manager", "email": "data_manager@musth.mw", "phone": null, "full_name": "data_manager", "is_active": false, "created_at": "2026-06-23T05:11:51.982038+00:00", "last_login": "2026-06-23T06:03:39.735+00:00", "license_no": null, "updated_at": "2026-06-30T08:20:56.55+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:05.955235+00
6d4fa093-8265-47dd-9753-174c8ac911bf	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	{"id": "67b0ee4b-33a3-4b72-aa52-3ee9678c3f88", "role": "supervisor", "email": "supervisor@musth.mw", "phone": null, "full_name": "supervisor", "is_active": true, "created_at": "2026-06-23T05:11:47.951762+00:00", "last_login": "2026-06-23T06:03:37.155+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:47.951762+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "67b0ee4b-33a3-4b72-aa52-3ee9678c3f88", "role": "supervisor", "email": "supervisor@musth.mw", "phone": null, "full_name": "supervisor", "is_active": false, "created_at": "2026-06-23T05:11:47.951762+00:00", "last_login": "2026-06-23T06:03:37.155+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:02.233+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:11.65898+00
e719aa74-dcb1-49e4-812e-97a7b26f528d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	5b00fddb-5641-4f75-b889-7c10b444f63b	{"id": "5b00fddb-5641-4f75-b889-7c10b444f63b", "role": "icu_nurse", "email": "icu_nurse@musth.mw", "phone": null, "full_name": "icu_nurse", "is_active": true, "created_at": "2026-06-23T05:11:39.73163+00:00", "last_login": "2026-06-23T06:03:32.294+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:39.73163+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "5b00fddb-5641-4f75-b889-7c10b444f63b", "role": "icu_nurse", "email": "icu_nurse@musth.mw", "phone": null, "full_name": "icu_nurse", "is_active": false, "created_at": "2026-06-23T05:11:39.73163+00:00", "last_login": "2026-06-23T06:03:32.294+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:10.4+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:19.820901+00
c6b82f32-092e-49e3-8b91-8bb6240184bd	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	29b0e244-fc78-4d69-9f81-4ad736e6ffe9	{"id": "29b0e244-fc78-4d69-9f81-4ad736e6ffe9", "role": "dialysis_nurse", "email": "dialysis_nurse@musth.mw", "phone": null, "full_name": "dialysis_nurse", "is_active": true, "created_at": "2026-06-23T05:11:35.592691+00:00", "last_login": "2026-06-23T06:03:29.923+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:35.592691+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "29b0e244-fc78-4d69-9f81-4ad736e6ffe9", "role": "dialysis_nurse", "email": "dialysis_nurse@musth.mw", "phone": null, "full_name": "dialysis_nurse", "is_active": false, "created_at": "2026-06-23T05:11:35.592691+00:00", "last_login": "2026-06-23T06:03:29.923+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:15.457+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:24.925116+00
bb60b8d4-aad9-466f-99a6-be0c7b61f0d4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	d844a64d-95a3-4a18-988c-785cf30c0f28	{"id": "d844a64d-95a3-4a18-988c-785cf30c0f28", "role": "ward_clerk", "email": "ward_clerk@musth.mw", "phone": null, "full_name": "ward_clerk", "is_active": true, "created_at": "2026-06-23T05:11:31.294719+00:00", "last_login": "2026-06-23T06:03:27.472+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:31.294719+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "d844a64d-95a3-4a18-988c-785cf30c0f28", "role": "ward_clerk", "email": "ward_clerk@musth.mw", "phone": null, "full_name": "ward_clerk", "is_active": false, "created_at": "2026-06-23T05:11:31.294719+00:00", "last_login": "2026-06-23T06:03:27.472+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:21.982+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:31.400417+00
ee2199c1-d11e-4e52-99f1-2c11a8bd949b	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	7510a985-250a-4b05-b94e-fb5bb34ed35d	{"id": "7510a985-250a-4b05-b94e-fb5bb34ed35d", "role": "billing_officer", "email": "billing_officer@musth.mw", "phone": null, "full_name": "billing_officer", "is_active": true, "created_at": "2026-06-23T05:11:26.381854+00:00", "last_login": "2026-06-23T06:03:22.672+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:26.381854+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "7510a985-250a-4b05-b94e-fb5bb34ed35d", "role": "billing_officer", "email": "billing_officer@musth.mw", "phone": null, "full_name": "billing_officer", "is_active": false, "created_at": "2026-06-23T05:11:26.381854+00:00", "last_login": "2026-06-23T06:03:22.672+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:23.214+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:32.619859+00
91ddd995-1bbc-47cb-a936-58cb6c9b5acc	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	93a16910-58d2-410d-9db4-41b725af71d9	{"id": "93a16910-58d2-410d-9db4-41b725af71d9", "role": "radiographer", "email": "radiographer@musth.mw", "phone": null, "full_name": "radiographer", "is_active": true, "created_at": "2026-06-23T05:11:22.231924+00:00", "last_login": "2026-06-23T06:03:20.268+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:22.231924+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "93a16910-58d2-410d-9db4-41b725af71d9", "role": "radiographer", "email": "radiographer@musth.mw", "phone": null, "full_name": "radiographer", "is_active": false, "created_at": "2026-06-23T05:11:22.231924+00:00", "last_login": "2026-06-23T06:03:20.268+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:24.431+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:33.839261+00
e9ec66a3-3b42-464a-895f-b36fb1e1e588	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	7b161543-af59-4d25-8e81-0fd94d3e7294	{"id": "7b161543-af59-4d25-8e81-0fd94d3e7294", "role": "radiologist", "email": "radiologist@musth.mw", "phone": null, "full_name": "radiologist", "is_active": true, "created_at": "2026-06-23T05:11:17.997704+00:00", "last_login": "2026-06-23T06:03:17.877+00:00", "license_no": null, "updated_at": "2026-06-23T05:11:17.997704+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "7b161543-af59-4d25-8e81-0fd94d3e7294", "role": "radiologist", "email": "radiologist@musth.mw", "phone": null, "full_name": "radiologist", "is_active": false, "created_at": "2026-06-23T05:11:17.997704+00:00", "last_login": "2026-06-23T06:03:17.877+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:25.684+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:35.100689+00
762c162f-eb06-49ef-bb0d-95b64cbdcdea	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	admissions	f544f413-612b-4b96-8679-d6a23745db88	\N	{"id": "f544f413-612b-4b96-8679-d6a23745db88", "bed_id": "d32b2a9d-5aac-4482-b07a-99c1ee41e33c", "status": "admitted", "ward_id": "a1b2c3d4-0000-4000-8000-000000000001", "created_at": "2026-07-04T09:57:46.472733+00:00", "patient_id": "a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4", "updated_at": "2026-07-04T09:57:46.472733+00:00", "encounter_id": null, "admission_date": "2026-07-04T09:57:46.472733+00:00", "admission_type": "transfer", "admitting_team": null, "admission_diagnosis": null, "discharge_condition": null, "actual_discharge_date": null, "discharge_destination": null, "admitting_clinician_id": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "expected_discharge_date": null}	::1	\N	\N	2026-07-04 09:57:47.022379+00
fc2995ff-fa58-4e4f-bb2c-fa0d4d7a6c7e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	302ff17e-74f8-47ab-9376-66893cbaa860	{"id": "302ff17e-74f8-47ab-9376-66893cbaa860", "role": "lab_scientist", "email": "lab_scientist@musth.mw", "phone": null, "full_name": "lab_scientist", "is_active": true, "created_at": "2026-06-23T05:09:06.037373+00:00", "last_login": "2026-06-23T06:03:15.496+00:00", "license_no": null, "updated_at": "2026-06-23T05:09:06.037373+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "302ff17e-74f8-47ab-9376-66893cbaa860", "role": "lab_scientist", "email": "lab_scientist@musth.mw", "phone": null, "full_name": "lab_scientist", "is_active": false, "created_at": "2026-06-23T05:09:06.037373+00:00", "last_login": "2026-06-23T06:03:15.496+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:26.891+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:36.292938+00
ab329ab0-0688-4f5a-bfec-89344531ca57	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	{"id": "0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28", "role": "medical_director", "email": "medical_director@musth.mw", "phone": null, "full_name": "medical_director", "is_active": true, "created_at": "2026-06-23T05:08:58.296377+00:00", "last_login": "2026-06-23T06:03:05.926+00:00", "license_no": null, "updated_at": "2026-06-23T05:08:58.296377+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28", "role": "medical_director", "email": "medical_director@musth.mw", "phone": null, "full_name": "medical_director", "is_active": false, "created_at": "2026-06-23T05:08:58.296377+00:00", "last_login": "2026-06-23T06:03:05.926+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:28.082+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:37.501771+00
d1cc2fb0-d5dc-4c88-beb9-5f58f6604d38	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	b7849748-11ba-4230-aa9b-b91e40ef6396	{"id": "b7849748-11ba-4230-aa9b-b91e40ef6396", "role": "system_admin", "email": "system_admin@musth.mw", "phone": null, "full_name": "system_admin", "is_active": true, "created_at": "2026-06-23T05:08:54.142872+00:00", "last_login": "2026-06-23T06:03:03.536+00:00", "license_no": null, "updated_at": "2026-06-23T05:08:54.142872+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "b7849748-11ba-4230-aa9b-b91e40ef6396", "role": "system_admin", "email": "system_admin@musth.mw", "phone": null, "full_name": "system_admin", "is_active": false, "created_at": "2026-06-23T05:08:54.142872+00:00", "last_login": "2026-06-23T06:03:03.536+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:29.29+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:38.709629+00
93c49998-77fa-44d4-afef-920fe7ba2b2a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	6c969134-bdd6-4661-8502-26c38ba7999a	{"id": "6c969134-bdd6-4661-8502-26c38ba7999a", "role": "super_admin", "email": "super_admin@musth.mw", "phone": null, "full_name": "super_admin", "is_active": true, "created_at": "2026-06-23T05:05:40.788751+00:00", "last_login": "2026-06-23T06:03:00.323+00:00", "license_no": null, "updated_at": "2026-06-23T05:05:40.788751+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "6c969134-bdd6-4661-8502-26c38ba7999a", "role": "super_admin", "email": "super_admin@musth.mw", "phone": null, "full_name": "super_admin", "is_active": false, "created_at": "2026-06-23T05:05:40.788751+00:00", "last_login": "2026-06-23T06:03:00.323+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:30.482+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:39.929098+00
d8f806b9-7d47-4ef0-a363-041b5c55ff60	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	206a7d67-e315-469e-aff2-c2c37ae1a135	{"id": "206a7d67-e315-469e-aff2-c2c37ae1a135", "role": "receptionist", "email": "receptionist@musth.mw", "phone": null, "full_name": "receptionist", "is_active": true, "created_at": "2026-06-23T04:16:39.074692+00:00", "last_login": "2026-06-23T06:03:25.073+00:00", "license_no": null, "updated_at": "2026-06-23T04:16:39.074692+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "206a7d67-e315-469e-aff2-c2c37ae1a135", "role": "receptionist", "email": "receptionist@musth.mw", "phone": null, "full_name": "receptionist", "is_active": false, "created_at": "2026-06-23T04:16:39.074692+00:00", "last_login": "2026-06-23T06:03:25.073+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:31.702+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:41.112308+00
7765a760-2ad2-40f4-a045-19b13241e4e3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	6927a76b-509d-484b-9d8f-fe747200ab8c	{"id": "6927a76b-509d-484b-9d8f-fe747200ab8c", "role": "nurse", "email": "nurse@musth.mw", "phone": null, "full_name": "nurse", "is_active": true, "created_at": "2026-06-23T04:16:31.333236+00:00", "last_login": "2026-06-23T06:03:10.697+00:00", "license_no": null, "updated_at": "2026-06-23T04:16:31.333236+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "6927a76b-509d-484b-9d8f-fe747200ab8c", "role": "nurse", "email": "nurse@musth.mw", "phone": null, "full_name": "nurse", "is_active": false, "created_at": "2026-06-23T04:16:31.333236+00:00", "last_login": "2026-06-23T06:03:10.697+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:32.89+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:42.29044+00
8535b4ed-b6d7-44db-b24c-a399dec99925	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	8248250d-7db3-48df-b614-ba5dec46021d	{"id": "8248250d-7db3-48df-b614-ba5dec46021d", "role": "clinician", "email": "clinician@musth.mw", "phone": null, "full_name": "clinician", "is_active": true, "created_at": "2026-06-23T04:16:27.513457+00:00", "last_login": "2026-06-23T06:03:08.314+00:00", "license_no": null, "updated_at": "2026-06-23T04:16:27.513457+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "8248250d-7db3-48df-b614-ba5dec46021d", "role": "clinician", "email": "clinician@musth.mw", "phone": null, "full_name": "clinician", "is_active": false, "created_at": "2026-06-23T04:16:27.513457+00:00", "last_login": "2026-06-23T06:03:08.314+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:34.081+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:43.494264+00
82ff0316-c162-4825-8518-39495cb53a70	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	e6531727-dc9d-435c-bfec-c7a1363b7242	{"id": "e6531727-dc9d-435c-bfec-c7a1363b7242", "role": "super_admin", "email": "admin@musth.mw", "phone": null, "full_name": "admin", "is_active": true, "created_at": "2026-06-23T04:16:16.331469+00:00", "last_login": "2026-06-23T04:59:31.197+00:00", "license_no": null, "updated_at": "2026-06-23T04:16:16.331469+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "e6531727-dc9d-435c-bfec-c7a1363b7242", "role": "super_admin", "email": "admin@musth.mw", "phone": null, "full_name": "admin", "is_active": false, "created_at": "2026-06-23T04:16:16.331469+00:00", "last_login": "2026-06-23T04:59:31.197+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:35.304+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:44.762209+00
1b80529f-ae6a-4e90-ad91-ae939450149d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	f04f776d-938f-4ac9-945e-3d06ed6d5a17	{"id": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "role": "clinician", "email": "clinician@mustteach.com", "phone": null, "full_name": "John Doe", "is_active": true, "created_at": "2026-06-22T15:51:11.085611+00:00", "last_login": "2026-06-22T16:06:23.134+00:00", "license_no": null, "updated_at": "2026-06-22T15:51:11.085611+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "f04f776d-938f-4ac9-945e-3d06ed6d5a17", "role": "clinician", "email": "clinician@mustteach.com", "phone": null, "full_name": "John Doe", "is_active": false, "created_at": "2026-06-22T15:51:11.085611+00:00", "last_login": "2026-06-22T16:06:23.134+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:36.559+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:46.009876+00
35098375-1606-470c-9c7b-ef23944629bb	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DEACTIVATE_USER	profiles	f8acd6a9-5f93-479e-8620-8f1332a503ec	{"id": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "role": "clinician", "email": "test.rls@example.com", "phone": null, "full_name": "Dr. RLS", "is_active": true, "created_at": "2026-06-22T15:22:13.68903+00:00", "last_login": "2026-06-22T15:40:13.672+00:00", "license_no": null, "updated_at": "2026-06-22T15:22:13.68903+00:00", "employee_no": null, "department_id": null, "specialization": null}	{"id": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "role": "clinician", "email": "test.rls@example.com", "phone": null, "full_name": "Dr. RLS", "is_active": false, "created_at": "2026-06-22T15:22:13.68903+00:00", "last_login": "2026-06-22T15:40:13.672+00:00", "license_no": null, "updated_at": "2026-06-30T08:21:37.791+00:00", "employee_no": null, "department_id": null, "specialization": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:23:47.200639+00
46e6328c-3fff-4023-901d-78f83761b4ee	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	CREATE_USER	profiles	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	\N	{"id": "5ff9bc80-0b7f-4417-a270-8f435a18fc4c", "role": "system_admin", "email": "precious@gmail.com", "phone": "0999779090", "full_name": "Precious Winstone", "is_active": true, "created_at": "2026-06-30T08:25:06.295848+00:00", "last_login": null, "license_no": "HJH878", "updated_at": "2026-06-30T08:25:06.295848+00:00", "employee_no": "09fhfu85", "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": "ICU"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:25:06.811508+00
6126a9e1-82f4-4568-b59a-39f0159dff25	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:25:25.885372+00
1dd353d5-b0d1-486c-a296-ea1f993a7687	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	LOGIN	profiles	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:25:38.680676+00
0b0524f7-3d7f-49ff-942c-4d5b74c4c6f1	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	LOGOUT	profiles	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:26:00.114679+00
ec367467-aa7d-4568-b80f-3ee7b3d4fe77	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:26:22.183219+00
86777cba-0a8b-4afd-978e-bdc68238b871	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE_USER	profiles	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	{"id": "5ff9bc80-0b7f-4417-a270-8f435a18fc4c", "role": "system_admin", "email": "precious@gmail.com", "phone": "0999779090", "full_name": "Precious Winstone", "is_active": true, "created_at": "2026-06-30T08:25:06.295848+00:00", "last_login": "2026-06-30T08:23:29.052+00:00", "license_no": "HJH878", "updated_at": "2026-06-30T08:25:06.295848+00:00", "employee_no": "09fhfu85", "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": "ICU"}	{"id": "5ff9bc80-0b7f-4417-a270-8f435a18fc4c", "role": "system_admin", "email": "precious@gmail.com", "phone": "0999779090", "full_name": "Precious Winstone", "is_active": true, "created_at": "2026-06-30T08:25:06.295848+00:00", "last_login": "2026-06-30T08:23:29.052+00:00", "license_no": "HJH878", "updated_at": "2026-06-30T08:25:51.31+00:00", "employee_no": "09fhfu85", "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": "ICU"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:28:01.557364+00
082f7189-14d2-43cb-a5b8-17e3691a9a9c	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE_USER	profiles	5ff9bc80-0b7f-4417-a270-8f435a18fc4c	{"id": "5ff9bc80-0b7f-4417-a270-8f435a18fc4c", "role": "system_admin", "email": "precious@gmail.com", "phone": "0999779090", "full_name": "Precious Winstone", "is_active": true, "created_at": "2026-06-30T08:25:06.295848+00:00", "last_login": "2026-06-30T08:23:29.052+00:00", "license_no": "HJH878", "updated_at": "2026-06-30T08:25:51.31+00:00", "employee_no": "09fhfu85", "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": "ICU"}	{"id": "5ff9bc80-0b7f-4417-a270-8f435a18fc4c", "role": "system_admin", "email": "precious@gmail.com", "phone": "0999779090", "full_name": "Precious Winstone", "is_active": true, "created_at": "2026-06-30T08:25:06.295848+00:00", "last_login": "2026-06-30T08:23:29.052+00:00", "license_no": "HJH878", "updated_at": "2026-06-30T08:26:25.215+00:00", "employee_no": "09fhfu85", "department_id": "2bdd4231-c336-4da2-be54-dbeeda4b784c", "specialization": "ICU"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 08:28:35.548088+00
a1b48f2f-3529-42ad-8f7e-6d08a360803d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 15:02:20.604097+00
81376995-5cc6-47d3-af5e-35ae3f046501	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 15:30:02.256955+00
bf26ac89-5c65-49fd-85be-6c58291f8fa0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 16:04:04.58105+00
0699f8d9-f7b5-4f47-8675-36a1253ad462	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-06-30 16:07:04.909024+00
01c22da4-e71e-473e-b73f-d090fb1ee98d	\N	UPDATE	clinical_notes	4c3ccfb8-316d-4e19-bc5b-c952f2dea57d	\N	{"id": "4c3ccfb8-316d-4e19-bc5b-c952f2dea57d", "hpc": null, "plan": "Start antibiotics, review in 48 hours", "content": null, "note_type": "progress_note", "objective": "Temperature 38.5C, BP 120/80, appears unwell", "signed_at": null, "amended_at": null, "amended_by": null, "assessment": "Suspected upper respiratory infection", "created_at": "2026-06-22T15:43:32.694136+00:00", "is_amended": false, "patient_id": "594d02a8-7e15-4d15-847a-57019a336c84", "subjective": "Patient reports fever for 3 days and persistent cough", "authored_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "co_signed_by": null, "encounter_id": null, "amendment_reason": null, "clinical_decision": null, "review_of_systems": null, "examination_findings": null, "presenting_complaint": null, "differential_diagnosis": null}	\N	\N	\N	2026-06-30 16:23:50.232148+00
d828f763-34e5-4f10-92b9-ae96b6bdaf8f	\N	UPDATE	clinical_notes	4c3ccfb8-316d-4e19-bc5b-c952f2dea57d	\N	{"id": "4c3ccfb8-316d-4e19-bc5b-c952f2dea57d", "hpc": null, "plan": "Start antibiotics, review in 48 hours", "content": null, "note_type": "progress_note", "objective": "Temperature 38.5C, BP 120/80, appears unwell", "signed_at": null, "amended_at": null, "amended_by": null, "assessment": "Suspected upper respiratory infection", "created_at": "2026-06-22T15:43:32.694136+00:00", "is_amended": false, "patient_id": null, "subjective": "Patient reports fever for 3 days and persistent cough", "authored_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "co_signed_by": null, "encounter_id": null, "amendment_reason": null, "clinical_decision": null, "review_of_systems": null, "examination_findings": null, "presenting_complaint": null, "differential_diagnosis": null}	\N	\N	\N	2026-06-30 16:24:02.239211+00
3af39ece-33a8-4070-9c98-66b2b1a3ed10	\N	DELETE	clinical_notes	4c3ccfb8-316d-4e19-bc5b-c952f2dea57d	{"id": "4c3ccfb8-316d-4e19-bc5b-c952f2dea57d", "hpc": null, "plan": "Start antibiotics, review in 48 hours", "content": null, "note_type": "progress_note", "objective": "Temperature 38.5C, BP 120/80, appears unwell", "signed_at": null, "amended_at": null, "amended_by": null, "assessment": "Suspected upper respiratory infection", "created_at": "2026-06-22T15:43:32.694136+00:00", "is_amended": false, "patient_id": null, "subjective": "Patient reports fever for 3 days and persistent cough", "authored_by": "f8acd6a9-5f93-479e-8620-8f1332a503ec", "co_signed_by": null, "encounter_id": null, "amendment_reason": null, "clinical_decision": null, "review_of_systems": null, "examination_findings": null, "presenting_complaint": null, "differential_diagnosis": null}	\N	\N	\N	\N	2026-06-30 16:24:08.479519+00
64fe48c6-8d81-4c18-a1f1-7bce0b59c544	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 04:45:52.497653+00
402713f4-ce9d-43e0-b16b-01dbe8223ce7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 04:47:56.101632+00
092d43da-22a2-4d0f-8648-859bc6713ed1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 04:49:54.656965+00
6499738a-0380-43eb-97af-20c1639a240f	\N	INSERT	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T04:52:01.754826+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 04:52:01.754826+00
d56f5f60-b013-49bc-b82a-caff35e80d5f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T04:52:01.754826+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 04:52:02.115187+00
a69a4d48-3b69-464a-b968-ff1a58ee7c5d	\N	DELETE	patients	029bc863-7552-4704-834d-9c81b5350f71	{"id": "029bc863-7552-4704-834d-9c81b5350f71", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:01:58.794785+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:01:58.794785+00:00", "hospital_no": "MUSTH-2026-000005", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	\N	2026-07-01 04:53:21.291283+00
daeb8e77-55e7-46c8-b85f-20d83ea76b07	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DELETE	patients	029bc863-7552-4704-834d-9c81b5350f71	{"id": "029bc863-7552-4704-834d-9c81b5350f71", "sex": "male", "email": "john@example.mw", "phone": "+265888123456", "region": "Central", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "is_merged": false, "last_name": "Doe", "nok_phone": null, "phone_alt": null, "created_at": "2026-06-23T05:01:58.794785+00:00", "first_name": "John", "occupation": null, "updated_at": "2026-06-23T05:01:58.794785+00:00", "hospital_no": "MUSTH-2026-000005", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-01-15", "date_of_death": null, "registered_by": "e6531727-dc9d-435c-bfec-c7a1363b7242", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 04:53:21.666685+00
788d40fe-bc71-4bc0-8291-b9e2de71dbc6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 06:36:35.652388+00
a23dc480-286f-48c1-95a4-e344b9fb4756	\N	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T06:54:00.151846+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 06:54:00.151846+00
343df1f8-214c-4407-8fa6-e00f3f63aeff	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T04:52:01.754826+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T06:54:00.151846+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 06:54:00.585411+00
1e2b73bd-e850-4908-96a1-36cb2a638e6b	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:13:42.542196+00
a87977f8-7257-427c-8ac2-c4e6dbf2baf3	\N	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "image_url": "http://localhost:4000/uploads/patients/b768aede-32a7-4980-bcb4-f0525cbdcc74-1782893591734.png", "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T08:15:20.148773+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:15:20.148773+00
b53884be-defe-4cf9-8ea8-e5a86714241c	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"image_url": "http://localhost:4000/uploads/patients/b768aede-32a7-4980-bcb4-f0525cbdcc74-1782893591734.png"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:15:20.505111+00
154121a9-3bc0-4479-94d6-20f4c8273d31	\N	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	\N	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "image_url": "http://localhost:4000/uploads/patients/b768aede-32a7-4980-bcb4-f0525cbdcc74-1782893591734.png", "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T08:15:36.835466+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:15:36.835466+00
adb8f373-2f10-4fa7-bfad-301ae9db5941	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	b768aede-32a7-4980-bcb4-f0525cbdcc74	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "image_url": "http://localhost:4000/uploads/patients/b768aede-32a7-4980-bcb4-f0525cbdcc74-1782893591734.png", "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T08:15:20.148773+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "b768aede-32a7-4980-bcb4-f0525cbdcc74", "sex": "male", "email": null, "phone": null, "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": 10, "image_url": "http://localhost:4000/uploads/patients/b768aede-32a7-4980-bcb4-f0525cbdcc74-1782893591734.png", "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T04:52:01.754826+00:00", "first_name": "Miracle", "occupation": null, "updated_at": "2026-07-01T08:15:36.835466+00:00", "hospital_no": "MUSTH-2026-000010", "is_deceased": true, "merged_into": null, "middle_name": null, "national_id": "099gy87", "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": "2026-07-01", "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:15:37.127827+00
b454f2db-2d1e-488c-8af6-b879ffd3fd3b	\N	INSERT	patients	47af3aad-08d4-4c77-85f0-30a388fc62d1	\N	{"id": "47af3aad-08d4-4c77-85f0-30a388fc62d1", "sex": "male", "email": null, "phone": null, "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Nkhata Bay", "nok_name": null, "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Bangwe", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:21:05.492627+00:00", "first_name": "Judi", "occupation": null, "updated_at": "2026-07-01T08:21:05.492627+00:00", "hospital_no": "MUSTH-2026-000011", "is_deceased": false, "merged_into": null, "middle_name": "Mary", "national_id": "09gdgdj", "nok_address": null, "passport_no": "09946g", "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": true, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:21:05.492627+00
1c9a7097-842f-4010-a926-65fe081476da	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	patients	47af3aad-08d4-4c77-85f0-30a388fc62d1	\N	{"id": "47af3aad-08d4-4c77-85f0-30a388fc62d1", "sex": "male", "email": null, "phone": null, "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Nkhata Bay", "nok_name": null, "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Bangwe", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:21:05.492627+00:00", "first_name": "Judi", "occupation": null, "updated_at": "2026-07-01T08:21:05.492627+00:00", "hospital_no": "MUSTH-2026-000011", "is_deceased": false, "merged_into": null, "middle_name": "Mary", "national_id": "09gdgdj", "nok_address": null, "passport_no": "09946g", "biometric_ref": null, "date_of_birth": "1996-07-01", "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": true, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:21:06.202771+00
82f4dc9e-95e8-416a-b9a4-a9b11fda97cf	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:41:35.667284+00
086b0b6d-d9bd-4545-a138-a6b2a7707410	\N	INSERT	patients	7d132ced-2c12-44c6-89e6-0dfbf56bc934	\N	{"id": "7d132ced-2c12-44c6-89e6-0dfbf56bc934", "sex": "unknown", "email": null, "phone": null, "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mzimba", "nok_name": null, "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:44:36.712854+00:00", "first_name": "Aubrey", "occupation": null, "updated_at": "2026-07-01T08:44:36.712854+00:00", "hospital_no": "MUSTH-2026-000012", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": null, "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:44:36.712854+00
5046c504-a70c-494d-945d-15aa0bc9f893	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	patients	7d132ced-2c12-44c6-89e6-0dfbf56bc934	\N	{"id": "7d132ced-2c12-44c6-89e6-0dfbf56bc934", "sex": "unknown", "email": null, "phone": null, "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mzimba", "nok_name": null, "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:44:36.712854+00:00", "first_name": "Aubrey", "occupation": null, "updated_at": "2026-07-01T08:44:36.712854+00:00", "hospital_no": "MUSTH-2026-000012", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": null, "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:44:37.185329+00
39c0552c-eb98-4b18-835d-69cf26fe4e94	\N	UPDATE	patients	7d132ced-2c12-44c6-89e6-0dfbf56bc934	\N	{"id": "7d132ced-2c12-44c6-89e6-0dfbf56bc934", "sex": "unknown", "email": null, "phone": null, "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mzimba", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/7d132ced-2c12-44c6-89e6-0dfbf56bc934-1782895365326.png", "is_merged": false, "last_name": "Kuseli", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:44:36.712854+00:00", "first_name": "Aubrey", "occupation": null, "updated_at": "2026-07-01T08:44:54.013637+00:00", "hospital_no": "MUSTH-2026-000012", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": null, "date_of_death": null, "registered_by": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:44:54.013637+00
7e99958b-c6d3-40d9-bb96-9dcf68c59e07	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	7d132ced-2c12-44c6-89e6-0dfbf56bc934	\N	{"image_url": "http://localhost:4000/uploads/patients/7d132ced-2c12-44c6-89e6-0dfbf56bc934-1782895365326.png"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 08:44:54.820393+00
0db80837-e033-493b-86c8-9fcc63555d02	\N	INSERT	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/1.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi", "occupation": "Teacher", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
e1ed582d-d2e7-4df3-afd2-bbda3ad38350	\N	INSERT	patients	a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4	\N	{"id": "a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4", "sex": "female", "email": "tadala.phiri@example.mw", "phone": "+265991234502", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/1.jpg", "is_merged": false, "last_name": "Phiri", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Tadala", "occupation": "Nurse", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000014", "is_deceased": false, "merged_into": null, "middle_name": "Grace", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1995-07-22", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
4a3ac427-20f9-46b9-b491-9576c510d5e9	\N	INSERT	patients	1466a383-d473-4f5a-825f-4e1569bb905c	\N	{"id": "1466a383-d473-4f5a-825f-4e1569bb905c", "sex": "male", "email": "yamikani.mvula@example.mw", "phone": "+265991234503", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "inpatient", "district": "Mzuzu", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/2.jpg", "is_merged": false, "last_name": "Mvula", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Yamikani", "occupation": "Farmer", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000015", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1979-11-05", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
97aca47a-27e5-4067-ac26-8a5d5a81d468	\N	INSERT	patients	faca3797-482a-4200-a8fd-fd120a5949ce	\N	{"id": "faca3797-482a-4200-a8fd-fd120a5949ce", "sex": "female", "email": "chisomo.kachale@example.mw", "phone": "+265991234504", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Zomba", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/2.jpg", "is_merged": false, "last_name": "Kachale", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chisomo", "occupation": "Student", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000016", "is_deceased": false, "merged_into": null, "middle_name": "Faith", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2001-01-18", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
b401c579-c744-489a-ace8-aa241df21ead	\N	INSERT	patients	e937faad-d795-4d94-a158-6316c3a1df32	\N	{"id": "e937faad-d795-4d94-a158-6316c3a1df32", "sex": "female", "email": "thandiwe.nyirenda@example.mw", "phone": "+265991234505", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Kasungu", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/3.jpg", "is_merged": false, "last_name": "Nyirenda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Thandiwe", "occupation": "Trader", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000017", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1966-09-30", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
dc050308-19fa-490d-bfe9-78f2a4d10356	\N	INSERT	patients	65c1c517-fff1-49d8-8727-f4db7787c8d6	\N	{"id": "65c1c517-fff1-49d8-8727-f4db7787c8d6", "sex": "male", "email": "blessings.chirwa@example.mw", "phone": "+265991234506", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mangochi", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/3.jpg", "is_merged": false, "last_name": "Chirwa", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Blessings", "occupation": "Driver", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000018", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1992-04-14", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
a865f17b-ab87-4491-896e-396de619e004	\N	INSERT	patients	655d4c87-b2fe-44ae-854e-bd1f9c838b80	\N	{"id": "655d4c87-b2fe-44ae-854e-bd1f9c838b80", "sex": "male", "email": null, "phone": "+265991234507", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Karonga", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/4.jpg", "is_merged": false, "last_name": "Gondwe", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Ellube", "occupation": null, "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000019", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2010-06-09", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
df7e965b-a8b6-4e8b-a057-a47d54c7915e	\N	INSERT	patients	f3caa97c-3d36-4437-8665-a1b6e6c3321e	\N	{"id": "f3caa97c-3d36-4437-8665-a1b6e6c3321e", "sex": "female", "email": "memory.kaunda@example.mw", "phone": "+265991234508", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Salima", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/4.jpg", "is_merged": false, "last_name": "Kaunda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Memory", "occupation": "Accountant", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000020", "is_deceased": false, "merged_into": null, "middle_name": "Joy", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1983-12-25", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
9409ad51-5639-4fa5-9f27-be0e07747e36	\N	INSERT	patients	3bacb966-2d4d-4595-bfd3-6f59951c789b	\N	{"id": "3bacb966-2d4d-4595-bfd3-6f59951c789b", "sex": "male", "email": "isaac.mhango@example.mw", "phone": "+265991234509", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Thyolo", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/5.jpg", "is_merged": false, "last_name": "Mhango", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Isaac", "occupation": "Mechanic", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000021", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1974-02-17", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
57872e88-280e-4437-b3a8-2451b81132c5	\N	INSERT	patients	0e6a46ed-6877-40a3-8207-e82902429a3a	\N	{"id": "0e6a46ed-6877-40a3-8207-e82902429a3a", "sex": "female", "email": "precious.zimba@example.mw", "phone": "+265991234510", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Dedza", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/5.jpg", "is_merged": false, "last_name": "Zimba", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Precious", "occupation": "Hairdresser", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000022", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1998-08-08", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
bba4cec2-a767-486f-9bf5-c1333f43be1f	\N	INSERT	patients	2a4cc1f8-f525-4ba3-af89-98745403a914	\N	{"id": "2a4cc1f8-f525-4ba3-af89-98745403a914", "sex": "male", "email": null, "phone": "+265991234511", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "inpatient", "district": "Rumphi", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/6.jpg", "is_merged": false, "last_name": "Msowoya", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Given", "occupation": "Retired", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000023", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1955-05-05", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
8412f2b2-ce6e-456a-aa22-f48193513dcf	\N	INSERT	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/6.jpg", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
424d75e4-d964-45f6-aafe-5cc7194cfda1	\N	INSERT	patients	8b3d9d1a-2ad5-4237-b51e-acc8126a26c7	\N	{"id": "8b3d9d1a-2ad5-4237-b51e-acc8126a26c7", "sex": "male", "email": "enock.kalinde@example.mw", "phone": "+265991234513", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mulanje", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/7.jpg", "is_merged": false, "last_name": "Kalinde", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Enock", "occupation": "Carpenter", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000025", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1990-10-10", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
66dbc0aa-f54b-4ce5-be64-410ec562f33c	\N	INSERT	patients	cc306916-0543-42e0-86f5-0bc5016d3953	\N	{"id": "cc306916-0543-42e0-86f5-0bc5016d3953", "sex": "female", "email": "vitumbiko.tembo@example.mw", "phone": "+265991234514", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Nkhotakota", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/7.jpg", "is_merged": false, "last_name": "Tembo", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Vitumbiko", "occupation": "Businesswoman", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000026", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1987-06-21", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
b8198f39-4f0a-4020-9049-cd8b57ad9ea6	\N	INSERT	patients	5a9880be-8be4-4d1c-9d61-aebf95f403de	\N	{"id": "5a9880be-8be4-4d1c-9d61-aebf95f403de", "sex": "male", "email": "watipaso.chulu@example.mw", "phone": "+265991234515", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Chitipa", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/8.jpg", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Watipaso", "occupation": "Pastor", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000027", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1969-01-29", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
cbc75333-6e58-4894-8b05-592e89e6d381	\N	INSERT	patients	7e7f7df8-4757-4296-91f0-d073a29a92a6	\N	{"id": "7e7f7df8-4757-4296-91f0-d073a29a92a6", "sex": "female", "email": "alinafe.nkhoma@example.mw", "phone": "+265991234516", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Balaka", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/8.jpg", "is_merged": false, "last_name": "Nkhoma", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Alinafe", "occupation": "Tailor", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000028", "is_deceased": false, "merged_into": null, "middle_name": "Mercy", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-11-11", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
bf6ee29a-7a61-4490-a010-4ec6fa6edaff	\N	INSERT	patients	fad599eb-36b1-40e8-89c2-bb28c9533434	\N	{"id": "fad599eb-36b1-40e8-89c2-bb28c9533434", "sex": "male", "email": "dalitso.kaphesi@example.mw", "phone": "+265991234517", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "referred", "district": "Ntchisi", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/9.jpg", "is_merged": false, "last_name": "Kaphesi", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Dalitso", "occupation": "Electrician", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000029", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1982-07-07", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
2d71e318-5949-4ce3-8c32-1fe011858d61	\N	INSERT	patients	c40c79d9-c338-4870-abae-55567526be50	\N	{"id": "c40c79d9-c338-4870-abae-55567526be50", "sex": "female", "email": null, "phone": "+265991234518", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "inpatient", "district": "Nkhata Bay", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/9.jpg", "is_merged": false, "last_name": "Mkandawire", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Grace", "occupation": "Retired", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000030", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1959-04-04", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
f44e2526-7fe5-4598-8589-7cdc64d52ef1	\N	INSERT	patients	9b39ec37-1e5b-423f-ad99-c787bb4b8fb5	\N	{"id": "9b39ec37-1e5b-423f-ad99-c787bb4b8fb5", "sex": "male", "email": null, "phone": "+265991234519", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Machinga", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/10.jpg", "is_merged": false, "last_name": "Manda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Owen", "occupation": null, "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000031", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2015-09-09", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
893ba70d-70c2-4444-b9eb-bb25701acab5	\N	INSERT	patients	1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c	\N	{"id": "1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c", "sex": "female", "email": "ruth.chisale@example.mw", "phone": "+265991234520", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Dowa", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/10.jpg", "is_merged": false, "last_name": "Chisale", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Ruth", "occupation": "Chef", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000032", "is_deceased": false, "merged_into": null, "middle_name": "Naomi", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1993-02-02", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
e6a337d7-da87-406b-b062-032bf2cceb1a	\N	INSERT	patients	f7711901-36b5-4c53-a909-2dc035c009d2	\N	{"id": "f7711901-36b5-4c53-a909-2dc035c009d2", "sex": "male", "email": "frank.nkhata@example.mw", "phone": "+265991234521", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Phalombe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/11.jpg", "is_merged": false, "last_name": "Nkhata", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Frank", "occupation": "Fisherman", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000033", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1971-08-19", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
05bd1235-d523-4c99-a5fa-183ec85f7e49	\N	INSERT	patients	4456ffe2-2179-477d-bee2-23a0eb813097	\N	{"id": "4456ffe2-2179-477d-bee2-23a0eb813097", "sex": "female", "email": "ester.manondo@example.mw", "phone": "+265991234522", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Mchinji", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/11.jpg", "is_merged": false, "last_name": "Manondo", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Ester", "occupation": "Student", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000034", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2000-05-30", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
ae29c1d3-6bbd-4056-8d50-814af0e5ff2f	\N	INSERT	patients	c89efd2d-7e5b-4c9b-add6-996d58d3706b	\N	{"id": "c89efd2d-7e5b-4c9b-add6-996d58d3706b", "sex": "male", "email": "peter.zulu@example.mw", "phone": "+265991234523", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Likoma", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/12.jpg", "is_merged": false, "last_name": "Zulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Peter", "occupation": "Boat operator", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000035", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1963-12-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
0ece8a4f-8404-45e3-b86e-0fcc871f5d90	\N	INSERT	patients	c8f6a9ba-cf97-452a-9537-f27bb4d9d333	\N	{"id": "c8f6a9ba-cf97-452a-9537-f27bb4d9d333", "sex": "female", "email": "rosemary.chimwaza@example.mw", "phone": "+265991234524", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "private", "district": "Chikwawa", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/12.jpg", "is_merged": false, "last_name": "Chimwaza", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Rosemary", "occupation": "Nurse", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000036", "is_deceased": false, "merged_into": null, "middle_name": "Faith", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1985-03-27", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
7bb04157-bc85-4bf8-bf6c-af3d29db1eab	\N	INSERT	patients	fd23c0a8-7105-4cbe-b357-0978a5628480	\N	{"id": "fd23c0a8-7105-4cbe-b357-0978a5628480", "sex": "male", "email": "charles.msiska@example.mw", "phone": "+265991234525", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Ntchisi", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/13.jpg", "is_merged": false, "last_name": "Msiska", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Charles", "occupation": "Police Officer", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000037", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1977-10-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
44a44cd2-7197-4b28-ab0c-b53fa9e21fa8	\N	INSERT	patients	cde6afe7-3379-4378-bf59-8fe36de423df	\N	{"id": "cde6afe7-3379-4378-bf59-8fe36de423df", "sex": "female", "email": "winnie.chirambo@example.mw", "phone": "+265991234526", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Neno", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/13.jpg", "is_merged": false, "last_name": "Chirambo", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Winnie", "occupation": "Student", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000038", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1999-06-16", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
988a3a3e-5073-4d63-aee2-109460041419	\N	INSERT	patients	7f2aab22-f48f-4161-a5ec-529c7366d809	\N	{"id": "7f2aab22-f48f-4161-a5ec-529c7366d809", "sex": "male", "email": null, "phone": "+265991234527", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "inpatient", "district": "Nsanje", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/14.jpg", "is_merged": false, "last_name": "Kaira", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Steven", "occupation": "Retired", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000039", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1958-01-01", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
04bc4f02-5f91-4243-8589-91c0df594838	\N	INSERT	patients	21e951fc-7b2d-4637-8980-3fccb2d5c7e1	\N	{"id": "21e951fc-7b2d-4637-8980-3fccb2d5c7e1", "sex": "female", "email": "doris.malunga@example.mw", "phone": "+265991234528", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/14.jpg", "is_merged": false, "last_name": "Malunga", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Doris", "occupation": "Banker", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000040", "is_deceased": false, "merged_into": null, "middle_name": "Naomi", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1991-09-23", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
62080549-2f64-4454-8ee9-8532061030b8	\N	INSERT	patients	7fee75a5-8675-4d65-8378-9a9cb7e89f57	\N	{"id": "7fee75a5-8675-4d65-8378-9a9cb7e89f57", "sex": "male", "email": "kondwani.chikapa@example.mw", "phone": "+265991234529", "region": "Southern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Blantyre", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/15.jpg", "is_merged": false, "last_name": "Chikapa", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Kondwani", "occupation": "IT Technician", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000041", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1986-04-08", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
ae2bf734-d00a-400d-96ad-6dbe512e7b2c	\N	INSERT	patients	3255ab06-975b-4be0-a5e6-f353ebfc4dda	\N	{"id": "3255ab06-975b-4be0-a5e6-f353ebfc4dda", "sex": "female", "email": "agnes.nyasulu@example.mw", "phone": "+265991234530", "region": "Northern", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Mzuzu", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/15.jpg", "is_merged": false, "last_name": "Nyasulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Agnes", "occupation": "Market vendor", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000042", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1973-11-27", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-01 08:47:46.764037+00
339b8e13-d418-442b-a041-50e851354b30	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 10:16:59.355517+00
7fce667f-b02e-41a8-ac6a-1c479790c208	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 10:46:21.988881+00
7d214665-8f19-4270-93ed-6a8cb01b3c8f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	{"phone": null, "full_name": "System bb Admin"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 10:47:02.524436+00
796851d0-1a2a-445d-aa19-372a8412abf0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 11:29:33.727332+00
e2df87a7-84ba-40f8-8aaa-a673ee38ee20	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 11:45:25.064903+00
3f9662f5-60c0-4273-a6ff-bc3529eaef1f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	{"phone": null, "full_name": "System aubrey bb Admin"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 11:46:05.638266+00
ab2b32d4-dc67-4c57-b8db-2206eeb11c3c	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 13:27:24.411589+00
f83e0707-8637-46a8-874a-5d7bee3015ed	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 22:36:31.852719+00
211fdfd2-f1ac-471f-89dc-455508f483b3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 22:37:12.065859+00
18ce36a8-d407-4e78-8d31-8e3f41b247b5	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-01 22:56:57.905331+00
5ba184cf-31a9-41eb-a54a-1238a3778acf	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 00:49:15.670476+00
e206e846-434c-481e-a07d-d54ccdd9dce2	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 00:55:23.750921+00
6febeb03-cd0a-4c41-8659-ea30b9d7a1e7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 01:21:27.070348+00
55c4081b-d72d-4b36-b998-70dd733f3d5d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	{"phone": null, "full_name": "Aubrey Kuseli"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 01:34:03.086935+00
3ffd50a0-2117-42c7-a91f-92efb0d81558	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 06:01:24.993135+00
caf66400-9475-4ad1-b03a-85bba8aac1f7	\N	DELETE	patients	1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c	{"id": "1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c", "sex": "female", "email": "ruth.chisale@example.mw", "phone": "+265991234520", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Dowa", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/10.jpg", "is_merged": false, "last_name": "Chisale", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Ruth", "occupation": "Chef", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000032", "is_deceased": false, "merged_into": null, "middle_name": "Naomi", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1993-02-02", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	\N	2026-07-02 06:05:03.908516+00
b0c4957c-06a4-47f0-a059-578d5585ad75	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DELETE	patients	1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c	{"id": "1c06a1df-b26d-4f1e-8fd0-68c88d5ce74c", "sex": "female", "email": "ruth.chisale@example.mw", "phone": "+265991234520", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Dowa", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/women/10.jpg", "is_merged": false, "last_name": "Chisale", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Ruth", "occupation": "Chef", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000032", "is_deceased": false, "merged_into": null, "middle_name": "Naomi", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1993-02-02", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 06:05:04.342047+00
093bcc68-7372-4c76-9e3c-07e619c6a227	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 06:30:26.285244+00
1f6a31ac-f95f-4e1b-95d4-afa9ba94a645	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Linux; Android 8.0.0; SM-G955U Build/R16NW) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Mobile Safari/537.36	\N	2026-07-02 06:33:12.112734+00
95373e5b-2a76-415a-9c7c-81e176d95f57	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 06:33:53.691331+00
9d7fd108-b3cd-4f56-8786-12843d5aa344	\N	INSERT	patients	70a01e17-efa7-4a7a-ad4d-f76b694d1dca	\N	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T06:38:56.603815+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-02 06:38:56.603815+00
63a4baad-1fa6-4512-b2ce-685ef8b380c9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:23:24.877339+00
4236a124-942a-440b-86e2-239da0332aeb	\N	UPDATE	patients	70a01e17-efa7-4a7a-ad4d-f76b694d1dca	\N	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T08:24:44.289752+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-02 08:24:44.289752+00
59084cda-3aa2-4694-b2e0-00c1c2ee7404	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	70a01e17-efa7-4a7a-ad4d-f76b694d1dca	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T06:38:56.603815+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T08:24:44.289752+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:24:44.622183+00
5e7bab1d-6778-47cc-afc0-5a1c24e0eec4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:25:45.209988+00
b41794fb-67a5-4ff3-b1b1-c6cf1124e71b	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:27:03.417354+00
1854c2f4-b724-4df6-a282-fb0be48bb6cc	\N	DELETE	patients	70a01e17-efa7-4a7a-ad4d-f76b694d1dca	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T08:24:44.289752+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	\N	2026-07-02 08:29:07.852424+00
52cec6bd-f89c-4786-b5f2-15a2945bd770	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	DELETE	patients	70a01e17-efa7-4a7a-ad4d-f76b694d1dca	{"id": "70a01e17-efa7-4a7a-ad4d-f76b694d1dca", "sex": "male", "email": "johnaub@example.mw", "phone": "+265888123456", "region": "Northern", "address": "123 Main St", "country": "Malawi", "village": null, "category": "outpatient", "district": "Karonga", "nok_name": "precous", "religion": null, "age_years": null, "image_url": null, "is_merged": false, "last_name": "Doe", "nok_phone": "0999776767", "phone_alt": null, "created_at": "2026-07-02T06:36:49.79+00:00", "first_name": "MOYOwako", "occupation": null, "updated_at": "2026-07-02T08:24:44.289752+00:00", "hospital_no": "MUSTH-2026-000043", "is_deceased": false, "merged_into": null, "middle_name": "kuno", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1996-06-13", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": "ughghgh", "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:29:08.264842+00
e0f8537c-4d4b-4e87-ac61-def409bdc73f	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/1.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-02T08:30:28.303689+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-02 08:30:28.303689+00
a0d56f9c-a8ac-46ee-b8f0-c528d85b0777	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/1.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi", "occupation": "Teacher", "updated_at": "2026-07-01T08:47:46.764037+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "https://randomuser.me/api/portraits/men/1.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-02T08:30:28.303689+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:30:28.672074+00
f05bb2f8-4f3f-4c3d-83a0-8c8387cfbad2	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 08:36:45.029019+00
803fcd7f-1578-4bd7-a70a-1079a24e744f	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 09:20:55.107667+00
cbb63173-1584-43ff-8c2d-89118ee1cce9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 09:36:15.75206+00
8d434597-91a7-4169-ad00-a259b8fd276d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 09:37:16.449703+00
3a0c653f-cd86-4719-beae-a273a5cd53e9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-02 09:52:57.733236+00
88fbd42a-6386-450a-a4c6-d76bb89aa012	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:25:06.832276+00
e24c9b8a-10ff-44e3-923c-9e505d567bb6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:27:29.250593+00
2d340e95-e51d-4043-9515-4cfcef387616	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	admissions	5360fbdc-8a25-4ef8-bada-47afec030ce6	\N	{"id": "5360fbdc-8a25-4ef8-bada-47afec030ce6", "bed_id": null, "status": "admitted", "ward_id": "a1b2c3d4-0000-4000-8000-000000000001", "created_at": "2026-07-04T09:31:48.140043+00:00", "patient_id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "updated_at": "2026-07-04T09:31:48.140043+00:00", "encounter_id": null, "admission_date": "2026-07-04T09:31:48.140043+00:00", "admission_type": "elective", "admitting_team": null, "admission_diagnosis": null, "discharge_condition": null, "actual_discharge_date": null, "discharge_destination": null, "admitting_clinician_id": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "expected_discharge_date": null}	::1	\N	\N	2026-07-04 09:31:48.485986+00
43ee1ddc-0aeb-44d2-bdf1-ed28d66a4459	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:39:17.737628+00
141031f6-2646-4cb0-90ef-7a9ece04f9d4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:43:33.453941+00
5afed624-9ed5-462e-8225-4ed01c07fc93	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158129899.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:44:18.339207+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 09:44:18.339207+00
0509671e-552b-445c-8f0a-7724d08c9bbc	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158129899.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:44:18.645665+00
c5b0d0a5-be0f-4426-afa7-e9c4081528b5	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158129899.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:44:33.359521+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 09:44:33.359521+00
3278bfe1-bb59-41f9-b101-aa5b0426dac3	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159198745.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:02:07.038676+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 10:02:07.038676+00
4e05855c-b3af-423a-9351-decb3248c49e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158129899.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:44:18.339207+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158129899.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:44:33.359521+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:44:33.699732+00
8e3ab20d-fb07-475c-a296-e7074ab316c1	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158184466.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:45:12.882403+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 09:45:12.882403+00
2b0ca47e-ac72-48b4-ae87-a7d02a08e7a7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158184466.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:45:13.234133+00
554177dc-18bd-456e-a478-dfe304f2069b	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158184466.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:45:18.437349+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 09:45:18.437349+00
49bc6644-1bdb-4850-839e-668ca56462b0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158184466.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:45:12.882403+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158184466.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:45:18.437349+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:45:18.748447+00
46628983-85f3-4664-b9b0-5d2ff906c21a	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158371720.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T09:48:22.10726+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 09:48:22.10726+00
e14e86b6-c6d5-429d-af6f-ae6a9c4b0784	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783158371720.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:48:22.432118+00
6325adce-b640-4e14-9ef5-ca3af787b8e3	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 09:55:27.011787+00
20fc206d-3347-4702-869b-fbd66f9c87fc	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	INSERT	admissions	288b124f-8a47-4dda-adcb-810012ea9281	\N	{"id": "288b124f-8a47-4dda-adcb-810012ea9281", "bed_id": "927cb862-c903-48cb-9f6d-1fdcb2a2ea9b", "status": "admitted", "ward_id": "a1b2c3d4-0000-4000-8000-000000000001", "created_at": "2026-07-04T09:56:31.71013+00:00", "patient_id": "a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4", "updated_at": "2026-07-04T09:56:31.71013+00:00", "encounter_id": null, "admission_date": "2026-07-04T09:56:31.71013+00:00", "admission_type": "elective", "admitting_team": null, "admission_diagnosis": null, "discharge_condition": null, "actual_discharge_date": null, "discharge_destination": null, "admitting_clinician_id": "4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f", "expected_discharge_date": null}	::1	\N	\N	2026-07-04 09:56:32.221935+00
fbe93692-6be7-4e30-acab-a6c072334afa	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159198745.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:02:15.16998+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 10:02:15.16998+00
9bc90a4d-4e6d-4602-aba6-ac20be0b7821	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159198745.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:02:07.038676+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159198745.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:02:15.16998+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 10:02:15.483871+00
a8231a92-4bc5-4044-ae58-585a0c3bd92e	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159663424.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:09:52.185876+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 10:09:52.185876+00
d357f431-df09-454b-83be-867fab0b9bc2	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159663424.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 10:09:52.565371+00
b9a8338c-7436-47a1-8148-189f464dc1e9	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159663424.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:10:02.096438+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 10:10:02.096438+00
ab7848c9-482f-4756-9064-33295b8d1f1a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159663424.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:09:52.185876+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783159663424.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T10:10:02.096438+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 10:10:02.361542+00
3b93a63a-af67-48b9-a562-69804c23eef0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 15:08:51.351238+00
dc3151d2-3a5a-4f04-89c6-7036c306b8fd	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 15:55:27.196343+00
e1c303e1-9652-4707-a696-af75101788d6	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T16:01:42.355585+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 16:01:42.355585+00
0c5cea56-5bc2-472e-9549-2abb7ed52c25	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 16:01:42.957525+00
ccc0bf14-b373-43c9-b9f2-08ee4bbbe210	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 15:25:22.572361+00
995fd62e-211f-477d-972d-1a16df9b4418	\N	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	\N	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T16:01:51.734875+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-04 16:01:51.734875+00
99e758c4-b278-48ee-bec2-f17df718cf47	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	a643c04f-f23f-4dd4-99dc-560358aedbac	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T16:01:42.355585+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "a643c04f-f23f-4dd4-99dc-560358aedbac", "sex": "male", "email": "chikondi.banda@example.mw", "phone": "+265991234501", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "outpatient", "district": "Lilongwe", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg", "is_merged": false, "last_name": "Banda", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Chikondi ggg", "occupation": "Teacher", "updated_at": "2026-07-04T16:01:51.734875+00:00", "hospital_no": "MUSTH-2026-000013", "is_deceased": false, "merged_into": null, "middle_name": null, "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "1988-03-12", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 16:01:52.256427+00
cec4c2a4-35ce-4cc3-8923-ea5894ef52cd	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-04 16:27:15.065928+00
06a3fd8a-1003-48c2-bb1f-19e621438f5d	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:31:30.230965+00
06516a9c-19bc-41db-b306-b1a3b5b2abe0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:31:59.228342+00
c9d1efa4-4fc9-4361-8663-4e9f8e6b4459	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:33:10.066096+00
4330adfc-3bdc-43d2-bf1d-ab2b79eb51b4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:40:41.567267+00
e5ab232a-f740-4ca0-9537-9752aedfd815	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:46:47.307372+00
eac4b663-3b01-48f7-be33-971e5d2522c4	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:49:43.822517+00
b435a5eb-1e65-4ea6-8179-59af5a423853	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:50:57.682781+00
66fa8112-24c5-44d2-9b5c-d605160d9c04	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783227346817.jpg", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-05T04:57:54.848683+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-05 04:57:54.848683+00
e9841ee8-adde-45f2-84fa-441b960a5c4b	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783227346817.jpg"}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 04:57:55.162337+00
6b433352-3c41-492d-b83c-372c7e65dcb7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 11:02:28.85132+00
4c3de42e-abda-4fca-aed7-33213321d86e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-05 11:21:03.791282+00
60069a0a-8e0a-4649-8b69-312fb6e9e6a0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 07:09:10.965373+00
d159cbbc-6795-457a-bf45-ca01a5baf36e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 09:05:14.491406+00
bf0d6771-a497-429d-ac50-4bdbbaf0aaf0	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 10:25:27.805553+00
f2768b46-33d5-4542-a828-993da1849799	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 10:47:41.471679+00
daeb7cb6-5e24-4137-8f0e-884ad9ed4fe7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 10:49:54.43167+00
a963ca10-ce7e-4ec7-a436-0a82056d8d64	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 10:49:54.662389+00
89e57dd1-7c56-45ff-a9a7-4fe9b79651af	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 15:04:29.4434+00
946f6ed2-3bec-440f-84b7-4fb0b599d85b	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-06T15:25:22.148074+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-06 15:25:22.148074+00
998d90d4-1ce1-4bdb-8fa2-d3cd1b0bbd6f	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-06T15:25:56.80277+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-06 15:25:56.80277+00
2fa34c7a-874e-4c84-898b-eb844229bca5	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-06T15:25:22.148074+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-06T15:25:56.80277+00:00", "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-06 15:25:57.134879+00
3a17ce7e-f4cc-4ee6-b055-5491cc69b131	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-07 14:25:56.407196+00
919d490c-7772-4ae3-809d-44177e6d9501	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-07 14:27:11.277401+00
8354f3b2-8410-473f-b664-ec8b63fdf287	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-07 14:27:56.234418+00
ff204373-c5d7-488d-94fe-68a3d3057747	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 05:02:11.931444+00
dd8466c0-e821-4608-af2b-95bcd22115b6	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 05:23:54.260464+00
37c47c47-30c7-46ab-ab2f-19630a6b07fe	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 05:48:29.699354+00
b6ffd324-fab8-4f78-a60b-a77af072e505	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 06:32:16.452495+00
7699ef75-fc89-4387-9bfa-f48479f54c47	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 2, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness fgfgf", "occupation": "Student", "updated_at": "2026-07-09T06:36:15.785433+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-09 06:36:15.785433+00
a6513df2-804d-47c2-9c01-f890e45e3ba1	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 1, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness", "occupation": "Student", "updated_at": "2026-07-06T15:25:56.80277+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 2, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness fgfgf", "occupation": "Student", "updated_at": "2026-07-09T06:36:15.785433+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 06:36:16.224516+00
17dc2ab8-0e42-499b-891a-6c9f8c94b6ae	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-09 06:38:03.836636+00
07f7905b-db89-43ac-9120-086d07f70688	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 3, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "khumbo", "occupation": "Student", "updated_at": "2026-07-10T03:03:18.136855+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-10 03:03:18.136855+00
134091ef-1fb5-45e6-91ff-06ccbeeb580a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 2, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Loveness fgfgf", "occupation": "Student", "updated_at": "2026-07-09T06:36:15.785433+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 3, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "khumbo", "occupation": "Student", "updated_at": "2026-07-10T03:03:18.136855+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 03:03:18.519109+00
8a2d03c1-b103-4502-91d9-920b98595496	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 03:10:40.826748+00
95bdcb36-28ec-49a2-b404-474e66821017	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGOUT	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 03:10:56.597423+00
3570b834-62c2-460e-bec9-398c0e8c198e	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 04:44:27.969122+00
42105cec-e903-4b06-b45f-82210d74fc35	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 08:09:26.109621+00
b6e245f8-b28b-4721-a575-18478ae7ab15	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 11:37:18.667111+00
f802e1c6-64f7-4358-9997-e4de2a6560f7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 11:41:32.078712+00
96407e61-d20f-4d90-8ad2-5de3757ab151	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 4, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Maria", "occupation": "Student", "updated_at": "2026-07-10T11:45:50.61366+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-10 11:45:50.61366+00
795ab1f0-374a-4c50-b1c2-6e93753f0dd0	\N	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	\N	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 5, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Maria", "occupation": "Student", "updated_at": "2026-07-10T11:45:51.322786+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	\N	\N	\N	2026-07-10 11:45:51.322786+00
c1fe41ce-be9f-42ee-9920-98d5813cf57c	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 3, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "khumbo", "occupation": "Student", "updated_at": "2026-07-10T03:03:18.136855+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 4, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Maria", "occupation": "Student", "updated_at": "2026-07-10T11:45:50.61366+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 11:45:51.418584+00
a4bdba18-538e-4da6-be4c-104a47231fa7	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	UPDATE	patients	bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 3, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "khumbo", "occupation": "Student", "updated_at": "2026-07-10T03:03:18.136855+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	{"id": "bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7", "sex": "female", "email": "loveness.chulu@example.mw", "phone": "+265991234512", "region": "Central", "address": null, "country": "Malawi", "version": 5, "village": null, "category": "student", "district": "Ntcheu", "nok_name": null, "religion": null, "age_years": null, "image_url": "http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png", "is_merged": false, "last_name": "Chulu", "nok_phone": null, "phone_alt": null, "created_at": "2026-07-01T08:47:46.764037+00:00", "first_name": "Maria", "occupation": "Student", "updated_at": "2026-07-10T11:45:51.322786+00:00", "updated_by": null, "hospital_no": "MUSTH-2026-000024", "is_deceased": false, "merged_into": null, "middle_name": "Anne", "national_id": null, "nok_address": null, "passport_no": null, "biometric_ref": null, "date_of_birth": "2003-03-03", "date_of_death": null, "registered_by": null, "gender_identity": null, "referral_source": null, "nok_relationship": null, "school_workplace": null, "biometric_enrolled": false, "referral_source_type": null, "traditional_authority": null}	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36	\N	2026-07-10 11:45:51.988453+00
224eeab0-6fad-4354-8d40-874269efc99a	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-11 06:32:04.750773+00
8a4fccbd-0845-409d-bdad-a1059e68edd9	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	LOGIN	profiles	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	\N	\N	::1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36	\N	2026-07-14 07:18:09.944989+00
\.


--
-- TOC entry 5012 (class 0 OID 41324)
-- Dependencies: 376
-- Data for Name: beds; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.beds (id, ward_id, bed_number, status, notes, updated_at) FROM stdin;
f36a61a0-872c-4eb8-9d6a-3a21a6f423f7	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B02	occupied	\N	2026-07-02 09:11:03.141548+00
462b0004-3dfa-4895-8338-7f31dd753837	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B03	available	\N	2026-07-02 09:11:03.141548+00
e7de7100-39b9-40b2-a57c-970452e530c6	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B01	available	\N	2026-07-02 09:29:56.008977+00
dcea0ce1-f973-4ca2-ac73-9184e633495f	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B02	occupied	\N	2026-07-02 09:29:56.008977+00
927cb862-c903-48cb-9f6d-1fdcb2a2ea9b	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B01	occupied	\N	2026-07-04 09:56:31.71013+00
d32b2a9d-5aac-4482-b07a-99c1ee41e33c	a1b2c3d4-0000-4000-8000-000000000001	MMW-01-B03	occupied	\N	2026-07-04 09:57:46.472733+00
\.


--
-- TOC entry 5063 (class 0 OID 42711)
-- Dependencies: 427
-- Data for Name: blood_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.blood_requests (id, patient_id, encounter_id, blood_group, rhesus_factor, product_type, units_requested, clinical_indication, urgency, crossmatch_status, units_issued, status, requested_by, requested_at) FROM stdin;
\.


--
-- TOC entry 5034 (class 0 OID 41921)
-- Dependencies: 398
-- Data for Name: care_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.care_plans (id, patient_id, admission_id, goal, intervention, expected_outcome, evaluation, start_date, review_date, status, created_by, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5025 (class 0 OID 41635)
-- Dependencies: 389
-- Data for Name: clinical_notes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clinical_notes (id, encounter_id, patient_id, note_type, subjective, objective, assessment, plan, content, presenting_complaint, hpc, review_of_systems, examination_findings, differential_diagnosis, clinical_decision, authored_by, co_signed_by, signed_at, is_amended, amended_at, amended_by, amendment_reason, created_at) FROM stdin;
\.


--
-- TOC entry 5024 (class 0 OID 41615)
-- Dependencies: 388
-- Data for Name: current_medications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.current_medications (id, patient_id, drug_name, dose, route, frequency, started_date, stopped_date, indication, prescriber, is_active, recorded_by, created_at) FROM stdin;
\.


--
-- TOC entry 5071 (class 0 OID 42953)
-- Dependencies: 435
-- Data for Name: delivery_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.delivery_records (id, patient_id, encounter_id, delivery_date, delivery_mode, cs_indication, duration_labour_hours, birth_attendant_id, live_births, stillbirths, neonatal_deaths, maternal_outcome, maternal_complications, blood_loss_ml, postpartum_haemorrhage, placenta_complete, perineum_status, postpartum_notes, postnatal_discharge_date, created_at) FROM stdin;
\.


--
-- TOC entry 5010 (class 0 OID 41293)
-- Dependencies: 374
-- Data for Name: departments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.departments (id, facility_id, name, code, type, floor, is_active, created_at) FROM stdin;
56a931a7-882e-4963-afce-274bb5cb1515	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Laboratory	LAB	lab	1	t	2026-06-29 09:35:47.582682+00
430edc0a-243c-4abb-82d6-98c3e7251e48	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Theatre	THEATRE	theatre	3	t	2026-06-29 09:35:47.582682+00
1b7f99cd-0349-426c-b11b-287cc30794bd	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Imaging Department	IMG	imaging	1	t	2026-06-29 09:35:47.582682+00
f3875bed-3b05-4482-a6a8-851860841660	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Outpatient Department	OPD	outpatient	1	t	2026-06-29 09:35:47.582682+00
2bdd4231-c336-4da2-be54-dbeeda4b784c	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	ICU	ICU	icu	3	t	2026-06-29 09:35:47.582682+00
b1092c21-285b-4210-8aff-c1865053ff5a	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Pharmacy	PHARM	pharmacy	1	t	2026-06-29 09:35:47.582682+00
75c86035-5af8-4a1a-bd5f-952330ac6218	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Dialysis Unit	DIALYSIS	inpatient	2	t	2026-06-29 09:35:47.582682+00
a0213f21-e371-4511-bf75-b3f0ba683f9e	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Billing	BILL	admin	G	t	2026-06-29 09:35:47.582682+00
c362d550-cbe8-4053-88bc-f4afbe4e6cf2	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Emergency Department	ED	emergency	G	t	2026-06-29 09:35:47.582682+00
82769a3a-0302-4429-b5b6-8a66534d5b2d	aa747dd7-694b-4268-ae56-bb8c5b97c2c6	Inpatient Ward	IPD	inpatient	2	t	2026-06-29 09:35:47.582682+00
\.


--
-- TOC entry 5026 (class 0 OID 41670)
-- Dependencies: 390
-- Data for Name: diagnoses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.diagnoses (id, encounter_id, patient_id, icd_code, icd_version, description, type, status, onset_date, recorded_by, recorded_at) FROM stdin;
\.


--
-- TOC entry 5056 (class 0 OID 42519)
-- Dependencies: 420
-- Data for Name: dialysis_patients; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dialysis_patients (id, patient_id, ckd_stage, dialysis_start_date, access_type, access_site, target_weight_kg, dialysis_frequency, is_active, registered_by, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5057 (class 0 OID 42542)
-- Dependencies: 421
-- Data for Name: dialysis_prescriptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dialysis_prescriptions (id, patient_id, dialysis_type, blood_flow_rate, dialysate_flow_rate, dialyzer_type, session_duration_hours, anticoagulant, anticoagulant_dose, fluid_removal_target_ml, prescribed_by, valid_from, valid_to, created_at) FROM stdin;
\.


--
-- TOC entry 5058 (class 0 OID 42562)
-- Dependencies: 422
-- Data for Name: dialysis_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dialysis_sessions (id, patient_id, prescription_id, session_date, machine_no, start_time, end_time, pre_weight_kg, post_weight_kg, fluid_removed_ml, pre_bp_systolic, pre_bp_diastolic, post_bp_systolic, post_bp_diastolic, access_type, access_condition, complications, session_outcome, early_termination_reason, status, nurse_id, notes, created_at) FROM stdin;
\.


--
-- TOC entry 5062 (class 0 OID 42671)
-- Dependencies: 426
-- Data for Name: discharge_summaries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.discharge_summaries (id, patient_id, encounter_id, admission_id, admission_date, discharge_date, admitting_diagnosis, final_diagnosis, procedures_performed, significant_findings, treatment_summary, condition_at_discharge, discharge_medications, follow_up_instructions, follow_up_date, follow_up_department, referral_on_discharge, is_death_summary, date_of_death, cause_of_death, mode_of_death, authored_by, co_signed_by, signed_at, created_at) FROM stdin;
\.


--
-- TOC entry 5047 (class 0 OID 42287)
-- Dependencies: 411
-- Data for Name: dispense_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dispense_records (id, prescription_id, patient_id, drug_id, batch_no, expiry_date, quantity_dispensed, unit, status, dispensed_by, dispensed_at, counselling_given, notes) FROM stdin;
\.


--
-- TOC entry 5083 (class 0 OID 43228)
-- Dependencies: 447
-- Data for Name: downtime_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.downtime_logs (id, started_at, ended_at, type, affected_services, description, reported_by, resolved_by) FROM stdin;
\.


--
-- TOC entry 5044 (class 0 OID 42213)
-- Dependencies: 408
-- Data for Name: drug_catalogue; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drug_catalogue (id, generic_name, brand_name, formulation, strength, unit, drug_class, controlled_drug, controlled_schedule, is_on_essential_list, max_paediatric_dose, renal_caution, hepatic_caution, pregnancy_category, breastfeeding_safe, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5045 (class 0 OID 42227)
-- Dependencies: 409
-- Data for Name: drug_interactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drug_interactions (id, drug_a_id, drug_b_id, severity, description, management) FROM stdin;
\.


--
-- TOC entry 5036 (class 0 OID 41972)
-- Dependencies: 400
-- Data for Name: emergency_registrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.emergency_registrations (id, patient_id, encounter_id, arrival_time, arrival_mode, triage_category, triage_time, presenting_emergency, initial_vital_signs, is_unidentified, temp_name, outcome, outcome_time, triaged_by, created_at) FROM stdin;
\.


--
-- TOC entry 5021 (class 0 OID 41540)
-- Dependencies: 385
-- Data for Name: encounters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.encounters (id, patient_id, encounter_type, department_id, primary_clinician_id, visit_date, start_time, end_time, status, chief_complaint, referral_reason, referred_to_dept, referred_from_facility, outcome, follow_up_date, created_at, updated_at) FROM stdin;
082a970c-2e43-46a5-a8ce-42585d0bdb13	7d132ced-2c12-44c6-89e6-0dfbf56bc934	inpatient	82769a3a-0302-4429-b5b6-8a66534d5b2d	\N	2026-07-02	2026-07-02 09:11:03.141548+00	\N	open	Admission for observation	\N	\N	\N	\N	\N	2026-07-02 09:11:03.141548+00	2026-07-02 09:11:03.141548+00
0b6806fe-038f-45ac-8d62-9b8dd387cd07	7d132ced-2c12-44c6-89e6-0dfbf56bc934	inpatient	82769a3a-0302-4429-b5b6-8a66534d5b2d	\N	2026-07-02	2026-07-02 09:29:56.008977+00	\N	open	Admission for observation	\N	\N	\N	\N	\N	2026-07-02 09:29:56.008977+00	2026-07-02 09:29:56.008977+00
\.


--
-- TOC entry 5009 (class 0 OID 41281)
-- Dependencies: 373
-- Data for Name: facilities; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.facilities (id, name, facility_code, address, district, region, phone, email, moh_facility_id, is_active, created_at) FROM stdin;
aa747dd7-694b-4268-ae56-bb8c5b97c2c6	MUST Teaching Hospital	MUSTH	\N	Thyolo	Southern	\N	\N	\N	t	2026-06-22 15:14:10.623465+00
\.


--
-- TOC entry 5031 (class 0 OID 41840)
-- Dependencies: 395
-- Data for Name: fluid_balance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fluid_balance (id, admission_id, patient_id, record_date, record_time, type, route, amount_ml, description, recorded_by, recorded_at) FROM stdin;
\.


--
-- TOC entry 5059 (class 0 OID 42588)
-- Dependencies: 423
-- Data for Name: icu_admissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.icu_admissions (id, patient_id, admission_id, icu_type, admission_reason, apache_score, sofa_score, ventilated, ventilation_mode, fio2, peep, on_vasopressors, vasopressor_details, on_renal_support, renal_support_details, sedation_score, sepsis_alert, admitted_at, discharged_at, discharge_destination, admitted_by, created_at) FROM stdin;
\.


--
-- TOC entry 5060 (class 0 OID 42618)
-- Dependencies: 424
-- Data for Name: icu_observations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.icu_observations (id, patient_id, icu_admission_id, observed_at, temperature, bp_systolic, bp_diastolic, mean_arterial_pressure, heart_rate, respiratory_rate, spo2, etco2, gcs_total, rass_score, pupil_left, pupil_right, urine_output_ml_hr, cvp, icp, notes, recorded_by) FROM stdin;
\.


--
-- TOC entry 5043 (class 0 OID 42164)
-- Dependencies: 407
-- Data for Name: imaging_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.imaging_requests (id, encounter_id, patient_id, order_id, modality, body_part, clinical_indication, priority, is_pregnant, contrast_required, contrast_allergy, renal_function_checked, egfr, scheduled_at, status, radiographer_id, acquisition_time, radiographer_notes, pacs_accession_no, dicom_study_uid, image_url, reporting_radiologist_id, report_content, report_impression, report_status, report_signed_at, is_critical_finding, critical_finding_text, critical_notified_at, critical_notified_by, requested_by, requested_at) FROM stdin;
\.


--
-- TOC entry 5074 (class 0 OID 43021)
-- Dependencies: 438
-- Data for Name: immunization_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.immunization_records (id, patient_id, encounter_id, vaccine_id, vaccine_name, dose_number, batch_no, expiry_date, date_given, site, route, given_by, next_due_date, notes) FROM stdin;
\.


--
-- TOC entry 5082 (class 0 OID 43198)
-- Dependencies: 446
-- Data for Name: incidents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.incidents (id, patient_id, encounter_id, incident_date, incident_type, description, immediate_action, severity, reported_by, reported_at, reviewed_by, review_notes, status, root_cause, corrective_action, closed_at) FROM stdin;
\.


--
-- TOC entry 5065 (class 0 OID 42766)
-- Dependencies: 429
-- Data for Name: infection_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.infection_records (id, patient_id, encounter_id, infection_type, site, organism, is_hospital_acquired, is_notifiable, notification_sent, isolation_required, isolation_type, recorded_by, recorded_at, notes) FROM stdin;
\.


--
-- TOC entry 5061 (class 0 OID 42643)
-- Dependencies: 425
-- Data for Name: infusion_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.infusion_records (id, patient_id, admission_id, drug_name, concentration, rate_ml_hr, total_volume_ml, route, started_at, stopped_at, reason, started_by, stopped_by, notes) FROM stdin;
\.


--
-- TOC entry 5054 (class 0 OID 42474)
-- Dependencies: 418
-- Data for Name: invoice_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.invoice_items (id, invoice_id, service_id, description, quantity, unit_price, total_price, service_date, linked_record_id, linked_record_type) FROM stdin;
\.


--
-- TOC entry 5053 (class 0 OID 42428)
-- Dependencies: 417
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.invoices (id, patient_id, encounter_id, admission_id, invoice_no, invoice_date, subtotal, discount, tax, total_amount, amount_paid, status, payer_type, insurance_company, insurance_policy_no, nhima_no, waiver_approved_by, waiver_reason, created_by, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5040 (class 0 OID 42053)
-- Dependencies: 404
-- Data for Name: lab_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lab_orders (id, encounter_id, patient_id, order_id, panel_id, test_name, loinc_code, clinical_indication, priority, sample_type, specimen_label, barcode, status, ordered_by, ordered_at, specimen_collected_by, specimen_collected_at, specimen_received_at, specimen_received_by, specimen_condition, sent_to_external_lab, external_lab_name, external_lab_ref, created_at) FROM stdin;
\.


--
-- TOC entry 5038 (class 0 OID 42023)
-- Dependencies: 402
-- Data for Name: lab_panels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lab_panels (id, name, code, department_id, sample_type, turnaround_hours, is_active) FROM stdin;
\.


--
-- TOC entry 5042 (class 0 OID 42145)
-- Dependencies: 406
-- Data for Name: lab_qc_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lab_qc_records (id, panel_id, qc_level, result_value, expected_range, passed, recorded_by, recorded_at, notes) FROM stdin;
\.


--
-- TOC entry 5041 (class 0 OID 42103)
-- Dependencies: 405
-- Data for Name: lab_results; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lab_results (id, order_id, patient_id, test_id, test_name, result_value, result_numeric, unit, reference_range, is_abnormal, is_critical, abnormal_flag, interpretation, result_status, resulted_by, resulted_at, verified_by, verified_at, acknowledged_by, acknowledged_at) FROM stdin;
\.


--
-- TOC entry 5039 (class 0 OID 42039)
-- Dependencies: 403
-- Data for Name: lab_tests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lab_tests (id, panel_id, test_name, loinc_code, unit, reference_range_male, reference_range_female, reference_range_paediatric, critical_low, critical_high, is_active) FROM stdin;
\.


--
-- TOC entry 5081 (class 0 OID 43189)
-- Dependencies: 445
-- Data for Name: login_attempts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.login_attempts (id, email, ip_address, success, failure_reason, attempted_at) FROM stdin;
f13839bd-6944-4ed1-8154-8acd3f5c9d8c	kuseli13@gmail.con	::1	f	Invalid email or password	2026-07-05 04:50:50.446241+00
a7ffbd07-fcf4-4bc0-b35a-f1421654a145	kuseli13@gail.com	::1	f	Invalid email or password	2026-07-06 10:25:11.583971+00
974aa315-1ef2-4225-8821-59d4f1a5a537	kuseli13@gmail.com	::1	f	Invalid email or password	2026-07-09 05:23:34.090899+00
08d9f734-54f2-43c6-88b9-cb7ca37898db	kuseli13@gmail.com	::1	f	Invalid email or password	2026-07-09 06:32:02.011863+00
e84cc043-78ea-4ad3-80e2-33712b45e4fc	kuseli3@gmail.com	::1	f	Invalid email or password	2026-07-10 11:36:14.552595+00
43345094-5f08-4e28-a973-46f20b00a188	kuseli3@gmail.com	::1	f	Invalid email or password	2026-07-10 11:36:38.744543+00
49c3e1a8-5067-4893-b522-350ad3a90717	kuseli3@gmail.com	::1	f	Invalid email or password	2026-07-10 11:37:05.980813+00
20cd1745-42c4-4cf6-9dd1-57e8f9086629	mmb000223@must.ac.mw	::1	f	Invalid email or password	2026-07-10 19:39:27.006977+00
b9240c1c-09c5-4d0d-b346-7e95bbe7bbd2	chingolifelistas@gmail.com	::1	f	Invalid email or password	2026-07-10 19:39:59.99252+00
a8432172-90d1-40e4-b155-5cbfadbe3542	kuseli13@gmai.com	::1	f	Invalid email or password	2026-07-14 07:16:01.008559+00
05f45096-bdde-42ed-a28e-79d53c7b5d44	kuseli13@gmai.com	::1	f	Invalid email or password	2026-07-14 07:17:30.627085+00
\.


--
-- TOC entry 5048 (class 0 OID 42318)
-- Dependencies: 412
-- Data for Name: medication_administration_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medication_administration_records (id, patient_id, admission_id, prescription_id, drug_name, dose, route, scheduled_time, administered_at, status, omission_reason, administered_by, witness_id, notes) FROM stdin;
\.


--
-- TOC entry 5072 (class 0 OID 42982)
-- Dependencies: 436
-- Data for Name: neonatal_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.neonatal_records (id, delivery_id, mother_patient_id, patient_id, birth_weight_grams, gestational_age_at_birth, apgar_1min, apgar_5min, apgar_10min, sex, resuscitation_required, resuscitation_details, neonatal_condition, cord_condition, bcg_given, opv0_given, hep_b_given, vitamin_k_given, outcome, created_at) FROM stdin;
\.


--
-- TOC entry 5033 (class 0 OID 41891)
-- Dependencies: 397
-- Data for Name: nursing_assessments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nursing_assessments (id, patient_id, encounter_id, admission_id, assessment_date, nursing_problem_list, fall_risk_score, fall_risk_level, pressure_sore_risk_score, pressure_sore_risk_level, nutritional_risk, pain_assessment, mobility_status, continence_status, skin_integrity, notes, assessed_by, created_at) FROM stdin;
\.


--
-- TOC entry 5032 (class 0 OID 41866)
-- Dependencies: 396
-- Data for Name: nursing_handovers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nursing_handovers (id, ward_id, shift, handover_time, outgoing_nurse, incoming_nurse, summary, patient_updates, created_at) FROM stdin;
\.


--
-- TOC entry 5028 (class 0 OID 41727)
-- Dependencies: 392
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, encounter_id, patient_id, order_type, description, priority, status, ordered_by, ordered_at, acknowledged_by, acknowledged_at, completed_at, notes, linked_record_id) FROM stdin;
\.


--
-- TOC entry 5017 (class 0 OID 41431)
-- Dependencies: 381
-- Data for Name: patient_consents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patient_consents (id, patient_id, consent_type, given, given_at, withdrawn_at, witnessed_by, notes, created_at) FROM stdin;
\.


--
-- TOC entry 5022 (class 0 OID 41575)
-- Dependencies: 386
-- Data for Name: patient_histories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patient_histories (id, patient_id, past_medical_history, past_surgical_history, smoking_status, alcohol_use, substance_use, social_history, family_history, gravida, para, lmp, recorded_by, recorded_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5018 (class 0 OID 41451)
-- Dependencies: 382
-- Data for Name: patient_merge_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patient_merge_log (id, source_patient_id, target_patient_id, merged_by, reason, merged_at) FROM stdin;
\.


--
-- TOC entry 5016 (class 0 OID 41400)
-- Dependencies: 380
-- Data for Name: patients; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patients (id, hospital_no, national_id, passport_no, first_name, middle_name, last_name, date_of_birth, age_years, sex, gender_identity, phone, phone_alt, email, address, village, traditional_authority, district, region, country, occupation, school_workplace, religion, category, nok_name, nok_relationship, nok_phone, nok_address, referral_source, referral_source_type, is_deceased, date_of_death, is_merged, merged_into, biometric_enrolled, biometric_ref, registered_by, created_at, updated_at, image_url, version, updated_by) FROM stdin;
7d132ced-2c12-44c6-89e6-0dfbf56bc934	MUSTH-2026-000012	\N	\N	Aubrey	\N	Kuseli	\N	\N	unknown	\N	\N	\N	\N	\N	\N	\N	Mzimba	Northern	Malawi	\N	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	2026-07-01 08:44:36.712854+00	2026-07-01 08:44:54.013637+00	http://localhost:4000/uploads/patients/7d132ced-2c12-44c6-89e6-0dfbf56bc934-1782895365326.png	1	\N
a7ee8902-c8eb-4b73-bff1-b09ffd52b2a4	MUSTH-2026-000014	\N	\N	Tadala	Grace	Phiri	1995-07-22	\N	female	\N	+265991234502	\N	tadala.phiri@example.mw	\N	\N	\N	Blantyre	Southern	Malawi	Nurse	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/1.jpg	1	\N
1466a383-d473-4f5a-825f-4e1569bb905c	MUSTH-2026-000015	\N	\N	Yamikani	\N	Mvula	1979-11-05	\N	male	\N	+265991234503	\N	yamikani.mvula@example.mw	\N	\N	\N	Mzuzu	Northern	Malawi	Farmer	\N	\N	inpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/2.jpg	1	\N
faca3797-482a-4200-a8fd-fd120a5949ce	MUSTH-2026-000016	\N	\N	Chisomo	Faith	Kachale	2001-01-18	\N	female	\N	+265991234504	\N	chisomo.kachale@example.mw	\N	\N	\N	Zomba	Southern	Malawi	Student	\N	\N	student	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/2.jpg	1	\N
e937faad-d795-4d94-a158-6316c3a1df32	MUSTH-2026-000017	\N	\N	Thandiwe	\N	Nyirenda	1966-09-30	\N	female	\N	+265991234505	\N	thandiwe.nyirenda@example.mw	\N	\N	\N	Kasungu	Central	Malawi	Trader	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/3.jpg	1	\N
65c1c517-fff1-49d8-8727-f4db7787c8d6	MUSTH-2026-000018	\N	\N	Blessings	\N	Chirwa	1992-04-14	\N	male	\N	+265991234506	\N	blessings.chirwa@example.mw	\N	\N	\N	Mangochi	Southern	Malawi	Driver	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/3.jpg	1	\N
655d4c87-b2fe-44ae-854e-bd1f9c838b80	MUSTH-2026-000019	\N	\N	Ellube	\N	Gondwe	2010-06-09	\N	male	\N	+265991234507	\N	\N	\N	\N	\N	Karonga	Northern	Malawi	\N	\N	\N	student	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/4.jpg	1	\N
f3caa97c-3d36-4437-8665-a1b6e6c3321e	MUSTH-2026-000020	\N	\N	Memory	Joy	Kaunda	1983-12-25	\N	female	\N	+265991234508	\N	memory.kaunda@example.mw	\N	\N	\N	Salima	Central	Malawi	Accountant	\N	\N	private	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/4.jpg	1	\N
3bacb966-2d4d-4595-bfd3-6f59951c789b	MUSTH-2026-000021	\N	\N	Isaac	\N	Mhango	1974-02-17	\N	male	\N	+265991234509	\N	isaac.mhango@example.mw	\N	\N	\N	Thyolo	Southern	Malawi	Mechanic	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/5.jpg	1	\N
0e6a46ed-6877-40a3-8207-e82902429a3a	MUSTH-2026-000022	\N	\N	Precious	\N	Zimba	1998-08-08	\N	female	\N	+265991234510	\N	precious.zimba@example.mw	\N	\N	\N	Dedza	Central	Malawi	Hairdresser	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/5.jpg	1	\N
2a4cc1f8-f525-4ba3-af89-98745403a914	MUSTH-2026-000023	\N	\N	Given	\N	Msowoya	1955-05-05	\N	male	\N	+265991234511	\N	\N	\N	\N	\N	Rumphi	Northern	Malawi	Retired	\N	\N	inpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/6.jpg	1	\N
8b3d9d1a-2ad5-4237-b51e-acc8126a26c7	MUSTH-2026-000025	\N	\N	Enock	\N	Kalinde	1990-10-10	\N	male	\N	+265991234513	\N	enock.kalinde@example.mw	\N	\N	\N	Mulanje	Southern	Malawi	Carpenter	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/7.jpg	1	\N
cc306916-0543-42e0-86f5-0bc5016d3953	MUSTH-2026-000026	\N	\N	Vitumbiko	\N	Tembo	1987-06-21	\N	female	\N	+265991234514	\N	vitumbiko.tembo@example.mw	\N	\N	\N	Nkhotakota	Central	Malawi	Businesswoman	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/7.jpg	1	\N
5a9880be-8be4-4d1c-9d61-aebf95f403de	MUSTH-2026-000027	\N	\N	Watipaso	\N	Chulu	1969-01-29	\N	male	\N	+265991234515	\N	watipaso.chulu@example.mw	\N	\N	\N	Chitipa	Northern	Malawi	Pastor	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/8.jpg	1	\N
7e7f7df8-4757-4296-91f0-d073a29a92a6	MUSTH-2026-000028	\N	\N	Alinafe	Mercy	Nkhoma	1996-11-11	\N	female	\N	+265991234516	\N	alinafe.nkhoma@example.mw	\N	\N	\N	Balaka	Southern	Malawi	Tailor	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/8.jpg	1	\N
fad599eb-36b1-40e8-89c2-bb28c9533434	MUSTH-2026-000029	\N	\N	Dalitso	\N	Kaphesi	1982-07-07	\N	male	\N	+265991234517	\N	dalitso.kaphesi@example.mw	\N	\N	\N	Ntchisi	Central	Malawi	Electrician	\N	\N	referred	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/9.jpg	1	\N
c40c79d9-c338-4870-abae-55567526be50	MUSTH-2026-000030	\N	\N	Grace	\N	Mkandawire	1959-04-04	\N	female	\N	+265991234518	\N	\N	\N	\N	\N	Nkhata Bay	Northern	Malawi	Retired	\N	\N	inpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/9.jpg	1	\N
9b39ec37-1e5b-423f-ad99-c787bb4b8fb5	MUSTH-2026-000031	\N	\N	Owen	\N	Manda	2015-09-09	\N	male	\N	+265991234519	\N	\N	\N	\N	\N	Machinga	Southern	Malawi	\N	\N	\N	student	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/10.jpg	1	\N
f7711901-36b5-4c53-a909-2dc035c009d2	MUSTH-2026-000033	\N	\N	Frank	\N	Nkhata	1971-08-19	\N	male	\N	+265991234521	\N	frank.nkhata@example.mw	\N	\N	\N	Phalombe	Southern	Malawi	Fisherman	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/11.jpg	1	\N
4456ffe2-2179-477d-bee2-23a0eb813097	MUSTH-2026-000034	\N	\N	Ester	\N	Manondo	2000-05-30	\N	female	\N	+265991234522	\N	ester.manondo@example.mw	\N	\N	\N	Mchinji	Central	Malawi	Student	\N	\N	student	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/11.jpg	1	\N
c89efd2d-7e5b-4c9b-add6-996d58d3706b	MUSTH-2026-000035	\N	\N	Peter	\N	Zulu	1963-12-12	\N	male	\N	+265991234523	\N	peter.zulu@example.mw	\N	\N	\N	Likoma	Northern	Malawi	Boat operator	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/12.jpg	1	\N
c8f6a9ba-cf97-452a-9537-f27bb4d9d333	MUSTH-2026-000036	\N	\N	Rosemary	Faith	Chimwaza	1985-03-27	\N	female	\N	+265991234524	\N	rosemary.chimwaza@example.mw	\N	\N	\N	Chikwawa	Southern	Malawi	Nurse	\N	\N	private	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/12.jpg	1	\N
fd23c0a8-7105-4cbe-b357-0978a5628480	MUSTH-2026-000037	\N	\N	Charles	\N	Msiska	1977-10-03	\N	male	\N	+265991234525	\N	charles.msiska@example.mw	\N	\N	\N	Ntchisi	Central	Malawi	Police Officer	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/13.jpg	1	\N
cde6afe7-3379-4378-bf59-8fe36de423df	MUSTH-2026-000038	\N	\N	Winnie	\N	Chirambo	1999-06-16	\N	female	\N	+265991234526	\N	winnie.chirambo@example.mw	\N	\N	\N	Neno	Southern	Malawi	Student	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/13.jpg	1	\N
7f2aab22-f48f-4161-a5ec-529c7366d809	MUSTH-2026-000039	\N	\N	Steven	\N	Kaira	1958-01-01	\N	male	\N	+265991234527	\N	\N	\N	\N	\N	Nsanje	Southern	Malawi	Retired	\N	\N	inpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/14.jpg	1	\N
21e951fc-7b2d-4637-8980-3fccb2d5c7e1	MUSTH-2026-000040	\N	\N	Doris	Naomi	Malunga	1991-09-23	\N	female	\N	+265991234528	\N	doris.malunga@example.mw	\N	\N	\N	Lilongwe	Central	Malawi	Banker	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/14.jpg	1	\N
7fee75a5-8675-4d65-8378-9a9cb7e89f57	MUSTH-2026-000041	\N	\N	Kondwani	\N	Chikapa	1986-04-08	\N	male	\N	+265991234529	\N	kondwani.chikapa@example.mw	\N	\N	\N	Blantyre	Southern	Malawi	IT Technician	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/men/15.jpg	1	\N
3255ab06-975b-4be0-a5e6-f353ebfc4dda	MUSTH-2026-000042	\N	\N	Agnes	\N	Nyasulu	1973-11-27	\N	female	\N	+265991234530	\N	agnes.nyasulu@example.mw	\N	\N	\N	Mzuzu	Northern	Malawi	Market vendor	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-01 08:47:46.764037+00	https://randomuser.me/api/portraits/women/15.jpg	1	\N
a643c04f-f23f-4dd4-99dc-560358aedbac	MUSTH-2026-000013	\N	\N	Chikondi ggg	\N	Banda	1988-03-12	\N	male	\N	+265991234501	\N	chikondi.banda@example.mw	\N	\N	\N	Lilongwe	Central	Malawi	Teacher	\N	\N	outpatient	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-04 16:01:51.734875+00	http://localhost:4000/uploads/patients/a643c04f-f23f-4dd4-99dc-560358aedbac-1783180771975.jpg	1	\N
bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7	MUSTH-2026-000024	\N	\N	Maria	Anne	Chulu	2003-03-03	\N	female	\N	+265991234512	\N	loveness.chulu@example.mw	\N	\N	\N	Ntcheu	Central	Malawi	Student	\N	\N	student	\N	\N	\N	\N	\N	\N	f	\N	f	\N	f	\N	\N	2026-07-01 08:47:46.764037+00	2026-07-10 11:45:51.322786+00	http://localhost:4000/uploads/patients/bb2cc3da-d17e-4fb3-8247-3aaa52f9c8b7-1783351390765.png	5	\N
\.


--
-- TOC entry 5055 (class 0 OID 42493)
-- Dependencies: 419
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payments (id, invoice_id, patient_id, payment_no, amount, method, reference_no, mobile_money_network, received_by, paid_at, notes) FROM stdin;
\.


--
-- TOC entry 5046 (class 0 OID 42245)
-- Dependencies: 410
-- Data for Name: prescriptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.prescriptions (id, encounter_id, patient_id, drug_id, drug_name, formulation, strength, dose, route, frequency, duration, quantity, refills_allowed, refills_used, indication, special_instructions, allergy_checked, interaction_checked, is_controlled_drug, requires_approval, approved_by, approved_at, status, prescribed_by, prescribed_at, valid_until, created_at) FROM stdin;
\.


--
-- TOC entry 5068 (class 0 OID 42867)
-- Dependencies: 432
-- Data for Name: procedure_notes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.procedure_notes (id, patient_id, encounter_id, theatre_booking_id, procedure_name, procedure_date, findings, technique, complications, implants_used, specimens_sent, estimated_blood_loss_ml, post_op_orders, surgeon_id, anaesthetist_id, created_at) FROM stdin;
\.


--
-- TOC entry 5013 (class 0 OID 41339)
-- Dependencies: 377
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.profiles (id, email, full_name, role, department_id, employee_no, phone, specialization, license_no, is_active, last_login, created_at, updated_at) FROM stdin;
6927a76b-509d-484b-9d8f-fe747200ab8c	nurse@musth.mw	nurse	nurse	\N	\N	\N	\N	\N	f	2026-06-23 06:03:10.697+00	2026-06-23 04:16:31.333236+00	2026-06-30 08:21:32.89+00
8248250d-7db3-48df-b614-ba5dec46021d	clinician@musth.mw	clinician	clinician	\N	\N	\N	\N	\N	f	2026-06-23 06:03:08.314+00	2026-06-23 04:16:27.513457+00	2026-06-30 08:21:34.081+00
e6531727-dc9d-435c-bfec-c7a1363b7242	admin@musth.mw	admin	super_admin	\N	\N	\N	\N	\N	f	2026-06-23 04:59:31.197+00	2026-06-23 04:16:16.331469+00	2026-06-30 08:21:35.304+00
f04f776d-938f-4ac9-945e-3d06ed6d5a17	clinician@mustteach.com	John Doe	clinician	\N	\N	\N	\N	\N	f	2026-06-22 16:06:23.134+00	2026-06-22 15:51:11.085611+00	2026-06-30 08:21:36.559+00
f8acd6a9-5f93-479e-8620-8f1332a503ec	test.rls@example.com	Dr. RLS	clinician	\N	\N	\N	\N	\N	f	2026-06-22 15:40:13.672+00	2026-06-22 15:22:13.68903+00	2026-06-30 08:21:37.791+00
5ff9bc80-0b7f-4417-a270-8f435a18fc4c	precious@gmail.com	Precious Winstone	system_admin	2bdd4231-c336-4da2-be54-dbeeda4b784c	09fhfu85	0999779090	ICU	HJH878	t	2026-06-30 08:23:29.052+00	2026-06-30 08:25:06.295848+00	2026-06-30 08:26:25.215+00
453236d4-8477-43ce-8919-d79f782acb29	student@musth.mw	student	student	\N	\N	\N	\N	\N	f	2026-06-23 06:03:34.723+00	2026-06-23 05:11:43.941807+00	2026-06-30 07:28:24.359+00
9b2e889f-a548-4a06-9d9c-fcfc7109d032	pharmacist@musth.mw	pharmacist	pharmacist	\N	\N	\N	\N	\N	f	2026-06-23 06:03:13.086+00	2026-06-23 04:16:35.495088+00	2026-06-30 07:31:01.889+00
72d9dd3a-a9d9-4113-addd-2733e66cf435	prise@gmail.com	praise kuseli	receptionist	2bdd4231-c336-4da2-be54-dbeeda4b784c	\N	\N	\N	\N	f	\N	2026-06-29 08:38:09.65321+00	2026-06-30 08:03:27.52+00
6aa87d7d-d5b4-4108-998b-b7fe1077ecc3	brand.new@example.com	brand.new	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
55b366e2-8742-4aad-a7c0-a62ffdfc179e	mac@gmail.com	kuseli kuselig	super_admin	a0213f21-e371-4511-bf75-b3f0ba683f9e	\N	\N	\N	\N	f	2026-06-28 14:56:39.717+00	2026-06-28 14:58:33.449393+00	2026-06-30 08:19:54.955+00
1f087793-2371-4523-a553-e1b22ca191ba	kk@yahoo.com	GGGF HGGHGHG	system_admin	\N	\N	\N	\N	\N	f	\N	2026-06-28 14:20:16.484826+00	2026-06-30 08:20:01.633+00
df3e7b0d-89cf-4720-9a63-55a6116fb344	chiso@gmail.com	FFFFFFG FGFG	system_admin	\N	\N	\N	\N	\N	f	\N	2026-06-28 14:17:24.712681+00	2026-06-30 08:20:21.925+00
369278f7-8427-44dd-bc14-7c3c7ca296f4	governance_officer@musth.mw	governance_officer	governance_officer	\N	\N	\N	\N	\N	f	2026-06-23 06:03:42.281+00	2026-06-23 05:11:56.333349+00	2026-06-30 08:20:27.226+00
e182768b-5f23-4705-b13b-7104b0cb4308	data_manager@musth.mw	data_manager	data_manager	\N	\N	\N	\N	\N	f	2026-06-23 06:03:39.735+00	2026-06-23 05:11:51.982038+00	2026-06-30 08:20:56.55+00
67b0ee4b-33a3-4b72-aa52-3ee9678c3f88	supervisor@musth.mw	supervisor	supervisor	\N	\N	\N	\N	\N	f	2026-06-23 06:03:37.155+00	2026-06-23 05:11:47.951762+00	2026-06-30 08:21:02.233+00
5b00fddb-5641-4f75-b889-7c10b444f63b	icu_nurse@musth.mw	icu_nurse	icu_nurse	\N	\N	\N	\N	\N	f	2026-06-23 06:03:32.294+00	2026-06-23 05:11:39.73163+00	2026-06-30 08:21:10.4+00
29b0e244-fc78-4d69-9f81-4ad736e6ffe9	dialysis_nurse@musth.mw	dialysis_nurse	dialysis_nurse	\N	\N	\N	\N	\N	f	2026-06-23 06:03:29.923+00	2026-06-23 05:11:35.592691+00	2026-06-30 08:21:15.457+00
0bc8a65f-3dbe-4d73-b3c6-246cdc457081	test.wordks@example.com	test.wordks	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
1828ba36-073b-4883-84f8-992719f04619	brand.neddw@example.com	brand.neddw	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
d844a64d-95a3-4a18-988c-785cf30c0f28	ward_clerk@musth.mw	ward_clerk	ward_clerk	\N	\N	\N	\N	\N	f	2026-06-23 06:03:27.472+00	2026-06-23 05:11:31.294719+00	2026-06-30 08:21:21.982+00
7510a985-250a-4b05-b94e-fb5bb34ed35d	billing_officer@musth.mw	billing_officer	billing_officer	\N	\N	\N	\N	\N	f	2026-06-23 06:03:22.672+00	2026-06-23 05:11:26.381854+00	2026-06-30 08:21:23.214+00
93a16910-58d2-410d-9db4-41b725af71d9	radiographer@musth.mw	radiographer	radiographer	\N	\N	\N	\N	\N	f	2026-06-23 06:03:20.268+00	2026-06-23 05:11:22.231924+00	2026-06-30 08:21:24.431+00
7b161543-af59-4d25-8e81-0fd94d3e7294	radiologist@musth.mw	radiologist	radiologist	\N	\N	\N	\N	\N	f	2026-06-23 06:03:17.877+00	2026-06-23 05:11:17.997704+00	2026-06-30 08:21:25.684+00
302ff17e-74f8-47ab-9376-66893cbaa860	lab_scientist@musth.mw	lab_scientist	lab_scientist	\N	\N	\N	\N	\N	f	2026-06-23 06:03:15.496+00	2026-06-23 05:09:06.037373+00	2026-06-30 08:21:26.891+00
0f1fda14-0f9f-4ce5-9ba2-09b21a0d2b28	medical_director@musth.mw	medical_director	medical_director	\N	\N	\N	\N	\N	f	2026-06-23 06:03:05.926+00	2026-06-23 05:08:58.296377+00	2026-06-30 08:21:28.082+00
b7849748-11ba-4230-aa9b-b91e40ef6396	system_admin@musth.mw	system_admin	system_admin	\N	\N	\N	\N	\N	f	2026-06-23 06:03:03.536+00	2026-06-23 05:08:54.142872+00	2026-06-30 08:21:29.29+00
40aae265-1653-451c-a2fa-901b3db3fd9f	another.nsddsew@example.com	another.nsddsew	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
dcb6ae8e-9e8a-4577-acb4-ca94bab1efbf	another.nssew@example.com	another.nssew	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
b1cae49a-889c-4893-a25a-60f2ae5864e0	test.final@effxample.com	test.final	receptionist	\N	\N	\N	\N	\N	t	\N	2026-07-01 11:24:11.695724+00	2026-07-01 11:24:11.695724+00
4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	kuseli13@gmail.com	Aubrey Kuseli	system_admin	\N	\N	\N	\N	\N	t	2026-07-14 07:18:04.269+00	2026-06-28 14:11:56.964761+00	2026-07-02 01:31:52.004+00
6c969134-bdd6-4661-8502-26c38ba7999a	super_admin@musth.mw	super_admin	super_admin	\N	\N	\N	\N	\N	f	2026-06-23 06:03:00.323+00	2026-06-23 05:05:40.788751+00	2026-06-30 08:21:30.482+00
206a7d67-e315-469e-aff2-c2c37ae1a135	receptionist@musth.mw	receptionist	receptionist	\N	\N	\N	\N	\N	f	2026-06-23 06:03:25.073+00	2026-06-23 04:16:39.074692+00	2026-06-30 08:21:31.702+00
\.


--
-- TOC entry 5015 (class 0 OID 41382)
-- Dependencies: 379
-- Data for Name: provider_schedules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.provider_schedules (id, provider_id, department_id, day_of_week, start_time, end_time, max_appointments, is_active) FROM stdin;
\.


--
-- TOC entry 5020 (class 0 OID 41509)
-- Dependencies: 384
-- Data for Name: queue_entries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.queue_entries (id, patient_id, appointment_id, department_id, triage_category, priority, queue_number, check_in_time, called_at, consultation_start, consultation_end, status, notes, triaged_by, version, updated_by, created_at, updated_at) FROM stdin;
170d4f3f-211a-435b-a37d-0c0a07a7b7d1	7d132ced-2c12-44c6-89e6-0dfbf56bc934	bde57555-c870-4663-b371-42622d8dd388	75c86035-5af8-4a1a-bd5f-952330ac6218	\N	5	\N	2026-07-01 10:20:00.79+00	\N	\N	\N	called	\N	4a1ef700-8ec5-4d32-a8cf-fbf0cd0ebe5f	1	\N	2026-07-08 05:09:17.906478+00	2026-07-08 05:09:17.906478+00
\.


--
-- TOC entry 5079 (class 0 OID 43148)
-- Dependencies: 443
-- Data for Name: research_participants; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.research_participants (id, patient_id, study_id, enrolled_at, consent_date, withdrawn_at, withdrawal_reason, enrolled_by) FROM stdin;
\.


--
-- TOC entry 5078 (class 0 OID 43138)
-- Dependencies: 442
-- Data for Name: research_registry; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.research_registry (id, study_title, pi_name, study_type, ethics_ref, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5037 (class 0 OID 41998)
-- Dependencies: 401
-- Data for Name: resuscitation_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.resuscitation_records (id, patient_id, encounter_id, arrest_time, rhythm_at_arrest, cpr_started, rosc_time, outcome, medications_given, defibrillation_count, total_cpr_duration_mins, notes, led_by, recorded_at) FROM stdin;
\.


--
-- TOC entry 5052 (class 0 OID 42411)
-- Dependencies: 416
-- Data for Name: service_catalogue; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_catalogue (id, department_id, service_code, service_name, category, unit_price, insurance_price, nhima_price, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5076 (class 0 OID 43087)
-- Dependencies: 440
-- Data for Name: sms_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sms_notifications (id, patient_id, appointment_id, phone_no, message, status, sent_at, provider_response, created_at) FROM stdin;
\.


--
-- TOC entry 5050 (class 0 OID 42366)
-- Dependencies: 414
-- Data for Name: stock_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_items (id, location_id, drug_id, item_name, item_type, batch_no, expiry_date, quantity_in_stock, reorder_level, unit, unit_cost, supplier, received_date, updated_at) FROM stdin;
\.


--
-- TOC entry 5049 (class 0 OID 42352)
-- Dependencies: 413
-- Data for Name: stock_locations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_locations (id, department_id, name, is_active) FROM stdin;
\.


--
-- TOC entry 5051 (class 0 OID 42387)
-- Dependencies: 415
-- Data for Name: stock_transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_transactions (id, item_id, location_id, transaction_type, quantity, reference, notes, performed_by, performed_at) FROM stdin;
\.


--
-- TOC entry 5086 (class 0 OID 43279)
-- Dependencies: 450
-- Data for Name: sync_devices_deprecated; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sync_devices_deprecated (id, device_id, user_id, device_name, last_sync_at, registered_at) FROM stdin;
\.


--
-- TOC entry 5085 (class 0 OID 43263)
-- Dependencies: 449
-- Data for Name: sync_queue_deprecated; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sync_queue_deprecated (id, device_id, user_id, table_name, record_id, operation, payload, status, conflict_details, created_offline_at, synced_at, attempts, created_at) FROM stdin;
\.


--
-- TOC entry 5084 (class 0 OID 43247)
-- Dependencies: 448
-- Data for Name: system_config; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_config (id, key, value, description, updated_by, updated_at) FROM stdin;
6e987722-32c2-4934-b21b-17d10f094624	hospital_name	MUST Teaching Hospital	Facility display name	\N	2026-06-22 15:14:10.623465+00
b1044c89-cfb6-4572-830b-9026b0fdf68f	session_timeout_minutes	30	Auto logout after inactivity	\N	2026-06-22 15:14:10.623465+00
4cd4e702-95ec-4108-9044-dae907594835	max_login_attempts	5	Lock account after N failed attempts	\N	2026-06-22 15:14:10.623465+00
9975cd6d-d784-4d51-b0bb-e985b7f0d719	ews_alert_threshold	5	EWS score to trigger alert	\N	2026-06-22 15:14:10.623465+00
e3db0049-251a-42ed-a45b-be6d1717685a	low_stock_threshold_percent	20	Alert when stock below X% of reorder level	\N	2026-06-22 15:14:10.623465+00
dc0f6b8c-62dc-4724-a7ce-3b1a2c44623d	sync_interval_minutes	5	Offline sync frequency	\N	2026-06-22 15:14:10.623465+00
\.


--
-- TOC entry 5077 (class 0 OID 43107)
-- Dependencies: 441
-- Data for Name: teaching_cases; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.teaching_cases (id, encounter_id, patient_id, title, learning_objectives, clinical_summary, key_findings, teaching_points, specialty, flagged_by, approved_by, is_approved, is_de_identified, created_at) FROM stdin;
\.


--
-- TOC entry 5067 (class 0 OID 42821)
-- Dependencies: 431
-- Data for Name: theatre_bookings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.theatre_bookings (id, patient_id, encounter_id, admission_id, procedure_name, icd_procedure_code, theatre_no, scheduled_date, scheduled_time, duration_minutes, urgency, surgeon_id, anaesthetist_id, scrub_nurse_id, pre_op_checklist_done, consent_obtained, fasting_confirmed, allergy_checked, site_marked, status, cancellation_reason, created_at) FROM stdin;
\.


--
-- TOC entry 5064 (class 0 OID 42737)
-- Dependencies: 428
-- Data for Name: transfusion_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.transfusion_records (id, patient_id, blood_request_id, product_type, unit_no, blood_group, volume_ml, start_time, end_time, pre_temp, pre_bp_systolic, pre_bp_diastolic, pre_pulse, reaction_occurred, reaction_type, reaction_management, outcome, transfused_by, witnessed_by, notes) FROM stdin;
\.


--
-- TOC entry 5014 (class 0 OID 41363)
-- Dependencies: 378
-- Data for Name: user_departments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_departments (id, user_id, department_id, is_primary) FROM stdin;
\.


--
-- TOC entry 5073 (class 0 OID 43011)
-- Dependencies: 437
-- Data for Name: vaccines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vaccines (id, name, antigen, schedule_age, doses_required, route, site, is_active) FROM stdin;
\.


--
-- TOC entry 5027 (class 0 OID 41697)
-- Dependencies: 391
-- Data for Name: vitals; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vitals (id, patient_id, encounter_id, admission_id, temperature, bp_systolic, bp_diastolic, pulse_rate, respiratory_rate, oxygen_saturation, weight, height, bmi, pain_score, blood_glucose, gcs_eye, gcs_verbal, gcs_motor, early_warning_score, muac, head_circumference, pregnancy_status, gestational_age_weeks, "position", notes, recorded_by, recorded_at) FROM stdin;
\.


--
-- TOC entry 5030 (class 0 OID 41796)
-- Dependencies: 394
-- Data for Name: ward_transfers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ward_transfers (id, admission_id, patient_id, from_ward_id, from_bed_id, to_ward_id, to_bed_id, reason, transferred_by, transferred_at) FROM stdin;
\.


--
-- TOC entry 5011 (class 0 OID 41308)
-- Dependencies: 375
-- Data for Name: wards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.wards (id, department_id, name, ward_code, capacity, ward_type, is_active, created_at) FROM stdin;
12345678-abcd-1000-8abc-123456789abc	\N	General Ward	GEN-01	20	general	t	2026-06-22 15:57:51.979435+00
a1b2c3d4-0000-4000-8000-000000000001	82769a3a-0302-4429-b5b6-8a66534d5b2d	Male Medical Ward	MMW-01	20	general	t	2026-07-02 09:11:03.141548+00
\.


--
-- TOC entry 5035 (class 0 OID 41948)
-- Dependencies: 399
-- Data for Name: wound_care_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.wound_care_records (id, patient_id, admission_id, wound_location, wound_type, wound_size, wound_depth, wound_appearance, exudate, dressing_type, dressing_changed_by, next_change_date, recorded_at, notes) FROM stdin;
\.


--
-- TOC entry 5194 (class 0 OID 0)
-- Dependencies: 451
-- Name: hospital_no_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.hospital_no_seq', 43, true);


--
-- TOC entry 5195 (class 0 OID 0)
-- Dependencies: 452
-- Name: invoice_no_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.invoice_no_seq', 1, false);


--
-- TOC entry 4467 (class 2606 OID 41770)
-- Name: admissions admissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_pkey PRIMARY KEY (id);


--
-- TOC entry 4571 (class 2606 OID 43061)
-- Name: alerts alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_pkey PRIMARY KEY (id);


--
-- TOC entry 4454 (class 2606 OID 41604)
-- Name: allergies allergies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.allergies
    ADD CONSTRAINT allergies_pkey PRIMARY KEY (id);


--
-- TOC entry 4559 (class 2606 OID 42910)
-- Name: anaesthesia_records anaesthesia_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anaesthesia_records
    ADD CONSTRAINT anaesthesia_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4561 (class 2606 OID 42937)
-- Name: antenatal_records antenatal_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antenatal_records
    ADD CONSTRAINT antenatal_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4553 (class 2606 OID 42805)
-- Name: antimicrobial_reviews antimicrobial_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antimicrobial_reviews
    ADD CONSTRAINT antimicrobial_reviews_pkey PRIMARY KEY (id);


--
-- TOC entry 4602 (class 2606 OID 43879)
-- Name: applied_mutations applied_mutations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.applied_mutations
    ADD CONSTRAINT applied_mutations_pkey PRIMARY KEY (mutation_id);


--
-- TOC entry 4444 (class 2606 OID 41488)
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- TOC entry 4581 (class 2606 OID 43180)
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 4418 (class 2606 OID 41333)
-- Name: beds beds_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beds
    ADD CONSTRAINT beds_pkey PRIMARY KEY (id);


--
-- TOC entry 4547 (class 2606 OID 42721)
-- Name: blood_requests blood_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.blood_requests
    ADD CONSTRAINT blood_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 4477 (class 2606 OID 41932)
-- Name: care_plans care_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.care_plans
    ADD CONSTRAINT care_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 4458 (class 2606 OID 41644)
-- Name: clinical_notes clinical_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_pkey PRIMARY KEY (id);


--
-- TOC entry 4456 (class 2606 OID 41624)
-- Name: current_medications current_medications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.current_medications
    ADD CONSTRAINT current_medications_pkey PRIMARY KEY (id);


--
-- TOC entry 4563 (class 2606 OID 42966)
-- Name: delivery_records delivery_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_records
    ADD CONSTRAINT delivery_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4414 (class 2606 OID 41302)
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- TOC entry 4460 (class 2606 OID 41681)
-- Name: diagnoses diagnoses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT diagnoses_pkey PRIMARY KEY (id);


--
-- TOC entry 4531 (class 2606 OID 42531)
-- Name: dialysis_patients dialysis_patients_patient_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_patients
    ADD CONSTRAINT dialysis_patients_patient_id_key UNIQUE (patient_id);


--
-- TOC entry 4533 (class 2606 OID 42529)
-- Name: dialysis_patients dialysis_patients_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_patients
    ADD CONSTRAINT dialysis_patients_pkey PRIMARY KEY (id);


--
-- TOC entry 4535 (class 2606 OID 42551)
-- Name: dialysis_prescriptions dialysis_prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_prescriptions
    ADD CONSTRAINT dialysis_prescriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 4537 (class 2606 OID 42572)
-- Name: dialysis_sessions dialysis_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_sessions
    ADD CONSTRAINT dialysis_sessions_pkey PRIMARY KEY (id);


--
-- TOC entry 4545 (class 2606 OID 42680)
-- Name: discharge_summaries discharge_summaries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_pkey PRIMARY KEY (id);


--
-- TOC entry 4507 (class 2606 OID 42297)
-- Name: dispense_records dispense_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dispense_records
    ADD CONSTRAINT dispense_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4590 (class 2606 OID 43236)
-- Name: downtime_logs downtime_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 4501 (class 2606 OID 42226)
-- Name: drug_catalogue drug_catalogue_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_catalogue
    ADD CONSTRAINT drug_catalogue_pkey PRIMARY KEY (id);


--
-- TOC entry 4503 (class 2606 OID 42234)
-- Name: drug_interactions drug_interactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_interactions
    ADD CONSTRAINT drug_interactions_pkey PRIMARY KEY (id);


--
-- TOC entry 4481 (class 2606 OID 41982)
-- Name: emergency_registrations emergency_registrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emergency_registrations
    ADD CONSTRAINT emergency_registrations_pkey PRIMARY KEY (id);


--
-- TOC entry 4448 (class 2606 OID 41552)
-- Name: encounters encounters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.encounters
    ADD CONSTRAINT encounters_pkey PRIMARY KEY (id);


--
-- TOC entry 4410 (class 2606 OID 41292)
-- Name: facilities facilities_facility_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facilities
    ADD CONSTRAINT facilities_facility_code_key UNIQUE (facility_code);


--
-- TOC entry 4412 (class 2606 OID 41290)
-- Name: facilities facilities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facilities
    ADD CONSTRAINT facilities_pkey PRIMARY KEY (id);


--
-- TOC entry 4471 (class 2606 OID 41850)
-- Name: fluid_balance fluid_balance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fluid_balance
    ADD CONSTRAINT fluid_balance_pkey PRIMARY KEY (id);


--
-- TOC entry 4539 (class 2606 OID 42602)
-- Name: icu_admissions icu_admissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_admissions
    ADD CONSTRAINT icu_admissions_pkey PRIMARY KEY (id);


--
-- TOC entry 4541 (class 2606 OID 42627)
-- Name: icu_observations icu_observations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_observations
    ADD CONSTRAINT icu_observations_pkey PRIMARY KEY (id);


--
-- TOC entry 4499 (class 2606 OID 42177)
-- Name: imaging_requests imaging_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 4569 (class 2606 OID 43030)
-- Name: immunization_records immunization_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.immunization_records
    ADD CONSTRAINT immunization_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4588 (class 2606 OID 43207)
-- Name: incidents incidents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_pkey PRIMARY KEY (id);


--
-- TOC entry 4551 (class 2606 OID 42778)
-- Name: infection_records infection_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infection_records
    ADD CONSTRAINT infection_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4543 (class 2606 OID 42650)
-- Name: infusion_records infusion_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infusion_records
    ADD CONSTRAINT infusion_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4525 (class 2606 OID 42482)
-- Name: invoice_items invoice_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_pkey PRIMARY KEY (id);


--
-- TOC entry 4521 (class 2606 OID 42448)
-- Name: invoices invoices_invoice_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_no_key UNIQUE (invoice_no);


--
-- TOC entry 4523 (class 2606 OID 42446)
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 4491 (class 2606 OID 42067)
-- Name: lab_orders lab_orders_barcode_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_barcode_key UNIQUE (barcode);


--
-- TOC entry 4493 (class 2606 OID 42065)
-- Name: lab_orders lab_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_pkey PRIMARY KEY (id);


--
-- TOC entry 4485 (class 2606 OID 42033)
-- Name: lab_panels lab_panels_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_panels
    ADD CONSTRAINT lab_panels_code_key UNIQUE (code);


--
-- TOC entry 4487 (class 2606 OID 42031)
-- Name: lab_panels lab_panels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_panels
    ADD CONSTRAINT lab_panels_pkey PRIMARY KEY (id);


--
-- TOC entry 4497 (class 2606 OID 42153)
-- Name: lab_qc_records lab_qc_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_qc_records
    ADD CONSTRAINT lab_qc_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4495 (class 2606 OID 42114)
-- Name: lab_results lab_results_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_pkey PRIMARY KEY (id);


--
-- TOC entry 4489 (class 2606 OID 42047)
-- Name: lab_tests lab_tests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT lab_tests_pkey PRIMARY KEY (id);


--
-- TOC entry 4586 (class 2606 OID 43197)
-- Name: login_attempts login_attempts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.login_attempts
    ADD CONSTRAINT login_attempts_pkey PRIMARY KEY (id);


--
-- TOC entry 4509 (class 2606 OID 42326)
-- Name: medication_administration_records medication_administration_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4565 (class 2606 OID 42995)
-- Name: neonatal_records neonatal_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neonatal_records
    ADD CONSTRAINT neonatal_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4475 (class 2606 OID 41900)
-- Name: nursing_assessments nursing_assessments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_assessments
    ADD CONSTRAINT nursing_assessments_pkey PRIMARY KEY (id);


--
-- TOC entry 4473 (class 2606 OID 41875)
-- Name: nursing_handovers nursing_handovers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_handovers
    ADD CONSTRAINT nursing_handovers_pkey PRIMARY KEY (id);


--
-- TOC entry 4465 (class 2606 OID 41737)
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- TOC entry 4440 (class 2606 OID 41440)
-- Name: patient_consents patient_consents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT patient_consents_pkey PRIMARY KEY (id);


--
-- TOC entry 4452 (class 2606 OID 41584)
-- Name: patient_histories patient_histories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_histories
    ADD CONSTRAINT patient_histories_pkey PRIMARY KEY (id);


--
-- TOC entry 4442 (class 2606 OID 41459)
-- Name: patient_merge_log patient_merge_log_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_merge_log
    ADD CONSTRAINT patient_merge_log_pkey PRIMARY KEY (id);


--
-- TOC entry 4436 (class 2606 OID 41416)
-- Name: patients patients_hospital_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_hospital_no_key UNIQUE (hospital_no);


--
-- TOC entry 4438 (class 2606 OID 41414)
-- Name: patients patients_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (id);


--
-- TOC entry 4527 (class 2606 OID 42503)
-- Name: payments payments_payment_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_payment_no_key UNIQUE (payment_no);


--
-- TOC entry 4529 (class 2606 OID 42501)
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- TOC entry 4505 (class 2606 OID 42261)
-- Name: prescriptions prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 4557 (class 2606 OID 42875)
-- Name: procedure_notes procedure_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_pkey PRIMARY KEY (id);


--
-- TOC entry 4420 (class 2606 OID 41350)
-- Name: profiles profiles_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_email_key UNIQUE (email);


--
-- TOC entry 4422 (class 2606 OID 41352)
-- Name: profiles profiles_employee_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_employee_no_key UNIQUE (employee_no);


--
-- TOC entry 4424 (class 2606 OID 41348)
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- TOC entry 4430 (class 2606 OID 41389)
-- Name: provider_schedules provider_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_schedules
    ADD CONSTRAINT provider_schedules_pkey PRIMARY KEY (id);


--
-- TOC entry 4446 (class 2606 OID 41519)
-- Name: queue_entries queue_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_entries
    ADD CONSTRAINT queue_entries_pkey PRIMARY KEY (id);


--
-- TOC entry 4579 (class 2606 OID 43156)
-- Name: research_participants research_participants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.research_participants
    ADD CONSTRAINT research_participants_pkey PRIMARY KEY (id);


--
-- TOC entry 4577 (class 2606 OID 43147)
-- Name: research_registry research_registry_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.research_registry
    ADD CONSTRAINT research_registry_pkey PRIMARY KEY (id);


--
-- TOC entry 4483 (class 2606 OID 42007)
-- Name: resuscitation_records resuscitation_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resuscitation_records
    ADD CONSTRAINT resuscitation_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4517 (class 2606 OID 42420)
-- Name: service_catalogue service_catalogue_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_catalogue
    ADD CONSTRAINT service_catalogue_pkey PRIMARY KEY (id);


--
-- TOC entry 4519 (class 2606 OID 42422)
-- Name: service_catalogue service_catalogue_service_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_catalogue
    ADD CONSTRAINT service_catalogue_service_code_key UNIQUE (service_code);


--
-- TOC entry 4573 (class 2606 OID 43096)
-- Name: sms_notifications sms_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sms_notifications
    ADD CONSTRAINT sms_notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 4513 (class 2606 OID 42376)
-- Name: stock_items stock_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_items
    ADD CONSTRAINT stock_items_pkey PRIMARY KEY (id);


--
-- TOC entry 4511 (class 2606 OID 42360)
-- Name: stock_locations stock_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_pkey PRIMARY KEY (id);


--
-- TOC entry 4515 (class 2606 OID 42395)
-- Name: stock_transactions stock_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transactions
    ADD CONSTRAINT stock_transactions_pkey PRIMARY KEY (id);


--
-- TOC entry 4598 (class 2606 OID 43289)
-- Name: sync_devices_deprecated sync_devices_device_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sync_devices_deprecated
    ADD CONSTRAINT sync_devices_device_id_key UNIQUE (device_id);


--
-- TOC entry 4600 (class 2606 OID 43287)
-- Name: sync_devices_deprecated sync_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sync_devices_deprecated
    ADD CONSTRAINT sync_devices_pkey PRIMARY KEY (id);


--
-- TOC entry 4596 (class 2606 OID 43273)
-- Name: sync_queue_deprecated sync_queue_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sync_queue_deprecated
    ADD CONSTRAINT sync_queue_pkey PRIMARY KEY (id);


--
-- TOC entry 4592 (class 2606 OID 43257)
-- Name: system_config system_config_key_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_config
    ADD CONSTRAINT system_config_key_key UNIQUE (key);


--
-- TOC entry 4594 (class 2606 OID 43255)
-- Name: system_config system_config_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_config
    ADD CONSTRAINT system_config_pkey PRIMARY KEY (id);


--
-- TOC entry 4575 (class 2606 OID 43117)
-- Name: teaching_cases teaching_cases_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.teaching_cases
    ADD CONSTRAINT teaching_cases_pkey PRIMARY KEY (id);


--
-- TOC entry 4555 (class 2606 OID 42836)
-- Name: theatre_bookings theatre_bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_pkey PRIMARY KEY (id);


--
-- TOC entry 4549 (class 2606 OID 42745)
-- Name: transfusion_records transfusion_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transfusion_records
    ADD CONSTRAINT transfusion_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4426 (class 2606 OID 41369)
-- Name: user_departments user_departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_departments
    ADD CONSTRAINT user_departments_pkey PRIMARY KEY (id);


--
-- TOC entry 4428 (class 2606 OID 41371)
-- Name: user_departments user_departments_user_id_department_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_departments
    ADD CONSTRAINT user_departments_user_id_department_id_key UNIQUE (user_id, department_id);


--
-- TOC entry 4567 (class 2606 OID 43020)
-- Name: vaccines vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT vaccines_pkey PRIMARY KEY (id);


--
-- TOC entry 4463 (class 2606 OID 41710)
-- Name: vitals vitals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vitals
    ADD CONSTRAINT vitals_pkey PRIMARY KEY (id);


--
-- TOC entry 4469 (class 2606 OID 41804)
-- Name: ward_transfers ward_transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_pkey PRIMARY KEY (id);


--
-- TOC entry 4416 (class 2606 OID 41318)
-- Name: wards wards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT wards_pkey PRIMARY KEY (id);


--
-- TOC entry 4479 (class 2606 OID 41956)
-- Name: wound_care_records wound_care_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wound_care_records
    ADD CONSTRAINT wound_care_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4603 (class 1259 OID 43880)
-- Name: idx_applied_mutations_entity; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_applied_mutations_entity ON public.applied_mutations USING btree (entity_type, entity_id);


--
-- TOC entry 4582 (class 1259 OID 43188)
-- Name: idx_audit_action; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_action ON public.audit_logs USING btree (action, created_at DESC);


--
-- TOC entry 4583 (class 1259 OID 43187)
-- Name: idx_audit_record; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_record ON public.audit_logs USING btree (table_name, record_id);


--
-- TOC entry 4584 (class 1259 OID 43186)
-- Name: idx_audit_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_user ON public.audit_logs USING btree (user_id, created_at DESC);


--
-- TOC entry 4449 (class 1259 OID 41574)
-- Name: idx_encounters_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_encounters_date ON public.encounters USING btree (visit_date);


--
-- TOC entry 4450 (class 1259 OID 41573)
-- Name: idx_encounters_patient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_encounters_patient ON public.encounters USING btree (patient_id);


--
-- TOC entry 4431 (class 1259 OID 41427)
-- Name: idx_patients_hospital_no; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_patients_hospital_no ON public.patients USING btree (hospital_no);


--
-- TOC entry 4432 (class 1259 OID 41428)
-- Name: idx_patients_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_patients_name ON public.patients USING gin (to_tsvector('simple'::regconfig, ((first_name || ' '::text) || last_name)));


--
-- TOC entry 4433 (class 1259 OID 41429)
-- Name: idx_patients_national_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_patients_national_id ON public.patients USING btree (national_id);


--
-- TOC entry 4434 (class 1259 OID 41430)
-- Name: idx_patients_phone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_patients_phone ON public.patients USING btree (phone);


--
-- TOC entry 4461 (class 1259 OID 41726)
-- Name: idx_vitals_patient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vitals_patient ON public.vitals USING btree (patient_id, recorded_at DESC);


--
-- TOC entry 4837 (class 2620 OID 43307)
-- Name: clinical_notes audit_clinical_notes; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_clinical_notes AFTER INSERT OR DELETE OR UPDATE ON public.clinical_notes FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4838 (class 2620 OID 43310)
-- Name: diagnoses audit_diagnoses; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_diagnoses AFTER INSERT OR DELETE OR UPDATE ON public.diagnoses FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4846 (class 2620 OID 43309)
-- Name: dispense_records audit_dispense_records; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_dispense_records AFTER INSERT OR DELETE OR UPDATE ON public.dispense_records FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4847 (class 2620 OID 43312)
-- Name: invoices audit_invoices; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_invoices AFTER INSERT OR DELETE OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4843 (class 2620 OID 43311)
-- Name: lab_results audit_lab_results; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_lab_results AFTER INSERT OR DELETE OR UPDATE ON public.lab_results FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4831 (class 2620 OID 43306)
-- Name: patients audit_patients; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_patients AFTER INSERT OR DELETE OR UPDATE ON public.patients FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4851 (class 2620 OID 43313)
-- Name: payments audit_payments; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_payments AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4845 (class 2620 OID 43308)
-- Name: prescriptions audit_prescriptions; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER audit_prescriptions AFTER INSERT OR DELETE OR UPDATE ON public.prescriptions FOR EACH ROW EXECUTE FUNCTION public.fn_audit_trigger();


--
-- TOC entry 4840 (class 2620 OID 43326)
-- Name: admissions trg_admissions_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_admissions_updated BEFORE UPDATE ON public.admissions FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4834 (class 2620 OID 43867)
-- Name: appointments trg_appointments_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_appointments_updated BEFORE UPDATE ON public.appointments FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- ADDED (see migrations/2026071601_emergency_offline_sync.sql)
-- Name: emergency_registrations trg_emergency_registrations_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_emergency_registrations_updated BEFORE UPDATE ON public.emergency_registrations FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- ADDED (see migrations/2026072001_icu_offline_sync.sql)
-- Name: icu_admissions/icu_observations/infusion_records triggers
--

CREATE TRIGGER trg_icu_admissions_updated BEFORE UPDATE ON public.icu_admissions FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();
CREATE TRIGGER trg_icu_observations_updated BEFORE UPDATE ON public.icu_observations FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();
CREATE TRIGGER trg_infusion_records_updated BEFORE UPDATE ON public.infusion_records FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4841 (class 2620 OID 43321)
-- Name: admissions trg_bed_status; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_bed_status AFTER INSERT OR UPDATE ON public.admissions FOR EACH ROW EXECUTE FUNCTION public.fn_bed_status_on_admission();


--
-- TOC entry 4842 (class 2620 OID 43329)
-- Name: care_plans trg_care_plans_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_care_plans_updated BEFORE UPDATE ON public.care_plans FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4844 (class 2620 OID 43315)
-- Name: lab_results trg_critical_lab_alert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_critical_lab_alert AFTER INSERT OR UPDATE ON public.lab_results FOR EACH ROW EXECUTE FUNCTION public.fn_critical_lab_alert();


--
-- TOC entry 4836 (class 2620 OID 43327)
-- Name: encounters trg_encounters_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_encounters_updated BEFORE UPDATE ON public.encounters FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4839 (class 2620 OID 43317)
-- Name: vitals trg_ews_alert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_ews_alert AFTER INSERT ON public.vitals FOR EACH ROW EXECUTE FUNCTION public.fn_ews_alert();


--
-- TOC entry 4832 (class 2620 OID 43301)
-- Name: patients trg_hospital_no; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_hospital_no BEFORE INSERT ON public.patients FOR EACH ROW WHEN ((new.hospital_no IS NULL)) EXECUTE FUNCTION public.generate_hospital_no();


--
-- TOC entry 4848 (class 2620 OID 43304)
-- Name: invoices trg_invoice_no; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_invoice_no BEFORE INSERT ON public.invoices FOR EACH ROW WHEN ((new.invoice_no IS NULL)) EXECUTE FUNCTION public.generate_invoice_no();


--
-- TOC entry 4852 (class 2620 OID 43323)
-- Name: payments trg_invoice_payment_status; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_invoice_payment_status AFTER INSERT ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_update_invoice_payment_status();


--
-- TOC entry 4850 (class 2620 OID 43319)
-- Name: invoice_items trg_invoice_total; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_invoice_total AFTER INSERT OR DELETE OR UPDATE ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION public.fn_update_invoice_total();


--
-- TOC entry 4849 (class 2620 OID 43328)
-- Name: invoices trg_invoices_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_invoices_updated BEFORE UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4833 (class 2620 OID 43325)
-- Name: patients trg_patients_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_patients_updated BEFORE UPDATE ON public.patients FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4835 (class 2620 OID 43868)
-- Name: queue_entries trg_queue_entries_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_queue_entries_updated BEFORE UPDATE ON public.queue_entries FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();


--
-- TOC entry 4653 (class 2606 OID 41791)
-- Name: admissions admissions_admitting_clinician_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_admitting_clinician_id_fkey FOREIGN KEY (admitting_clinician_id) REFERENCES public.profiles(id);


--
-- TOC entry 4654 (class 2606 OID 41786)
-- Name: admissions admissions_bed_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_bed_id_fkey FOREIGN KEY (bed_id) REFERENCES public.beds(id);


--
-- TOC entry 4655 (class 2606 OID 41776)
-- Name: admissions admissions_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4656 (class 2606 OID 41771)
-- Name: admissions admissions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4657 (class 2606 OID 41781)
-- Name: admissions admissions_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.admissions
    ADD CONSTRAINT admissions_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- TOC entry 4807 (class 2606 OID 43077)
-- Name: alerts alerts_acknowledged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_acknowledged_by_fkey FOREIGN KEY (acknowledged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4808 (class 2606 OID 43067)
-- Name: alerts alerts_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4809 (class 2606 OID 43082)
-- Name: alerts alerts_escalated_to_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_escalated_to_fkey FOREIGN KEY (escalated_to) REFERENCES public.profiles(id);


--
-- TOC entry 4810 (class 2606 OID 43062)
-- Name: alerts alerts_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4811 (class 2606 OID 43072)
-- Name: alerts alerts_triggered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_triggered_by_fkey FOREIGN KEY (triggered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4634 (class 2606 OID 41605)
-- Name: allergies allergies_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.allergies
    ADD CONSTRAINT allergies_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4635 (class 2606 OID 41610)
-- Name: allergies allergies_reported_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.allergies
    ADD CONSTRAINT allergies_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES public.profiles(id);


--
-- TOC entry 4791 (class 2606 OID 42921)
-- Name: anaesthesia_records anaesthesia_records_anaesthetist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anaesthesia_records
    ADD CONSTRAINT anaesthesia_records_anaesthetist_id_fkey FOREIGN KEY (anaesthetist_id) REFERENCES public.profiles(id);


--
-- TOC entry 4792 (class 2606 OID 42911)
-- Name: anaesthesia_records anaesthesia_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anaesthesia_records
    ADD CONSTRAINT anaesthesia_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4793 (class 2606 OID 42916)
-- Name: anaesthesia_records anaesthesia_records_theatre_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anaesthesia_records
    ADD CONSTRAINT anaesthesia_records_theatre_booking_id_fkey FOREIGN KEY (theatre_booking_id) REFERENCES public.theatre_bookings(id);


--
-- TOC entry 4794 (class 2606 OID 42948)
-- Name: antenatal_records antenatal_records_booked_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antenatal_records
    ADD CONSTRAINT antenatal_records_booked_by_fkey FOREIGN KEY (booked_by) REFERENCES public.profiles(id);


--
-- TOC entry 4795 (class 2606 OID 42943)
-- Name: antenatal_records antenatal_records_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antenatal_records
    ADD CONSTRAINT antenatal_records_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4796 (class 2606 OID 42938)
-- Name: antenatal_records antenatal_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antenatal_records
    ADD CONSTRAINT antenatal_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4777 (class 2606 OID 42806)
-- Name: antimicrobial_reviews antimicrobial_reviews_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antimicrobial_reviews
    ADD CONSTRAINT antimicrobial_reviews_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4778 (class 2606 OID 42811)
-- Name: antimicrobial_reviews antimicrobial_reviews_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antimicrobial_reviews
    ADD CONSTRAINT antimicrobial_reviews_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.prescriptions(id);


--
-- TOC entry 4779 (class 2606 OID 42816)
-- Name: antimicrobial_reviews antimicrobial_reviews_reviewed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.antimicrobial_reviews
    ADD CONSTRAINT antimicrobial_reviews_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4620 (class 2606 OID 41504)
-- Name: appointments appointments_booked_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_booked_by_fkey FOREIGN KEY (booked_by) REFERENCES public.profiles(id);


--
-- TOC entry 4621 (class 2606 OID 41494)
-- Name: appointments appointments_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4622 (class 2606 OID 41489)
-- Name: appointments appointments_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4623 (class 2606 OID 41499)
-- Name: appointments appointments_provider_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES public.profiles(id);


--
-- TOC entry 4821 (class 2606 OID 43181)
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);


--
-- TOC entry 4606 (class 2606 OID 41334)
-- Name: beds beds_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beds
    ADD CONSTRAINT beds_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- TOC entry 4767 (class 2606 OID 42727)
-- Name: blood_requests blood_requests_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.blood_requests
    ADD CONSTRAINT blood_requests_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4768 (class 2606 OID 42722)
-- Name: blood_requests blood_requests_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.blood_requests
    ADD CONSTRAINT blood_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4769 (class 2606 OID 42732)
-- Name: blood_requests blood_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.blood_requests
    ADD CONSTRAINT blood_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.profiles(id);


--
-- TOC entry 4675 (class 2606 OID 41938)
-- Name: care_plans care_plans_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.care_plans
    ADD CONSTRAINT care_plans_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4676 (class 2606 OID 41943)
-- Name: care_plans care_plans_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.care_plans
    ADD CONSTRAINT care_plans_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);


--
-- TOC entry 4677 (class 2606 OID 41933)
-- Name: care_plans care_plans_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.care_plans
    ADD CONSTRAINT care_plans_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4638 (class 2606 OID 41665)
-- Name: clinical_notes clinical_notes_amended_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_amended_by_fkey FOREIGN KEY (amended_by) REFERENCES public.profiles(id);


--
-- TOC entry 4639 (class 2606 OID 41655)
-- Name: clinical_notes clinical_notes_authored_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_authored_by_fkey FOREIGN KEY (authored_by) REFERENCES public.profiles(id);


--
-- TOC entry 4640 (class 2606 OID 41660)
-- Name: clinical_notes clinical_notes_co_signed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_co_signed_by_fkey FOREIGN KEY (co_signed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4641 (class 2606 OID 41645)
-- Name: clinical_notes clinical_notes_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4642 (class 2606 OID 41650)
-- Name: clinical_notes clinical_notes_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4636 (class 2606 OID 41625)
-- Name: current_medications current_medications_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.current_medications
    ADD CONSTRAINT current_medications_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4637 (class 2606 OID 41630)
-- Name: current_medications current_medications_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.current_medications
    ADD CONSTRAINT current_medications_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4797 (class 2606 OID 42977)
-- Name: delivery_records delivery_records_birth_attendant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_records
    ADD CONSTRAINT delivery_records_birth_attendant_id_fkey FOREIGN KEY (birth_attendant_id) REFERENCES public.profiles(id);


--
-- TOC entry 4798 (class 2606 OID 42972)
-- Name: delivery_records delivery_records_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_records
    ADD CONSTRAINT delivery_records_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4799 (class 2606 OID 42967)
-- Name: delivery_records delivery_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.delivery_records
    ADD CONSTRAINT delivery_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4604 (class 2606 OID 41303)
-- Name: departments departments_facility_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_facility_id_fkey FOREIGN KEY (facility_id) REFERENCES public.facilities(id);


--
-- TOC entry 4643 (class 2606 OID 41682)
-- Name: diagnoses diagnoses_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT diagnoses_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4644 (class 2606 OID 41687)
-- Name: diagnoses diagnoses_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT diagnoses_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4645 (class 2606 OID 41692)
-- Name: diagnoses diagnoses_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT diagnoses_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4744 (class 2606 OID 42532)
-- Name: dialysis_patients dialysis_patients_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_patients
    ADD CONSTRAINT dialysis_patients_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4745 (class 2606 OID 42537)
-- Name: dialysis_patients dialysis_patients_registered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_patients
    ADD CONSTRAINT dialysis_patients_registered_by_fkey FOREIGN KEY (registered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4746 (class 2606 OID 42552)
-- Name: dialysis_prescriptions dialysis_prescriptions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_prescriptions
    ADD CONSTRAINT dialysis_prescriptions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4747 (class 2606 OID 42557)
-- Name: dialysis_prescriptions dialysis_prescriptions_prescribed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_prescriptions
    ADD CONSTRAINT dialysis_prescriptions_prescribed_by_fkey FOREIGN KEY (prescribed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4748 (class 2606 OID 42583)
-- Name: dialysis_sessions dialysis_sessions_nurse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_sessions
    ADD CONSTRAINT dialysis_sessions_nurse_id_fkey FOREIGN KEY (nurse_id) REFERENCES public.profiles(id);


--
-- TOC entry 4749 (class 2606 OID 42573)
-- Name: dialysis_sessions dialysis_sessions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_sessions
    ADD CONSTRAINT dialysis_sessions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4750 (class 2606 OID 42578)
-- Name: dialysis_sessions dialysis_sessions_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dialysis_sessions
    ADD CONSTRAINT dialysis_sessions_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.dialysis_prescriptions(id);


--
-- TOC entry 4761 (class 2606 OID 42691)
-- Name: discharge_summaries discharge_summaries_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4762 (class 2606 OID 42701)
-- Name: discharge_summaries discharge_summaries_authored_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_authored_by_fkey FOREIGN KEY (authored_by) REFERENCES public.profiles(id);


--
-- TOC entry 4763 (class 2606 OID 42706)
-- Name: discharge_summaries discharge_summaries_co_signed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_co_signed_by_fkey FOREIGN KEY (co_signed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4764 (class 2606 OID 42686)
-- Name: discharge_summaries discharge_summaries_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4765 (class 2606 OID 42696)
-- Name: discharge_summaries discharge_summaries_follow_up_department_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_follow_up_department_fkey FOREIGN KEY (follow_up_department) REFERENCES public.departments(id);


--
-- TOC entry 4766 (class 2606 OID 42681)
-- Name: discharge_summaries discharge_summaries_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.discharge_summaries
    ADD CONSTRAINT discharge_summaries_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4718 (class 2606 OID 42313)
-- Name: dispense_records dispense_records_dispensed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dispense_records
    ADD CONSTRAINT dispense_records_dispensed_by_fkey FOREIGN KEY (dispensed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4719 (class 2606 OID 42308)
-- Name: dispense_records dispense_records_drug_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dispense_records
    ADD CONSTRAINT dispense_records_drug_id_fkey FOREIGN KEY (drug_id) REFERENCES public.drug_catalogue(id);


--
-- TOC entry 4720 (class 2606 OID 42303)
-- Name: dispense_records dispense_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dispense_records
    ADD CONSTRAINT dispense_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4721 (class 2606 OID 42298)
-- Name: dispense_records dispense_records_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dispense_records
    ADD CONSTRAINT dispense_records_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.prescriptions(id);


--
-- TOC entry 4826 (class 2606 OID 43237)
-- Name: downtime_logs downtime_logs_reported_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES public.profiles(id);


--
-- TOC entry 4827 (class 2606 OID 43242)
-- Name: downtime_logs downtime_logs_resolved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES public.profiles(id);


--
-- TOC entry 4711 (class 2606 OID 42235)
-- Name: drug_interactions drug_interactions_drug_a_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_interactions
    ADD CONSTRAINT drug_interactions_drug_a_id_fkey FOREIGN KEY (drug_a_id) REFERENCES public.drug_catalogue(id);


--
-- TOC entry 4712 (class 2606 OID 42240)
-- Name: drug_interactions drug_interactions_drug_b_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drug_interactions
    ADD CONSTRAINT drug_interactions_drug_b_id_fkey FOREIGN KEY (drug_b_id) REFERENCES public.drug_catalogue(id);


--
-- TOC entry 4681 (class 2606 OID 41988)
-- Name: emergency_registrations emergency_registrations_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emergency_registrations
    ADD CONSTRAINT emergency_registrations_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4682 (class 2606 OID 41983)
-- Name: emergency_registrations emergency_registrations_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emergency_registrations
    ADD CONSTRAINT emergency_registrations_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4683 (class 2606 OID 41993)
-- Name: emergency_registrations emergency_registrations_triaged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emergency_registrations
    ADD CONSTRAINT emergency_registrations_triaged_by_fkey FOREIGN KEY (triaged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4628 (class 2606 OID 41558)
-- Name: encounters encounters_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.encounters
    ADD CONSTRAINT encounters_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4629 (class 2606 OID 41553)
-- Name: encounters encounters_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.encounters
    ADD CONSTRAINT encounters_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4630 (class 2606 OID 41563)
-- Name: encounters encounters_primary_clinician_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.encounters
    ADD CONSTRAINT encounters_primary_clinician_id_fkey FOREIGN KEY (primary_clinician_id) REFERENCES public.profiles(id);


--
-- TOC entry 4631 (class 2606 OID 41568)
-- Name: encounters encounters_referred_to_dept_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.encounters
    ADD CONSTRAINT encounters_referred_to_dept_fkey FOREIGN KEY (referred_to_dept) REFERENCES public.departments(id);


--
-- TOC entry 4665 (class 2606 OID 41851)
-- Name: fluid_balance fluid_balance_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fluid_balance
    ADD CONSTRAINT fluid_balance_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4666 (class 2606 OID 41856)
-- Name: fluid_balance fluid_balance_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fluid_balance
    ADD CONSTRAINT fluid_balance_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4667 (class 2606 OID 41861)
-- Name: fluid_balance fluid_balance_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fluid_balance
    ADD CONSTRAINT fluid_balance_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4751 (class 2606 OID 42608)
-- Name: icu_admissions icu_admissions_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_admissions
    ADD CONSTRAINT icu_admissions_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4752 (class 2606 OID 42613)
-- Name: icu_admissions icu_admissions_admitted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_admissions
    ADD CONSTRAINT icu_admissions_admitted_by_fkey FOREIGN KEY (admitted_by) REFERENCES public.profiles(id);


--
-- TOC entry 4753 (class 2606 OID 42603)
-- Name: icu_admissions icu_admissions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_admissions
    ADD CONSTRAINT icu_admissions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4754 (class 2606 OID 42633)
-- Name: icu_observations icu_observations_icu_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_observations
    ADD CONSTRAINT icu_observations_icu_admission_id_fkey FOREIGN KEY (icu_admission_id) REFERENCES public.icu_admissions(id);


--
-- TOC entry 4755 (class 2606 OID 42628)
-- Name: icu_observations icu_observations_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_observations
    ADD CONSTRAINT icu_observations_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4756 (class 2606 OID 42638)
-- Name: icu_observations icu_observations_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icu_observations
    ADD CONSTRAINT icu_observations_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4704 (class 2606 OID 42203)
-- Name: imaging_requests imaging_requests_critical_notified_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_critical_notified_by_fkey FOREIGN KEY (critical_notified_by) REFERENCES public.profiles(id);


--
-- TOC entry 4705 (class 2606 OID 42178)
-- Name: imaging_requests imaging_requests_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4706 (class 2606 OID 42188)
-- Name: imaging_requests imaging_requests_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- TOC entry 4707 (class 2606 OID 42183)
-- Name: imaging_requests imaging_requests_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4708 (class 2606 OID 42193)
-- Name: imaging_requests imaging_requests_radiographer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_radiographer_id_fkey FOREIGN KEY (radiographer_id) REFERENCES public.profiles(id);


--
-- TOC entry 4709 (class 2606 OID 42198)
-- Name: imaging_requests imaging_requests_reporting_radiologist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_reporting_radiologist_id_fkey FOREIGN KEY (reporting_radiologist_id) REFERENCES public.profiles(id);


--
-- TOC entry 4710 (class 2606 OID 42208)
-- Name: imaging_requests imaging_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.imaging_requests
    ADD CONSTRAINT imaging_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.profiles(id);


--
-- TOC entry 4803 (class 2606 OID 43036)
-- Name: immunization_records immunization_records_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.immunization_records
    ADD CONSTRAINT immunization_records_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4804 (class 2606 OID 43046)
-- Name: immunization_records immunization_records_given_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.immunization_records
    ADD CONSTRAINT immunization_records_given_by_fkey FOREIGN KEY (given_by) REFERENCES public.profiles(id);


--
-- TOC entry 4805 (class 2606 OID 43031)
-- Name: immunization_records immunization_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.immunization_records
    ADD CONSTRAINT immunization_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4806 (class 2606 OID 43041)
-- Name: immunization_records immunization_records_vaccine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.immunization_records
    ADD CONSTRAINT immunization_records_vaccine_id_fkey FOREIGN KEY (vaccine_id) REFERENCES public.vaccines(id);


--
-- TOC entry 4822 (class 2606 OID 43213)
-- Name: incidents incidents_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4823 (class 2606 OID 43208)
-- Name: incidents incidents_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4824 (class 2606 OID 43218)
-- Name: incidents incidents_reported_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES public.profiles(id);


--
-- TOC entry 4825 (class 2606 OID 43223)
-- Name: incidents incidents_reviewed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4774 (class 2606 OID 42784)
-- Name: infection_records infection_records_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infection_records
    ADD CONSTRAINT infection_records_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4775 (class 2606 OID 42779)
-- Name: infection_records infection_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infection_records
    ADD CONSTRAINT infection_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4776 (class 2606 OID 42789)
-- Name: infection_records infection_records_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infection_records
    ADD CONSTRAINT infection_records_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4757 (class 2606 OID 42656)
-- Name: infusion_records infusion_records_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infusion_records
    ADD CONSTRAINT infusion_records_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4758 (class 2606 OID 42651)
-- Name: infusion_records infusion_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infusion_records
    ADD CONSTRAINT infusion_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4759 (class 2606 OID 42661)
-- Name: infusion_records infusion_records_started_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infusion_records
    ADD CONSTRAINT infusion_records_started_by_fkey FOREIGN KEY (started_by) REFERENCES public.profiles(id);


--
-- TOC entry 4760 (class 2606 OID 42666)
-- Name: infusion_records infusion_records_stopped_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.infusion_records
    ADD CONSTRAINT infusion_records_stopped_by_fkey FOREIGN KEY (stopped_by) REFERENCES public.profiles(id);


--
-- TOC entry 4739 (class 2606 OID 42483)
-- Name: invoice_items invoice_items_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- TOC entry 4740 (class 2606 OID 42488)
-- Name: invoice_items invoice_items_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.service_catalogue(id);


--
-- TOC entry 4734 (class 2606 OID 42459)
-- Name: invoices invoices_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4735 (class 2606 OID 42469)
-- Name: invoices invoices_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);


--
-- TOC entry 4736 (class 2606 OID 42454)
-- Name: invoices invoices_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4737 (class 2606 OID 42449)
-- Name: invoices invoices_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4738 (class 2606 OID 42464)
-- Name: invoices invoices_waiver_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_waiver_approved_by_fkey FOREIGN KEY (waiver_approved_by) REFERENCES public.profiles(id);


--
-- TOC entry 4689 (class 2606 OID 42068)
-- Name: lab_orders lab_orders_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4690 (class 2606 OID 42078)
-- Name: lab_orders lab_orders_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- TOC entry 4691 (class 2606 OID 42088)
-- Name: lab_orders lab_orders_ordered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_ordered_by_fkey FOREIGN KEY (ordered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4692 (class 2606 OID 42083)
-- Name: lab_orders lab_orders_panel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_panel_id_fkey FOREIGN KEY (panel_id) REFERENCES public.lab_panels(id);


--
-- TOC entry 4693 (class 2606 OID 42073)
-- Name: lab_orders lab_orders_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4694 (class 2606 OID 42093)
-- Name: lab_orders lab_orders_specimen_collected_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_specimen_collected_by_fkey FOREIGN KEY (specimen_collected_by) REFERENCES public.profiles(id);


--
-- TOC entry 4695 (class 2606 OID 42098)
-- Name: lab_orders lab_orders_specimen_received_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_specimen_received_by_fkey FOREIGN KEY (specimen_received_by) REFERENCES public.profiles(id);


--
-- TOC entry 4687 (class 2606 OID 42034)
-- Name: lab_panels lab_panels_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_panels
    ADD CONSTRAINT lab_panels_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4702 (class 2606 OID 42154)
-- Name: lab_qc_records lab_qc_records_panel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_qc_records
    ADD CONSTRAINT lab_qc_records_panel_id_fkey FOREIGN KEY (panel_id) REFERENCES public.lab_panels(id);


--
-- TOC entry 4703 (class 2606 OID 42159)
-- Name: lab_qc_records lab_qc_records_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_qc_records
    ADD CONSTRAINT lab_qc_records_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4696 (class 2606 OID 42140)
-- Name: lab_results lab_results_acknowledged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_acknowledged_by_fkey FOREIGN KEY (acknowledged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4697 (class 2606 OID 42115)
-- Name: lab_results lab_results_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.lab_orders(id);


--
-- TOC entry 4698 (class 2606 OID 42120)
-- Name: lab_results lab_results_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4699 (class 2606 OID 42130)
-- Name: lab_results lab_results_resulted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_resulted_by_fkey FOREIGN KEY (resulted_by) REFERENCES public.profiles(id);


--
-- TOC entry 4700 (class 2606 OID 42125)
-- Name: lab_results lab_results_test_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_test_id_fkey FOREIGN KEY (test_id) REFERENCES public.lab_tests(id);


--
-- TOC entry 4701 (class 2606 OID 42135)
-- Name: lab_results lab_results_verified_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES public.profiles(id);


--
-- TOC entry 4688 (class 2606 OID 42048)
-- Name: lab_tests lab_tests_panel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT lab_tests_panel_id_fkey FOREIGN KEY (panel_id) REFERENCES public.lab_panels(id);


--
-- TOC entry 4722 (class 2606 OID 42342)
-- Name: medication_administration_records medication_administration_records_administered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_administered_by_fkey FOREIGN KEY (administered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4723 (class 2606 OID 42332)
-- Name: medication_administration_records medication_administration_records_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4724 (class 2606 OID 42327)
-- Name: medication_administration_records medication_administration_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4725 (class 2606 OID 42337)
-- Name: medication_administration_records medication_administration_records_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.prescriptions(id);


--
-- TOC entry 4726 (class 2606 OID 42347)
-- Name: medication_administration_records medication_administration_records_witness_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_administration_records
    ADD CONSTRAINT medication_administration_records_witness_id_fkey FOREIGN KEY (witness_id) REFERENCES public.profiles(id);


--
-- TOC entry 4800 (class 2606 OID 42996)
-- Name: neonatal_records neonatal_records_delivery_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neonatal_records
    ADD CONSTRAINT neonatal_records_delivery_id_fkey FOREIGN KEY (delivery_id) REFERENCES public.delivery_records(id);


--
-- TOC entry 4801 (class 2606 OID 43001)
-- Name: neonatal_records neonatal_records_mother_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neonatal_records
    ADD CONSTRAINT neonatal_records_mother_patient_id_fkey FOREIGN KEY (mother_patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4802 (class 2606 OID 43006)
-- Name: neonatal_records neonatal_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neonatal_records
    ADD CONSTRAINT neonatal_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4671 (class 2606 OID 41911)
-- Name: nursing_assessments nursing_assessments_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_assessments
    ADD CONSTRAINT nursing_assessments_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4672 (class 2606 OID 41916)
-- Name: nursing_assessments nursing_assessments_assessed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_assessments
    ADD CONSTRAINT nursing_assessments_assessed_by_fkey FOREIGN KEY (assessed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4673 (class 2606 OID 41906)
-- Name: nursing_assessments nursing_assessments_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_assessments
    ADD CONSTRAINT nursing_assessments_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4674 (class 2606 OID 41901)
-- Name: nursing_assessments nursing_assessments_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_assessments
    ADD CONSTRAINT nursing_assessments_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4668 (class 2606 OID 41886)
-- Name: nursing_handovers nursing_handovers_incoming_nurse_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_handovers
    ADD CONSTRAINT nursing_handovers_incoming_nurse_fkey FOREIGN KEY (incoming_nurse) REFERENCES public.profiles(id);


--
-- TOC entry 4669 (class 2606 OID 41881)
-- Name: nursing_handovers nursing_handovers_outgoing_nurse_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_handovers
    ADD CONSTRAINT nursing_handovers_outgoing_nurse_fkey FOREIGN KEY (outgoing_nurse) REFERENCES public.profiles(id);


--
-- TOC entry 4670 (class 2606 OID 41876)
-- Name: nursing_handovers nursing_handovers_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nursing_handovers
    ADD CONSTRAINT nursing_handovers_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- TOC entry 4649 (class 2606 OID 41753)
-- Name: orders orders_acknowledged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_acknowledged_by_fkey FOREIGN KEY (acknowledged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4650 (class 2606 OID 41738)
-- Name: orders orders_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4651 (class 2606 OID 41748)
-- Name: orders orders_ordered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_ordered_by_fkey FOREIGN KEY (ordered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4652 (class 2606 OID 41743)
-- Name: orders orders_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4615 (class 2606 OID 41441)
-- Name: patient_consents patient_consents_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT patient_consents_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4616 (class 2606 OID 41446)
-- Name: patient_consents patient_consents_witnessed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT patient_consents_witnessed_by_fkey FOREIGN KEY (witnessed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4632 (class 2606 OID 41585)
-- Name: patient_histories patient_histories_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_histories
    ADD CONSTRAINT patient_histories_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4633 (class 2606 OID 41590)
-- Name: patient_histories patient_histories_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_histories
    ADD CONSTRAINT patient_histories_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4617 (class 2606 OID 41470)
-- Name: patient_merge_log patient_merge_log_merged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_merge_log
    ADD CONSTRAINT patient_merge_log_merged_by_fkey FOREIGN KEY (merged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4618 (class 2606 OID 41460)
-- Name: patient_merge_log patient_merge_log_source_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_merge_log
    ADD CONSTRAINT patient_merge_log_source_patient_id_fkey FOREIGN KEY (source_patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4619 (class 2606 OID 41465)
-- Name: patient_merge_log patient_merge_log_target_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_merge_log
    ADD CONSTRAINT patient_merge_log_target_patient_id_fkey FOREIGN KEY (target_patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4613 (class 2606 OID 41417)
-- Name: patients patients_merged_into_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_merged_into_fkey FOREIGN KEY (merged_into) REFERENCES public.patients(id);


--
-- TOC entry 4614 (class 2606 OID 41422)
-- Name: patients patients_registered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_registered_by_fkey FOREIGN KEY (registered_by) REFERENCES public.profiles(id);


--
-- TOC entry 4741 (class 2606 OID 42504)
-- Name: payments payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- TOC entry 4742 (class 2606 OID 42509)
-- Name: payments payments_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4743 (class 2606 OID 42514)
-- Name: payments payments_received_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_received_by_fkey FOREIGN KEY (received_by) REFERENCES public.profiles(id);


--
-- TOC entry 4713 (class 2606 OID 42277)
-- Name: prescriptions prescriptions_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.profiles(id);


--
-- TOC entry 4714 (class 2606 OID 42272)
-- Name: prescriptions prescriptions_drug_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_drug_id_fkey FOREIGN KEY (drug_id) REFERENCES public.drug_catalogue(id);


--
-- TOC entry 4715 (class 2606 OID 42262)
-- Name: prescriptions prescriptions_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4716 (class 2606 OID 42267)
-- Name: prescriptions prescriptions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4717 (class 2606 OID 42282)
-- Name: prescriptions prescriptions_prescribed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_prescribed_by_fkey FOREIGN KEY (prescribed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4786 (class 2606 OID 42896)
-- Name: procedure_notes procedure_notes_anaesthetist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_anaesthetist_id_fkey FOREIGN KEY (anaesthetist_id) REFERENCES public.profiles(id);


--
-- TOC entry 4787 (class 2606 OID 42881)
-- Name: procedure_notes procedure_notes_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4788 (class 2606 OID 42876)
-- Name: procedure_notes procedure_notes_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4789 (class 2606 OID 42891)
-- Name: procedure_notes procedure_notes_surgeon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_surgeon_id_fkey FOREIGN KEY (surgeon_id) REFERENCES public.profiles(id);


--
-- TOC entry 4790 (class 2606 OID 42886)
-- Name: procedure_notes procedure_notes_theatre_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.procedure_notes
    ADD CONSTRAINT procedure_notes_theatre_booking_id_fkey FOREIGN KEY (theatre_booking_id) REFERENCES public.theatre_bookings(id);


--
-- TOC entry 4607 (class 2606 OID 41358)
-- Name: profiles profiles_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4608 (class 2606 OID 41353)
-- Name: profiles profiles_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- TOC entry 4611 (class 2606 OID 41395)
-- Name: provider_schedules provider_schedules_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_schedules
    ADD CONSTRAINT provider_schedules_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4612 (class 2606 OID 41390)
-- Name: provider_schedules provider_schedules_provider_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_schedules
    ADD CONSTRAINT provider_schedules_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES public.profiles(id);


--
-- TOC entry 4624 (class 2606 OID 41525)
-- Name: queue_entries queue_entries_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_entries
    ADD CONSTRAINT queue_entries_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id);


--
-- TOC entry 4625 (class 2606 OID 41530)
-- Name: queue_entries queue_entries_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_entries
    ADD CONSTRAINT queue_entries_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4626 (class 2606 OID 41520)
-- Name: queue_entries queue_entries_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_entries
    ADD CONSTRAINT queue_entries_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4627 (class 2606 OID 41535)
-- Name: queue_entries queue_entries_triaged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_entries
    ADD CONSTRAINT queue_entries_triaged_by_fkey FOREIGN KEY (triaged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4818 (class 2606 OID 43167)
-- Name: research_participants research_participants_enrolled_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.research_participants
    ADD CONSTRAINT research_participants_enrolled_by_fkey FOREIGN KEY (enrolled_by) REFERENCES public.profiles(id);


--
-- TOC entry 4819 (class 2606 OID 43157)
-- Name: research_participants research_participants_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.research_participants
    ADD CONSTRAINT research_participants_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4820 (class 2606 OID 43162)
-- Name: research_participants research_participants_study_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.research_participants
    ADD CONSTRAINT research_participants_study_id_fkey FOREIGN KEY (study_id) REFERENCES public.research_registry(id);


--
-- TOC entry 4684 (class 2606 OID 42013)
-- Name: resuscitation_records resuscitation_records_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resuscitation_records
    ADD CONSTRAINT resuscitation_records_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4685 (class 2606 OID 42018)
-- Name: resuscitation_records resuscitation_records_led_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resuscitation_records
    ADD CONSTRAINT resuscitation_records_led_by_fkey FOREIGN KEY (led_by) REFERENCES public.profiles(id);


--
-- TOC entry 4686 (class 2606 OID 42008)
-- Name: resuscitation_records resuscitation_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resuscitation_records
    ADD CONSTRAINT resuscitation_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4733 (class 2606 OID 42423)
-- Name: service_catalogue service_catalogue_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_catalogue
    ADD CONSTRAINT service_catalogue_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4812 (class 2606 OID 43102)
-- Name: sms_notifications sms_notifications_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sms_notifications
    ADD CONSTRAINT sms_notifications_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id);


--
-- TOC entry 4813 (class 2606 OID 43097)
-- Name: sms_notifications sms_notifications_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sms_notifications
    ADD CONSTRAINT sms_notifications_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4728 (class 2606 OID 42382)
-- Name: stock_items stock_items_drug_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_items
    ADD CONSTRAINT stock_items_drug_id_fkey FOREIGN KEY (drug_id) REFERENCES public.drug_catalogue(id);


--
-- TOC entry 4729 (class 2606 OID 42377)
-- Name: stock_items stock_items_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_items
    ADD CONSTRAINT stock_items_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.stock_locations(id);


--
-- TOC entry 4727 (class 2606 OID 42361)
-- Name: stock_locations stock_locations_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4730 (class 2606 OID 42396)
-- Name: stock_transactions stock_transactions_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transactions
    ADD CONSTRAINT stock_transactions_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.stock_items(id);


--
-- TOC entry 4731 (class 2606 OID 42401)
-- Name: stock_transactions stock_transactions_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transactions
    ADD CONSTRAINT stock_transactions_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.stock_locations(id);


--
-- TOC entry 4732 (class 2606 OID 42406)
-- Name: stock_transactions stock_transactions_performed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transactions
    ADD CONSTRAINT stock_transactions_performed_by_fkey FOREIGN KEY (performed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4830 (class 2606 OID 43290)
-- Name: sync_devices_deprecated sync_devices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sync_devices_deprecated
    ADD CONSTRAINT sync_devices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);


--
-- TOC entry 4829 (class 2606 OID 43274)
-- Name: sync_queue_deprecated sync_queue_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sync_queue_deprecated
    ADD CONSTRAINT sync_queue_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);


--
-- TOC entry 4828 (class 2606 OID 43258)
-- Name: system_config system_config_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_config
    ADD CONSTRAINT system_config_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.profiles(id);


--
-- TOC entry 4814 (class 2606 OID 43133)
-- Name: teaching_cases teaching_cases_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.teaching_cases
    ADD CONSTRAINT teaching_cases_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.profiles(id);


--
-- TOC entry 4815 (class 2606 OID 43118)
-- Name: teaching_cases teaching_cases_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.teaching_cases
    ADD CONSTRAINT teaching_cases_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4816 (class 2606 OID 43128)
-- Name: teaching_cases teaching_cases_flagged_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.teaching_cases
    ADD CONSTRAINT teaching_cases_flagged_by_fkey FOREIGN KEY (flagged_by) REFERENCES public.profiles(id);


--
-- TOC entry 4817 (class 2606 OID 43123)
-- Name: teaching_cases teaching_cases_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.teaching_cases
    ADD CONSTRAINT teaching_cases_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4780 (class 2606 OID 42847)
-- Name: theatre_bookings theatre_bookings_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4781 (class 2606 OID 42857)
-- Name: theatre_bookings theatre_bookings_anaesthetist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_anaesthetist_id_fkey FOREIGN KEY (anaesthetist_id) REFERENCES public.profiles(id);


--
-- TOC entry 4782 (class 2606 OID 42842)
-- Name: theatre_bookings theatre_bookings_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4783 (class 2606 OID 42837)
-- Name: theatre_bookings theatre_bookings_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4784 (class 2606 OID 42862)
-- Name: theatre_bookings theatre_bookings_scrub_nurse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_scrub_nurse_id_fkey FOREIGN KEY (scrub_nurse_id) REFERENCES public.profiles(id);


--
-- TOC entry 4785 (class 2606 OID 42852)
-- Name: theatre_bookings theatre_bookings_surgeon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.theatre_bookings
    ADD CONSTRAINT theatre_bookings_surgeon_id_fkey FOREIGN KEY (surgeon_id) REFERENCES public.profiles(id);


--
-- TOC entry 4770 (class 2606 OID 42751)
-- Name: transfusion_records transfusion_records_blood_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transfusion_records
    ADD CONSTRAINT transfusion_records_blood_request_id_fkey FOREIGN KEY (blood_request_id) REFERENCES public.blood_requests(id);


--
-- TOC entry 4771 (class 2606 OID 42746)
-- Name: transfusion_records transfusion_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transfusion_records
    ADD CONSTRAINT transfusion_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4772 (class 2606 OID 42756)
-- Name: transfusion_records transfusion_records_transfused_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transfusion_records
    ADD CONSTRAINT transfusion_records_transfused_by_fkey FOREIGN KEY (transfused_by) REFERENCES public.profiles(id);


--
-- TOC entry 4773 (class 2606 OID 42761)
-- Name: transfusion_records transfusion_records_witnessed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transfusion_records
    ADD CONSTRAINT transfusion_records_witnessed_by_fkey FOREIGN KEY (witnessed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4609 (class 2606 OID 41377)
-- Name: user_departments user_departments_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_departments
    ADD CONSTRAINT user_departments_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4610 (class 2606 OID 41372)
-- Name: user_departments user_departments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_departments
    ADD CONSTRAINT user_departments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);


--
-- TOC entry 4646 (class 2606 OID 41716)
-- Name: vitals vitals_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vitals
    ADD CONSTRAINT vitals_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounters(id);


--
-- TOC entry 4647 (class 2606 OID 41711)
-- Name: vitals vitals_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vitals
    ADD CONSTRAINT vitals_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4648 (class 2606 OID 41721)
-- Name: vitals vitals_recorded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vitals
    ADD CONSTRAINT vitals_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES public.profiles(id);


--
-- TOC entry 4658 (class 2606 OID 41805)
-- Name: ward_transfers ward_transfers_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4659 (class 2606 OID 41820)
-- Name: ward_transfers ward_transfers_from_bed_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_from_bed_id_fkey FOREIGN KEY (from_bed_id) REFERENCES public.beds(id);


--
-- TOC entry 4660 (class 2606 OID 41815)
-- Name: ward_transfers ward_transfers_from_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_from_ward_id_fkey FOREIGN KEY (from_ward_id) REFERENCES public.wards(id);


--
-- TOC entry 4661 (class 2606 OID 41810)
-- Name: ward_transfers ward_transfers_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 4662 (class 2606 OID 41830)
-- Name: ward_transfers ward_transfers_to_bed_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_to_bed_id_fkey FOREIGN KEY (to_bed_id) REFERENCES public.beds(id);


--
-- TOC entry 4663 (class 2606 OID 41825)
-- Name: ward_transfers ward_transfers_to_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_to_ward_id_fkey FOREIGN KEY (to_ward_id) REFERENCES public.wards(id);


--
-- TOC entry 4664 (class 2606 OID 41835)
-- Name: ward_transfers ward_transfers_transferred_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ward_transfers
    ADD CONSTRAINT ward_transfers_transferred_by_fkey FOREIGN KEY (transferred_by) REFERENCES public.profiles(id);


--
-- TOC entry 4605 (class 2606 OID 41319)
-- Name: wards wards_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT wards_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4678 (class 2606 OID 41962)
-- Name: wound_care_records wound_care_records_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wound_care_records
    ADD CONSTRAINT wound_care_records_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.admissions(id);


--
-- TOC entry 4679 (class 2606 OID 41967)
-- Name: wound_care_records wound_care_records_dressing_changed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wound_care_records
    ADD CONSTRAINT wound_care_records_dressing_changed_by_fkey FOREIGN KEY (dressing_changed_by) REFERENCES public.profiles(id);


--
-- TOC entry 4680 (class 2606 OID 41957)
-- Name: wound_care_records wound_care_records_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wound_care_records
    ADD CONSTRAINT wound_care_records_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- TOC entry 5007 (class 3256 OID 43298)
-- Name: audit_logs Audit log access; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY "Audit log access" ON public.audit_logs FOR SELECT USING ((auth.uid() IN ( SELECT profiles.id
   FROM public.profiles
  WHERE (profiles.role = ANY (ARRAY['super_admin'::public.user_role, 'system_admin'::public.user_role, 'medical_director'::public.user_role, 'governance_officer'::public.user_role, 'data_manager'::public.user_role])))));


--
-- TOC entry 5005 (class 3256 OID 43295)
-- Name: patients Clinicians read patients; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY "Clinicians read patients" ON public.patients FOR SELECT USING ((auth.uid() IN ( SELECT profiles.id
   FROM public.profiles
  WHERE (profiles.role = ANY (ARRAY['clinician'::public.user_role, 'nurse'::public.user_role, 'pharmacist'::public.user_role, 'lab_scientist'::public.user_role, 'radiologist'::public.user_role, 'billing_officer'::public.user_role, 'receptionist'::public.user_role, 'medical_director'::public.user_role, 'super_admin'::public.user_role, 'system_admin'::public.user_role])))));


--
-- TOC entry 5004 (class 3256 OID 43296)
-- Name: patients Only admins delete patients; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY "Only admins delete patients" ON public.patients FOR DELETE USING ((auth.uid() IN ( SELECT profiles.id
   FROM public.profiles
  WHERE (profiles.role = ANY (ARRAY['super_admin'::public.user_role, 'medical_director'::public.user_role])))));


--
-- TOC entry 5006 (class 3256 OID 43297)
-- Name: clinical_notes Students see approved teaching cases only; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY "Students see approved teaching cases only" ON public.clinical_notes FOR SELECT USING (((NOT (auth.uid() IN ( SELECT profiles.id
   FROM public.profiles
  WHERE (profiles.role = 'student'::public.user_role)))) OR (encounter_id IN ( SELECT teaching_cases.encounter_id
   FROM public.teaching_cases
  WHERE ((teaching_cases.is_approved = true) AND (teaching_cases.is_de_identified = true))))));


--
-- TOC entry 5002 (class 0 OID 43869)
-- Dependencies: 453
-- Name: applied_mutations; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.applied_mutations ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5001 (class 0 OID 41293)
-- Dependencies: 374
-- Name: departments; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5003 (class 3256 OID 43333)
-- Name: profiles profiles_service_role_insert; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY profiles_service_role_insert ON public.profiles FOR INSERT WITH CHECK ((auth.role() = 'service_role'::text));


--
-- TOC entry 5095 (class 0 OID 0)
-- Dependencies: 106
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO service_role;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;


--
-- TOC entry 5096 (class 0 OID 0)
-- Dependencies: 596
-- Name: FUNCTION fn_audit_trigger(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_audit_trigger() TO service_role;


--
-- TOC entry 5097 (class 0 OID 0)
-- Dependencies: 600
-- Name: FUNCTION fn_bed_status_on_admission(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_bed_status_on_admission() TO service_role;


--
-- TOC entry 5098 (class 0 OID 0)
-- Dependencies: 597
-- Name: FUNCTION fn_critical_lab_alert(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_critical_lab_alert() TO service_role;


--
-- TOC entry 5099 (class 0 OID 0)
-- Dependencies: 598
-- Name: FUNCTION fn_ews_alert(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_ews_alert() TO service_role;


--
-- TOC entry 5100 (class 0 OID 0)
-- Dependencies: 601
-- Name: FUNCTION fn_update_invoice_payment_status(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_update_invoice_payment_status() TO service_role;


--
-- TOC entry 5101 (class 0 OID 0)
-- Dependencies: 599
-- Name: FUNCTION fn_update_invoice_total(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_update_invoice_total() TO service_role;


--
-- TOC entry 5102 (class 0 OID 0)
-- Dependencies: 602
-- Name: FUNCTION fn_updated_at(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.fn_updated_at() TO service_role;


--
-- TOC entry 5103 (class 0 OID 0)
-- Dependencies: 594
-- Name: FUNCTION generate_hospital_no(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.generate_hospital_no() TO service_role;


--
-- TOC entry 5104 (class 0 OID 0)
-- Dependencies: 595
-- Name: FUNCTION generate_invoice_no(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.generate_invoice_no() TO service_role;


--
-- TOC entry 5105 (class 0 OID 0)
-- Dependencies: 603
-- Name: FUNCTION handle_new_auth_user(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.handle_new_auth_user() TO service_role;


--
-- TOC entry 5107 (class 0 OID 0)
-- Dependencies: 393
-- Name: TABLE admissions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.admissions TO service_role;


--
-- TOC entry 5108 (class 0 OID 0)
-- Dependencies: 439
-- Name: TABLE alerts; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.alerts TO service_role;


--
-- TOC entry 5109 (class 0 OID 0)
-- Dependencies: 387
-- Name: TABLE allergies; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.allergies TO service_role;


--
-- TOC entry 5110 (class 0 OID 0)
-- Dependencies: 433
-- Name: TABLE anaesthesia_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.anaesthesia_records TO service_role;


--
-- TOC entry 5111 (class 0 OID 0)
-- Dependencies: 434
-- Name: TABLE antenatal_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.antenatal_records TO service_role;


--
-- TOC entry 5112 (class 0 OID 0)
-- Dependencies: 430
-- Name: TABLE antimicrobial_reviews; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.antimicrobial_reviews TO service_role;


--
-- TOC entry 5114 (class 0 OID 0)
-- Dependencies: 453
-- Name: TABLE applied_mutations; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.applied_mutations TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.applied_mutations TO authenticated;
GRANT ALL ON TABLE public.applied_mutations TO service_role;


--
-- TOC entry 5116 (class 0 OID 0)
-- Dependencies: 383
-- Name: TABLE appointments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.appointments TO service_role;


--
-- TOC entry 5117 (class 0 OID 0)
-- Dependencies: 444
-- Name: TABLE audit_logs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.audit_logs TO service_role;


--
-- TOC entry 5118 (class 0 OID 0)
-- Dependencies: 376
-- Name: TABLE beds; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.beds TO service_role;


--
-- TOC entry 5119 (class 0 OID 0)
-- Dependencies: 427
-- Name: TABLE blood_requests; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.blood_requests TO service_role;


--
-- TOC entry 5120 (class 0 OID 0)
-- Dependencies: 398
-- Name: TABLE care_plans; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.care_plans TO service_role;


--
-- TOC entry 5121 (class 0 OID 0)
-- Dependencies: 389
-- Name: TABLE clinical_notes; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.clinical_notes TO service_role;


--
-- TOC entry 5122 (class 0 OID 0)
-- Dependencies: 388
-- Name: TABLE current_medications; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.current_medications TO service_role;


--
-- TOC entry 5123 (class 0 OID 0)
-- Dependencies: 435
-- Name: TABLE delivery_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.delivery_records TO service_role;


--
-- TOC entry 5124 (class 0 OID 0)
-- Dependencies: 374
-- Name: TABLE departments; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.departments TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.departments TO authenticated;
GRANT ALL ON TABLE public.departments TO service_role;


--
-- TOC entry 5125 (class 0 OID 0)
-- Dependencies: 390
-- Name: TABLE diagnoses; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.diagnoses TO service_role;


--
-- TOC entry 5126 (class 0 OID 0)
-- Dependencies: 420
-- Name: TABLE dialysis_patients; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.dialysis_patients TO service_role;


--
-- TOC entry 5127 (class 0 OID 0)
-- Dependencies: 421
-- Name: TABLE dialysis_prescriptions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.dialysis_prescriptions TO service_role;


--
-- TOC entry 5128 (class 0 OID 0)
-- Dependencies: 422
-- Name: TABLE dialysis_sessions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.dialysis_sessions TO service_role;


--
-- TOC entry 5129 (class 0 OID 0)
-- Dependencies: 426
-- Name: TABLE discharge_summaries; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.discharge_summaries TO service_role;


--
-- TOC entry 5130 (class 0 OID 0)
-- Dependencies: 411
-- Name: TABLE dispense_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.dispense_records TO service_role;


--
-- TOC entry 5131 (class 0 OID 0)
-- Dependencies: 447
-- Name: TABLE downtime_logs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.downtime_logs TO service_role;


--
-- TOC entry 5132 (class 0 OID 0)
-- Dependencies: 408
-- Name: TABLE drug_catalogue; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.drug_catalogue TO service_role;


--
-- TOC entry 5133 (class 0 OID 0)
-- Dependencies: 409
-- Name: TABLE drug_interactions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.drug_interactions TO service_role;


--
-- TOC entry 5134 (class 0 OID 0)
-- Dependencies: 400
-- Name: TABLE emergency_registrations; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.emergency_registrations TO service_role;


--
-- TOC entry 5135 (class 0 OID 0)
-- Dependencies: 385
-- Name: TABLE encounters; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.encounters TO service_role;


--
-- TOC entry 5136 (class 0 OID 0)
-- Dependencies: 373
-- Name: TABLE facilities; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.facilities TO service_role;


--
-- TOC entry 5137 (class 0 OID 0)
-- Dependencies: 395
-- Name: TABLE fluid_balance; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.fluid_balance TO service_role;


--
-- TOC entry 5138 (class 0 OID 0)
-- Dependencies: 451
-- Name: SEQUENCE hospital_no_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.hospital_no_seq TO service_role;


--
-- TOC entry 5139 (class 0 OID 0)
-- Dependencies: 423
-- Name: TABLE icu_admissions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.icu_admissions TO service_role;


--
-- TOC entry 5140 (class 0 OID 0)
-- Dependencies: 424
-- Name: TABLE icu_observations; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.icu_observations TO service_role;


--
-- TOC entry 5141 (class 0 OID 0)
-- Dependencies: 407
-- Name: TABLE imaging_requests; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.imaging_requests TO service_role;


--
-- TOC entry 5142 (class 0 OID 0)
-- Dependencies: 438
-- Name: TABLE immunization_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.immunization_records TO service_role;


--
-- TOC entry 5143 (class 0 OID 0)
-- Dependencies: 446
-- Name: TABLE incidents; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.incidents TO service_role;


--
-- TOC entry 5144 (class 0 OID 0)
-- Dependencies: 429
-- Name: TABLE infection_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.infection_records TO service_role;


--
-- TOC entry 5145 (class 0 OID 0)
-- Dependencies: 425
-- Name: TABLE infusion_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.infusion_records TO service_role;


--
-- TOC entry 5146 (class 0 OID 0)
-- Dependencies: 418
-- Name: TABLE invoice_items; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.invoice_items TO service_role;


--
-- TOC entry 5147 (class 0 OID 0)
-- Dependencies: 452
-- Name: SEQUENCE invoice_no_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.invoice_no_seq TO service_role;


--
-- TOC entry 5148 (class 0 OID 0)
-- Dependencies: 417
-- Name: TABLE invoices; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.invoices TO service_role;


--
-- TOC entry 5149 (class 0 OID 0)
-- Dependencies: 404
-- Name: TABLE lab_orders; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.lab_orders TO service_role;


--
-- TOC entry 5150 (class 0 OID 0)
-- Dependencies: 402
-- Name: TABLE lab_panels; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.lab_panels TO service_role;


--
-- TOC entry 5151 (class 0 OID 0)
-- Dependencies: 406
-- Name: TABLE lab_qc_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.lab_qc_records TO service_role;


--
-- TOC entry 5152 (class 0 OID 0)
-- Dependencies: 405
-- Name: TABLE lab_results; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.lab_results TO service_role;


--
-- TOC entry 5153 (class 0 OID 0)
-- Dependencies: 403
-- Name: TABLE lab_tests; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.lab_tests TO service_role;


--
-- TOC entry 5154 (class 0 OID 0)
-- Dependencies: 445
-- Name: TABLE login_attempts; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.login_attempts TO service_role;


--
-- TOC entry 5155 (class 0 OID 0)
-- Dependencies: 412
-- Name: TABLE medication_administration_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.medication_administration_records TO service_role;


--
-- TOC entry 5156 (class 0 OID 0)
-- Dependencies: 436
-- Name: TABLE neonatal_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.neonatal_records TO service_role;


--
-- TOC entry 5157 (class 0 OID 0)
-- Dependencies: 397
-- Name: TABLE nursing_assessments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.nursing_assessments TO service_role;


--
-- TOC entry 5158 (class 0 OID 0)
-- Dependencies: 396
-- Name: TABLE nursing_handovers; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.nursing_handovers TO service_role;


--
-- TOC entry 5159 (class 0 OID 0)
-- Dependencies: 392
-- Name: TABLE orders; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.orders TO service_role;


--
-- TOC entry 5160 (class 0 OID 0)
-- Dependencies: 381
-- Name: TABLE patient_consents; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.patient_consents TO service_role;


--
-- TOC entry 5161 (class 0 OID 0)
-- Dependencies: 386
-- Name: TABLE patient_histories; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.patient_histories TO service_role;


--
-- TOC entry 5162 (class 0 OID 0)
-- Dependencies: 382
-- Name: TABLE patient_merge_log; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.patient_merge_log TO service_role;


--
-- TOC entry 5164 (class 0 OID 0)
-- Dependencies: 380
-- Name: TABLE patients; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.patients TO service_role;


--
-- TOC entry 5165 (class 0 OID 0)
-- Dependencies: 419
-- Name: TABLE payments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.payments TO service_role;


--
-- TOC entry 5166 (class 0 OID 0)
-- Dependencies: 410
-- Name: TABLE prescriptions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.prescriptions TO service_role;


--
-- TOC entry 5167 (class 0 OID 0)
-- Dependencies: 432
-- Name: TABLE procedure_notes; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.procedure_notes TO service_role;


--
-- TOC entry 5168 (class 0 OID 0)
-- Dependencies: 377
-- Name: TABLE profiles; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.profiles TO service_role;


--
-- TOC entry 5169 (class 0 OID 0)
-- Dependencies: 379
-- Name: TABLE provider_schedules; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.provider_schedules TO service_role;


--
-- TOC entry 5171 (class 0 OID 0)
-- Dependencies: 384
-- Name: TABLE queue_entries; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.queue_entries TO service_role;


--
-- TOC entry 5172 (class 0 OID 0)
-- Dependencies: 443
-- Name: TABLE research_participants; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.research_participants TO service_role;


--
-- TOC entry 5173 (class 0 OID 0)
-- Dependencies: 442
-- Name: TABLE research_registry; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.research_registry TO service_role;


--
-- TOC entry 5174 (class 0 OID 0)
-- Dependencies: 401
-- Name: TABLE resuscitation_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.resuscitation_records TO service_role;


--
-- TOC entry 5175 (class 0 OID 0)
-- Dependencies: 416
-- Name: TABLE service_catalogue; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.service_catalogue TO service_role;


--
-- TOC entry 5176 (class 0 OID 0)
-- Dependencies: 440
-- Name: TABLE sms_notifications; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.sms_notifications TO service_role;


--
-- TOC entry 5177 (class 0 OID 0)
-- Dependencies: 414
-- Name: TABLE stock_items; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.stock_items TO service_role;


--
-- TOC entry 5178 (class 0 OID 0)
-- Dependencies: 413
-- Name: TABLE stock_locations; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.stock_locations TO service_role;


--
-- TOC entry 5179 (class 0 OID 0)
-- Dependencies: 415
-- Name: TABLE stock_transactions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.stock_transactions TO service_role;


--
-- TOC entry 5181 (class 0 OID 0)
-- Dependencies: 450
-- Name: TABLE sync_devices_deprecated; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.sync_devices_deprecated TO service_role;


--
-- TOC entry 5183 (class 0 OID 0)
-- Dependencies: 449
-- Name: TABLE sync_queue_deprecated; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.sync_queue_deprecated TO service_role;


--
-- TOC entry 5184 (class 0 OID 0)
-- Dependencies: 448
-- Name: TABLE system_config; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.system_config TO service_role;


--
-- TOC entry 5185 (class 0 OID 0)
-- Dependencies: 441
-- Name: TABLE teaching_cases; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.teaching_cases TO service_role;


--
-- TOC entry 5186 (class 0 OID 0)
-- Dependencies: 431
-- Name: TABLE theatre_bookings; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.theatre_bookings TO service_role;


--
-- TOC entry 5187 (class 0 OID 0)
-- Dependencies: 428
-- Name: TABLE transfusion_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.transfusion_records TO service_role;


--
-- TOC entry 5188 (class 0 OID 0)
-- Dependencies: 378
-- Name: TABLE user_departments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.user_departments TO service_role;


--
-- TOC entry 5189 (class 0 OID 0)
-- Dependencies: 437
-- Name: TABLE vaccines; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vaccines TO service_role;


--
-- TOC entry 5190 (class 0 OID 0)
-- Dependencies: 391
-- Name: TABLE vitals; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vitals TO service_role;


--
-- TOC entry 5191 (class 0 OID 0)
-- Dependencies: 394
-- Name: TABLE ward_transfers; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.ward_transfers TO service_role;


--
-- TOC entry 5192 (class 0 OID 0)
-- Dependencies: 375
-- Name: TABLE wards; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.wards TO service_role;


--
-- TOC entry 5193 (class 0 OID 0)
-- Dependencies: 399
-- Name: TABLE wound_care_records; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.wound_care_records TO service_role;


--
-- TOC entry 2878 (class 826 OID 43349)
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON SEQUENCES TO service_role;


--
-- TOC entry 2879 (class 826 OID 43842)
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON FUNCTIONS TO service_role;


--
-- TOC entry 2877 (class 826 OID 43348)
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT,INSERT,DELETE,UPDATE ON TABLES TO anon;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT,INSERT,DELETE,UPDATE ON TABLES TO authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES TO service_role;


-- Completed on 2026-07-15 15:43:09

--
-- PostgreSQL database dump complete
--

\unrestrict Q6aDpsOoaztMZhs0BjuUnPVKJ8g1DYnsSJfm6ObLVjiniwr2cDme7OBOsS68ME0

