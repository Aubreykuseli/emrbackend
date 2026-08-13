const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  AuthorizationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Clinical Notes Controller
 * Handles creation and management of clinical notes (SOAP, progress, etc.)
 *
 * FIX / EXTENSION: this used to have no draft/final concept at all —
 * createNote wrote a note straight into existence, updateNote let anyone
 * edit any note at any time, and signNote let anyone "sign" any note
 * with no state check and no restriction on co-signing your own note.
 * This adds the student/supervisor workflow that was asked for: a
 * student's note is a private draft until they submit it, at which point
 * it's locked from further silent edits and awaits a supervisor's
 * co-sign; every other role's note is final as soon as it's submitted
 * (no co-sign step for them). A comment thread sits alongside the
 * co-sign gate as a separate, non-blocking teaching/feedback channel.
 */

const NOTE_SELECT = `
  *,
  authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name, role),
  co_signed_by:profiles!clinical_notes_co_signed_by_fkey (id, full_name),
  amended_by:profiles!clinical_notes_amended_by_fkey (id, full_name)
`;

/** Only a 'student' authored note goes through the mandatory co-sign gate. */
const requiresCosign = (authorRole) => authorRole === 'student';

/** Anyone senior enough to supervise can co-sign — not students. */
const canCosign = (role) => !!role && role !== 'student';

/** A draft is only ever visible to the person who wrote it. */
const assertVisible = (note, userId) => {
  if (note.status === 'draft' && note.authored_by !== userId && note.authored_by?.id !== userId) {
    throw new AuthorizationError('This draft is only visible to its author');
  }
};

const fetchComments = async (noteId) => {
  const { data: comments, error } = await supabase
    .from('clinical_note_comments')
    .select('id, body, created_at, author:profiles(id, full_name, role)')
    .eq('note_id', noteId)
    .order('created_at', { ascending: true });
  if (error) throw new DatabaseError(error.message);
  return comments;
};

/**
 * Create a new clinical note
 * POST /api/clinical-notes
 *
 * Always created as a draft, regardless of author role — submitting
 * (see submitNote) is a separate, explicit step.
 */
const createNote = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const authorRole = req.user?.role;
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
    throw new NotFoundError('Encounter');
  }

  if (encounter.patient_id !== patientId) {
    throw new ValidationError('Patient ID does not match encounter');
  }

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
        author_role: authorRole,
        status: 'draft',
      },
    ])
    .select(NOTE_SELECT)
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create clinical note: ${error.message}`);
  }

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
    message: 'Draft note created',
    data: note,
  });
});

/**
 * Get clinical note by ID
 * GET /api/clinical-notes/:id
 */
const getNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;

  const { data: note, error } = await supabase.from('clinical_notes').select(NOTE_SELECT).eq('id', id).single();

  if (error || !note) {
    throw new NotFoundError('Clinical note');
  }

  assertVisible(note, userId);
  const comments = await fetchComments(id);

  res.status(200).json({
    success: true,
    data: { ...note, comments },
  });
});

/**
 * Update clinical note content
 * PUT /api/clinical-notes/:id
 *
 * FIX: previously any authenticated user could update any note at any
 * time — no author check, no status check. Now restricted to the
 * author, and only while the note is still a draft; once submitted a
 * note is append-only (comments) or gets superseded by an amendment
 * (see amendNote), never silently edited.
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

  const { data: oldNote } = await supabase.from('clinical_notes').select('*').eq('id', id).single();
  if (!oldNote) throw new NotFoundError('Clinical note');
  if (oldNote.authored_by !== userId) throw new AuthorizationError('Only the author can edit this note');
  if (oldNote.status !== 'draft') throw new ValidationError('Only draft notes can be edited — submitted notes are append-only (add a comment) or corrected via an amendment');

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

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update(updateData)
    .eq('id', id)
    .select(NOTE_SELECT)
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update clinical note: ${error.message}`);
  }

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
 * Submit a draft for finalization
 * POST /api/clinical-notes/:id/submit
 *
 * Student notes -> pending_cosign (awaiting a supervisor).
 * Every other role's notes -> final immediately (no co-sign step).
 */
const submitNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;

  const { data: existing } = await supabase
    .from('clinical_notes')
    .select('id, authored_by, author_role, status')
    .eq('id', id)
    .single();
  if (!existing) throw new NotFoundError('Clinical note');
  if (existing.authored_by !== userId) throw new AuthorizationError('Only the author can submit this note');
  if (existing.status !== 'draft') throw new ValidationError('Only draft notes can be submitted');

  const nextStatus = requiresCosign(existing.author_role) ? 'pending_cosign' : 'final';

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update({ status: nextStatus, submitted_at: new Date().toISOString() })
    .eq('id', id)
    .select(NOTE_SELECT)
    .single();
  if (error) throw new DatabaseError(`Failed to submit note: ${error.message}`);

  res.status(200).json({
    success: true,
    message: nextStatus === 'pending_cosign' ? 'Submitted for co-sign' : 'Note finalized',
    data: note,
  });
});

/**
 * Get all notes for an encounter
 * GET /api/clinical-notes/encounter/:encounterId
 *
 * Draft-privacy: a draft only shows up for its own author.
 */
const getEncounterNotes = asyncHandler(async (req, res) => {
  const { encounterId } = req.params;
  const { page = 1, limit = 20 } = req.validated;
  const userId = req.user?.userId;

  const offset = (page - 1) * limit;

  const { data: notes, error, count } = await supabase
    .from('clinical_notes')
    .select('*, authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name, role)', { count: 'exact' })
    .eq('encounter_id', encounterId)
    .or(`status.neq.draft,authored_by.eq.${userId}`)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch notes: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: notes,
    pagination: { currentPage: page, limit, total: count, totalPages: Math.ceil(count / limit) },
  });
});

/**
 * Get all notes for a patient
 * GET /api/clinical-notes/patient/:patientId
 *
 * Supports ?status= and ?pendingMyCosign=true (notes awaiting the
 * requester's co-sign) on top of the original pagination-only behavior.
 */
const getPatientNotes = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;
  const { status, pendingMyCosign } = req.query;
  const userId = req.user?.userId;

  const offset = (page - 1) * limit;

  let query = supabase
    .from('clinical_notes')
    .select('*, authored_by:profiles!clinical_notes_authored_by_fkey (id, full_name, role)', { count: 'exact' })
    .eq('patient_id', patientId);

  if (status) query = query.eq('status', status);
  if (pendingMyCosign === 'true') {
    if (!canCosign(req.user?.role)) throw new AuthorizationError('Your role cannot co-sign notes');
    query = query.eq('status', 'pending_cosign');
  }

  query = query.or(`status.neq.draft,authored_by.eq.${userId}`);

  const { data: notes, error, count } = await query
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch notes: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: notes,
    pagination: { currentPage: page, limit, total: count, totalPages: Math.ceil(count / limit) },
  });
});

/**
 * Co-sign a clinical note
 * POST /api/clinical-notes/:id/sign
 *
 * FIX: previously anyone could "sign" any note at any time, including
 * their own. Now restricted to notes actually awaiting co-sign, by a
 * role that isn't 'student', and never by the note's own author.
 */
const signNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const role = req.user?.role;
  const comment = req.validated?.comment || req.body?.comment;

  if (!canCosign(role)) throw new AuthorizationError('Your role cannot co-sign notes');

  const { data: oldNote } = await supabase.from('clinical_notes').select('*').eq('id', id).single();
  if (!oldNote) throw new NotFoundError('Clinical note');
  if (oldNote.status !== 'pending_cosign') {
    throw new ValidationError('Only notes pending co-sign can be co-signed');
  }
  if (oldNote.authored_by === userId) {
    throw new AuthorizationError('You cannot co-sign your own note');
  }

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update({
      co_signed_by: userId,
      signed_at: new Date().toISOString(),
      status: 'cosigned',
      cosign_comment: comment || null,
    })
    .eq('id', id)
    .select(NOTE_SELECT)
    .single();

  if (error) {
    throw new DatabaseError(`Failed to sign note: ${error.message}`);
  }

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
    message: 'Clinical note co-signed',
    data: note,
  });
});

/**
 * Amend/correct a clinical note
 * POST /api/clinical-notes/:id/amend
 *
 * FIX: added a status guard — a draft or a note still awaiting co-sign
 * isn't "amended", it's just edited (or discarded); amendment is
 * specifically the correction mechanism for something already final.
 */
