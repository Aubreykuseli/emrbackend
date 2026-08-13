const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');
const { PAGINATION } = require('../utils/constants');

/**
 * Encounter Management Controller
 */

/**
 * Create a new encounter
 * POST /api/encounters
 */
const createEncounter = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterType,
    departmentId,
    chiefComplaint,
    referralReason,
    referredToDepart,
    referredFromFacility,
  } = req.validated;

  // Verify patient exists
  const { data: patient, error: patientError } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (patientError || !patient) {
    throw new NotFoundError('Patient');
  }

  // Create encounter
  // FIX: visit_date was never set on insert, so it was always NULL.
  // Every "today/yesterday/this week" encounter count — the Reports
  // screen's Clinical Care > Encounters card, the clinical dashboard's
  // "Patients Today" metric, the 7-day trend charts, and the
  // encounters_by_department distribution — filters on visit_date, so
  // all of those silently returned 0 no matter how many encounters
  // existed. patients.controller.js also sorts/returns visit_date for
  // a patient's encounter history, which was blank for the same reason.
  // Set it to today's date (server-local, matching the isoDate() helper
  // used everywhere that reads this column) at creation time.
  const today = new Date();
  const visitDate = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;

  const { data: encounter, error: createError } = await supabase
    .from('encounters')
    .insert([
      {
        patient_id: patientId,
        encounter_type: encounterType,
        department_id: departmentId,
        primary_clinician_id: userId,
        chief_complaint: chiefComplaint,
        referral_reason: referralReason,
        referred_to_dept: referredToDepart,
        referred_from_facility: referredFromFacility,
        status: 'open',
        visit_date: visitDate,
      },
    ])
    .select()
    .single();

  if (createError) {
    throw new DatabaseError(`Failed to create encounter: ${createError.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'encounters',
    record_id: encounter.id,
    new_data: encounter,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  });

  res.status(201).json({
    success: true,
    message: 'Encounter created successfully',
    data: {
      encounterId: encounter.id,
      patientId: encounter.patient_id,
      hospitalNo: patient.hospital_no,
      encounterType: encounter.encounter_type,
      status: encounter.status,
      createdAt: encounter.created_at,
    },
  });
});

/**
 * List/search all encounters (paginated, filterable, sortable)
 * GET /api/encounters
 *
 * ADDED: this endpoint didn't exist at all — only create/get-by-id/
 * update/getPatientEncounters/close existed. The Flutter Encounters
 * screen's main list calls exactly this path (see
 * EncounterRepositoryImpl.searchEncounters), but with no route registered
 * for GET '/', that request had nowhere to go and the screen always
 * showed "No encounters found" regardless of what was in the database —
 * same failure mode documented on listAdmissions in
 * admissions.controller.js.
 */
const listEncounters = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    status,
    encounterType,
    patientId,
    departmentId,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  // Search matches the patient's name/hospital number (via a lookup
  // against `patients`, since PostgREST can't ilike-search across a
  // joined table in the same .or() as the base table) OR the encounter's
  // own chief complaint text — same approach as listAdmissions.
  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search encounters: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('encounters')
    .select(
      `
      *,
      patients!encounters_patient_id_fkey (id, hospital_no, first_name, last_name),
      departments!encounters_department_id_fkey (id, name, code),
      profiles!encounters_primary_clinician_id_fkey (id, full_name, role)
      `,
      { count: 'exact' }
    );

  if (search) {
    const orFilters = [`chief_complaint.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (status) {
    query = query.eq('status', status);
  }

  if (encounterType) {
    query = query.eq('encounter_type', encounterType);
  }

  if (patientId) {
    query = query.eq('patient_id', patientId);
  }

  if (departmentId) {
    query = query.eq('department_id', departmentId);
  }

  // department_name/patient_name aren't columns on `encounters` itself —
  // they live on the joined departments/patients tables, so they need
  // PostgREST's foreignTable ordering rather than a plain .order(), same
  // reasoning as listAdmissions' ward_name/patient_name handling.
  if (orderBy === 'department_name') {
    query = query.order('name', { foreignTable: 'departments', ascending });
  } else if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: encounters, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to fetch encounters: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: encounters,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

/**
 * Get encounter by ID
 * GET /api/encounters/:id
 */
const getEncounter = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: encounter, error } = await supabase
    .from('encounters')
    .select(
      `
      *,
      patients!encounters_patient_id_fkey (id, hospital_no, first_name, last_name),
      profiles!encounters_primary_clinician_id_fkey (id, full_name, role)
      `
    )
    .eq('id', id)
    .single();

  if (error || !encounter) {
    throw new NotFoundError('Encounter');
  }

  res.status(200).json({
    success: true,
    data: encounter,
  });
});

