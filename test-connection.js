require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

async function testSupabase() {
  console.log('Testing Supabase client connection...');
  const { data, error } = await supabase
    .from('facilities')
    .select('*')
    .limit(5);

  if (error) {
    console.error('❌ Supabase client FAILED:', error.message);
  } else {
    console.log('✅ Supabase client OK. Facilities found:', data);
  }
}

testSupabase();