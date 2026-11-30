-- Migration 0009: fix 42P17 "infinite recursion detected in policy for
-- space_members" found by live probing 2026-11-30.
--
-- Root cause: policies on categories/items/history/activity/spaces called
-- `exists (select 1 from space_members ...)`; evaluating that subquery
-- applies space_members' own select policy, which itself contains an
-- `exists (select 1 from space_members ...)` -> unbounded recursion.
--
-- Fix: membership checks go through SECURITY DEFINER helpers. The functions
-- run as the owner (postgres), whose rows are not filtered by RLS, so the
-- self-referential policy loop is broken. Same semantics for callers.
--
-- NOTE: FCM/pg_net dispatch (originally promised as 0009) becomes 0010.

create or replace function public.is_space_member(p_space_id uuid)
returns boolean
language sql security definer set search_path = public
as $$
  select exists (
    select 1 from public.space_members
    where space_id = p_space_id and user_id = auth.uid()
  );
$$;

create or replace function public.is_space_owner(p_space_id uuid)
returns boolean
language sql security definer set search_path = public
as $$
  select exists (
    select 1 from public.space_members
    where space_id = p_space_id
      and user_id = auth.uid()
      and role = 'owner'
  );
$$;

create or replace function public.shares_space_with(p_user_id uuid)
returns boolean
language sql security definer set search_path = public
as $$
  select exists (
    select 1
    from public.space_members mine
    join public.space_members theirs on theirs.space_id = mine.space_id
    where mine.user_id = auth.uid()
      and theirs.user_id = p_user_id
  );
$$;

-- spaces: member visibility via helper (delete/insert policies only touch
-- owner_id and were never recursive — left as-is).
drop policy if exists spaces_select_member on public.spaces;
create policy spaces_select_member on public.spaces
  for select using (public.is_space_member(spaces.id));

-- space_members: owner check via helper instead of self-scan.
drop policy if exists members_select_own on public.space_members;
create policy members_select_own on public.space_members
  for select using (
    user_id = auth.uid()
    or public.is_space_owner(space_members.space_id)
  );

drop policy if exists members_delete_own_or_owner on public.space_members;
create policy members_delete_own_or_owner on public.space_members
  for delete using (
    user_id = auth.uid()
    or public.is_space_owner(space_members.space_id)
  );

-- categories
drop policy if exists categories_member_all on public.categories;
create policy categories_member_all on public.categories
  for all
  using (public.is_space_member(categories.space_id))
  with check (public.is_space_member(categories.space_id));

-- items
drop policy if exists items_member_all on public.items;
create policy items_member_all on public.items
  for all
  using (public.is_space_member(items.space_id))
  with check (public.is_space_member(items.space_id));

-- purchase_history
drop policy if exists history_member_select on public.purchase_history;
create policy history_member_select on public.purchase_history
  for select using (public.is_space_member(purchase_history.space_id));

drop policy if exists history_member_insert on public.purchase_history;
create policy history_member_insert on public.purchase_history
  for insert with check (
    public.is_space_member(purchase_history.space_id)
    and purchased_by = auth.uid()
  );

-- activity_events
drop policy if exists activity_member_select on public.activity_events;
create policy activity_member_select on public.activity_events
  for select using (public.is_space_member(activity_events.space_id));

-- profiles: co-member visibility via helper (0008 recursed through
-- space_members' select policy).
drop policy if exists profiles_select_comembers on public.profiles;
create policy profiles_select_comembers on public.profiles
  for select using (public.shares_space_with(profiles.user_id));
