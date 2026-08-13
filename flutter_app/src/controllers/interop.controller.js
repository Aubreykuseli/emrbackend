const { createClient } = require('@supabase/supabase-js');
const { AppError, NotFoundError, DatabaseError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Interoperability Controller
 * FHIR export, MoH reporting, ICD code search, HL7 export, plus full CRUD
 * over the interop_exports log (see migrations/2026081101_interop_exports.sql)
 * that backs the interoperability screen's list/search/filter/sort.
 */

/**
 * Best-effort write to interop_exports. Never throws - a failure to log
 * an export must not fail the export itself. Returns the inserted row
 * (or null) so callers can surface it if useful.
 */
async function logInteropExport({ type, status, notes, query, patientId, payload, requestedBy }) {
  try {
    const { data, error } = await supabase
      .from('interop_exports')
      .insert({
        type,
        status,
        notes: notes || null,
        query: query || null,
        patient_id: patientId || null,
        payload: payload || null,
        requested_by: requestedBy || null,
      })
      .select()
      .single();
    if (error) {
      console.error('Failed to log interop export:', error.message);
      return null;
    }
    return data;
  } catch (err) {
    console.error('Failed to log interop export:', err.message);
    return null;
  }
}

/**
 * GET /api/interop/fhir/Patient/:id
 * Export patient data in FHIR-compatible format
 */
exports.getFHIRPatient = asyncHandler(async (req, res) => {
  const { id: patientId } = req.params;

  const { data: patient, error: patientError } = await supabase
    .from('patients')
    .select(`
      id, hospital_no, first_name, last_name, date_of_birth, sex, 
      phone, email, address, district, region,
      nok_name, nok_phone, nok_relationship
    `)
    .eq('id', patientId)
    .single();

  if (patientError) {
    await logInteropExport({
      type: 'fhir',
      status: 'failed',
      notes: 'FHIR Patient export',
      query: `Patient/${patientId}`,
      patientId,
      requestedBy: req.user?.userId,
    });
    throw new AppError('Patient not found', 404);
  }

  // Get allergies
  const { data: allergies } = await supabase
    .from('allergies')
    .select('allergen, reaction, severity')
    .eq('patient_id', patientId)
    .eq('status', 'active');

  // Get current medications
  const { data: medications } = await supabase
    .from('current_medications')
    .select('drug_name, dose, frequency, route')
    .eq('patient_id', patientId)
    .eq('is_active', true);

  // Build FHIR Patient resource
  const fhirPatient = {
    resourceType: 'Patient',
    id: patient.id,
    identifier: [{
      system: 'http://mustemr.mw/hospital-id',
      value: patient.hospital_no,
    }],
    name: [{
      use: 'official',
      family: patient.last_name,
      given: [patient.first_name],
    }],
    telecom: [
      ...(patient.phone ? [{ system: 'phone', value: patient.phone }] : []),
      ...(patient.email ? [{ system: 'email', value: patient.email }] : []),
    ],
    gender: patient.sex === 'male' ? 'male' : patient.sex === 'female' ? 'female' : 'unknown',
    birthDate: patient.date_of_birth,
    address: [{
      city: patient.district,
      state: patient.region,
    }],
    contact: patient.nok_name ? [{
      relationship: [{ coding: [{ code: patient.nok_relationship }] }],
      name: { text: patient.nok_name },
      telecom: [{ system: 'phone', value: patient.nok_phone }],
    }] : [],
  };

  // Add extensions for allergies
  if (allergies && allergies.length > 0) {
    fhirPatient.extension = [{
      url: 'http://hl7.org/fhir/StructureDefinition/patient-allergyIntolerance',
      valueReference: {
        reference: `AllergyIntolerance?patient=${patientId}`,
      },
    }];
  }

  await logInteropExport({
    type: 'fhir',
    status: 'completed',
    notes: 'FHIR Patient export',
    query: `Patient/${patientId}`,
    patientId,
    requestedBy: req.user?.userId,
  });

  res.status(200).json({
    success: true,
    data: fhirPatient,
    related: {
      allergies: allergies || [],
      medications: medications || [],
    },
  });
});

/**
 * GET /api/interop/fhir/Observation/:patientId
 * Export patient observations (vitals, lab results) in FHIR format
 */
exports.getFHIRObservations = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  // Get latest vitals
  const { data: vitals } = await supabase
    .from('vitals')
    .select('*')
    .eq('patient_id', patientId)
    .order('recorded_at', { ascending: false })
    .limit(10);

  // Get lab results
  const { data: labResults } = await supabase
    .from('lab_results')
    .select('test_name, result_value, unit, reference_range, is_abnormal, is_critical, resulted_at')
    .eq('patient_id', patientId)
    .order('resulted_at', { ascending: false })
    .limit(20);

  // Build FHIR Observation bundle
  const observations = [];

  // Vitals as observations
  if (vitals && vitals.length > 0) {
    vitals.forEach((vital, idx) => {
      if (vital.bp_systolic) {
        observations.push({
          resourceType: 'Observation',
          id: `bp-${idx}`,
          code: { coding: [{ system: 'http://loinc.org', code: '55417-0', display: 'Blood Pressure' }] },
          valueQuantity: {
            value: `${vital.bp_systolic}/${vital.bp_diastolic}`,
            unit: 'mmHg',
          },
          effectiveDateTime: vital.recorded_at,
        });
      }
      if (vital.temperature) {
        observations.push({
          resourceType: 'Observation',
          id: `temp-${idx}`,
          code: { coding: [{ system: 'http://loinc.org', code: '8310-5', display: 'Body Temperature' }] },
          valueQuantity: { value: vital.temperature, unit: 'Cel' },
          effectiveDateTime: vital.recorded_at,
        });
      }
      if (vital.pulse_rate) {
        observations.push({
          resourceType: 'Observation',
          id: `hr-${idx}`,
          code: { coding: [{ system: 'http://loinc.org', code: '8867-4', display: 'Heart Rate' }] },
          valueQuantity: { value: vital.pulse_rate, unit: '/min' },
          effectiveDateTime: vital.recorded_at,
        });
      }
    });
  }

  // Lab results as observations
  if (labResults && labResults.length > 0) {
    labResults.forEach((result, idx) => {
      observations.push({
        resourceType: 'Observation',
        id: `lab-${idx}`,
        code: { coding: [{ display: result.test_name }] },
        valueQuantity: { value: result.result_value, unit: result.unit },
        referenceRange: [{ text: result.reference_range }],
        interpretation: result.is_critical ? 'critical' : result.is_abnormal ? 'abnormal' : 'normal',
        effectiveDateTime: result.resulted_at,
      });
    });
  }

  await logInteropExport({
    type: 'fhir',
    status: 'completed',
    notes: 'FHIR Observation bundle export',
    query: `Observation?patient=${patientId}`,
    patientId,
    requestedBy: req.user?.userId,
  });

  res.status(200).json({
    success: true,
    resourceType: 'Bundle',
    type: 'searchset',
    total: observations.length,
    entry: observations.map(obs => ({ resource: obs })),
  });
});

