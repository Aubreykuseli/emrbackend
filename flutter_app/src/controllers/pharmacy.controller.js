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
  // FIX: this used `patient_id`/`drug_id` (snake_case) which were never
  // declared anywhere in this function — only `patientId`/`drugId`
  // (destructured from req.validated above) exist — so this threw
  // "patient_id is not defined" and crashed the endpoint on every single
  // call, before a response was ever sent.
  const { data: currentMeds } = await supabase
    .from('current_medications')
    .select('drug_name, id')
    .eq('patient_id', patientId)
    .eq('is_active', true);

  // Check for interactions (simplified - would need full interaction database)
  const interactionWarnings = [];
  if (currentMeds && currentMeds.length > 0) {
    for (const med of currentMeds) {
      const { data: interaction } = await supabase
        .from('drug_interactions')
        .select('severity, description, management')
        .or(`drug_a_id.eq.${drugId},drug_b_id.eq.${drugId}`)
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
 * ADDED (pharmacy screen build-out): shapes a raw `stock_items` row (with
 * its joined `stock_locations` name) into the camelCase response the
 * Flutter Pharmacy screen expects, plus two derived flags the table/badges
 * use — belowReorderLevel and isExpired — computed once here instead of
 * separately in every caller.
 */
const toStockItemResponse = (row) => {
  const qty = Number(row.quantity_in_stock) || 0;
  const reorder = row.reorder_level != null ? Number(row.reorder_level) : null;
  return {
    itemId: row.id,
    locationId: row.location_id,
    locationName: row.stock_locations?.name || null,
    drugId: row.drug_id,
    itemName: row.item_name,
    itemType: row.item_type,
    batchNo: row.batch_no,
    expiryDate: row.expiry_date,
    quantityInStock: qty,
    reorderLevel: reorder,
    unit: row.unit,
    unitCost: row.unit_cost,
    supplier: row.supplier,
    receivedDate: row.received_date,
    updatedAt: row.updated_at,
    belowReorderLevel: reorder != null && qty < reorder,
    isExpired: row.expiry_date ? new Date(row.expiry_date) < new Date() : false,
  };
};

/**
 * GET /api/pharmacy/stock-locations
 * List active stock locations — backs the location filter dropdown and
 * the stock item create/edit form's location picker.
 */
exports.listStockLocations = asyncHandler(async (req, res) => {
  const { data, error } = await supabase
    .from('stock_locations')
    .select('id, name, department_id')
    .eq('is_active', true)
    .order('name', { ascending: true });

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    data: (data || []).map((l) => ({
      locationId: l.id,
      name: l.name,
      departmentId: l.department_id,
    })),
  });
});

/**
 * GET /api/pharmacy/stock-items
 * Search / list stock items with pagination, filters, and sort — the main
 * list endpoint for the Pharmacy screen's table.
 *
 * lowStock is a comparison between two columns (quantity_in_stock vs
 * reorder_level) that PostgREST/supabase-js can't express as a single
 * column filter, so filtering, sorting, and pagination for this endpoint
 * are all done in JS after a single fetch rather than pushed down to the
 * DB via .range()/.order() — simplest way to keep the lowStock filter,
 * the sort, and the pagination math all consistent with each other.
 * Pharmacy stock tables are small enough (hundreds, not millions of rows)
 * for this to be fine.
 */
exports.searchStockItems = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'item_name',
    orderDir = 'asc',
    locationId,
    itemType,
    lowStock,
    expired,
  } = req.validated;

  let query = supabase.from('stock_items').select('*, stock_locations(id, name)');

  if (search) {
    query = query.or(
      `item_name.ilike.%${search}%,batch_no.ilike.%${search}%,supplier.ilike.%${search}%`
    );
  }
  if (locationId) query = query.eq('location_id', locationId);
  if (itemType) query = query.eq('item_type', itemType);
  if (expired) query = query.lt('expiry_date', new Date().toISOString().split('T')[0]);

  const { data: rows, error } = await query;
  if (error) throw new AppError(`Failed to search stock items: ${error.message}`, 500);

  let mapped = (rows || []).map(toStockItemResponse);

  if (lowStock) {
    mapped = mapped.filter((i) => i.belowReorderLevel);
  }

  const orderKeyMap = {
    item_name: 'itemName',
    quantity_in_stock: 'quantityInStock',
    expiry_date: 'expiryDate',
    updated_at: 'updatedAt',
    unit_cost: 'unitCost',
  };
  const sortKey = orderKeyMap[orderBy] || 'itemName';
  const dir = orderDir === 'desc' ? -1 : 1;
  mapped.sort((a, b) => {
    const av = a[sortKey];
    const bv = b[sortKey];
    if (av == null && bv == null) return 0;
    if (av == null) return 1;
    if (bv == null) return -1;
    if (av < bv) return -1 * dir;
    if (av > bv) return 1 * dir;
    return 0;
  });

  const total = mapped.length;
  const totalPages = Math.max(1, Math.ceil(total / limit));
  const start = (page - 1) * limit;
  const pageItems = mapped.slice(start, start + limit);

  res.status(200).json({
    success: true,
    data: pageItems,
    pagination: {
      currentPage: page,
      limit,
      total,
      totalPages,
    },
  });
});

