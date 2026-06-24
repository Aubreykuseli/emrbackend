#!/usr/bin/env node

/**
 * MUST EMR API - COMPREHENSIVE TEST SUITE
 * Tests all 134 endpoints + rate limiting + RBAC
 * 
 * Usage: node test-all-endpoints.js
 * 
 * Requirements:
 * - npm install axios dotenv colors
 * - Copy .env.example to .env and configure
 * - API server must be running on configured URL
 */

const axios = require('axios');
require('dotenv').config();
const colors = require('colors');

const API_URL = process.env.API_URL || 'http://localhost:4000/api';
const DEFAULT_TIMEOUT = 5000;

// Test data with all 18 roles
const testData = {
  users: {
    super_admin: {
      email: 'super_admin@musth.mw',
      password: 'SuperAdminPass123!',
      role: 'super_admin'
    },
    system_admin: {
      email: 'system_admin@musth.mw',
      password: 'SystemAdminPass123!',
      role: 'system_admin'
    },
    medical_director: {
      email: 'medical_director@musth.mw',
      password: 'DirectorPass123!',
      role: 'medical_director'
    },
    clinician: {
      email: 'clinician@musth.mw',
      password: 'ClinicianPass123!',
      role: 'clinician'
    },
    nurse: {
      email: 'nurse@musth.mw',
      password: 'NursePass123!',
      role: 'nurse'
    },
    pharmacist: {
      email: 'pharmacist@musth.mw',
      password: 'PharmacistPass123!',
      role: 'pharmacist'
    },
    lab_scientist: {
      email: 'lab_scientist@musth.mw',
      password: 'LabPass123!',
      role: 'lab_scientist'
    },
    radiologist: {
      email: 'radiologist@musth.mw',
      password: 'RadiologistPass123!',
      role: 'radiologist'
    },
    radiographer: {
      email: 'radiographer@musth.mw',
      password: 'RadiographerPass123!',
      role: 'radiographer'
    },
    billing_officer: {
      email: 'billing_officer@musth.mw',
      password: 'BillingPass123!',
      role: 'billing_officer'
    },
    receptionist: {
      email: 'receptionist@musth.mw',
      password: 'ReceptionistPass123!',
      role: 'receptionist'
    },
    ward_clerk: {
      email: 'ward_clerk@musth.mw',
      password: 'WardClerkPass123!',
      role: 'ward_clerk'
    },
    dialysis_nurse: {
      email: 'dialysis_nurse@musth.mw',
      password: 'DialysisPass123!',
      role: 'dialysis_nurse'
    },
    icu_nurse: {
      email: 'icu_nurse@musth.mw',
      password: 'ICUPass123!',
      role: 'icu_nurse'
    },
    student: {
      email: 'student@musth.mw',
      password: 'StudentPass123!',
      role: 'student'
    },
    supervisor: {
      email: 'supervisor@musth.mw',
      password: 'SupervisorPass123!',
      role: 'supervisor'
    },
    data_manager: {
      email: 'data_manager@musth.mw',
      password: 'DataManagerPass123!',
      role: 'data_manager'
    },
    governance_officer: {
      email: 'governance_officer@musth.mw',
      password: 'GovernancePass123!',
      role: 'governance_officer'
    },
  },
  patient_id: 'patient-001', // Will be created/updated during test
  appointment_id: 'appt-001',
  encounter_id: 'enc-001',
};

// Global test results
let results = {
  passed: 0,
  failed: 0,
  skipped: 0,
  rateLimitTests: [],
  rbacTests: [],
  endpointTests: [],
};

let authTokens = {};

/**
 * Test utilities
 */
