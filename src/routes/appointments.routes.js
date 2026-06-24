const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { appointmentCreateSchema, appointmentUpdateSchema } = require('../utils/validators');
const appointmentController = require('../controllers/appointments.controller');

const router = express.Router();

/**
 * Appointments & Queue Management Routes
 * POST   /api/appointments         - Book appointment
 * GET    /api/appointments/:id     - Get appointment details
 * GET    /api/appointments/patient/:patientId - Get patient's appointments
 * PUT    /api/appointments/:id     - Update appointment
 * POST   /api/appointments/:id/cancel - Cancel appointment
 * GET    /api/appointments/clinic/:clinicId/queue - Get clinic queue
 * POST   /api/appointments/check-in - Check in patient
 * POST   /api/appointments/complete - Mark appointment complete
 */

router.post(
  '/',
  authenticate,
  authorize('receptionist', 'clinician', 'medical_director'),
  validate(appointmentCreateSchema),
  appointmentController.bookAppointment
);

router.get(
  '/:id',
  authenticate,
  appointmentController.getAppointment
);

router.get(
  '/patient/:patientId',
  authenticate,
  appointmentController.getPatientAppointments
);

router.put(
  '/:id',
  authenticate,
  authorize('receptionist', 'clinician', 'medical_director'),
  validate(appointmentUpdateSchema),
  appointmentController.updateAppointment
);

router.post(
  '/:id/cancel',
  authenticate,
  appointmentController.cancelAppointment
);

router.get(
  '/clinic/:clinicId/queue',
  authenticate,
  appointmentController.getClinicQueue
);

router.post(
  '/check-in',
  authenticate,
  validate(appointmentCreateSchema.pick({ appointmentId: true })),
  appointmentController.checkInPatient
);

/**
 * PUT /api/appointments/queue/:queueId/status
 * Update queue entry status (called, fast-tracked, skipped, completed)
 * Roles: Authenticated
 */
router.put(
  '/queue/:queueId/status',
  authenticate,
  appointmentController.updateQueueStatus
);

router.post(
  '/complete',
  authenticate,
  appointmentController.completeAppointment
);

module.exports = router;
