const express = require('express');
const { validate } = require('../utils/validators');
const {
  clinicalNoteCreateSchema,
  clinicalNoteUpdateSchema,
  clinicalNoteListSchema,
  clinicalNoteCommentSchema,
  clinicalNoteCosignSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const clinicalNotesController = require('../controllers/clinical-notes.controller');

// Every role that can write or review a clinical note. Fine-grained rules
// (can't co-sign your own note, only the author can edit/submit a draft,
// drafts are private to their author, only students go through the
// co-sign gate) are enforced in the controller, not here.
const CLINICAL_NOTE_ROLES = [
  USER_ROLES.STUDENT,
  USER_ROLES.SUPERVISOR,
  USER_ROLES.NURSE,
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.SURGEON,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const router = express.Router();

/**
 * Clinical Notes Routes
 * All routes require authentication
 */

/**
 * POST /api/clinical-notes
 * Create a new clinical note (SOAP, progress, etc.) — always as a draft.
 * Allowed roles: everyone in the clinical-notes workflow, including
 * students now that drafts exist and are private to their author.
 */
router.post(
  '/',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteCreateSchema),
  clinicalNotesController.createNote
);

/**
 * GET /api/clinical-notes
 * List/search clinical notes across every patient (paginated,
 * filterable, sortable). ADDED so the standalone Clinical Notes screen
 * shows all notes by default instead of requiring a patient first.
 * Must be registered before GET /:id below.
 */
router.get(
  '/',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteListSchema),
  clinicalNotesController.listNotes
);

/**
 * GET /api/clinical-notes/pending-cosign
 * Cross-patient queue of notes awaiting the requester's co-sign.
 * IMPORTANT: must be registered before GET /:id, or Express will treat
 * "pending-cosign" as an :id value and this route will never match.
 */
router.get(
  '/pending-cosign',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  clinicalNotesController.getPendingCosignQueue
);

/**
 * GET /api/clinical-notes/:id
 * Get clinical note by ID
 */
router.get(
  '/:id',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  clinicalNotesController.getNote
);

/**
 * PUT /api/clinical-notes/:id
 * Update clinical note content — author only, draft-only.
 */
router.put(
  '/:id',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteUpdateSchema),
  clinicalNotesController.updateNote
);

/**
 * POST /api/clinical-notes/:id/submit
 * Submit a draft — student notes go to pending_cosign, every other
 * role's note goes straight to final.
 */
router.post(
  '/:id/submit',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  clinicalNotesController.submitNote
);

/**
 * GET /api/clinical-notes/encounter/:encounterId
 * Get all notes for an encounter
 */
router.get(
  '/encounter/:encounterId',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(paginationSchema),
  clinicalNotesController.getEncounterNotes
);

/**
 * GET /api/clinical-notes/patient/:patientId
 * Get all notes for a patient. Supports ?status= and
 * ?pendingMyCosign=true on top of pagination.
 */
router.get(
  '/patient/:patientId',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(paginationSchema),
  clinicalNotesController.getPatientNotes
);

/**
 * POST /api/clinical-notes/:id/sign
 * Co-sign a note pending co-sign — supervisor/clinician approval gate
 * for a student note. Optional comment.
 */
router.post(
  '/:id/sign',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteCosignSchema),
  clinicalNotesController.signNote
);

/**
 * POST /api/clinical-notes/:id/amend
 * Amend/correct a clinical note (finalized notes only)
 */
router.post(
  '/:id/amend',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteUpdateSchema),
  clinicalNotesController.amendNote
);

/**
 * POST /api/clinical-notes/:id/comments
 * Freeform teaching/feedback thread, separate from the co-sign gate.
 */
router.post(
  '/:id/comments',
  authenticate,
  authorize(...CLINICAL_NOTE_ROLES),
  validate(clinicalNoteCommentSchema),
  clinicalNotesController.addComment
);

module.exports = router;