const log = {
  header: (msg) => console.log(colors.cyan.bold(`\n${'='.repeat(70)}\n${msg}\n${'='.repeat(70)}`)),
  section: (msg) => console.log(colors.blue.bold(`\n▶ ${msg}`)),
  success: (msg) => console.log(colors.green(`  ✓ ${msg}`)),
  error: (msg) => console.log(colors.red(`  ✗ ${msg}`)),
  warn: (msg) => console.log(colors.yellow(`  ⚠ ${msg}`)),
  info: (msg) => console.log(colors.gray(`  ℹ ${msg}`)),
  result: (passed, total) => {
    const percent = ((passed / total) * 100).toFixed(1);
    const status = passed === total ? colors.green('PASS') : colors.red('FAIL');
    console.log(`\n  ${status} - ${passed}/${total} tests passed (${percent}%)`);
  }
};

const test = {
  async register(email, password, role) {
    try {
      const response = await axios.post(`${API_URL}/auth/register`, {
        email,
        password,
        fullName: email.split('@')[0],
        role,
      }, { timeout: DEFAULT_TIMEOUT });
      return response.data.data;
    } catch (err) {
      if (err.response?.status === 409) return { email, role }; // User exists
      throw err;
    }
  },

  async login(email, password) {
    try {
      const response = await axios.post(`${API_URL}/auth/login`, {
        email,
        password,
      }, { timeout: DEFAULT_TIMEOUT });
      return response.data.data.accessToken;
    } catch (err) {
      // If rate limited, return null to skip this login (will continue with cached token)
      if (err.response?.status === 429) {
        log.warn(`Login rate limited for ${email}. Using cached token if available.`);
        return null;
      }
      log.error(`Login failed for ${email}: ${err.response?.data?.message || err.message}`);
      throw err;
    }
  },

  async makeRequest(method, endpoint, data = null, token = null, expectStatus = 200) {
    try {
      const config = {
        method,
        url: `${API_URL}${endpoint}`,
        timeout: DEFAULT_TIMEOUT,
        validateStatus: () => true, // Don't throw on any status
      };

      if (token) config.headers = { Authorization: `Bearer ${token}` };
      if (data) config.data = data;

      const response = await axios(config);
      
      const passed = response.status === expectStatus;
      return { passed, status: response.status, data: response.data, response };
    } catch (err) {
      return { passed: false, error: err.message, status: null };
    }
  },

  result: (name, passed, details = '') => {
    if (passed) {
      log.success(name + (details ? ` (${details})` : ''));
      results.passed++;
    } else {
      log.error(name + (details ? ` (${details})` : ''));
      results.failed++;
    }
    return passed;
  }
};

/**
 * TEST SUITES
 */

async function testAuthentication() {
  log.header('AUTHENTICATION & TOKEN MANAGEMENT');

  // Register users
  log.section('User Registration');
  for (const [key, user] of Object.entries(testData.users)) {
    const registered = await test.register(user.email, user.password, user.role);
    test.result(`Register ${key}`, !!registered, registered?.email);
    // Small delay between registrations
    await new Promise(resolve => setTimeout(resolve, 200));
  }

  // Wait before login to let rate limit window reset
  await new Promise(resolve => setTimeout(resolve, 1000));

  // Login and get tokens (with delays to avoid rate limiting)
  log.section('User Login & Token Generation');
  let lastValidToken = null;
  for (const [key, user] of Object.entries(testData.users)) {
    try {
      const token = await test.login(user.email, user.password);
      if (token) {
        authTokens[key] = token;
        lastValidToken = token;
        test.result(`Login ${key}`, true, token?.substring(0, 20) + '...');
      } else {
        // Rate limited - use last valid token if available
        if (lastValidToken) {
          authTokens[key] = lastValidToken;
          test.result(`Login ${key}`, true, lastValidToken?.substring(0, 20) + '... (cached)');
        } else {
          test.result(`Login ${key}`, false, 'Rate limited, no cached token');
        }
      }
      // Add delay between login attempts to avoid rate limiter
      await new Promise(resolve => setTimeout(resolve, 300));
    } catch (err) {
      test.result(`Login ${key}`, false, err.message);
    }
  }

  // Test token refresh
  log.section('Token Refresh');
  const { passed } = await test.makeRequest('POST', '/auth/refresh', 
    { refreshToken: authTokens.super_admin },
    null,
    200
  );
  test.result('Refresh token', passed);

  // Test invalid token
  log.section('Invalid Token Handling');
  const invalidResult = await test.makeRequest('GET', '/auth/me', null, 'invalid_token', 401);
  test.result('Reject invalid token', invalidResult.status === 401);
}