const amendNote = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { amendmentReason, ...amendmentFields } = req.validated;

  const { data: oldNote } = await supabase.from('clinical_notes').select('*').eq('id', id).single();
  if (!oldNote) throw new NotFoundError('Clinical note');
  if (oldNote.status === 'draft' || oldNote.status === 'pending_cosign') {
    throw new ValidationError('Only a finalized (final/cosigned) note can be amended');
  }

  const updateData = {
    is_amended: true,
    amended_at: new Date().toISOString(),
    amended_by: userId,
    amendment_reason: amendmentReason,
    ...amendmentFields,
  };

  const { data: note, error } = await supabase
    .from('clinical_notes')
    .update(updateData)
    .eq('id', id)
    .select(NOTE_SELECT)
    .single();

  if (error) {
    throw new DatabaseError(`Failed to amend note: ${error.message}`);
  }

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

/**
 * Add a comment to a note
 * POST /api/clinical-notes/:id/comments
 *
 * Freeform teaching/feedback thread, separate from the co-sign gate —
 * open to anyone who could view the note in the first place.
 */
const addComment = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { body } = req.validated;

  const { data: note } = await supabase.from('clinical_notes').select('id, status, authored_by').eq('id', id).single();
  if (!note) throw new NotFoundError('Clinical note');
  assertVisible(note, userId);

  const { data: comment, error } = await supabase
    .from('clinical_note_comments')
    .insert([{ note_id: id, author_id: userId, body }])
    .select('id, body, created_at, author:profiles(id, full_name, role)')
    .single();

  if (error) throw new DatabaseError(`Failed to add comment: ${error.message}`);

  res.status(201).json({ success: true, data: comment });
});

/**
 * Get the cross-patient "pending my co-sign" queue
 * GET /api/clinical-notes/pending-cosign
 *
 * The patient-scoped getPatientNotes already supports ?pendingMyCosign=true,
 * but a supervisor's actual workflow is "show me everything waiting on my
 * signature, across every student, right now" — not one patient at a
 * time. This is what backs the standalone Clinical Notes screen (reached
 * from the sidebar, with no patient already selected).
 */
const getPendingCosignQueue = asyncHandler(async (req, res) => {
  const role = req.user?.role;
  if (!canCosign(role)) throw new AuthorizationError('Your role cannot co-sign notes');

  const { data: notes, error } = await supabase
    .from('clinical_notes')
    .select(
      `${NOTE_SELECT}, patient:patients (id, first_name, last_name, hospital_no)`
    )
    .eq('status', 'pending_cosign')
    .order('submitted_at', { ascending: true });

  if (error) throw new DatabaseError(`Failed to fetch pending co-sign queue: ${error.message}`);

  res.status(200).json({ success: true, data: notes, count: notes.length });
});

/**
 * GET /api/clinical-notes
 * List/search clinical notes across every patient (paginated, filterable,
 * sortable). ADDED so the Clinical Notes screen's main table doesn't
 * require picking a patient first — same shape as listVitals/
 * listPrescriptions. Other authors' drafts are excluded (see
 * assertVisible above); a user's own drafts are included.
 */
const listNotes = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    status,
    noteType,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';
  // FIX: was req.user?.id — middleware sets req.user.userId (not .id, see
  // every other handler in this file), so this was always undefined and
  // got interpolated into the query as the literal string "undefined",
  // which Postgres rejects as an invalid uuid.
  const userId = req.user?.userId;

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%`
      );
    if (patientSearchError) {
      throw new DatabaseError(`Failed to search clinical notes: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('clinical_notes')
    .select(
      `${NOTE_SELECT}, patient:patients (id, first_name, last_name, hospital_no)`,
      { count: 'exact' }
    )
    // A draft is only visible to whoever wrote it — every other status
    // (pending_cosign, cosigned, final) is visible to everyone, same
    // rule assertVisible enforces on the single-note read path.
    .or(`status.neq.draft,authored_by.eq.${userId}`);

  if (search) {
    const orFilters = [`content.ilike.%${search}%`, `assessment.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (status) query = query.eq('status', status);
  if (noteType) query = query.eq('note_type', noteType);

  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: notes, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to fetch clinical notes: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: notes,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

module.exports = {
  createNote,
  getNote,
  updateNote,
  submitNote,
  getEncounterNotes,
  getPatientNotes,
  getPendingCosignQueue,
  listNotes,
  signNote,
  amendNote,
  addComment,
};
