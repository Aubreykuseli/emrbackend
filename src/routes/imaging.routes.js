const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { imagingRequestCreateSchema, imagingResultCreateSchema } = require('../utils/validators');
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
 */

router.post(
  '/requests',
  authenticate,
  authorize('clinician', 'radiologist', 'medical_director'),
  validate(imagingRequestCreateSchema),
  imagingController.createImagingRequest
);

router.get(
  '/requests/:id',
  authenticate,
  imagingController.getImagingRequest
);

router.get(
  '/requests/patient/:patientId',
  authenticate,
  imagingController.getPatientImagingRequests
);

router.put(
  '/requests/:id',
  authenticate,
  authorize('clinician', 'radiologist', 'medical_director'),
  validate(imagingRequestCreateSchema.partial()),
  imagingController.updateImagingRequest
);

router.post(
  '/results',
  authenticate,
  authorize('radiologist', 'medical_director'),
  validate(imagingResultCreateSchema),
  imagingController.createImagingResult
);

router.get(
  '/results/:id',
  authenticate,
  imagingController.getImagingResult
);

router.post(
  '/results/:id/sign',
  authenticate,
  authorize('radiologist', 'medical_director'),
  imagingController.signImagingReport
);

module.exports = router;
