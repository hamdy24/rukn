-- Migration 0011: spaces SELECT visibility must not depend on the
-- AFTER-insert trigger (fixes 42501 on insert-with-representation).
--
-- Found by live probing 2026-12-01:
--   POST /rest/v1/spaces  Prefer: return=minimal        -> 201 (row written)
--   POST /rest/v1/spaces  Prefer: return=representation -> 403 42501
--        "new row violates row-level security policy for table spaces"
-- Same payload, same JWT; reproduced with curl and PowerShell, so it is
-- server-side, not a client artifact.
--
-- Why: when the response returns the row (RETURNING), PostgreSQL also
-- applies the table's SELECT policy to that row. The INSERT policy
-- `spaces_insert_self_owner` (WITH CHECK owner_id = auth.uid()) passes,
-- but `spaces_select_member` (is_space_member(spaces.id)) is still false
-- for a brand-new space: the owner's membership row is created by the
-- AFTER INSERT trigger `on_space_created`, which has not run yet when the
-- returned row is checked. The statement is then rejected and rolled
-- back. categories/items are unaffected because their membership already
-- exists (verified live: insert+representation -> 201 with body).
--
-- Impact: supabase-dart's `.insert().select().single()`
-- (postgrest_transform_builder.dart sets Prefer: return=representation)
-- is exactly this path, so creating a space from the app failed live
-- with 42501.
--
-- Fix: the owner can always see their own space (they are always a member
-- via the trigger anyway) — visibility no longer depends on trigger
-- ordering. Editors/members unchanged; non-members still see nothing.

drop policy if exists spaces_select_member on public.spaces;
create policy spaces_select_member on public.spaces
  for select using (
    owner_id = auth.uid()
    or public.is_space_member(spaces.id)
  );
