-- Migration 0010: fix owner-membership trigger (found by live E2E 2026-11-30).
--
-- Bug: handle_new_space (0002) inserted `values (new.id, new.id, 'owner')`
-- into space_members — user_id received the SPACE id, which is not in
-- auth.users -> FK violation `space_members_user_id_fkey` on every space
-- creation (REST 409). user_id must be new.owner_id.
--
-- NOTE: FCM/pg_net dispatch becomes 0011 (0009 = RLS recursion fix).

create or replace function public.handle_new_space()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.space_members (space_id, user_id, role)
  values (new.id, new.owner_id, 'owner')
  on conflict do nothing;
  return new;
end;
$$;
