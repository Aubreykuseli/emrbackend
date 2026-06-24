const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Clinical Notes Controller
 * Handles creation and management of clinical notes (SOAP, progress notes, etc.)
 */

/**
 * Create a new clinical note
 * POST /api/clinical-notes
 */
const createNote = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    encounterId,
    patientId,
    noteType,
    subjective,
    objective,
    assessment,
    plan,
    content,
    presentingComplaint,
    hpc,
    reviewOfSystems,
    examinationFindings,
    differentialDiagnosis,
  } = req.validated;

  // Verify encounter exists
  const { data: encounter } = await supabase
    .from('encounters')
    .select('id, patient_id')
    .eq('id', encounterId)
    .single();

  if (!encounter) {
    throw new NotFoundError('Encounter not found');
  }

  if (encounter.patient_id !== patientId) {
    throw new ValidationError('Patient ID does not match encounter');
  }

  // Create clinical note
  const { data: note, error } = await supabase
    .from('clinical_notes')
    .insert([
      {
        encounter_id: encounterId,
        patient_id: patientId,
        note_type: noteType,
        subjective: subjective || null,
        objective: objective || null,
        assessment: assessment || null,
        plan: plan || null,
        content: content || null,
        presenting_complaint: presentingComplaint || null,
        hpc: hpc || null,
        review_of_systems: reviewOfSystems || null,
        examination_findings: examinationFindings || null,
        differential_diagnosis: differentialDiagnosis || null,
        authored_by: userId,
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create clinical note: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'clinical_notes',
    record_id: note.id,
    new_data: note,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Clinical note created successfully',
    data: {
      noteId: note.id,
      encounterId: note.encounter_id,
      noteType: note.note_type,
      authoredBy: note.authored_by,
      createdAt: note.created_at,
    },
  });
});

/**
 * Get clinical note by ID
 * GET /api/clinical-notes/:id
 */
const getNote = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .select(
      `
      *,
      authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name, role),
      co_signed_by:profiles!clinical_notes_co_signed_by_fkey (id, full_name),
      amended_by:profiles!clinical_notes_amended_by_fkey (id, full_name)
      `
    )
    .eq('id', id)
    .single();

  if (error || !note) {
    throw new NotFoundError('Clinical note not found');
  }

  res.status(200).json({
    success: true,
    data: note,
  });
});

/**
 * Update clinical note
 * PUT /api/clinical-notes/:id
 */
const updateNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const {
    subjective,
    objective,
    assessment,
    plan,
    content,
    presentingComplaint,
    examinationFindings,
    differentialDiagnosis,
  } = req.validated;

  const updateData = {};
  if (subjective !== undefined) updateData.subjective = subjective;
  if (objective !== undefined) updateData.objective = objective;
  if (assessment !== undefined) updateData.assessment = assessment;
  if (plan !== undefined) updateData.plan = plan;
  if (content !== undefined) updateData.content = content;
  if (presentingComplaint !== undefined) updateData.presenting_complaint = presentingComplaint;
  if (examinationFindings !== undefined) updateData.examination_findings = examinationFindings;
  if (differentialDiagnosis !== undefined) updateData.differential_diagnosis = differentialDiagnosis;

  if (Object.keys(updateData).length === 0) {
    throw new ValidationError('No fields to update');
  }

  const { data: oldNote } = await supabase
    .from('clinical_notes')
    .select('*')
    .eq('id', id)
    .single();

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update clinical note: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'clinical_notes',
    record_id: id,
    old_data: oldNote,
    new_data: note,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Clinical note updated successfully',
    data: note,
  });
});

/**
 * Get all notes for an encounter
 * GET /api/clinical-notes/encounter/:encounterId
 */
const getEncounterNotes = asyncHandler(async (req, res) => {
  const { encounterId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: notes, error, count } = await supabase
    .from('clinical_notes')
    .select('*, authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name)', { count: 'exact' })
    .eq('encounter_id', encounterId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch notes: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: notes,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Get all notes for a patient
 * GET /api/clinical-notes/patient/:patientId
 */
const getPatientNotes = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: notes, error, count } = await supabase
    .from('clinical_notes')
    .select('*, authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name)', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch notes: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: notes,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Sign/co-sign a clinical note
 * POST /api/clinical-notes/:id/sign
 */
const signNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;

  const { data: oldNote } = await supabase
    .from('clinical_notes')
    .select('*')
    .eq('id', id)
    .single();

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update({
      co_signed_by: userId,
      signed_at: new Date().toISOString(),
    })
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to sign note: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'clinical_notes',
    record_id: id,
    old_data: oldNote,
    new_data: note,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Clinical note signed successfully',
    data: note,
  });
});

/**
 * Amend/correct a clinical note
 * POST /api/clinical-notes/:id/amend
 */
const amendNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { amendmentReason, ...amendmentFields } = req.validated;

  const updateData = {
    is_amended: true,
    amended_at: new Date().toISOString(),
    amended_by: userId,
    amendment_reason: amendmentReason,
    ...amendmentFields,
  };

  const { data: oldNote } = await supabase
    .from('clinical_notes')
    .select('*')
    .eq('id', id)
    .single();

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to amend note: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'clinical_notes',
    record_id: id,
    old_data: oldNote,
    new_data: note,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Clinical note amended successfully',
    data: note,
  });
});

module.exports = {
  createNote,
  getNote,
  updateNote,
  getEncounterNotes,
  getPatientNotes,
  signNote,
  amendNote,
};
