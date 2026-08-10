-- =============================================================================
-- Migration: Enable agent-to-agent order flow (dual-role fix)
-- Date: 2026-07-02
--
-- This migration is ADDITIVE. It does not edit the existing
-- "database migration.sql" history file; it only redefines (CREATE OR REPLACE)
-- functions/policies that already exist there, plus adds one new function.
--
-- Fixes, in order:
--   1. promote_to_agent()            -- root cause: was destroying the seeker role
--   2. trg_check_listing_creator_is_agent() -- role source-of-truth: roles[] not role
--   3. ensure_agent_wallet() + its trigger  -- role source-of-truth: roles[] not role
--   4. "Agents read seeker trusted flag" RLS policy -- role source-of-truth
--   5. spend_coins()                 -- integrity: block self-tipping abuse
--   6. get_agent_earnings_breakdown() -- new function, was missing (orphaned RPC)
--   7. backfill for any existing agent rows missing 'seeker' in roles[]
--
-- NOT touched (confirmed role-agnostic / correct as-is, see audit):
--   accept_proposal, credit_wallet_on_order_completion, sign_contract,
--   is_contract_fully_signed, can_start_work, create_withdrawal_request,
--   cancel_withdrawal_request, sync_profile_deal_counts, trg_update_agent_rating,
--   RLS on orders/requests/request_responses, is_admin() (admin is not part of
--   the dual seeker/agent roles[] system and is left as role = 'admin' by design).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. promote_to_agent() — append 'agent' to roles[] instead of overwriting it.
--    The legacy singular `role` column is kept in sync as 'agent' for
--    back-compat (several triggers/policies still read it in parallel during
--    this migration; see fixes below that make those readers roles[]-aware
--    too). roles[] is the source of truth going forward.
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.promote_to_agent() RETURNS public.profiles
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_row public.profiles%ROWTYPE;
  v_grant_trial boolean := false;
  v_trial_until timestamptz;
  v_new_roles text[];
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_row FROM public.profiles WHERE id = v_uid;
  IF NOT FOUND THEN RAISE EXCEPTION 'PROFILE_NOT_FOUND'; END IF;
  IF length(trim(coalesce(v_row.bio, ''))) < 20 THEN
    RAISE EXCEPTION 'BIO_TOO_SHORT';
  END IF;
  IF v_row.phone IS NULL OR length(trim(v_row.phone)) < 9 THEN
    RAISE EXCEPTION 'PHONE_REQUIRED';
  END IF;

  -- Grant the trial only once per account, and never shorten an existing
  -- (e.g. paid) Pro window — extend from whichever is later.
  IF v_row.pro_trial_granted_at IS NULL THEN
    v_grant_trial := true;
    v_trial_until := greatest(coalesce(v_row.pro_expires_at, now()), now())
                     + interval '3 days';
  END IF;

  -- FIX (Bug 1, root cause): append 'agent' to the existing roles[] instead of
  -- replacing it, so a promoted user keeps 'seeker' and becomes dual-role.
  v_new_roles := (
    SELECT ARRAY(
      SELECT DISTINCT unnest(COALESCE(v_row.roles, ARRAY['seeker']::text[]) || ARRAY['agent']::text[])
    )
  );

  PERFORM set_config('app.profile_privileged_update', 'true', true);
  UPDATE public.profiles SET
    role           = 'agent',              -- legacy column kept for back-compat
    roles          = v_new_roles,          -- source of truth: seeker + agent
    is_pro         = CASE WHEN v_grant_trial THEN true        ELSE is_pro END,
    pro_expires_at = CASE WHEN v_grant_trial THEN v_trial_until ELSE pro_expires_at END,
    pro_trial_granted_at = CASE WHEN v_grant_trial THEN now()  ELSE pro_trial_granted_at END,
    updated_at     = now()
  WHERE id = v_uid
  RETURNING * INTO v_row;

  IF v_grant_trial THEN
    INSERT INTO public.notifications(user_id, type, title, body, data)
    VALUES (
      v_uid,
      'pro_trial_started',
      'Welcome to Pro — free for 3 days',
      'Your provider account comes with 3 days of AgentWanga Pro: unlimited AI tools, '
        || 'lower fees and premium visibility until '
        || to_char(v_trial_until, 'Mon DD') || '. Enjoy it on us.',
      jsonb_build_object(
        'pro_expires_at', v_trial_until,
        'trial_days', 3,
        'route', '/pro-upgrade'
      )
    );
  END IF;

  RETURN v_row;
