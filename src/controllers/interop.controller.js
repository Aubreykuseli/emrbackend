const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Interoperability Controller
 * FHIR export, MoH reporting, ICD code search, HL7 export
 */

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

  if (patientError) throw new AppError('Patient not found', 404);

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
  const { fromDate, toDate, facilityId } = req.validated;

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
    reporting_period: { from: from_date, to: to_date },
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
 * Export patient data in HL7v2 format
 */
exports.exportHL7 = asyncHandler(async (req, res) => {
  const { patientId } = req.validated;

  const { data: patient } = await supabase
    .from('patients')
    .select('hospital_no, first_name, last_name, date_of_birth, sex')
    .eq('id', patientId)
    .single();

  if (!patient) throw new AppError('Patient not found', 404);

  // Simplified HL7v2 message
  const hl7Message = `MSH|^~\\&|MUSTEMR|MUSTH|RECIPIENT|RECIPFAC|${new Date().toISOString()}||ADT^A01|${Math.random().toString(36).substring(7)}|P|2.5
PID|||${patient.hospital_no}||${patient.last_name}^${patient.first_name}||${patient.date_of_birth}|${patient.sex === 'male' ? 'M' : 'F'}`;

  res.status(200).json({
    success: true,
    format: 'HL7v2',
    message: hl7Message,
    patient_id: patientId,
  });
});
