const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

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
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

  // Verify ward exists
  const { data: ward } = await supabase
    .from('wards')
    .select('id')
    .eq('id', wardId)
    .single();

  if (!ward) {
    throw new NotFoundError('Ward not found');
  }

  // If bedId provided, verify bed exists and is available
  if (bedId) {
    const { data: bed } = await supabase
      .from('beds')
      .select('id, status')
      .eq('id', bedId)
      .single();

    if (!bed) {
      throw new NotFoundError('Bed not found');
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
    throw new NotFoundError('Admission not found');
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
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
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
  const { admissionDiagnosis, expectedDischargeDate } = req.validated;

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
    throw new NotFoundError('Admission not found');
  }

  // Verify destination ward exists
  const { data: toWard } = await supabase
    .from('wards')
    .select('id')
    .eq('id', toWardId)
    .single();

  if (!toWard) {
    throw new NotFoundError('Destination ward not found');
  }

  // If toBedId provided, verify it's available
  if (toBedId) {
    const { data: toBed } = await supabase
      .from('beds')
      .select('id, status')
      .eq('id', toBedId)
      .single();

    if (!toBed) {
      throw new NotFoundError('Destination bed not found');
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
    throw new NotFoundError('Admission not found');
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

module.exports = {
  createAdmission,
  getAdmission,
  getPatientAdmissions,
  updateAdmission,
  transferPatient,
  dischargePatient,
  getWardBeds,
  getWardOccupancy,
};