END;
$$;

ALTER FUNCTION public.promote_to_agent() OWNER TO postgres;
GRANT ALL ON FUNCTION public.promote_to_agent() TO anon;
GRANT ALL ON FUNCTION public.promote_to_agent() TO authenticated;
GRANT ALL ON FUNCTION public.promote_to_agent() TO service_role;


-- -----------------------------------------------------------------------------
-- 2. trg_check_listing_creator_is_agent() — check roles[] instead of the
--    legacy singular `role` column, so a dual-role (seeker+agent) user can
--    still create listings.
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.trg_check_listing_creator_is_agent() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
  v_user_roles text[];
BEGIN
  -- FIX (Bug 3): read roles[] (source of truth for dual-role), not the legacy
  -- singular `role` column, which promote_to_agent() no longer treats as
  -- exclusive.
  SELECT roles INTO v_user_roles FROM public.profiles
  WHERE id = auth.uid();

  IF v_user_roles IS NULL THEN
    RAISE EXCEPTION 'USER_NOT_FOUND';
  END IF;

  IF NOT ('agent' = ANY (v_user_roles)) THEN
    RAISE EXCEPTION 'ONLY_AGENTS_CAN_CREATE_LISTINGS';
  END IF;

  RETURN NEW;
END;
$$;

ALTER FUNCTION public.trg_check_listing_creator_is_agent() OWNER TO postgres;


-- -----------------------------------------------------------------------------
-- 3. ensure_agent_wallet() — check roles[] instead of legacy `role`, and
--    re-point the trigger to also fire on UPDATE OF roles (not just role),
--    so a wallet is created as soon as 'agent' lands in roles[] even in a
--    hypothetical future path that only touches roles[] and not role.
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.ensure_agent_wallet() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
  IF ('agent' = ANY (COALESCE(NEW.roles, ARRAY[]::text[]))) AND (
    TG_OP = 'INSERT'
    OR (TG_OP = 'UPDATE' AND NOT ('agent' = ANY (COALESCE(OLD.roles, ARRAY[]::text[]))))
  ) THEN
    INSERT INTO public.wallets (user_id, balance, currency)
    VALUES (NEW.id, 0.00, 'MWK')
    ON CONFLICT (user_id) DO NOTHING;
  END IF;
  RETURN NEW;
END;
$$;

ALTER FUNCTION public.ensure_agent_wallet() OWNER TO postgres;

DROP TRIGGER IF EXISTS trg_ensure_agent_wallet ON public.profiles;
CREATE TRIGGER trg_ensure_agent_wallet
  AFTER INSERT OR UPDATE OF role, roles ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.ensure_agent_wallet();


-- -----------------------------------------------------------------------------
-- 4. RLS policy "Agents read seeker trusted flag" on coin_balances — check
--    roles[] instead of the legacy `role` column.
-- -----------------------------------------------------------------------------

DROP POLICY IF EXISTS "Agents read seeker trusted flag" ON public.coin_balances;
CREATE POLICY "Agents read seeker trusted flag" ON public.coin_balances
  FOR SELECT USING (
    (auth.uid() = user_id)
    OR (EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid() AND 'agent' = ANY (p.roles)
    ))
  );


