const { createClient } = require('@supabase/supabase-js');

/**
 * Supabase Client Configuration
 * Provides authenticated access to the EMR database
 */

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseAnonKey = process.env.SUPABASE_ANON_KEY;
const supabaseServiceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceRoleKey) {
  throw new Error(
    'Missing Supabase environment variables. ' +
    'Please set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in .env'
  );
}

// Client with service role key (for server-side operations with elevated privileges)
const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

// Client with anon key (for user-authenticated operations)
const supabaseAnonClient = createClient(supabaseUrl, supabaseAnonKey);

/**
 * Get a Supabase client with user context
 * Used for RLS (Row Level Security) policies
 */
const getSupabaseClientWithAuth = (accessToken) => {
  return createClient(supabaseUrl, supabaseAnonKey, {
    global: {
      headers: {
        Authorization: `Bearer ${accessToken}`,
      },
    },
  });
};

/**
 * Query helper with error handling
 */
const query = async (table, method = 'select', data = null, filters = null) => {
  try {
    let query = supabase.from(table);

    switch (method.toLowerCase()) {
      case 'select':
        query = query.select(filters?.select || '*');
        if (filters?.eq) {
          Object.entries(filters.eq).forEach(([key, value]) => {
            query = query.eq(key, value);
          });
        }
        if (filters?.neq) {
          Object.entries(filters.neq).forEach(([key, value]) => {
            query = query.neq(key, value);
          });
        }
        if (filters?.in) {
          Object.entries(filters.in).forEach(([key, value]) => {
            query = query.in(key, value);
          });
        }
        if (filters?.range) {
          Object.entries(filters.range).forEach(([key, [from, to]]) => {
            query = query.range(key, from, to);
          });
        }
        if (filters?.order) {
          query = query.order(filters.order.column, {
            ascending: filters.order.ascending !== false,
          });
        }
        if (filters?.limit) {
          query = query.limit(filters.limit);
        }
        if (filters?.offset) {
          query = query.range(filters.offset, filters.offset + (filters.limit || 10) - 1);
        }
        break;

      case 'insert':
        query = query.insert(data);
        break;

      case 'update':
        if (filters?.eq) {
          Object.entries(filters.eq).forEach(([key, value]) => {
            query = query.eq(key, value);
          });
        }
        query = query.update(data);
        break;

      case 'delete':
        if (filters?.eq) {
          Object.entries(filters.eq).forEach(([key, value]) => {
            query = query.eq(key, value);
          });
        }
        query = query.delete();
        break;

      default:
        throw new Error(`Unknown method: ${method}`);
    }

    const { data: result, error } = await query;

    if (error) {
      throw error;
    }

    return { success: true, data: result };
  } catch (error) {
    console.error(`Database error [${table}.${method}]:`, error);
    return { success: false, error: error.message };
  }
};

module.exports = {
  supabase,
  supabaseAnonClient,
  getSupabaseClientWithAuth,
  query,
};
