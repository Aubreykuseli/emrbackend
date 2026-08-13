const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const { validate } = require('../utils/validators');
const {
  theatreBookingSchema,
  theatreBookingUpdateSchema,
  theatreSearchSchema,
  theatreCloseSchema,
  procedureNoteSchema,
  anesthesiaSchema,
} = require('../utils/validators');
const theatreController = require('../controllers/theatre.controller');

const router = express.Router();

/**
 * Theatre & Procedures Routes
 * GET    /api/theatre/bookings       - List/search theatre bookings
 * POST   /api/theatre/bookings       - Book theatre slot
 * GET    /api/theatre/bookings/:id   - Get booking details
 * GET    /api/theatre/schedule       - Get theatre schedule/availability
 * PUT    /api/theatre/bookings/:id   - Update booking (reschedule, assign
 *                                       staff, checklist, status/cancel)
 * POST   /api/theatre/procedures     - Create procedure record
 * GET    /api/theatre/procedures/:id - Get procedure details
 * POST   /api/theatre/anesthesia     - Record anaesthesia
 * GET    /api/theatre/anesthesia/:id - Get anaesthesia record
 * POST   /api/theatre/close          - Close theatre case
 *
 * Role set below (THEATRE_LIST_ROLES) matches canAccessTheatreModule in
 * the Flutter app's role_constants.dart exactly — this is the set that
 * backs the theatre screen's table itself, so list/detail/schedule all
 * share it. Per-action write sets (book/update/procedure/anesthesia/
 * close) mirror RolePermissions.canBookTheatre / canUpdateTheatreBooking
 * / canRecordProcedure / canRecordAnesthesia on the Flutter side —
 * super_admin/system_admin were added to both sides together so admins
 * have full theatre CRUD (create/update/cancel bookings, record
 * procedures/anaesthesia, close cases), not just read access.
 */
const THEATRE_LIST_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.SURGEON,
  USER_ROLES.ANESTHETIST,
  USER_ROLES.SURGICAL_COORDINATOR,
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

// FIX (theatre screen build-out): there was previously no way to list
// theatre bookings at all — only fetch-by-id or same-day schedule.
// Registered before '/bookings/:id' for readability; Express already
// disambiguates these by segment count so order doesn't strictly matter,
// but list-before-detail matches the convention used in patients.routes.js.
router.get(
  '/bookings',
  authenticate,
  authorize(...THEATRE_LIST_ROLES),
  validate(theatreSearchSchema),
  theatreController.searchTheatreBookings
);

router.post(
  '/bookings',
  authenticate,
  // FIX (admin CRUD): admins could list/view every booking but not create
  // one — added so canBookTheatre in role_constants.dart on the Flutter
  // side isn't granting a permission the backend then 403s on.
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.SURGICAL_COORDINATOR, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(theatreBookingSchema),
  theatreController.bookTheatre
);

router.get(
  '/bookings/:id',
  authenticate,
  authorize(...THEATRE_LIST_ROLES),
  theatreController.getTheatreBooking
);

// FIX (RBAC audit): was `authenticate` only — any authenticated account
// (e.g. billing_officer, receptionist) could pull the full theatre
// schedule, which includes patient identity and procedure details.
// Scoped to the same theatre/clinical-team role set used for bookings
// and procedure notes elsewhere in this file, plus governance/admin
// roles for oversight.
router.get(
  '/schedule',
  authenticate,
  authorize(...THEATRE_LIST_ROLES),
  theatreController.getTheatreSchedule
);

router.put(
  '/bookings/:id',
  authenticate,
  authorize(USER_ROLES.SURGICAL_COORDINATOR, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(theatreBookingUpdateSchema),
  theatreController.updateBooking
);

router.post(
  '/procedures',
  authenticate,
  authorize(USER_ROLES.SURGEON, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(procedureNoteSchema),
  theatreController.createProcedureNote
);

router.get(
  '/procedures/:id',
  authenticate,
  authorize(...THEATRE_LIST_ROLES),
  theatreController.getProcedureNote
);

router.post(
  '/anesthesia',
  authenticate,
  authorize(USER_ROLES.ANESTHETIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(anesthesiaSchema),
  theatreController.recordAnesthesia
);

router.get(
  '/anesthesia/:id',
  authenticate,
  authorize(...THEATRE_LIST_ROLES),
  theatreController.getAnesthesiaRecord
);

// FIX: was missing validate(...) entirely — closeTheatreCase reads
// req.validated, which was `undefined` on every call to this route,
// throwing a TypeError before the handler could do anything.
router.post(
  '/close',
  authenticate,
  authorize(USER_ROLES.SURGEON, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(theatreCloseSchema),
  theatreController.closeTheatreCase
);

module.exports = router;
