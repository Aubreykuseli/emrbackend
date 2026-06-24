require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: { rejectUnauthorized: false }
});

async function testDb() {
  console.log('Testing raw Postgres connection...');
  try {
    const result = await pool.query('SELECT COUNT(*) FROM patients');
    console.log('✅ Postgres connection OK. Patient count:', result.rows[0].count);
  } catch (err) {
    console.error('❌ Postgres connection FAILED:', err.message);
  } finally {
    await pool.end();
  }
}

testDb();