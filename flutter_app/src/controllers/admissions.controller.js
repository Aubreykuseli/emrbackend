const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  ConflictError,
  asyncHandler,
} = require('../utils/errors');
const { checkMutation, recordMutation } = require('../utils/mutationLedger');

/**
 * Admissions & Ward Management Controller
 */

/**
 * Create a new admission
 * POST /api/admissions
 */
const createAdmission = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    wardId,
    bedId,
    admissionType,
    admissionDiagnosis,
    expectedDischargeDate,
    mutationId,
  } = req.validated;

  // Idempotent replay (Phase 3 — see registerPatient for the pattern).
  // Admission creation is the highest-stakes create in this whole spec to
  // get idempotency right on: a duplicated admission record from a
  // retried offline mutation could double-occupy a bed or double-count a
  // ward census, not just create a harmless duplicate row.
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied && existingMutation.entityId) {
      const { data: existingAdmission } = await supabase
        .from('admissions')
        .select('*, patients(hospital_no)')
        .eq('id', existingMutation.entityId)
        .single();
      if (existingAdmission) {
        return res.status(201).json({
          success: true,
          message: 'Patient admitted successfully',
          data: {
            admissionId: existingAdmission.id,
            patientId: existingAdmission.patient_id,
            wardId: existingAdmission.ward_id,
            bedId: existingAdmission.bed_id,
            hospitalNo: existingAdmission.patients?.hospital_no,
            admissionType: existingAdmission.admission_type,
            status: existingAdmission.status,
            admittedAt: existingAdmission.created_at,
          },
        });
      }
    }
  }

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient');
  }

  // Verify ward exists
  const { data: ward } = await supabase
    .from('wards')
    .select('id')
    .eq('id', wardId)
    .single();

  if (!ward) {
    throw new NotFoundError('Ward');
  }

  // If bedId provided, verify bed exists and is available
  if (bedId) {
    const { data: bed } = await supabase
      .from('beds')
      .select('id, status')
      .eq('id', bedId)
      .single();

    if (!bed) {
      throw new NotFoundError('Bed');
    }

    if (bed.status !== 'available') {
      throw new ValidationError('Selected bed is not available');
    }
  }

  // Create admission
  const { data: admission, error } = await supabase
    .from('admissions')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        ward_id: wardId,
        bed_id: bedId || null,
        admission_type: admissionType || 'elective',
        admission_diagnosis: admissionDiagnosis || null,
        expected_discharge_date: expectedDischargeDate || null,
        admitting_clinician_id: userId,
        status: 'admitted',
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create admission: ${error.message}`);
  }

  // Update bed status if bedId provided
  if (bedId) {
    await supabase
      .from('beds')
      .update({ status: 'occupied' })
      .eq('id', bedId);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'admissions',
    record_id: admission.id,
    new_data: admission,
    ip_address: req.auditContext?.ip,
  });

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'admission',
      entityId: admission.id,
      operation: 'create',
      appliedBy: userId,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Patient admitted successfully',
    data: {
      admissionId: admission.id,
      patientId: admission.patient_id,
      wardId: admission.ward_id,
      bedId: admission.bed_id,
      hospitalNo: patient.hospital_no,
      admissionType: admission.admission_type,
      status: admission.status,
      admittedAt: admission.created_at,
    },
  });
});

/**
 * List/search all admissions (paginated, filterable)
 * GET /api/admissions
 *
 * ADDED: this endpoint didn't exist at all. The Flutter Admissions screen's
 * main list calls exactly this path (see AdmissionRepositoryImpl.
 * searchAdmissions), but with no route registered for GET '/', the request
 * had nothing to match and the screen always showed "No admissions found"
 * — including right after a successful admission creation, which is why it
 * looked like admissions were "created but the table stayed empty".
 */
const listAdmissions = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    status,
    admissionType,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  // Search matches the patient's name/hospital number (via a lookup against
  // `patients`, since PostgREST can't ilike-search across a joined table in
  // the same .or() as the base table) OR the admission's own diagnosis text.
  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search admissions: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('admissions')
    .select(
      '*, patients(first_name, last_name, hospital_no), wards(name), beds(bed_number)',
      { count: 'exact' }
    );

  if (search) {
    const orFilters = [`admission_diagnosis.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (status) {
    query = query.eq('status', status);
  }

  if (admissionType) {
    query = query.eq('admission_type', admissionType);
  }

  // ward_name/patient_name aren't columns on `admissions` itself — they live
  // on the joined wards/patients tables, so they need PostgREST's
  // foreignTable ordering rather than a plain .order().
  if (orderBy === 'ward_name') {
    query = query.order('name', { foreignTable: 'wards', ascending });
  } else if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: admissions, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to fetch admissions: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: admissions,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

