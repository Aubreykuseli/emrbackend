const express = require('express');
const { USER_ROLES } = require('../utils/constants');
const { authenticate, authorize } = require('../middleware/auth');
const {
  validate,
  emergencyTriageSchema,
  emergencyTriageUpdateSchema,
  emergencyQueueSchema,
  emergencyChangesSchema,
  resuscitationCreateSchema,
  resuscitationUpdateSchema,
  emergencyEscalationSchema,
} = require('../utils/validators');
const emergencyController = require('../controllers/emergency.controller');

const router = express.Router();

/**
 * Emergency & Triage Routes
 * POST   /api/emergency/triage         - Register emergency patient & triage
 * GET    /api/emergency/triage/:id     - Get triage/ED registration details
 * GET    /api/emergency/queue          - Get emergency department queue
 * PUT    /api/emergency/triage/:id     - Update triage assessment/disposition
 * POST   /api/emergency/resuscitate    - Start resuscitation
 * GET    /api/emergency/resuscitate/:id - Get resuscitation record
 * PUT    /api/emergency/resuscitate/:id - Record resuscitation outcome
 * POST   /api/emergency/escalate       - Escalate to ICU/HDU/theatre
 *
 * FIX: PUT /triage/:id, POST /resuscitate, and POST /escalate previously had
 * no `validate()` middleware wired in at all, so each controller's
 * `req.validated` destructure threw before ever reaching the database —
 * every Triage-update/Resuscitate/Escalate request 500'd regardless of
 * role or input. Also added SUPER_ADMIN/SYSTEM_ADMIN/CLINICAL_OFFICER to
 * every route below for consistency with every other clinical module
 * (admissions, appointments, etc. all allow those roles through) — they
 * were missing here, so an admin account couldn't even open the ED screen.
 */

router.post(
  '/triage',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(emergencyTriageSchema),
  emergencyController.registerAndTriage
);

/**
 * GET /api/emergency/queue
 * FIX: must be registered before GET /triage/:id below — /triage/:id is a
 * single-segment param route directly under /triage, so this is safe as
 * long as it stays a sibling path (/queue) rather than nested under
 * /triage; kept here for readability alongside the rest of the queue/
 * triage group.
 */
router.get(
  '/queue',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(emergencyQueueSchema),
  emergencyController.getEmergencyQueue
);

router.get(
  '/triage/:id',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  emergencyController.getTriageRecord
);

router.put(
  '/triage/:id',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(emergencyTriageUpdateSchema),
  emergencyController.updateTriageScore
);

router.post(
  '/resuscitate',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(resuscitationCreateSchema),
  emergencyController.startResuscitation
);

router.get(
  '/resuscitate/:id',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  emergencyController.getResuscitationRecord
);

/**
 * PUT /api/emergency/resuscitate/:id
 * ADDED: there was previously no way to ever record a resuscitation's
 * outcome (ROSC time, medications, defib count, duration) once started.
 */
router.put(
  '/resuscitate/:id',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(resuscitationUpdateSchema),
  emergencyController.updateResuscitation
);

/**
 * GET /api/emergency/changes
 * ADDED — offline delta-sync pull, mirrors GET /admissions/changes.
 * Requires migrations/2026071601_emergency_offline_sync.sql to have been
 * run (adds updated_at/version to emergency_registrations).
 */
router.get(
  '/changes',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(emergencyChangesSchema),
  emergencyController.getEmergencyChanges
);

router.post(
  '/escalate',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(emergencyEscalationSchema),
  emergencyController.escalatePatient
);

module.exports = router;