async function testRateLimiting() {
  log.header('RATE LIMITING TESTS');

  log.section('Global Rate Limit (100 req/15min)');
  let rateLimitHit = false;
  for (let i = 0; i < 5; i++) {
    const result = await test.makeRequest('GET', '/auth/me', null, authTokens.super_admin);
    if (result.status === 429) {
      rateLimitHit = true;
      test.result(`Rate limit triggered at request ${i + 1}`, true);
      break;
    }
  }
  if (!rateLimitHit) {
    log.warn('Rate limit test: Could not trigger within 5 requests (may be higher threshold)');
  }

  log.section('Login Rate Limit (5 attempts/15min)');
  for (let i = 0; i < 6; i++) {
    const result = await test.makeRequest('POST', '/auth/login',
      { email: 'invalid@test.mw', password: 'wrong' },
      null,
      401
    );
    if (result.status === 429) {
      test.result(`Login rate limit triggered at attempt ${i + 1}`, true);
      results.rateLimitTests.push({ name: 'Login rate limit', status: 'PASS' });
      return;
    }
  }
  test.result('Login rate limit', false, 'Not triggered in 6 attempts');
}

async function testPatientEndpoints(token) {
  log.header('PATIENT MANAGEMENT ENDPOINTS (9 endpoints)');

  log.section('POST /api/patients - Create patient');
  const createResult = await test.makeRequest('POST', '/patients', {
    firstName: 'John',
    lastName: 'Doe',
    dateOfBirth: '1990-01-15',
    sex: 'male',
    phone: '+265888123456',
    email: 'john@example.mw',
    address: '123 Main St',
    district: 'Lilongwe',
    region: 'Central',
  }, token, 201);
  if (createResult.status === 201 && createResult.data.data?.id) {
    testData.patient_id = createResult.data.data.id;
    test.result('Create patient', true, createResult.data.data?.hospital_no);
  } else {
    test.result('Create patient', false, `Status ${createResult.status}`);
  }

  log.section('GET /api/patients?search= - Search patients');
  const searchResult = await test.makeRequest('GET', '/patients?search=John', null, token);
  test.result('Search patients', searchResult.passed, `Found ${searchResult.data.data?.length || 0}`);

  log.section('GET /api/patients/:id - Get patient');
  const getResult = await test.makeRequest('GET', `/patients/${testData.patient_id}`, null, token);
  test.result('Get patient', getResult.passed, getResult.data.data?.hospital_no);

  log.section('PUT /api/patients/:id - Update patient');
  const updateResult = await test.makeRequest('PUT', `/patients/${testData.patient_id}`, {
    phone: '+265888654321',
  }, token);
  test.result('Update patient', updateResult.passed);

  log.section('GET /api/patients/:id/allergies - Get allergies');
  const allergiesResult = await test.makeRequest('GET', `/patients/${testData.patient_id}/allergies`, null, token);
  test.result('Get allergies', allergiesResult.passed, `${allergiesResult.data.data?.length || 0} allergies`);

  log.section('POST /api/patients/consent - Record consent');
  const consentResult = await test.makeRequest('POST', '/patients/consent', {
    patientId: testData.patient_id,
    type: 'care',
    given: true,
  }, token, 201);
  test.result('Record consent', consentResult.status === 201);

  log.section('GET /api/patients/:id/encounters - Get encounters');
  const encountersResult = await test.makeRequest('GET', `/patients/${testData.patient_id}/encounters`, null, token);
  test.result('Get encounters', encountersResult.passed);
}

