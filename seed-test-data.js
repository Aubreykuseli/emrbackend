const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceRoleKey) {
  console.error('❌ Missing Supabase credentials');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

async function seedTestData() {
  console.log('🌱 Starting test data seeding...\n');

  try {
    // 1. Create Facility
    console.log('📍 Creating facility...');
    const { data: facilityData, error: facilityError } = await supabase
      .from('facilities')
      .insert({
        name: 'MUST Teaching Hospital',
        facility_code: 'MUSTH-001',
        address: 'Lilongwe, Malawi',
        district: 'Lilongwe',
        region: 'Central',
        phone: '+265-1-123456',
        email: 'info@musth.mw',
        moh_facility_id: 'MOH-001',
        is_active: true,
      })
      .select();

    if (facilityError) throw facilityError;
    const facilityId = facilityData[0].id;
    console.log(`   ✓ Facility created: ${facilityId}`);

    // 2. Create Departments
    console.log('\n🏢 Creating departments...');
    const departments = [
      { name: 'Outpatient Department', code: 'OPD', type: 'outpatient' },
      { name: 'Inpatient Ward', code: 'IPD', type: 'inpatient' },
      { name: 'Emergency Department', code: 'ED', type: 'emergency' },
      { name: 'Laboratory', code: 'LAB', type: 'lab' },
      { name: 'Pharmacy', code: 'PHARM', type: 'pharmacy' },
      { name: 'Imaging Department', code: 'IMG', type: 'imaging' },
      { name: 'Theatre', code: 'THEATRE', type: 'theatre' },
      { name: 'Dialysis Unit', code: 'DIALYSIS', type: 'inpatient' },
      { name: 'ICU', code: 'ICU', type: 'icu' },
      { name: 'Billing', code: 'BILL', type: 'admin' },
    ];

    const { data: deptData, error: deptError } = await supabase
      .from('departments')
      .insert(
        departments.map(d => ({
          facility_id: facilityId,
          name: d.name,
          code: d.code,
          type: d.type,
          floor: '1',
          is_active: true,
        }))
      )
      .select();

    if (deptError) throw deptError;
    console.log(`   ✓ Created ${deptData.length} departments`);
    const departmentMap = {};
    deptData.forEach(d => {
      departmentMap[d.code] = d.id;
    });

    // 3. Create Stock Locations (in Pharmacy and Wards)
    console.log('\n📦 Creating stock locations...');
    const locations = [
      { name: 'Main Pharmacy', dept: 'PHARM' },
      { name: 'Ward 1 Drug Room', dept: 'IPD' },
      { name: 'Ward 2 Drug Room', dept: 'IPD' },
      { name: 'Emergency Drug Store', dept: 'ED' },
      { name: 'Dialysis Drug Store', dept: 'DIALYSIS' },
    ];

    const { data: locData, error: locError } = await supabase
      .from('stock_locations')
      .insert(
        locations.map(l => ({
          department_id: departmentMap[l.dept],
          name: l.name,
          is_active: true,
        }))
      )
      .select();

    if (locError) throw locError;
    console.log(`   ✓ Created ${locData.length} stock locations`);
    const locationMap = {};
    locData.forEach((l, i) => {
      locationMap[i] = l.id;
    });

    // 4. Create Drug Catalogue
    console.log('\n💊 Creating drug catalogue...');
    const drugs = [
      {
        generic_name: 'Amoxicillin',
        brand_name: 'Amoxil',
        formulation: 'tablet',
        strength: '500mg',
        unit: 'tablet',
        drug_class: 'Beta-lactam antibiotic',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'A',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Paracetamol',
        brand_name: 'Panadol',
        formulation: 'tablet',
        strength: '500mg',
        unit: 'tablet',
        drug_class: 'Analgesic',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'A',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Ibuprofen',
        brand_name: 'Brufen',
        formulation: 'tablet',
        strength: '200mg',
        unit: 'tablet',
        drug_class: 'NSAID',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'C',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Metformin',
        brand_name: 'Glucophage',
        formulation: 'tablet',
        strength: '500mg',
        unit: 'tablet',
        drug_class: 'Antidiabetic',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'B',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Lisinopril',
        brand_name: 'Prinivil',
        formulation: 'tablet',
        strength: '10mg',
        unit: 'tablet',
        drug_class: 'ACE inhibitor',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'D',
        breastfeeding_safe: false,
      },
      {
        generic_name: 'Amlodipine',
        brand_name: 'Norvasc',
        formulation: 'tablet',
        strength: '5mg',
        unit: 'tablet',
        drug_class: 'Calcium channel blocker',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'C',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Atorvastatin',
        brand_name: 'Lipitor',
        formulation: 'tablet',
        strength: '20mg',
        unit: 'tablet',
        drug_class: 'Statin',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'X',
        breastfeeding_safe: false,
      },
      {
        generic_name: 'Ciprofloxacin',
        brand_name: 'Cipro',
        formulation: 'tablet',
        strength: '500mg',
        unit: 'tablet',
        drug_class: 'Fluoroquinolone',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'C',
        breastfeeding_safe: false,
      },
      {
        generic_name: 'Azithromycin',
        brand_name: 'Zithromax',
        formulation: 'tablet',
        strength: '250mg',
        unit: 'tablet',
        drug_class: 'Macrolide antibiotic',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'B',
        breastfeeding_safe: true,
      },
      {
        generic_name: 'Diclofenac',
        brand_name: 'Voltaren',
        formulation: 'injection',
        strength: '75mg/3ml',
        unit: 'ampoule',
        drug_class: 'NSAID',
        controlled_drug: false,
        is_on_essential_list: true,
        pregnancy_category: 'C',
        breastfeeding_safe: false,
      },
    ];

    const { data: drugData, error: drugError } = await supabase
      .from('drug_catalogue')
      .insert(drugs.map(d => ({ ...d, is_active: true })))
      .select();

    if (drugError) throw drugError;
    console.log(`   ✓ Created ${drugData.length} drugs`);

    // 5. Create Stock Items
    console.log('\n🏭 Creating stock items...');
    const stockItems = [];
    drugData.forEach((drug, i) => {
      stockItems.push({
        location_id: locationMap[0], // Main Pharmacy
        drug_id: drug.id,
        item_name: drug.generic_name,
        item_type: 'drug',
        batch_no: `BATCH-${Date.now()}-${i}`,
        expiry_date: new Date(Date.now() + 365 * 24 * 60 * 60 * 1000)
          .toISOString()
          .split('T')[0],
        quantity_in_stock: 1000 + i * 100,
        reorder_level: 100,
        unit: drug.unit,
        unit_cost: Math.random() * 50 + 1,
        supplier: 'Test Supplier',
        received_date: new Date().toISOString().split('T')[0],
      });
    });

    const { data: stockData, error: stockError } = await supabase
      .from('stock_items')
      .insert(stockItems)
      .select();

    if (stockError) throw stockError;
    console.log(`   ✓ Created ${stockData.length} stock items`);

    // 6. Create System Config
    console.log('\n⚙️  Creating system configuration...');
    const systemConfig = [
      { key: 'HOSPITAL_NAME', value: 'MUST Teaching Hospital', category: 'general' },
      { key: 'HOSPITAL_CODE', value: 'MUSTH', category: 'general' },
      { key: 'CURRENCY', value: 'MWK', category: 'billing' },
      { key: 'TIMEZONE', value: 'Africa/Johannesburg', category: 'general' },
      { key: 'ENABLE_MFA', value: 'true', category: 'security' },
      { key: 'SESSION_TIMEOUT_MINS', value: '30', category: 'security' },
      { key: 'PASSWORD_MIN_LENGTH', value: '8', category: 'security' },
      { key: 'MAX_LOGIN_ATTEMPTS', value: '5', category: 'security' },
      { key: 'ENABLE_AUDIT_LOGGING', value: 'true', category: 'audit' },
      { key: 'ENABLE_RATE_LIMITING', value: 'true', category: 'performance' },
    ];

    const { data: configData, error: configError } = await supabase
      .from('system_config')
      .insert(systemConfig.map(c => ({ ...c, updated_at: new Date().toISOString() })))
      .select();

    if (configError) {
      console.log('   ⚠ System config insert had an issue (may already exist): ' + configError.message);
    } else {
      console.log(`   ✓ Created ${configData.length} config values`);
    }

    console.log('\n✅ Seed data creation complete!');
    console.log('\nSummary:');
    console.log(`  • Facility: 1`);
    console.log(`  • Departments: ${deptData.length}`);
    console.log(`  • Stock Locations: ${locData.length}`);
    console.log(`  • Drugs: ${drugData.length}`);
    console.log(`  • Stock Items: ${stockData.length}`);
    console.log('\nYou can now run: node test-all-endpoints.js');
  } catch (error) {
    console.error('❌ Seed data creation failed:', error.message);
    process.exit(1);
  }
}

seedTestData();