-- -----------------------------------------------------------------------------
-- 5. spend_coins() — abuse/integrity fix. Block self-tipping
--    (p_recipient_id = p_user_id). Without this, a user could tip themselves
--    to inflate lifetime_spent / weekly_spent-driven stats or badges while
--    the coins are immediately awarded straight back to the same account,
--    at zero real cost. This is unrelated to dual-role per se but was
--    surfaced by the abuse/integrity pass required before enabling
--    agent-to-agent transactions more broadly. Two distinct real accounts
--    tipping each other back and forth is still bounded by each account's
--    own weekly_spent cap (500/week) and is a legitimate zero-sum transfer,
--    so that case is left untouched.
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.spend_coins(p_user_id uuid, p_amount integer, p_reason text, p_reference_id text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb, p_recipient_id uuid DEFAULT NULL::uuid) RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
  v_ref         text := COALESCE(NULLIF(p_reference_id, ''), gen_random_uuid()::text);
  v_event_id    uuid;
  v_balance     int;
  v_weekly_spent int;
  v_new_balance int;
  v_weekly_cap  CONSTANT int := 500;
BEGIN
  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'spend_coins: amount must be positive (got %)', p_amount;
  END IF;

  IF p_recipient_id IS NOT NULL AND p_recipient_id = p_user_id THEN
    RAISE EXCEPTION 'CANNOT_TIP_SELF';
  END IF;

  PERFORM public._ensure_coin_balance(p_user_id);
  PERFORM public._maybe_reset_weekly_spent(p_user_id);

  SELECT balance, weekly_spent INTO v_balance, v_weekly_spent
  FROM public.coin_balances WHERE user_id = p_user_id FOR UPDATE;

  IF v_balance < p_amount THEN
    RAISE EXCEPTION 'INSUFFICIENT_COINS: balance % < cost %', v_balance, p_amount;
  END IF;

  IF (v_weekly_spent + p_amount) > v_weekly_cap THEN
    RAISE EXCEPTION 'WEEKLY_CAP_HIT: spending % would exceed weekly cap of %', p_amount, v_weekly_cap;
  END IF;

  INSERT INTO public.coin_events(user_id, event_type, reason, reference_id, amount, metadata)
  VALUES (p_user_id, 'spend', p_reason, v_ref, p_amount, p_metadata)
  ON CONFLICT (user_id, event_type, reference_id) DO NOTHING
  RETURNING id INTO v_event_id;

  IF v_event_id IS NULL THEN
    SELECT balance INTO v_new_balance FROM public.coin_balances WHERE user_id = p_user_id;
    RETURN v_new_balance;
  END IF;

  INSERT INTO public.coin_transactions(user_id, amount, type, reason, reference_id, metadata)
  VALUES (p_user_id, -p_amount, 'spend', p_reason, p_reference_id, p_metadata);

  UPDATE public.coin_balances
  SET balance = balance - p_amount,
      lifetime_spent = lifetime_spent + p_amount,
      weekly_spent = weekly_spent + p_amount,
      last_activity_at = now()
  WHERE user_id = p_user_id
  RETURNING balance INTO v_new_balance;

  INSERT INTO public.notifications(user_id, type, title, body, data)
  VALUES (
    p_user_id, 'coin_spent',
    p_amount || ' coins used for ' || public._coin_reason_label(p_reason),
    'New balance: ' || v_new_balance || ' coins',
    jsonb_build_object('reason', p_reason, 'amount', p_amount, 'new_balance', v_new_balance, 'reference_id', p_reference_id)
  );

  IF p_recipient_id IS NOT NULL AND p_reason = 'tip_agent' THEN
    PERFORM public.award_coins(p_recipient_id, p_amount, 'tip_received', p_reference_id, p_metadata);
  END IF;

  RETURN v_new_balance;
END;
$$;

ALTER FUNCTION public.spend_coins(p_user_id uuid, p_amount integer, p_reason text, p_reference_id text, p_metadata jsonb, p_recipient_id uuid) OWNER TO postgres;
GRANT ALL ON FUNCTION public.spend_coins(p_user_id uuid, p_amount integer, p_reason text, p_reference_id text, p_metadata jsonb, p_recipient_id uuid) TO anon;
GRANT ALL ON FUNCTION public.spend_coins(p_user_id uuid, p_amount integer, p_reason text, p_reference_id text, p_metadata jsonb, p_recipient_id uuid) TO authenticated;
GRANT ALL ON FUNCTION public.spend_coins(p_user_id uuid, p_amount integer, p_reason text, p_reference_id text, p_metadata jsonb, p_recipient_id uuid) TO service_role;