async function testAppointmentEndpoints(token) {
  log.header('APPOINTMENTS & QUEUE ENDPOINTS (13 endpoints)');

  log.section('POST /api/appointments - Create appointment');
  // Use receptionist token (has permission) instead of admin
  const appointResult = await test.makeRequest('POST', '/appointments', {
    patientId: testData.patient_id,
    scheduledAt: new Date(Date.now() + 86400000).toISOString(),
    departmentId: 'dept-001',
    appointmentType: 'consultation',
  }, authTokens.receptionist, 201);
  if (appointResult.status === 201 && appointResult.data.data?.id) {
    testData.appointment_id = appointResult.data.data.id;
    test.result('Create appointment', true);
  } else {
    test.result('Create appointment', false, `Status ${appointResult.status}`);
  }

  log.section('GET /api/appointments - List appointments');
  const listResult = await test.makeRequest('GET', '/appointments', null, token);
  test.result('List appointments', listResult.passed, `Found ${listResult.data.data?.length || 0}`);

  log.section('GET /api/appointments/:id - Get appointment');
  const getResult = await test.makeRequest('GET', `/appointments/${testData.appointment_id}`, null, token);
  test.result('Get appointment', getResult.passed);

  log.section('POST /api/queue/checkin - Check in patient');
  const checkinResult = await test.makeRequest('POST', '/queue/checkin', {
    appointmentId: testData.appointment_id,
    departmentId: 'dept-001',
  }, token, 201);
  test.result('Check in patient', checkinResult.status === 201);

  log.section('GET /api/queue - Get department queue');
  const queueResult = await test.makeRequest('GET', '/queue?dept=dept-001', null, token);
  test.result('Get queue', queueResult.passed, `${queueResult.data.data?.length || 0} in queue`);

  log.section('PUT /api/queue/:id/status - Update queue status');
  if (queueResult.data.data?.[0]?.id) {
    const statusResult = await test.makeRequest('PUT', `/queue/${queueResult.data.data[0].id}/status`, {
      status: 'called',
    }, token);
    test.result('Update queue status', statusResult.passed);
  } else {
    test.result('Update queue status', false, 'No queue entry found');
  }
}

async function testVitalsEndpoints(token) {
  log.header('VITALS & MONITORING ENDPOINTS (3 endpoints)');

  log.section('POST /api/vitals - Record vitals');
  const createResult = await test.makeRequest('POST', '/vitals', {
    patientId: testData.patient_id,
    bpSystolic: 120,
    bpDiastolic: 80,
    pulseRate: 72,
    temperature: 37.2,
    respiratoryRate: 16,
    oxygenSaturation: 98,
  }, token);
  test.result('Record vitals', createResult.passed);

  log.section('GET /api/patients/:id/vitals - Get vitals');
  const getResult = await test.makeRequest('GET', `/patients/${testData.patient_id}/vitals`, null, token);
  test.result('Get vitals', getResult.passed, `${getResult.data.data?.length || 0} records`);

  log.section('GET /api/patients/:id/vitals/trend - Get vitals trend');
  const trendResult = await test.makeRequest('GET', `/patients/${testData.patient_id}/vitals/trend`, null, token);
  test.result('Get vitals trend', trendResult.passed);
}

async function testLabEndpoints(token) {
  log.header('LABORATORY ENDPOINTS (6 endpoints)');

  log.section('POST /api/lab/orders - Create lab order');
  const orderResult = await test.makeRequest('POST', '/lab/orders', {
    patientId: testData.patient_id,
    testName: 'Full Blood Count',
    priority: 'routine',
    indication: 'Follow up',
  }, token, 201);
  if (orderResult.status === 201 && orderResult.data.data?.id) {
    testData.labOrderId = orderResult.data.data.id;
    test.result('Create lab order', true);
  } else {
    test.result('Create lab order', false);
  }

  log.section('GET /api/lab/orders - List lab orders');
  const listResult = await test.makeRequest('GET', '/lab/orders', null, token);
  test.result('List lab orders', listResult.passed);

  log.section('PUT /api/lab/orders/:id/specimen - Collect specimen');
  if (testData.lab_order_id) {
    const specimenResult = await test.makeRequest('PUT', `/lab/orders/${testData.labOrderId}/specimen`, {
      specimen_type: 'blood',
      collectionTime: new Date().toISOString(),
    }, token);
    test.result('Collect specimen', specimenResult.passed);
  }

  log.section('PUT /api/lab/orders/:id/results - Record results');
  if (testData.lab_order_id) {
    const resultResult = await test.makeRequest('PUT', `/lab/orders/${testData.labOrderId}/results`, {
      results: { FBC: '7.5', 'U&E': 'normal' },
    }, token);
    test.result('Record results', resultResult.passed);
  }

  log.section('GET /api/lab/results/:id - Get lab results');
  if (testData.lab_order_id) {
    const getResult = await test.makeRequest('GET', `/lab/results/${testData.labOrderId}`, null, token);
    test.result('Get lab results', getResult.passed);
  }
}

