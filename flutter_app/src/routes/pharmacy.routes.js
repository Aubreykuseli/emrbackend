const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES, ALL_STAFF_ROLES } = require('../utils/constants');
const {
  checkDrugAllergiesSchema,
  stockAdjustmentSchema,
  stockItemSearchSchema,
  stockItemCreateSchema,
  stockItemUpdateSchema,
  validate,
} = require('../utils/validators');
const pharmacyController = require('../controllers/pharmacy.controller');

const router = express.Router();

// ADDED (pharmacy screen build-out): the Pharmacy screen (stock_items
// list/create/edit) is only reachable via RolePermissions.canAccessPharmacy
// on the Flutter side — pharmacist, super_admin, system_admin. Kept as its
// own list here (rather than reusing ALL_STAFF_ROLES) so read, create, and
// edit all stay scoped to exactly the roles that can see the screen at
// all; delete is restricted further below to admins only, same pattern as
// PATIENT_API_ROLES vs the stricter DELETE /api/patients/:id.
const PHARMACY_ROLES = [
  USER_ROLES.PHARMACIST,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

/**
 * Pharmacy Stock & Safety Routes
 * Drug stock checking, allergy checks, interactions
 */

/**
 * GET /api/pharmacy/stock
 * Check drug stock availability
 * Query: ?drug=drug_name&location_id=location_id
 * Roles: Authenticated
 */
router.get(
  '/stock',
  authenticate,
  pharmacyController.checkStock
);

/**
 * POST /api/pharmacy/allergy-check
 * Check for drug allergies and interactions
 * Body: { patient_id, drug_id }
 * Roles: clinical staff who prescribe/dispense — this returns a specific
 * patient's allergy data, so it isn't left open to every authenticated role.
 * FIX (RBAC audit): was "Roles: Authenticated" with no authorize() at all.
 */
router.post(
  '/allergy-check',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.SPECIALIST,
    USER_ROLES.NURSE,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(checkDrugAllergiesSchema),
  pharmacyController.checkDrugAllergies
);

/**
 * GET /api/pharmacy/interactions
 * Check drug-drug interactions
 * Query: ?drug1_id=id&drug2_id=id
 * Roles: any authenticated staff member — this is a general drug-database
 * lookup with no specific patient data, unlike /allergy-check above.
 * FIX (RBAC audit): explicit ALL_STAFF_ROLES allow-list instead of bare
 * `authenticate`, matching the /allergy-check fix's reasoning.
 */
router.get(
  '/interactions',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  pharmacyController.checkInteractions
);

/**
 * ADDED (pharmacy screen build-out)
 * GET /api/pharmacy/stock-locations
 * List active stock locations — backs the location filter and the stock
 * item form's location picker.
 * Roles: pharmacist, super_admin, system_admin
 */
router.get(
  '/stock-locations',
  authenticate,
  authorize(...PHARMACY_ROLES),
  pharmacyController.listStockLocations
);

/**
 * ADDED (pharmacy screen build-out)
 * GET /api/pharmacy/stock-items
 * Search / list stock items (pagination, search, filters, sort) — the
 * Pharmacy screen's main table. Registered before GET /stock-items/:id so
 * Express doesn't try to match this path as an :id param.
 * Roles: pharmacist, super_admin, system_admin
 */
router.get(
  '/stock-items',
  authenticate,
  authorize(...PHARMACY_ROLES),
  validate(stockItemSearchSchema),
  pharmacyController.searchStockItems
);

/**
 * ADDED (pharmacy screen build-out)
 * POST /api/pharmacy/stock-items
 * Create a new stock item.
 * Roles: pharmacist, super_admin, system_admin
 */
router.post(
  '/stock-items',
  authenticate,
  authorize(...PHARMACY_ROLES),
  validate(stockItemCreateSchema),
  pharmacyController.createStockItem
);

/**
 * ADDED (pharmacy screen build-out)
 * GET /api/pharmacy/stock-items/:id
 * Roles: pharmacist, super_admin, system_admin
 */
router.get(
  '/stock-items/:id',
  authenticate,
  authorize(...PHARMACY_ROLES),
  pharmacyController.getStockItem
);

/**
 * ADDED (pharmacy screen build-out)
 * PUT /api/pharmacy/stock-items/:id
 * Roles: pharmacist, super_admin, system_admin
 */
router.put(
  '/stock-items/:id',
  authenticate,
  authorize(...PHARMACY_ROLES),
  validate(stockItemUpdateSchema),
  pharmacyController.updateStockItem
);

/**
 * ADDED (pharmacy screen build-out)
 * DELETE /api/pharmacy/stock-items/:id
 * Roles: super_admin, system_admin only — stricter than read/create/edit
 * above, same pattern as DELETE /api/patients/:id vs PATIENT_API_ROLES.
 */
router.delete(
  '/stock-items/:id',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  pharmacyController.deleteStockItem
);

/**
 * PUT /api/pharmacy/stock/:itemId/alert
 * Acknowledge low stock alert
 * Roles: pharmacist, super_admin
 */
router.put(
  '/stock/:itemId/alert',
  authenticate,
  authorize(
    USER_ROLES.PHARMACIST,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  pharmacyController.acknowledgeStockAlert
);

module.exports = router;