/**
 * Get admission by ID
 * GET /api/admissions/:id
 */
const getAdmission = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: admission, error } = await supabase
    .from('admissions')
    .select(
      `
      *,
      patients!admissions_patient_id_fkey (id, hospital_no, first_name, last_name),
      wards!admissions_ward_id_fkey (id, name),
      beds!admissions_bed_id_fkey (id, bed_number)
      `
    )
    .eq('id', id)
    .single();

  if (error || !admission) {
    throw new NotFoundError('Admission');
  }

  res.status(200).json({
    success: true,
    data: admission,
  });
});

/**
 * Get all admissions for a patient
 * GET /api/admissions/patient/:patientId
 */
const getPatientAdmissions = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: admissions, error, count } = await supabase
    .from('admissions')
    .select('*', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch admissions: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: admissions,
    pagination: {
      // FIX: was `currentPage`/`totalPages`, but AdmissionSearchResult.
      // fromJson on the Flutter side reads `pagination.page` and
      // `pagination.pages` — the mismatched keys silently fell back to
      // their defaults (page 1, pages 1) every time, so "load more"/page
      // navigation for a patient's admission history never worked.
      page,
      limit,
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * Update admission information
 * PUT /api/admissions/:id
 */
const updateAdmission = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { admissionDiagnosis, expectedDischargeDate, mutationId, baseVersion } = req.validated;

  const updateData = {};
  if (admissionDiagnosis !== undefined) updateData.admission_diagnosis = admissionDiagnosis;
  if (expectedDischargeDate !== undefined) updateData.expected_discharge_date = expectedDischargeDate;

  if (Object.keys(updateData).length === 0) {
    throw new ValidationError('No fields to update');
  }

  const { data: oldAdmission } = await supabase
    .from('admissions')
    .select('*')
    .eq('id', id)
    .single();

  if (!oldAdmission) {
    throw new NotFoundError('Admission');
  }

  // Idempotent replay (Phase 3 — see updatePatient for the pattern).
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied) {
      return res.status(200).json({
        success: true,
        message: 'Admission updated successfully',
        data: oldAdmission,
      });
    }
  }

  // Optimistic concurrency check (Phase 3 — see updatePatient).
  if (baseVersion !== undefined && oldAdmission.version !== baseVersion) {
    if (mutationId) {
      await recordMutation({
        mutationId,
        entityType: 'admission',
        entityId: id,
        operation: 'update',
        appliedBy: userId,
        resultStatus: 'conflict',
      });
    }
    const conflictError = new ConflictError(
      `Admission was modified by someone else (server version ${oldAdmission.version}, you had ${baseVersion}). Refresh and reapply your change.`
    );
    conflictError.details = { serverVersion: oldAdmission.version, yourVersion: baseVersion };
    throw conflictError;
  }

  const { data: admission, error } = await supabase
    .from('admissions')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update admission: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'admissions',
    record_id: id,
    old_data: oldAdmission,
    new_data: admission,
    ip_address: req.auditContext?.ip,
  });

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'admission',
      entityId: id,
      operation: 'update',
      appliedBy: userId,
    });
  }

  res.status(200).json({
    success: true,
    message: 'Admission updated successfully',
    data: admission,
  });
});

