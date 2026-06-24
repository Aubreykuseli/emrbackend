const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { emergencyTriageSchema } = require('../utils/validators');
const emergencyController = require('../controllers/emergency.controller');

const router = express.Router();

/**
 * Emergency & Triage Routes
 * POST   /api/emergency/triage       - Register emergency patient & triage
 * GET    /api/emergency/triage/:id   - Get triage details
 * GET    /api/emergency/queue        - Get emergency department queue
 * PUT    /api/emergency/triage/:id   - Update triage score
 * POST   /api/emergency/resuscitate  - Start resuscitation
 * GET    /api/emergency/resuscitate/:id - Get resuscitation record
 * POST   /api/emergency/escalate     - Escalate to ICU/HDU
 */

router.post(
  '/triage',
  authenticate,
  authorize('receptionist', 'nurse', 'clinician', 'medical_director'),
  validate(emergencyTriageSchema),
  emergencyController.registerAndTriage
);

router.get(
  '/triage/:id',
  authenticate,
  emergencyController.getTriageRecord
);

router.get(
  '/queue',
  authenticate,
  emergencyController.getEmergencyQueue
);

router.put(
  '/triage/:id',
  authenticate,
  authorize('nurse', 'clinician', 'medical_director'),
  emergencyController.updateTriageScore
);

router.post(
  '/resuscitate',
  authenticate,
  authorize('clinician', 'medical_director'),
  emergencyController.startResuscitation
);

router.get(
  '/resuscitate/:id',
  authenticate,
  emergencyController.getResuscitationRecord
);

router.post(
  '/escalate',
  authenticate,
  authorize('clinician', 'medical_director'),
  emergencyController.escalateToICU
);

module.exports = router;