/**
 * Update encounter
 * PUT /api/encounters/:id
 */
const updateEncounter = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { chiefComplaint, referralReason, referredToDepart, referredFromFacility } = req.validated;

  const updateData = {};
  if (chiefComplaint !== undefined) updateData.chief_complaint = chiefComplaint;
  if (referralReason !== undefined) updateData.referral_reason = referralReason;
  if (referredToDepart !== undefined) updateData.referred_to_dept = referredToDepart;
  if (referredFromFacility !== undefined) updateData.referred_from_facility = referredFromFacility;

  if (Object.keys(updateData).length === 0) {
    throw new ValidationError('No fields to update');
  }

  const { data: oldEncounter } = await supabase
    .from('encounters')
    .select('*')
    .eq('id', id)
    .single();

  const { data: encounter, error } = await supabase
    .from('encounters')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update encounter: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'encounters',
    record_id: id,
    old_data: oldEncounter,
    new_data: encounter,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Encounter updated successfully',
    data: encounter,
  });
});

/**
 * Get all encounters for a patient
 * GET /api/encounters/patient/:patientId
 */
const getPatientEncounters = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: encounters, error, count } = await supabase
    .from('encounters')
    .select('*', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch encounters: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: encounters,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Close/complete an encounter
 * POST /api/encounters/:id/close
 */
const closeEncounter = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { outcome = 'follow-up' } = req.validated;

  const { data: oldEncounter } = await supabase
    .from('encounters')
    .select('*')
    .eq('id', id)
    .single();

  const { data: encounter, error } = await supabase
    .from('encounters')
    .update({
      status: 'completed',
      outcome,
      end_time: new Date().toISOString(),
    })
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to close encounter: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'encounters',
    record_id: id,
    old_data: oldEncounter,
    new_data: encounter,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Encounter closed successfully',
    data: encounter,
  });
});

/**
 * GET /api/encounters/changes
 * Delta pull for the offline sync engine — same pattern as
 * getAdmissionChanges/getEmergencyChanges/getIcuAdmissionChanges. Requires
 * migrations/2026080201_encounters_offline_sync.sql to have been run
 * first (adds updated_at/version to `encounters`).
 */
const getEncounterChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  // Joins mirror listEncounters's select shape — without these the
  // offline cache only has patient_id/department_id/primary_clinician_id,
  // and the encounters screen would show raw UUIDs instead of names
  // offline (same issue found and fixed on getAdmissionChanges).
  let query = supabase
    .from('encounters')
    .select(`
      *,
      patients!encounters_patient_id_fkey (first_name, last_name, hospital_no),
      departments!encounters_department_id_fkey (name),
      profiles!encounters_primary_clinician_id_fkey (full_name)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: encounters, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch encounter changes: ${error.message}`);

  const hasMore = encounters.length === limit;
  const last = encounters[encounters.length - 1];

  res.status(200).json({
    success: true,
    data: encounters.map((e) => ({
      ...e,
      patient_first_name: e.patients?.first_name ?? null,
      patient_last_name: e.patients?.last_name ?? null,
      patient_hospital_no: e.patients?.hospital_no ?? null,
      department_name: e.departments?.name ?? null,
      clinician_full_name: e.profiles?.full_name ?? null,
      patients: undefined,
      departments: undefined,
      profiles: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

module.exports = {
  createEncounter,
  listEncounters,
  getEncounter,
  updateEncounter,
  getPatientEncounters,
  closeEncounter,
  getEncounterChanges,
};
