const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Prescriptions & Pharmacy Controller
 */

/**
 * Create a new prescription
 * POST /api/prescriptions
 */
const createPrescription = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    drugId,
    drugName,
    formulation,
    strength,
    dose,
    route,
    frequency,
    duration,
    quantity,
    indication,
    specialInstructions,
    refillsAllowed,
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

  // Create prescription
  const { data: prescription, error } = await supabase
    .from('prescriptions')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        drug_id: drugId || null,
        drug_name: drugName,
        formulation: formulation || null,
        strength: strength || null,
        dose,
        route,
        frequency,
        duration: duration || null,
        quantity: quantity || null,
        indication: indication || null,
        special_instructions: specialInstructions || null,
        refills_allowed: refillsAllowed || 0,
        status: 'active',
        prescribed_by: userId,
        valid_until: new Date(Date.now() + 90 * 24 * 60 * 60 * 1000).toISOString().split('T')[0], // 90 days default
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create prescription: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'prescriptions',
    record_id: prescription.id,
    new_data: prescription,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Prescription created successfully',
    data: {
      prescriptionId: prescription.id,
      patientId: prescription.patient_id,
      drugName: prescription.drug_name,
      dose: prescription.dose,
      frequency: prescription.frequency,
      status: prescription.status,
      createdAt: prescription.created_at,
    },
  });
});

/**
 * Get prescription by ID
 * GET /api/prescriptions/:id
 */
const getPrescription = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: prescription, error } = await supabase
    .from('prescriptions')
    .select('*, prescribed_by:profiles!prescriptions_prescribed_by_fkey (id, full_name)')
    .eq('id', id)
    .single();

  if (error || !prescription) {
    throw new NotFoundError('Prescription not found');
  }

  res.status(200).json({
    success: true,
    data: prescription,
  });
});

/**
 * Get all prescriptions for a patient
 * GET /api/prescriptions/patient/:patientId
 */
const getPatientPrescriptions = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: prescriptions, error, count } = await supabase
    .from('prescriptions')
    .select('*', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch prescriptions: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: prescriptions,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Update prescription
 * PUT /api/prescriptions/:id
 */
const updatePrescription = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { dose, frequency, duration, specialInstructions } = req.validated;

  const updateData = {};
  if (dose !== undefined) updateData.dose = dose;
  if (frequency !== undefined) updateData.frequency = frequency;
  if (duration !== undefined) updateData.duration = duration;
  if (specialInstructions !== undefined) updateData.special_instructions = specialInstructions;

  if (Object.keys(updateData).length === 0) {
    throw new ValidationError('No fields to update');
  }

  const { data: oldPrescription } = await supabase
    .from('prescriptions')
    .select('*')
    .eq('id', id)
    .single();

  const { data: prescription, error } = await supabase
    .from('prescriptions')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update prescription: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'prescriptions',
    record_id: id,
    old_data: oldPrescription,
    new_data: prescription,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Prescription updated successfully',
    data: prescription,
  });
});

/**
 * Record dispensing of medication
 * POST /api/prescriptions/:id/dispense
 */
const dispensePrescription = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { quantityDispensed, batchNo, expiryDate, counsellingGiven } = req.validated;

  if (!quantityDispensed) {
    throw new ValidationError('Quantity dispensed is required');
  }

  const { data: prescription } = await supabase
    .from('prescriptions')
    .select('*')
    .eq('id', id)
    .single();

  if (!prescription) {
    throw new NotFoundError('Prescription not found');
  }

  // Create dispense record
  const { data: dispenseRecord, error } = await supabase
    .from('dispense_records')
    .insert([
      {
        prescription_id: id,
        patient_id: prescription.patient_id,
        drug_id: prescription.drug_id || null,
        batch_no: batchNo || null,
        expiry_date: expiryDate || null,
        quantity_dispensed: quantityDispensed,
        unit: 'tablet', // default
        status: 'dispensed',
        counselling_given: counsellingGiven || false,
        dispensed_by: userId,
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to record dispensing: ${error.message}`);
  }

  // Update prescription status
  const newStatus = quantityDispensed >= (prescription.quantity || 0) ? 'dispensed' : 'partially_dispensed';

  await supabase
    .from('prescriptions')
    .update({ status: newStatus })
    .eq('id', id);

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'dispense_records',
    record_id: dispenseRecord.id,
    new_data: dispenseRecord,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Medication dispensed successfully',
    data: {
      dispenseId: dispenseRecord.id,
      prescriptionId: id,
      quantityDispensed: dispenseRecord.quantity_dispensed,
      status: newStatus,
    },
  });
});

/**
 * Cancel a prescription
 * POST /api/prescriptions/:id/cancel
 */
const cancelPrescription = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { reason } = req.validated;

  const { data: oldPrescription } = await supabase
    .from('prescriptions')
    .select('*')
    .eq('id', id)
    .single();

  const { data: prescription, error } = await supabase
    .from('prescriptions')
    .update({
      status: 'cancelled',
    })
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to cancel prescription: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'prescriptions',
    record_id: id,
    old_data: oldPrescription,
    new_data: prescription,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Prescription cancelled successfully',
    data: prescription,
  });
});

/**
 * Get all prescriptions for an encounter
 * GET /api/prescriptions/encounter/:encounterId
 */
const getEncounterPrescriptions = asyncHandler(async (req, res) => {
  const { encounterId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: prescriptions, error, count } = await supabase
    .from('prescriptions')
    .select('*', { count: 'exact' })
    .eq('encounter_id', encounterId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch prescriptions: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: prescriptions,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

module.exports = {
  createPrescription,
  getPrescription,
  getPatientPrescriptions,
  updatePrescription,
  dispensePrescription,
  cancelPrescription,
  getEncounterPrescriptions,
};