/**
 * POST /api/interop/export/moh-report
 * Generate MoH/DHIS2-compatible export
 */
exports.generateMoHReport = asyncHandler(async (req, res) => {
  const { fromDate, toDate, facilityId, query, notes } = req.validated;

  if (!fromDate || !toDate) {
    throw new AppError('fromDate and toDate are required', 400);
  }

  const startDate = new Date(fromDate).toISOString();
  const endDate = new Date(toDate).toISOString();

  // Get facility info
  const { data: facility } = await supabase
    .from('facilities')
    .select('name, facility_code, district, region, moh_facility_id')
    .eq('id', facilityId || process.env.DEFAULT_FACILITY_ID)
    .single();

  // Get encounters
  const { data: encounters, count: encounterCount } = await supabase
    .from('encounters')
    .select('id, encounter_type, status', { count: 'exact' })
    .gte('start_time', startDate)
    .lte('start_time', endDate);

  // Get diagnoses (ICD-10 codes)
  const { data: diagnoses } = await supabase
    .from('diagnoses')
    .select('icd_code, description, type')
    .gte('recorded_at', startDate)
    .lte('recorded_at', endDate);

  // Get lab results
  const { data: labResults, count: labCount } = await supabase
    .from('lab_results')
    .select('test_name, is_abnormal, is_critical', { count: 'exact' })
    .gte('resulted_at', startDate)
    .lte('resulted_at', endDate);

  // Get admissions
  const { data: admissions, count: admissionCount } = await supabase
    .from('admissions')
    .select('id, admission_type, status', { count: 'exact' })
    .gte('admission_date', startDate)
    .lte('admission_date', endDate);

  // Get prescriptions
  const { count: prescriptionCount } = await supabase
    .from('prescriptions')
    .select('id', { count: 'exact' })
    .gte('created_at', startDate)
    .lte('created_at', endDate);

  // Build MoH report
  const mohReport = {
    facility: {
      name: facility?.name,
      code: facility?.facility_code,
      moh_id: facility?.moh_facility_id,
      district: facility?.district,
      region: facility?.region,
    },
    reporting_period: { from: fromDate, to: toDate },
    summary: {
      total_encounters: encounterCount || 0,
      total_admissions: admissionCount || 0,
      total_lab_tests: labCount || 0,
      total_prescriptions: prescriptionCount || 0,
      abnormal_labs: labResults?.filter(r => r.is_abnormal).length || 0,
      critical_labs: labResults?.filter(r => r.is_critical).length || 0,
    },
    diagnoses_summary: diagnoses?.reduce((acc, d) => {
      acc[d.icd_code] = (acc[d.icd_code] || 0) + 1;
      return acc;
    }, {}),
    encounter_types: encounters?.reduce((acc, e) => {
      acc[e.encounter_type] = (acc[e.encounter_type] || 0) + 1;
      return acc;
    }, {}),
  };

  await logInteropExport({
    type: 'moh',
    status: 'completed',
    notes: notes || `MoH/DHIS2 report ${fromDate} to ${toDate}`,
    query: query || `${fromDate}..${toDate}`,
    payload: mohReport,
    requestedBy: req.user?.userId,
  });

  res.status(200).json({
    success: true,
    message: 'MoH report generated successfully',
    data: mohReport,
    export_format: 'DHIS2-compatible',
  });
});

