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
    throw new NotFoundError('Patient not found');
  }

  // Create encounter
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
    throw new NotFoundError('Encounter not found');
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

module.exports = {
  createEncounter,
  getEncounter,
  updateEncounter,
  getPatientEncounters,
  closeEncounter,
};
