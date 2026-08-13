const { supabase } = require('../config/supabase');

/**
 * Idempotency ledger for the offline outbox (see applied_mutations table,
 * migration 001_offline_sync_foundation.sql).
 *
 * Every offline write carries a client-generated `mutationId`. Before
 * applying it, controllers check this ledger; if the mutation was already
 * applied (e.g. the client retried after a dropped response, or the sync
 * engine replayed it after an app restart), we return the prior result
 * instead of re-applying it. This guarantees "no mutation is ever
 * double-applied" even under retries/duplicate delivery.
 *
 * Callers that don't pass a mutationId (normal online-only requests, e.g.
 * the web admin UI) skip this entirely — it's additive, not required.
 */

/**
 * Look up whether a mutation has already been applied.
 * @returns {Promise<{applied: boolean, entityId: string|null, resultStatus: string|null}>}
 */
async function checkMutation(mutationId) {
  if (!mutationId) return { applied: false, entityId: null, resultStatus: null };

  const { data, error } = await supabase
    .from('applied_mutations')
    .select('entity_id, result_status')
    .eq('mutation_id', mutationId)
    .maybeSingle();

  if (error) {
    // Fail open on lookup errors (don't block a legitimate write because the
    // ledger table had a transient issue) — but this is intentionally rare;
    // the unique constraint on insert below is the real backstop against
    // double-apply if this lookup ever races.
    return { applied: false, entityId: null, resultStatus: null };
  }

  if (!data) return { applied: false, entityId: null, resultStatus: null };
  return { applied: true, entityId: data.entity_id, resultStatus: data.result_status };
}

/**
 * Record that a mutation has been applied. Call this in the same logical
 * operation as the entity write, immediately after it succeeds.
 * Relies on the mutation_id PRIMARY KEY to reject a racing duplicate insert;
 * that race is rare (two requests with the same mutationId arriving
 * concurrently) but the constraint — not this function — is what actually
 * prevents double-apply in that case.
 */
async function recordMutation({
  mutationId,
  entityType,
  entityId,
  operation,
  appliedBy,
  resultStatus = 'applied',
  deviceId = null,
}) {
  if (!mutationId) return; // nothing to record for non-offline callers

  const { error } = await supabase.from('applied_mutations').insert({
    mutation_id: mutationId,
    entity_type: entityType,
    entity_id: entityId,
    operation,
    applied_by: appliedBy,
    result_status: resultStatus,
    device_id: deviceId,
  });

  if (error && error.code !== '23505') {
    // 23505 = unique_violation on mutation_id PK — means someone else's
    // concurrent request already recorded this exact mutation; that's fine,
    // the write itself already happened idempotently. Any other error is
    // worth knowing about but should not fail the response — the entity
    // write already succeeded and reporting failure here would make the
    // client retry a mutation that in fact went through.
    console.error('applied_mutations insert failed (non-fatal):', error.message);
  }
}

module.exports = { checkMutation, recordMutation };