/**
 * GET /api/interop/icd-codes
 * Search ICD-10/11 codes with autocomplete
 */
exports.searchICDCodes = asyncHandler(async (req, res) => {
  const { q, version = 'ICD-10', limit = 20 } = req.query;

  if (!q || q.length < 2) {
    throw new AppError('Search query must be at least 2 characters', 400);
  }

  // This is a simplified implementation - in production use official ICD databases
  const icdCodes = {
    'ICD-10': [
      { code: 'A01', description: 'Cholera', category: 'Bacterial infections' },
      { code: 'A00', description: 'Cholera', category: 'Infections' },
      { code: 'E11', description: 'Type 2 diabetes mellitus', category: 'Endocrine' },
      { code: 'E10', description: 'Type 1 diabetes mellitus', category: 'Endocrine' },
      { code: 'I10', description: 'Essential hypertension', category: 'Circulatory' },
      { code: 'J44', description: 'Chronic obstructive pulmonary disease', category: 'Respiratory' },
      { code: 'J45', description: 'Asthma', category: 'Respiratory' },
      { code: 'K80', description: 'Cholelithiasis', category: 'Digestive' },
      { code: 'M79', description: 'Other soft tissue disorders', category: 'Musculoskeletal' },
      { code: 'F32', description: 'Major depressive disorder', category: 'Mental health' },
    ],
    'ICD-11': [
      { code: '1A40.0', description: 'Cholera', category: 'Bacterial infections' },
      { code: '5A10', description: 'Type 1 diabetes mellitus', category: 'Endocrine' },
      { code: '5A11', description: 'Type 2 diabetes mellitus', category: 'Endocrine' },
    ],
  };

  const codes = icdCodes[version] || [];
  const filtered = codes
    .filter(c => 
      c.code.toLowerCase().includes(q.toLowerCase()) ||
      c.description.toLowerCase().includes(q.toLowerCase())
    )
    .slice(0, limit);

  res.status(200).json({
    success: true,
    query: q,
    version,
    results: filtered,
    total: filtered.length,
  });
});

