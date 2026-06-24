const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Pharmacy Stock Controller
 * Stock availability, allergy checks, drug interactions
 */

/**
 * GET /api/pharmacy/stock
 * Check stock availability for a drug
 * Query: ?drug=drug_name&location_id=location_id
 */
exports.checkStock = asyncHandler(async (req, res) => {
  const { drug, location_id } = req.query;

  if (!drug) {
    throw new AppError('Drug name or ID is required', 400);
  }

  // Search in drug catalogue
  const { data: drugRecord } = await supabase
    .from('drug_catalogue')
    .select('id, generic_name, brand_name, formulation, strength')
    .ilike('generic_name', `%${drug}%`)
    .single();

  if (!drugRecord) {
    throw new AppError('Drug not found', 404);
  }

  // Get stock from locations
  let query = supabase
    .from('stock_items')
    .select(`
      id, location_id, quantity_in_stock, reorder_level, unit,
      batch_no, expiry_date, unit_cost,
      stock_locations(name, department_id)
    `)
    .eq('drug_id', drugRecord.id);

  if (location_id) {
    query = query.eq('location_id', location_id);
  }

  const { data: stockItems, error } = await query;

  if (error) throw new AppError(error.message, 500);

  // Calculate availability
  const availableLocations = stockItems
    .filter(item => new Date(item.expiry_date) > new Date() && item.quantity_in_stock > 0)
    .map(item => ({
      location: item.stock_locations?.name,
      quantity: item.quantity_in_stock,
      unit: item.unit,
      batch_no: item.batch_no,
      expiry_date: item.expiry_date,
      unit_cost: item.unit_cost,
      below_reorder_level: item.quantity_in_stock < item.reorder_level,
    }));

  const totalAvailable = availableLocations.reduce((sum, item) => sum + item.quantity, 0);

  res.status(200).json({
    success: true,
    drug: {
      id: drugRecord.id,
      name: drugRecord.generic_name,
      brand_name: drugRecord.brand_name,
      formulation: drugRecord.formulation,
      strength: drugRecord.strength,
    },
    total_available: totalAvailable,
    locations: availableLocations,
    alert_below_reorder: availableLocations.some(l => l.below_reorder_level),
  });
});

/**
 * POST /api/pharmacy/allergy-check
 * Check for drug allergies and interactions before prescribing
 * Body: { patient_id, drug_id }
 */
exports.checkDrugAllergies = asyncHandler(async (req, res) => {
  const { patientId, drugId } = req.validated;

  if (!patientId || !drugId) {
    throw new AppError('patientId and drugId are required', 400);
  }

  // Get patient allergies
  const { data: allergies } = await supabase
    .from('allergies')
    .select('allergen, allergen_type, severity, reaction')
    .eq('patient_id', patientId)
    .eq('status', 'active');

  // Get drug information
  const { data: drug } = await supabase
    .from('drug_catalogue')
    .select('id, generic_name, drug_class, controlled_drug, pregnancy_category, breastfeeding_safe')
    .eq('id', drugId)
    .single();

  if (!drug) throw new AppError('Drug not found', 404);

  // Check for allergy matches
  const allergyWarnings = allergies
    ?.filter(a => a.allergen_type === 'drug')
    .map(a => ({
      allergen: a.allergen,
      severity: a.severity,
      reaction: a.reaction,
      match: a.allergen.toLowerCase().includes(drug.generic_name.toLowerCase()),
    })) || [];

  const hasAllergy = allergyWarnings.some(a => a.match);

  // Get current medications for interactions
  const { data: currentMeds } = await supabase
    .from('current_medications')
    .select('drug_name, id')
    .eq('patient_id', patient_id)
    .eq('is_active', true);

  // Check for interactions (simplified - would need full interaction database)
  const interactionWarnings = [];
  if (currentMeds && currentMeds.length > 0) {
    for (const med of currentMeds) {
      const { data: interaction } = await supabase
        .from('drug_interactions')
        .select('severity, description, management')
        .or(`drug_a_id.eq.${drug_id},drug_b_id.eq.${drug_id}`)
        .limit(1)
        .single();

      if (interaction) {
        interactionWarnings.push({
          with_drug: med.drug_name,
          severity: interaction.severity,
          description: interaction.description,
          management: interaction.management,
        });
      }
    }
  }

  res.status(200).json({
    success: true,
    drug: {
      id: drug.id,
      name: drug.generic_name,
      controlled_drug: drug.controlled_drug,
    },
    allergy_check: {
      has_allergy: hasAllergy,
      warnings: allergyWarnings,
    },
    interaction_check: {
      interactions_found: interactionWarnings.length > 0,
      warnings: interactionWarnings,
    },
    safety_warnings: {
      pregnancy_category: drug.pregnancy_category,
      breastfeeding_safe: drug.breastfeeding_safe,
    },
    safe_to_prescribe: !hasAllergy && interactionWarnings.length === 0,
  });
});

/**
 * GET /api/pharmacy/interactions
 * Check drug-drug interactions
 * Query: ?drug1_id=id&drug2_id=id
 */
exports.checkInteractions = asyncHandler(async (req, res) => {
  const { drug1_id, drug2_id } = req.query;

  if (!drug1_id || !drug2_id) {
    throw new AppError('Both drug1_id and drug2_id are required', 400);
  }

  const { data: interaction } = await supabase
    .from('drug_interactions')
    .select('severity, description, management')
    .or(`and(drug_a_id.eq.${drug1_id},drug_b_id.eq.${drug2_id}),and(drug_a_id.eq.${drug2_id},drug_b_id.eq.${drug1_id})`)
    .single();

  res.status(200).json({
    success: true,
    drug_pair: { drug1_id, drug2_id },
    interaction_found: !!interaction,
    details: interaction || { severity: 'none', description: 'No interaction found' },
  });
});

/**
 * PUT /api/pharmacy/stock/:itemId/alert
 * Acknowledge low stock alert
 */
exports.acknowledgeStockAlert = asyncHandler(async (req, res) => {
  const { itemId } = req.params;

  const { data: item, error } = await supabase
    .from('stock_items')
    .update({ alert_acknowledged_at: new Date().toISOString() })
    .eq('id', itemId)
    .select()
    .single();

  if (error) throw new AppError('Stock item not found', 404);

  res.status(200).json({
    success: true,
    message: 'Stock alert acknowledged',
    data: item,
  });
});
