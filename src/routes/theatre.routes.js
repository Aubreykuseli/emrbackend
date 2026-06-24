const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { theatreBookingSchema, procedureNoteSchema, anesthesiaSchema } = require('../utils/validators');
const theatreController = require('../controllers/theatre.controller');

const router = express.Router();

/**
 * Theatre & Procedures Routes
 * POST   /api/theatre/bookings       - Book theatre slot
 * GET    /api/theatre/bookings/:id   - Get booking details
 * GET    /api/theatre/schedule       - Get theatre schedule/availability
 * PUT    /api/theatre/bookings/:id   - Update booking
 * POST   /api/theatre/procedures     - Create procedure record
 * GET    /api/theatre/procedures/:id - Get procedure details
 * POST   /api/theatre/anesthesia     - Record anesthesia
 * GET    /api/theatre/anesthesia/:id - Get anesthesia record
 * POST   /api/theatre/close          - Close theatre case
 */

router.post(
  '/bookings',
  authenticate,
  authorize('clinician', 'surgical_coordinator', 'medical_director'),
  validate(theatreBookingSchema),
  theatreController.bookTheatre
);

router.get(
  '/bookings/:id',
  authenticate,
  theatreController.getTheatreBooking
);

router.get(
  '/schedule',
  authenticate,
  theatreController.getTheatreSchedule
);

router.put(
  '/bookings/:id',
  authenticate,
  authorize('surgical_coordinator', 'clinician', 'medical_director'),
  theatreController.updateBooking
);

router.post(
  '/procedures',
  authenticate,
  authorize('surgeon', 'clinician', 'medical_director'),
  validate(procedureNoteSchema),
  theatreController.createProcedureNote
);

router.get(
  '/procedures/:id',
  authenticate,
  theatreController.getProcedureNote
);

router.post(
  '/anesthesia',
  authenticate,
  authorize('anesthetist', 'medical_director'),
  validate(anesthesiaSchema),
  theatreController.recordAnesthesia
);

router.get(
  '/anesthesia/:id',
  authenticate,
  theatreController.getAnesthesiaRecord
);

router.post(
  '/close',
  authenticate,
  authorize('surgeon', 'clinician', 'medical_director'),
  theatreController.closeTheatreCase
);

module.exports = router;