/**
 * POST /api/interop/hl7/export
 * Export patient data in HL7v2 format.
 * FIX: this route previously had no `validate()` middleware at all, but
 * the handler destructured `req.validated.patientId` unconditionally -
 * req.validated was always undefined, so every call threw a TypeError
 * (500) before ever reaching the patient lookup. Now validated via
 * hl7ExportSchema (routes.js) with patientId optional: the interoperability
 * screen's generic "Export HL7" button doesn't target one patient, so with
 * no patientId this now logs a general export request instead of failing.
 */
exports.exportHL7 = asyncHandler(async (req, res) => {
  const { patientId, query } = req.validated || {};

  if (!patientId) {
    await logInteropExport({
      type: 'hl7',
      status: 'completed',
      notes: 'General HL7 export request (no specific patient)',
      query,
      requestedBy: req.user?.userId,
    });
    return res.status(200).json({
      success: true,
      format: 'HL7v2',
      message: 'HL7 export request logged. Provide a patientId to generate a specific ADT message.',
    });
  }

  const { data: patient } = await supabase
    .from('patients')
    .select('hospital_no, first_name, last_name, date_of_birth, sex')
    .eq('id', patientId)
    .single();

  if (!patient) {
    await logInteropExport({
      type: 'hl7',
      status: 'failed',
      notes: 'HL7 export - patient not found',
      query,
      patientId,
      requestedBy: req.user?.userId,
    });
    throw new AppError('Patient not found', 404);
  }

  // Simplified HL7v2 message
  const hl7Message = `MSH|^~\\&|MUSTEMR|MUSTH|RECIPIENT|RECIPFAC|${new Date().toISOString()}||ADT^A01|${Math.random().toString(36).substring(7)}|P|2.5
PID|||${patient.hospital_no}||${patient.last_name}^${patient.first_name}||${patient.date_of_birth}|${patient.sex === 'male' ? 'M' : 'F'}`;

  await logInteropExport({
    type: 'hl7',
    status: 'completed',
    notes: 'HL7v2 ADT^A01 export',
    query,
    patientId,
    requestedBy: req.user?.userId,
  });

  res.status(200).json({
    success: true,
    format: 'HL7v2',
    message: hl7Message,
    patient_id: patientId,
  });
});

/**
 * POST /api/interop/fhir/export
 * Generic/bulk FHIR export trigger used by the interoperability screen's
 * "Export FHIR" button (as opposed to the per-patient GET routes above).
 * Logs the request; a real bulk-bundle implementation is future work, but
 * this at minimum makes the button functional instead of 404ing and gives
 * admins a record of who requested a bulk export and when.
 */
exports.exportFHIRGeneric = asyncHandler(async (req, res) => {
  const { id, resource, query, notes } = req.body || {};

  const record = await logInteropExport({
    type: 'fhir',
    status: 'completed',
    notes: notes || `Bulk FHIR export request${resource ? ` (${resource})` : ''}`,
    query: query || id || null,
    requestedBy: req.user?.userId,
  });

  res.status(200).json({
    success: true,
    format: 'FHIR',
    message: 'FHIR export request logged.',
    data: record,
  });
});

/**
 * GET /api/interop/exports
 * List/search/filter/sort/paginate the interop_exports log.
 * Powers the interoperability screen's main table - mirrors the shape used
 * by admissions.controller.js's getPatientAdmissions (data + pagination).
 */
