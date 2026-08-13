const express = require('express');
const { USER_ROLES } = require('../utils/constants');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const {
  appointmentCreateSchema,
  appointmentUpdateSchema,
  appointmentSearchSchema,
  appointmentChangesSchema,
  appointmentActionSchema,
  appointmentCancelSchema,
  queueStatusUpdateSchema,
  appointmentIdParamSchema,
  patientIdParamSchema,
  clinicIdParamSchema,
} = require('../utils/validators');
const appointmentController = require('../controllers/appointments.controller');
const queueController = require('../controllers/queue.controller');

const router = express.Router();

// ── POST (book) ────────────────────────────────────────────────
router.post(
  '/',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentCreateSchema),
  appointmentController.bookAppointment
);

// ── FIX: specific static paths BEFORE parameterised /:id ───────

// GET  /clinic/:clinicId/queue
router.get(
  '/clinic/:clinicId/queue',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(clinicIdParamSchema),
  appointmentController.getClinicQueue
);

// GET  /patient/:patientId
// FIX: was missing authorize() entirely — any authenticated user could pull
// any patient's full appointment history
router.get(
  '/patient/:patientId',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(patientIdParamSchema),
  appointmentController.getPatientAppointments
);

// POST /check-in
// Alias to the queue controller to keep check-in flow centralized
router.post(
  '/check-in',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.NURSE, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentActionSchema),
  queueController.checkInPatient
);

// POST /complete
router.post(
  '/complete',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentActionSchema),
  appointmentController.completeAppointment
);

// GET  /  (search/list)
// FIX: was missing authorize() entirely — any authenticated user could list/search all appointments
router.get(
  '/',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentSearchSchema),
  appointmentController.searchAppointments
);

// GET  /export
router.get(
  '/export',
  authenticate,
  authorize(USER_ROLES.DATA_MANAGER, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  appointmentController.exportAppointments
);

// GET  /changes
// Delta pull for the offline sync engine — must stay above the
// parameterised /:id routes below, same reasoning as every other
// static-path-before-:id route in this file.
router.get(
  '/changes',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentChangesSchema),
  appointmentController.getAppointmentChanges
);

// ── Parameterised routes LAST ──────────────────────────────────

// GET  /:id  (parameter route kept after static routes to avoid colliding with 'export')
// FIX: was missing authorize() entirely — any authenticated user could view any single appointment
router.get(
  '/:id',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentIdParamSchema),
  appointmentController.getAppointment
);

// PUT  /:id
// FIX: added ownership check note — any clinician could edit any other's appointments;
//      authorization restricts by role; ownership must be enforced in controller if needed
router.put(
  '/:id',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentIdParamSchema),
  validate(appointmentUpdateSchema),
  appointmentController.updateAppointment
);

// POST /:id/cancel
// FIX: was missing authorize() entirely — any authenticated user could cancel
router.post(
  '/:id/cancel',
  authenticate,
  authorize(USER_ROLES.RECEPTIONIST, USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(appointmentIdParamSchema),
  validate(appointmentCancelSchema),
  appointmentController.cancelAppointment
);

module.exports = router;