-- -----------------------------------------------------------------------------
-- 6. get_agent_earnings_breakdown(p_user_id uuid) — Bug 4 fix.
--    This RPC did not exist anywhere in the schema, but
--    lib/shared/services/wallet_service.dart already calls it. The Dart
--    model EarningsBreakdown expects request_earnings, listing_earnings,
--    total_earnings.
--
--    Computed authoritatively from `orders`, mirroring exactly the split
--    that credit_wallet_on_order_completion() already uses to label a
--    completed order (listing_id present => listing-originated,
--    conversation_id/request-only => request-originated), and using
--    net_payout (post platform-fee amount actually credited to the wallet)
--    as the earnings figure, not agreed_price (gross), since that's what
--    credit_wallet_on_order_completion() actually pays out.
--    Role-agnostic: keyed purely by seller_id, so it works identically
--    whether the buyer was a seeker or another agent.
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_agent_earnings_breakdown(p_user_id uuid)
RETURNS TABLE (
  request_earnings numeric,
  listing_earnings numeric,
  total_earnings numeric
)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  SELECT
    COALESCE(SUM(o.net_payout) FILTER (WHERE o.listing_id IS NULL), 0)      AS request_earnings,
    COALESCE(SUM(o.net_payout) FILTER (WHERE o.listing_id IS NOT NULL), 0)  AS listing_earnings,
    COALESCE(SUM(o.net_payout), 0)                                          AS total_earnings
  FROM public.orders o
  WHERE o.seller_id = p_user_id
    AND o.status = 'completed';
$$;

ALTER FUNCTION public.get_agent_earnings_breakdown(p_user_id uuid) OWNER TO postgres;
GRANT EXECUTE ON FUNCTION public.get_agent_earnings_breakdown(p_user_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_agent_earnings_breakdown(p_user_id uuid) TO service_role;


-- -----------------------------------------------------------------------------
-- 7. Backfill for existing rows.
--
-- IMPORTANT — READ BEFORE RUNNING AGAINST PRODUCTION:
-- The UPDATE below repairs any existing profile that already has 'agent' in
-- roles[] (or role = 'agent') but is missing 'seeker', which is exactly the
-- damage the old promote_to_agent() was causing. This is a DATA-CHANGING
-- statement against real user rows if run against production.
--
--   - Safe / expected to run automatically: a fresh or dev/staging database.
--   - Production: DO NOT run this automatically. Review the SELECT preview
--     below first, confirm the row count and a sample of affected users are
--     as expected, and get explicit sign-off before running the UPDATE.
--
-- Preview (read-only, safe to run anywhere):
--   SELECT id, full_name, role, roles
--   FROM public.profiles
--   WHERE ('agent' = ANY(roles) OR role = 'agent')
--     AND NOT ('seeker' = ANY(COALESCE(roles, ARRAY[]::text[])));
--
-- The UPDATE itself is included below but is intentionally idempotent and
-- narrowly scoped (only adds 'seeker', touches nothing else) so it is safe
-- to run more than once and cannot demote or otherwise alter any other
-- profile field.
-- -----------------------------------------------------------------------------

DO $$
BEGIN
  PERFORM set_config('app.profile_privileged_update', 'true', true);

  UPDATE public.profiles
  SET roles = ARRAY(SELECT DISTINCT unnest(COALESCE(roles, ARRAY[]::text[]) || ARRAY['seeker']::text[])),
      updated_at = now()
  WHERE ('agent' = ANY (COALESCE(roles, ARRAY[]::text[])) OR role = 'agent')
    AND NOT ('seeker' = ANY (COALESCE(roles, ARRAY[]::text[])));
END;
$$;