exports.listExports = asyncHandler(async (req, res) => {
  const { search, page, limit, orderBy, orderDir, type, status } = req.validated;
  const offset = (page - 1) * limit;

  let queryBuilder = supabase
    .from('interop_exports')
    .select('*, profiles!interop_exports_requested_by_fkey(id, full_name)', { count: 'exact' });

  if (search) {
    queryBuilder = queryBuilder.or(`notes.ilike.%${search}%,query.ilike.%${search}%`);
  }
  if (type) {
    queryBuilder = queryBuilder.eq('type', type);
  }
  if (status) {
    queryBuilder = queryBuilder.eq('status', status);
  }

  queryBuilder = queryBuilder
    .order(orderBy, { ascending: orderDir === 'asc' })
    .range(offset, offset + limit - 1);

  const { data, error, count } = await queryBuilder;

  if (error) {
    throw new DatabaseError(`Failed to list interop exports: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: (data || []).map((row) => ({
      id: row.id,
      type: row.type,
      status: row.status,
      notes: row.notes,
      query: row.query,
      patient_id: row.patient_id,
      requested_by: row.requested_by,
      requested_by_name: row.profiles?.full_name || null,
      created_at: row.created_at,
      updated_at: row.updated_at,
    })),
    currentPage: page,
    totalPages: Math.max(1, Math.ceil((count || 0) / limit)),
    total: count || 0,
    limit,
  });
});

/**
 * GET /api/interop/exports/:id
 */
exports.getExportById = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data, error } = await supabase
    .from('interop_exports')
    .select('*, profiles!interop_exports_requested_by_fkey(id, full_name)')
    .eq('id', id)
    .single();

  if (error || !data) throw new NotFoundError('Export record');

  res.status(200).json({
    success: true,
    data: {
      id: data.id,
      type: data.type,
      status: data.status,
      notes: data.notes,
      query: data.query,
      patient_id: data.patient_id,
      payload: data.payload,
      requested_by: data.requested_by,
      requested_by_name: data.profiles?.full_name || null,
      created_at: data.created_at,
      updated_at: data.updated_at,
    },
  });
});

/**
 * POST /api/interop/exports
 * Manual creation of an export log entry (e.g. logging an export sent
 * through an external/offline channel). data_manager+/admins only.
 */
exports.createExportRecord = asyncHandler(async (req, res) => {
  const { type, status, notes, query, patientId } = req.validated;

  const { data, error } = await supabase
    .from('interop_exports')
    .insert({
      type,
      status,
      notes: notes || null,
      query: query || null,
      patient_id: patientId || null,
      requested_by: req.user?.userId || null,
    })
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create export record: ${error.message}`);
  }

  res.status(201).json({ success: true, data });
});

/**
 * PUT /api/interop/exports/:id
 * Edit status/notes/query on an existing export record. data_manager+/
 * admins only - matches canEditUser-style role gating elsewhere.
 */
exports.updateExportRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const updates = req.validated;

  const { data: existing, error: findError } = await supabase
    .from('interop_exports')
    .select('id')
    .eq('id', id)
    .single();

  if (findError || !existing) throw new NotFoundError('Export record');

  const { data, error } = await supabase
    .from('interop_exports')
    .update(updates)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update export record: ${error.message}`);
  }

  res.status(200).json({ success: true, data });
});

/**
 * DELETE /api/interop/exports/:id
 * Admins only (super_admin / system_admin) - matches the "admins only"
 * delete pattern used elsewhere (e.g. users_screen.dart / admin.routes.js).
 */
exports.deleteExportRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: existing, error: findError } = await supabase
    .from('interop_exports')
    .select('id')
    .eq('id', id)
    .single();

  if (findError || !existing) throw new NotFoundError('Export record');

  const { error } = await supabase
    .from('interop_exports')
    .delete()
    .eq('id', id);

  if (error) {
    throw new DatabaseError(`Failed to delete export record: ${error.message}`);
  }

  res.status(200).json({ success: true, message: 'Export record deleted' });
});