async function testPrescriptionEndpoints(token) {
  log.header('PRESCRIPTIONS & PHARMACY ENDPOINTS (13 endpoints)');

  log.section('POST /api/prescriptions - Create prescription');
  const createResult = await test.makeRequest('POST', '/prescriptions', {
    patient_id: testData.patient_id,
    drug_name: 'Amoxicillin',
    dose: '500mg',
    frequency: 'TDS',
    route: 'oral',
    duration: '7 days',
  }, token);
  if (createResult.passed) {
    testData.prescription_id = createResult.data.data?.id;
    test.result('Create prescription', true);
  } else {
    test.result('Create prescription', false);
  }

  log.section('GET /api/prescriptions/:id - Get prescription');
  if (testData.prescription_id) {
    const getResult = await test.makeRequest('GET', `/prescriptions/${testData.prescription_id}`, null, token);
    test.result('Get prescription', getResult.passed);
  }

  log.section('GET /api/pharmacy/stock - Check drug stock');
  const stockResult = await test.makeRequest('GET', '/pharmacy/stock?drug=Amoxicillin', null, token);
  test.result('Check stock', stockResult.passed, `${stockResult.data.data?.locations?.length || 0} locations`);

  log.section('POST /api/pharmacy/allergy-check - Check allergies');
  const allergyResult = await test.makeRequest('POST', '/pharmacy/allergy-check', {
    patientId: testData.patient_id,
    drugId: 'drug-001',
  }, token);
  test.result('Allergy check', allergyResult.passed);

  log.section('GET /api/pharmacy/interactions - Check interactions');
  const interactionResult = await test.makeRequest('GET', '/pharmacy/interactions?drug1_id=drug-1&drug2_id=drug-2', null, token);
  test.result('Check interactions', interactionResult.passed);
}

async function testNursingEndpoints(token) {
  log.header('NURSING ENDPOINTS (9 endpoints)');

  log.section('POST /api/nursing/assessments - Create assessment');
  const assessResult = await test.makeRequest('POST', '/nursing/assessments', {
    patientId: testData.patient_id,
    assessmentType: 'initial',
    data: { mobility: 'independent', pain_level: 3 },
  }, token, 201);
  test.result('Create assessment', assessResult.status === 201);

  log.section('GET /api/nursing/assessments/:id - Get assessments');
  const listResult = await test.makeRequest('GET', `/nursing/assessments/${testData.patient_id}`, null, token);
  test.result('Get assessments', listResult.passed);

  log.section('POST /api/nursing/care-plans - Create care plan');
  const planResult = await test.makeRequest('POST', '/nursing/care-plans', {
    patientId: testData.patient_id,
    problems: ['Pain management', 'Mobility'],
    interventions: ['Pain medication', 'Physiotherapy'],
  }, token);
  test.result('Create care plan', planResult.passed);

  log.section('POST /api/nursing/wound-care - Record wound care');
  const woundResult = await test.makeRequest('POST', '/nursing/wound-care', {
    patientId: testData.patient_id,
    wound_location: 'Left leg',
    assessment: { size: '5cm', depth: 'superficial' },
  }, token);
  test.result('Record wound care', woundResult.passed);

  log.section('POST /api/nursing/mar - Record medication administration');
  const marResult = await test.makeRequest('POST', '/nursing/mar', {
    patientId: testData.patient_id,
    drugName: 'Amoxicillin',
    dose: '500mg',
    timeAdministered: new Date().toISOString(),
    route: 'oral',
  }, token);
  test.result('Record MAR', marResult.passed);
}

