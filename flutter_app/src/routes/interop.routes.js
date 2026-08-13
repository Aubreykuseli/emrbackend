const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES, ALL_STAFF_ROLES } = require('../utils/constants');
const {
  mohReportSchema,
  patientMovementSchema,
  interopExportSearchSchema,
  interopExportCreateSchema,
  interopExportUpdateSchema,
  hl7ExportSchema,
  validate,
} = require('../utils/validators');
const interopController = require('../controllers/interop.controller');

// FIX (RBAC audit): both FHIR export routes had no authorize() at all -
// any authenticated role (billing officer, receptionist, student...) could
// pull a full FHIR Patient resource or Observation bundle (vitals + labs)
// for any patient. Restricted to clinical roles plus data/governance
// oversight roles who legitimately need interoperability exports.
const FHIR_EXPORT_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.NURSE,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.DATA_MANAGER,
  USER_ROLES.GOVERNANCE_OFFICER,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

// ADDED: full CRUD over the interop_exports log (interoperability screen).
// Read is the same broad "who can use the interop module" set as the FHIR
// exports above. Create/update (logging a manual record, correcting notes
// or status) is restricted to data_manager + admins - the roles that
// already own MoH/HL7 export generation. Delete is admins-only, matching
// the "admins only" delete pattern used by users_screen.dart / admin.routes.js
// elsewhere in the app.
const INTEROP_READ_ROLES = FHIR_EXPORT_ROLES;
const INTEROP_WRITE_ROLES = [
  USER_ROLES.DATA_MANAGER,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];
const INTEROP_DELETE_ROLES = [
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const router = express.Router();

/**
 * Interoperability Routes
 * FHIR, HL7, MoH/DHIS2 export, ICD code search, plus CRUD over the
 * interop_exports log that backs the interoperability screen.
 */

/**
 * GET /api/interop/exports
 * List/search/filter/sort/paginate export log records.
 * Roles: clinical + data/governance + admin (INTEROP_READ_ROLES)
 */
router.get(
  '/exports',
  authenticate,
  authorize(...INTEROP_READ_ROLES),
  validate(interopExportSearchSchema),
  interopController.listExports
);

/**
 * GET /api/interop/exports/:id
 * Roles: INTEROP_READ_ROLES
 */
router.get(
  '/exports/:id',
  authenticate,
  authorize(...INTEROP_READ_ROLES),
  interopController.getExportById
);

/**
 * POST /api/interop/exports
 * Manually log an export record.
 * Roles: data_manager, super_admin, system_admin
 */
router.post(
  '/exports',
  authenticate,
  authorize(...INTEROP_WRITE_ROLES),
  validate(interopExportCreateSchema),
  interopController.createExportRecord
);

/**
 * PUT /api/interop/exports/:id
 * Edit status/notes/query on an export record.
 * Roles: data_manager, super_admin, system_admin
 */
router.put(
  '/exports/:id',
  authenticate,
  authorize(...INTEROP_WRITE_ROLES),
  validate(interopExportUpdateSchema),
  interopController.updateExportRecord
);

/**
 * DELETE /api/interop/exports/:id
 * Roles: super_admin, system_admin (admins only)
 */
router.delete(
  '/exports/:id',
  authenticate,
  authorize(...INTEROP_DELETE_ROLES),
  interopController.deleteExportRecord
);

/**
 * GET /api/interop/fhir/Patient/:id
 * Export patient data in FHIR Patient resource format
 * Roles: Authenticated
 */
router.get(
  '/fhir/Patient/:id',
  authenticate,
  authorize(...FHIR_EXPORT_ROLES),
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
  authorize(...FHIR_EXPORT_ROLES),
  interopController.getFHIRObservations
);

/**
 * POST /api/interop/fhir/export
 * Generic/bulk FHIR export trigger (interoperability screen's "Export
 * FHIR" button, not scoped to a single patient).
 * Roles: FHIR_EXPORT_ROLES
 */
router.post(
  '/fhir/export',
  authenticate,
  authorize(...FHIR_EXPORT_ROLES),
  interopController.exportFHIRGeneric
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
 * Roles: any authenticated staff member - this is a reference-code
 * lookup with no patient data, so open access is appropriate; made
 * explicit via ALL_STAFF_ROLES rather than bare `authenticate` for the
 * same future-proofing reason as the FHIR/HL7 exports above.
 */
router.get(
  '/icd-codes',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  interopController.searchICDCodes
);

/**
 * POST /api/interop/hl7/export
 * Export patient data in HL7v2 format
 * Roles: data_manager, super_admin
 * FIX: was previously missing validate() entirely - see hl7ExportSchema
 * and interop.controller.js#exportHL7 for details.
 */
router.post(
  '/hl7/export',
  authenticate,
  authorize(
    USER_ROLES.DATA_MANAGER,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(hl7ExportSchema),
  interopController.exportHL7
);

module.exports = router;