/**
 * Transfer patient to another ward
 * POST /api/admissions/:id/transfer
 */
const transferPatient = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { toWardId, toBedId, reason } = req.validated;

  if (!toWardId) {
    throw new ValidationError('toWardId is required');
  }

  const { data: admission } = await supabase
    .from('admissions')
    .select('*')
    .eq('id', id)
    .single();

  if (!admission) {
    throw new NotFoundError('Admission');
  }

  // Verify destination ward exists
  const { data: toWard } = await supabase
    .from('wards')
    .select('id')
    .eq('id', toWardId)
    .single();

  if (!toWard) {
    throw new NotFoundError('Destination ward');
  }

  // If toBedId provided, verify it's available
  if (toBedId) {
    const { data: toBed } = await supabase
      .from('beds')
      .select('id, status')
      .eq('id', toBedId)
      .single();

    if (!toBed) {
      throw new NotFoundError('Destination bed');
    }

    if (toBed.status !== 'available') {
      throw new ValidationError('Destination bed is not available');
    }
  }

  // Create transfer record
  const { data: transfer, error: transferError } = await supabase
    .from('ward_transfers')
    .insert([
      {
        admission_id: id,
        patient_id: admission.patient_id,
        from_ward_id: admission.ward_id,
        from_bed_id: admission.bed_id,
        to_ward_id: toWardId,
        to_bed_id: toBedId || null,
        reason: reason || null,
        transferred_by: userId,
      },
    ])
    .select()
    .single();

  if (transferError) {
    throw new DatabaseError(`Failed to record transfer: ${transferError.message}`);
  }

  // Update admission with new ward and bed
  const updateData = { ward_id: toWardId };
  if (toBedId) updateData.bed_id = toBedId;

  const { data: updatedAdmission } = await supabase
    .from('admissions')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  // Update old bed status to available
  if (admission.bed_id) {
    await supabase
      .from('beds')
      .update({ status: 'available' })
      .eq('id', admission.bed_id);
  }

  // Update new bed status to occupied
  if (toBedId) {
    await supabase
      .from('beds')
      .update({ status: 'occupied' })
      .eq('id', toBedId);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'ward_transfers',
    record_id: transfer.id,
    new_data: transfer,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Patient transferred successfully',
    data: {
      transferId: transfer.id,
      admissionId: id,
      fromWardId: transfer.from_ward_id,
      toWardId: transfer.to_ward_id,
      transferredAt: transfer.transferred_at,
    },
  });
});

/**
 * Discharge patient from ward
 * POST /api/admissions/:id/discharge
 */
