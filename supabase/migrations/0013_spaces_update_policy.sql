-- Migration 0013: spaces UPDATE policy — Edit Space backend (FR-SPC-02).
--
-- Gap: spaces has SELECT (0002, reworked by 0011), INSERT (0002) and
-- DELETE (0002) policies but no UPDATE, so any PATCH from the app fails
-- 42501 "new row violates row-level security policy for table spaces".
-- (grep across 0001..0012 finds no `for update` on spaces; only profiles
-- got one in 0001.)
--
-- FR-SPC-02 grants owner AND editor full CRUD on the space (the design's
-- Edit pill is not role-gated), so this mirrors the 0009 member-all
-- pattern (categories_member_all / items_member_all): any member may
-- update rows they belong to. The membership check goes through the
-- SECURITY DEFINER helper `is_space_member` — the same fix class 0009
-- introduced, so this policy cannot re-introduce the space_members
-- policy recursion.
--
-- Scope note (flagged for review): the policy is row-level only — it
-- does not restrict WHICH columns a member may update (e.g. owner_id).
-- The app's Edit Space surface writes name + currency only; column-level
-- grants can be added later if that ever needs hardening.

drop policy if exists spaces_update_member on public.spaces;
create policy spaces_update_member on public.spaces
  for update
  using (public.is_space_member(spaces.id))
  with check (public.is_space_member(spaces.id));
