const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  mohReportSchema,
  patientMovementSchema,
  validate,
} = require('../utils/validators');
const interopController = require('../controllers/interop.controller');

const router = express.Router();

/**
 * Interoperability Routes
 * FHIR, HL7, MoH/DHIS2 export, ICD code search
 */

/**
 * GET /api/interop/fhir/Patient/:id
 * Export patient data in FHIR Patient resource format
 * Roles: Authenticated
 */
router.get(
  '/fhir/Patient/:id',
  authenticate,
  interopController.getFHIRPatient
);

/**
 * GET /api/interop/fhir/Observation/:patientId
 * Export patient observations (vitals, labs) in FHIR format
 * Roles: Authenticated
 */
router.get(
  '/fhir/Observation/:patientId',
  authenticate,
  interopController.getFHIRObservations
);

/**
 * POST /api/interop/export/moh-report
 * Generate MoH/DHIS2-compatible facility report
 * Roles: data_manager, super_admin, system_admin
 */
router.post(
  '/export/moh-report',
  authenticate,
  authorize(
    USER_ROLES.DATA_MANAGER,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(mohReportSchema),
  interopController.generateMoHReport
);

/**
 * GET /api/interop/icd-codes
 * Search ICD-10/11 diagnosis codes with autocomplete
 * Query: ?q=search_term&version=ICD-10&limit=20
 * Roles: Authenticated
 */
router.get(
  '/icd-codes',
  authenticate,
  interopController.searchICDCodes
);

/**
 * POST /api/interop/hl7/export
 * Export patient data in HL7v2 format
 * Roles: data_manager, super_admin
 */
router.post(
  '/hl7/export',
  authenticate,
  authorize(
    USER_ROLES.DATA_MANAGER,
    USER_ROLES.SUPER_ADMIN
  ),
  interopController.exportHL7
);

module.exports = router;