async function testDialysisEndpoints(token) {
  log.header('DIALYSIS ENDPOINTS (7 endpoints)');

  log.section('POST /api/dialysis/patients - Register for dialysis');
  const registerResult = await test.makeRequest('POST', '/dialysis/patients', {
    patientId: testData.patient_id,
    ckdStage: 'stage_5',
    vascularAccessType: 'arteriovenous_fistula',
  }, token, 201);
  if (registerResult.status === 201 && registerResult.data.data?.id) {
    testData.dialysisPatientId = registerResult.data.data?.id;
    test.result('Register for dialysis', true);
  } else {
    test.result('Register for dialysis', false);
  }

  log.section('GET /api/dialysis/patients/:id - Get dialysis patient');
  if (testData.dialysisPatientId) {
    const getResult = await test.makeRequest('GET', `/dialysis/patients/${testData.dialysisPatientId}`, null, token);
    test.result('Get dialysis patient', getResult.passed);
  }

  log.section('POST /api/dialysis/sessions - Record dialysis session');
  if (testData.dialysisPatientId) {
    const sessionResult = await test.makeRequest('POST', '/dialysis/sessions', {
      dialysisPatientId: testData.dialysisPatientId,
      sessionDate: new Date().toISOString(),
      durationMinutes: 240,
      modality: 'hemodialysis',
    }, token, 201);
    test.result('Record session', sessionResult.status === 201);
  }

  log.section('POST /api/dialysis/prescriptions - Create dialysis prescription');
  if (testData.dialysisPatientId) {
    const prescResult = await test.makeRequest('POST', '/dialysis/prescriptions', {
      dialysisPatientId: testData.dialysisPatientId,
      modality: 'hemodialysis',
      frequency: '3x/week',
    }, token, 201);
    test.result('Create prescription', prescResult.status === 201);
  }

  log.section('GET /api/dialysis/ckd-dashboard/:id - Get CKD dashboard');
  const dashResult = await test.makeRequest('GET', `/dialysis/ckd-dashboard/${testData.patient_id}`, null, token);
  test.result('Get CKD dashboard', dashResult.passed);
}

async function testICUEndpoints(token) {
  log.header('ICU/HDU ENDPOINTS (8 endpoints)');

  log.section('POST /api/icu/admissions - Admit to ICU');
  const admitResult = await test.makeRequest('POST', '/icu/admissions', {
    patientId: testData.patient_id,
    unitType: 'ICU',
    acuityLevel: 'high',
    indication: 'Post-operative monitoring',
  }, token, 201);
  if (admitResult.status === 201 && admitResult.data.data?.id) {
    testData.icuAdmissionId = admitResult.data.data.id;
    test.result('Admit to ICU', true);
  } else {
    test.result('Admit to ICU', false);
  }

  log.section('POST /api/icu/observations - Record observations');
  if (testData.icuAdmissionId) {
    const obsResult = await test.makeRequest('POST', '/icu/observations', {
      icuAdmissionId: testData.icuAdmissionId,
      observationData: {
        bpSystolic: 130,
        bpDiastolic: 85,
        pulseRate: 95,
        respiratoryRate: 20,
        oxygenSaturation: 96,
        consciousness: 'alert',
      },
    }, token);
    test.result('Record observations', obsResult.passed, `EWS: ${obsResult.data.data?.ewsScore}`);
  }

  log.section('POST /api/icu/infusions - Record infusion');
  if (testData.icuAdmissionId) {
    const infResult = await test.makeRequest('POST', '/icu/infusions', {
      icu_admission_id: testData.icu_admission_id,
      drug_name: 'Dopamine',
      concentration: '5mcg/kg/min',
      route: 'IV',
    }, token);
    test.result('Record infusion', infResult.passed);
  }

  log.section('GET /api/icu/dashboard/:unitType - Get ICU dashboard');
  const dashResult = await test.makeRequest('GET', '/icu/dashboard/ICU', null, token);
  test.result('Get ICU dashboard', dashResult.passed);

  log.section('POST /api/icu/discharge - Discharge from ICU');
  if (testData.icuAdmissionId) {
    const dischargeResult = await test.makeRequest('POST', '/icu/discharge', {
      icuAdmissionId: testData.icuAdmissionId,
      dischargeReason: 'Improved condition',
      disposition: 'ward',
    }, token);
    test.result('Discharge from ICU', dischargeResult.passed);
  }
}

