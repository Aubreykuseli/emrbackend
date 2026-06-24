const express = require('express');
const { validate } = require('../utils/validators');
const {
  clinicalNoteCreateSchema,
  clinicalNoteUpdateSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const clinicalNotesController = require('../controllers/clinical-notes.controller');

const router = express.Router();

/**
 * Clinical Notes Routes
 * All routes require authentication
 */

/**
 * POST /api/clinical-notes
 * Create a new clinical note (SOAP, progress, etc.)
 * Allowed roles: clinician, nurse, medical_director, admin
 */
router.post(
  '/',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(clinicalNoteCreateSchema),
  clinicalNotesController.createNote
);

/**
 * GET /api/clinical-notes/:id
 * Get clinical note by ID
 */
router.get(
  '/:id',
  authenticate,
  clinicalNotesController.getNote
);

/**
 * PUT /api/clinical-notes/:id
 * Update clinical note (amend/modify)
 */
router.put(
  '/:id',
  authenticate,
  validate(clinicalNoteUpdateSchema),
  clinicalNotesController.updateNote
);

/**
 * GET /api/clinical-notes/encounter/:encounterId
 * Get all notes for an encounter
 */
router.get(
  '/encounter/:encounterId',
  authenticate,
  validate(paginationSchema),
  clinicalNotesController.getEncounterNotes
);

/**
 * GET /api/clinical-notes/patient/:patientId
 * Get all notes for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  clinicalNotesController.getPatientNotes
);

/**
 * POST /api/clinical-notes/:id/sign
 * Sign/co-sign a clinical note
 */
router.post(
  '/:id/sign',
  authenticate,
  clinicalNotesController.signNote
);

/**
 * POST /api/clinical-notes/:id/amend
 * Amend/correct a clinical note
 */
router.post(
  '/:id/amend',
  authenticate,
  validate(clinicalNoteUpdateSchema),
  clinicalNotesController.amendNote
);

module.exports = router;