const dischargePatient = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { dischargeDestination, dischargeCondition, notes } = req.validated;

  const { data: oldAdmission } = await supabase
    .from('admissions')
    .select('*')
    .eq('id', id)
    .single();

  if (!oldAdmission) {
    throw new NotFoundError('Admission');
  }

  const updateData = {
    status: 'discharged',
    discharge_destination: dischargeDestination || 'home',
    discharge_condition: dischargeCondition || null,
    actual_discharge_date: new Date().toISOString(),
  };

  const { data: admission, error } = await supabase
    .from('admissions')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to discharge patient: ${error.message}`);
  }

  // Free up bed
  if (oldAdmission.bed_id) {
    await supabase
      .from('beds')
      .update({ status: 'available' })
      .eq('id', oldAdmission.bed_id);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'admissions',
    record_id: id,
    old_data: oldAdmission,
    new_data: admission,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Patient discharged successfully',
    data: {
      admissionId: id,
      dischargeDestination: admission.discharge_destination,
      dischargeDate: admission.actual_discharge_date,
    },
  });
});

/**
 * Get available beds in a ward
 * GET /api/wards/:wardId/beds
 */
const getWardBeds = asyncHandler(async (req, res) => {
  const { wardId } = req.params;

  const { data: beds, error } = await supabase
    .from('beds')
    .select('*')
    .eq('ward_id', wardId)
    .order('bed_number');

  if (error) {
    throw new DatabaseError(`Failed to fetch beds: ${error.message}`);
  }

  const availableBeds = beds.filter(b => b.status === 'available');
  const occupiedBeds = beds.filter(b => b.status === 'occupied');

  res.status(200).json({
    success: true,
    data: beds,
    summary: {
      total: beds.length,
      available: availableBeds.length,
      occupied: occupiedBeds.length,
      occupancyRate: ((occupiedBeds.length / beds.length) * 100).toFixed(1) + '%',
    },
  });
});

/**
 * Get ward occupancy status
 * GET /api/wards/:wardId/occupancy
 */
const getWardOccupancy = asyncHandler(async (req, res) => {
  const { wardId } = req.params;

  const { data: beds, error } = await supabase
    .from('beds')
    .select('status')
    .eq('ward_id', wardId);

  if (error) {
    throw new DatabaseError(`Failed to fetch occupancy: ${error.message}`);
  }

  const total = beds.length;
  const occupied = beds.filter(b => b.status === 'occupied').length;
  const available = beds.filter(b => b.status === 'available').length;

  res.status(200).json({
    success: true,
    data: {
      wardId,
      totalBeds: total,
      occupiedBeds: occupied,
      availableBeds: available,
      occupancyRate: total > 0 ? ((occupied / total) * 100).toFixed(1) : 0,
    },
  });
});

/**
 * List all active wards (for ward-selection dropdowns on admission/transfer forms)
 * GET /api/wards
 * ADDED: the Flutter WardBedPicker calls GET /api/admissions/wards to populate
 * the ward dropdown before a wardId is known, but no such route/controller
 * existed — only /wards/:wardId/beds and /wards/:wardId/occupancy did, both
 * of which require a wardId already selected. That 404 was being silently
 * swallowed on the client, so the ward dropdown always rendered empty even
 * though the wards/beds tables have data.
 */
const getAllWards = asyncHandler(async (req, res) => {
  const { data: wards, error } = await supabase
    .from('wards')
    .select('id, department_id, name, ward_code, capacity, ward_type, is_active')
    .eq('is_active', true)
    .order('name');

  if (error) {
    throw new DatabaseError(`Failed to fetch wards: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: wards,
  });
});

/**
 * GET /api/admissions/changes
 * Delta pull for the offline sync engine — same pattern as the other
 * three Phase-1 entities.
 */
const getAdmissionChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  // Joins mirror listAdmissions's select shape — without these the
  // offline cache only has patient_id/ward_id/bed_id, and the admissions
  // screen would show raw UUIDs instead of names (same issue found in
  // getQueueChanges/getAppointmentChanges — fixed the same way here).
  let query = supabase
    .from('admissions')
    .select(`
      *,
      patients(first_name, last_name, hospital_no),
      wards(name),
      beds(bed_number)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: admissions, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch admission changes: ${error.message}`);

  const hasMore = admissions.length === limit;
  const last = admissions[admissions.length - 1];

  res.status(200).json({
    success: true,
    data: admissions.map((a) => ({
      ...a,
      patient_first_name: a.patients?.first_name ?? null,
      patient_last_name: a.patients?.last_name ?? null,
      patient_hospital_no: a.patients?.hospital_no ?? null,
      ward_name: a.wards?.name ?? null,
      bed_number: a.beds?.bed_number ?? null,
      patients: undefined,
      wards: undefined,
      beds: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

module.exports = {
  createAdmission,
  listAdmissions,
  getAdmission,
  getPatientAdmissions,
  updateAdmission,
  transferPatient,
  dischargePatient,
  getAllWards,
  getWardBeds,
  getWardOccupancy,
  getAdmissionChanges,
};