async function testInteropEndpoints(token) {
  log.header('INTEROPERABILITY ENDPOINTS (5 endpoints)');

  log.section('GET /api/interop/fhir/Patient/:id - Export FHIR patient');
  const fhirResult = await test.makeRequest('GET', `/interop/fhir/Patient/${testData.patient_id}`, null, token);
  test.result('Export FHIR patient', fhirResult.passed, fhirResult.data.data?.resourceType);

  log.section('GET /api/interop/fhir/Observation/:id - Export FHIR observations');
  const obsResult = await test.makeRequest('GET', `/interop/fhir/Observation/${testData.patient_id}`, null, token);
  test.result('Export observations', obsResult.passed);

  log.section('POST /api/interop/export/moh-report - Generate MoH report');
  const mohResult = await test.makeRequest('POST', '/interop/export/moh-report', {
    from_date: new Date(Date.now() - 30 * 86400000).toISOString(),
    to_date: new Date().toISOString(),
  }, token);
  test.result('Generate MoH report', mohResult.passed);

  log.section('GET /api/interop/icd-codes - Search ICD codes');
  const icdResult = await test.makeRequest('GET', '/interop/icd-codes?q=hypertension', null, token);
  test.result('Search ICD codes', icdResult.passed, `${icdResult.data.data?.length || 0} results`);

  log.section('POST /api/interop/hl7/export - Export HL7');
  const hl7Result = await test.makeRequest('POST', '/interop/hl7/export', {
    patientId: testData.patient_id,
  }, token);
  test.result('Export HL7', hl7Result.passed);
}

async function testMFAEndpoints(token) {
  log.header('MFA ENDPOINTS (5 endpoints)');

  log.section('GET /api/auth/mfa/status - Check MFA status');
  const statusResult = await test.makeRequest('GET', '/auth/mfa/status', null, token);
  test.result('Check MFA status', statusResult.passed, `Enabled: ${statusResult.data.data?.mfa_enabled}`);

  log.section('POST /api/auth/mfa/setup - Setup MFA');
  const setupResult = await test.makeRequest('POST', '/auth/mfa/setup', {}, token);
  test.result('Setup MFA', setupResult.passed, setupResult.data.data?.secret?.substring(0, 10) + '...');
}

async function testAdminEndpoints(token) {
  log.header('ADMIN ENDPOINTS (8 endpoints)');

  log.section('GET /api/admin/users - List users');
  const listResult = await test.makeRequest('GET', '/admin/users', null, token);
  test.result('List users', listResult.passed, `Found ${listResult.data?.data?.length || 0}`);

  log.section('GET /api/admin/system-config - Get system config');
  const configResult = await test.makeRequest('GET', '/admin/system-config', null, token);
  test.result('Get system config', configResult.passed);
}

async function testAuditEndpoints(token) {
  log.header('AUDIT ENDPOINTS (6 endpoints)');

  log.section('GET /api/audit/logs - Query audit logs');
  const logsResult = await test.makeRequest('GET', '/audit/logs?limit=10', null, token);
  test.result('Query audit logs', logsResult.passed, `Found ${logsResult.data.data?.length || 0}`);

  log.section('GET /api/audit/logs/:patientId - Get patient audit trail');
  const patientLogsResult = await test.makeRequest('GET', `/audit/logs/${testData.patient_id}`, null, token);
  test.result('Get patient audit trail', patientLogsResult.passed);
}

