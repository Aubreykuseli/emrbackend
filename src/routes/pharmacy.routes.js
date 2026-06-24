const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  checkDrugAllergiesSchema,
  stockAdjustmentSchema,
  validate,
} = require('../utils/validators');
const pharmacyController = require('../controllers/pharmacy.controller');

const router = express.Router();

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
 * Roles: Authenticated
 */
router.post(
  '/allergy-check',
  authenticate,
  validate(checkDrugAllergiesSchema),
  pharmacyController.checkDrugAllergies
);

/**
 * GET /api/pharmacy/interactions
 * Check drug-drug interactions
 * Query: ?drug1_id=id&drug2_id=id
 * Roles: Authenticated
 */
router.get(
  '/interactions',
  authenticate,
  pharmacyController.checkInteractions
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
