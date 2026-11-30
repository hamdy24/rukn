-- Migration 0008: co-member profile visibility — needed by the member
-- management UI (FR-SPC): owners list members with email/display name.
-- Note: FCM/pg_net dispatch becomes 0009.

-- A user may read the basic profile of anyone who shares a space with them
-- (they already know each other's emails — invite/join flows involve them).
create policy "profiles_select_comembers"
  on public.profiles for select
  using (
    exists (
      select 1
      from public.space_members mine
      join public.space_members theirs on theirs.space_id = mine.space_id
      where mine.user_id = auth.uid()
        and theirs.user_id = profiles.user_id
    )
  );
