const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceRoleKey) {
  console.error('❌ Missing Supabase credentials');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

async function cleanupTestData() {
  console.log('🧹 Starting cleanup of test data...\n');

  try {
    // Get all test user emails
    const testEmails = [
      'super_admin@musth.mw',
      'system_admin@musth.mw',
      'medical_director@musth.mw',
      'clinician@musth.mw',
      'nurse@musth.mw',
      'pharmacist@musth.mw',
      'lab_scientist@musth.mw',
      'radiologist@musth.mw',
      'radiographer@musth.mw',
      'billing_officer@musth.mw',
      'receptionist@musth.mw',
      'ward_clerk@musth.mw',
      'dialysis_nurse@musth.mw',
      'icu_nurse@musth.mw',
      'student@musth.mw',
      'supervisor@musth.mw',
      'data_manager@musth.mw',
      'governance_officer@musth.mw',
    ];

    // Delete test patients
    console.log('📋 Cleaning test patients...');
    const { error: patientError } = await supabase
      .from('patients')
      .delete()
      .like('full_name', '%test%');
    if (!patientError) console.log('   ✓ Test patients deleted');
    else console.log('   ⚠ Could not delete test patients:', patientError.message);

    // Delete test profiles
    console.log('👤 Cleaning test profiles...');
    for (const email of testEmails) {
      const { error } = await supabase
        .from('profiles')
        .delete()
        .eq('email', email);
      if (!error) {
        console.log(`   ✓ Deleted ${email}`);
      } else {
        console.log(`   ⚠ Could not delete ${email}`);
      }
    }

    // Delete test audit logs
    console.log('📝 Cleaning audit logs...');
    const { data: profiles } = await supabase
      .from('profiles')
      .select('id')
      .in('email', testEmails);

    if (profiles && profiles.length > 0) {
      const userIds = profiles.map(p => p.id);
      const { error } = await supabase
        .from('audit_logs')
        .delete()
        .in('user_id', userIds);
      if (!error) console.log('   ✓ Audit logs deleted');
      else console.log('   ⚠ Could not delete audit logs');
    }

    console.log('\n✅ Cleanup complete!');
    console.log('\nYou can now run: node test-all-endpoints.js');
  } catch (error) {
    console.error('❌ Cleanup failed:', error.message);
    process.exit(1);
  }
}

cleanupTestData();