/**
 * GET /api/pharmacy/stock-items/:id
 */
exports.getStockItem = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data, error } = await supabase
    .from('stock_items')
    .select('*, stock_locations(id, name)')
    .eq('id', id)
    .single();

  if (error || !data) throw new AppError('Stock item not found', 404);

  res.status(200).json({ success: true, data: toStockItemResponse(data) });
});

/**
 * POST /api/pharmacy/stock-items
 * Create a new stock item (drug, consumable, or equipment) at a location.
 */
exports.createStockItem = asyncHandler(async (req, res) => {
  const {
    locationId,
    drugId,
    itemName,
    itemType,
    batchNo,
    expiryDate,
    quantityInStock,
    reorderLevel,
    unit,
    unitCost,
    supplier,
    receivedDate,
  } = req.validated;

  const { data, error } = await supabase
    .from('stock_items')
    .insert({
      location_id: locationId || null,
      drug_id: drugId || null,
      item_name: itemName,
      item_type: itemType || 'drug',
      batch_no: batchNo || null,
      expiry_date: expiryDate || null,
      quantity_in_stock: quantityInStock ?? 0,
      reorder_level: reorderLevel ?? null,
      unit: unit || null,
      unit_cost: unitCost ?? null,
      supplier: supplier || null,
      received_date: receivedDate || null,
    })
    .select('*, stock_locations(id, name)')
    .single();

  if (error) throw new AppError(`Failed to create stock item: ${error.message}`, 500);

  res.status(201).json({
    success: true,
    message: 'Stock item created successfully',
    data: toStockItemResponse(data),
  });
});

/**
 * PUT /api/pharmacy/stock-items/:id
 * Partial update — only fields present in the validated body are written.
 */
exports.updateStockItem = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const {
    locationId,
    drugId,
    itemName,
    itemType,
    batchNo,
    expiryDate,
    quantityInStock,
    reorderLevel,
    unit,
    unitCost,
    supplier,
    receivedDate,
  } = req.validated;

  const updatePayload = { updated_at: new Date().toISOString() };
  if (locationId !== undefined) updatePayload.location_id = locationId || null;
  if (drugId !== undefined) updatePayload.drug_id = drugId || null;
  if (itemName !== undefined) updatePayload.item_name = itemName;
  if (itemType !== undefined) updatePayload.item_type = itemType;
  if (batchNo !== undefined) updatePayload.batch_no = batchNo || null;
  if (expiryDate !== undefined) updatePayload.expiry_date = expiryDate || null;
  if (quantityInStock !== undefined) updatePayload.quantity_in_stock = quantityInStock;
  if (reorderLevel !== undefined) updatePayload.reorder_level = reorderLevel;
  if (unit !== undefined) updatePayload.unit = unit || null;
  if (unitCost !== undefined) updatePayload.unit_cost = unitCost;
  if (supplier !== undefined) updatePayload.supplier = supplier || null;
  if (receivedDate !== undefined) updatePayload.received_date = receivedDate || null;

  const { data, error } = await supabase
    .from('stock_items')
    .update(updatePayload)
    .eq('id', id)
    .select('*, stock_locations(id, name)')
    .single();

  if (error || !data) throw new AppError('Stock item not found', 404);

  res.status(200).json({
    success: true,
    message: 'Stock item updated successfully',
    data: toStockItemResponse(data),
  });
});

/**
 * DELETE /api/pharmacy/stock-items/:id
 */
exports.deleteStockItem = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data, error } = await supabase
    .from('stock_items')
    .delete()
    .eq('id', id)
    .select('id')
    .single();

  if (error || !data) throw new AppError('Stock item not found', 404);

  res.status(200).json({ success: true, message: 'Stock item deleted successfully' });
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
