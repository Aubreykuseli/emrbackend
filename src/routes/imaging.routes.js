const express = require('express');
const { USER_ROLES } = require('../utils/constants');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { imagingRequestCreateSchema, imagingRequestListSchema, imagingResultCreateSchema } = require('../utils/validators');
const imagingController = require('../controllers/imaging.controller');

const router = express.Router();

/**
 * Imaging/Radiology Routes
 * POST   /api/imaging/requests        - Create imaging request
 * GET    /api/imaging/requests/:id    - Get request details
 * GET    /api/imaging/requests/patient/:patientId - Get patient's imaging requests
 * PUT    /api/imaging/requests/:id    - Update request
 * POST   /api/imaging/results         - Create imaging result/report
 * GET    /api/imaging/results/:id     - Get result details
 * POST   /api/imaging/results/:id/sign - Sign/approve report
 *
 * FIX (imaging screen build-out): the create/update-request routes only
 * allowed clinician/radiologist/medical_director — clinical_officer and
 * specialist (who can order labs, prescribe, etc. everywhere else in
 * this codebase) couldn't order imaging at all, and system_admin was
 * missing too, inconsistent with every other module's write routes.
 */

router.post(
  '/requests',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.SPECIALIST,
    USER_ROLES.RADIOLOGIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(imagingRequestCreateSchema),
  imagingController.createImagingRequest
);

router.get(
  '/requests',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.RADIOLOGIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(imagingRequestListSchema),
  imagingController.listImagingRequests
);

router.get(
  '/requests/:id',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.RADIOLOGIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing super_admin/system_admin, unlike every other clinical module's read routes
  imagingController.getImagingRequest
);

router.get(
  '/requests/patient/:patientId',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.RADIOLOGIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing super_admin/system_admin, unlike every other clinical module's read routes
  imagingController.getPatientImagingRequests
);

router.put(
  '/requests/:id',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.SPECIALIST,
    USER_ROLES.RADIOLOGIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(imagingRequestCreateSchema.partial()),
  imagingController.updateImagingRequest
);

/**
 * POST /api/imaging/results
 * Roles kept narrower than requests on purpose: only radiologist/
 * medical_director/admins actually author a radiology report.
 */
router.post(
  '/results',
  authenticate,
  authorize(
    USER_ROLES.RADIOLOGIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(imagingResultCreateSchema),
  imagingController.createImagingResult
);

router.get(
  '/results/request/:requestId',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.RADIOLOGIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // ADDED (imaging screen build-out) — must be registered before GET /results/:id below, same reasoning as /changes routes elsewhere in this codebase
  imagingController.getImagingResultByRequest
);

router.get(
  '/results/:id',
  authenticate,
  authorize(USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.RADIOLOGIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing super_admin/system_admin, unlike every other clinical module's read routes
  imagingController.getImagingResult
);

router.post(
  '/results/:id/sign',
  authenticate,
  authorize(
    USER_ROLES.RADIOLOGIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  imagingController.signImagingReport
);

module.exports = router;