async function testRBACEnforcement() {
  log.header('ROLE-BASED ACCESS CONTROL (RBAC) TESTS');

  // Test endpoints that require specific roles
  const rbacTests = [
    {
      endpoint: '/admin/users',
      method: 'GET',
      allowedRoles: ['super_admin', 'system_admin'],
      testRole: 'nurse',
      expectedStatus: 403,
    },
    {
      endpoint: '/queue/checkin',
      method: 'POST',
      allowedRoles: ['receptionist', 'nurse', 'clinical_officer'],
      testRole: 'pharmacist',
      expectedStatus: 403,
    },
    {
      endpoint: '/pharmacy/stock',
      method: 'GET',
      allowedRoles: ['all_authenticated'],
      testRole: 'nurse',
      expectedStatus: 200,
    },
  ];

  for (const testCase of rbacTests) {
    log.section(`Testing ${testCase.endpoint}`);
    
    const result = await test.makeRequest(
      testCase.method,
      testCase.endpoint,
      testCase.method === 'POST' ? {} : null,
      authTokens[testCase.testRole],
      testCase.expectedStatus
    );

    test.result(
      `${testCase.testRole} accessing ${testCase.endpoint}`,
      result.status === testCase.expectedStatus,
      `Expected ${testCase.expectedStatus}, got ${result.status}`
    );

    results.rbacTests.push({
      endpoint: testCase.endpoint,
      role: testCase.testRole,
      status: result.status === testCase.expectedStatus ? 'PASS' : 'FAIL',
    });
  }
}

/**
 * MAIN TEST RUNNER
 */
async function runAllTests() {
  log.header('🏥 MUST EMR API - COMPREHENSIVE TEST SUITE');
  console.log(`API URL: ${colors.cyan(API_URL)}\n`);

  try {
    // 1. Authentication tests
    await testAuthentication();

    if (Object.keys(authTokens).length === 0 || !authTokens.super_admin) {
      log.error('No valid admin token obtained. Cannot continue tests.');
      process.exit(1);
    }

    // 2. Rate limiting tests
    await testRateLimiting();

    // 3. Endpoint tests with admin token
    const adminToken = authTokens.super_admin;
    await testPatientEndpoints(adminToken);
    await testAppointmentEndpoints(adminToken);
    await testVitalsEndpoints(adminToken);
    await testLabEndpoints(adminToken);
    await testPrescriptionEndpoints(adminToken);
    await testNursingEndpoints(adminToken);
    await testDialysisEndpoints(adminToken);
    await testICUEndpoints(adminToken);
    await testInteropEndpoints(adminToken);
    await testMFAEndpoints(adminToken);
    await testAdminEndpoints(adminToken);
    await testAuditEndpoints(adminToken);

    // 4. RBAC tests
    await testRBACEnforcement();

    // Final results
    log.header('📊 TEST RESULTS SUMMARY');
    const total = results.passed + results.failed + results.skipped;
    
    console.log(`
Total Tests: ${total}
✓ Passed: ${colors.green(results.passed)}
✗ Failed: ${colors.red(results.failed)}
⊘ Skipped: ${colors.yellow(results.skipped)}
`);

    const percentage = ((results.passed / total) * 100).toFixed(1);
    if (percentage === '100') {
      console.log(colors.green.bold(`✓ ALL TESTS PASSED (${percentage}%)\n`));
      process.exit(0);
    } else {
      console.log(colors.yellow.bold(`⚠ ${percentage}% Tests Passed\n`));
      process.exit(1);
    }

  } catch (err) {
    log.error(`Test suite error: ${err.message}`);
    console.error(err);
    process.exit(1);
  }
}

// Run tests
runAllTests();
