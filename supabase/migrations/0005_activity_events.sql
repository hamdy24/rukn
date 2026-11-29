-- Migration 0005: activity log + notification event feed (FR-NOT-01/03).
-- FCM dispatch via pg_net (FR-NOT-02) is added in 0006 once the Firebase
-- service account key exists — see DECISIONS.md.

create table if not exists public.activity_events (
  event_id    uuid primary key default gen_random_uuid(),
  space_id    uuid not null references public.spaces (id) on delete cascade,
  actor_id    uuid references auth.users (id) on delete set null,
  event_type  text not null
              check (event_type in ('ITEM_ADDED', 'ITEM_EDITED',
                                    'ITEM_PURCHASED', 'MEMBER_JOINED')),
  item_id     uuid,
  payload     jsonb not null default '{}',
  created_at  timestamptz not null default now()
);

create index if not exists activity_space_time_idx
  on public.activity_events (space_id, created_at desc);

alter table public.activity_events enable row level security;

-- Members read their space's feed; only the DB (security definer triggers) writes.
create policy "activity_member_select" on public.activity_events
  for select using (
    exists (select 1 from public.space_members m
            where m.space_id = activity_events.space_id
              and m.user_id = auth.uid())
  );

-- Item lifecycle events (FR-NOT-01: added / edited / purchased).
create or replace function public.log_item_event()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_type text;
  v_space uuid;
  v_item uuid;
  v_name text;
begin
  if tg_op = 'INSERT' then
    v_type := 'ITEM_ADDED';
  elsif new.stock_status = 'IN_STOCK'
        and (old.stock_status is distinct from new.stock_status) then
    v_type := 'ITEM_PURCHASED';
  else
    v_type := 'ITEM_EDITED';
  end if;

  v_space := coalesce(new.space_id, old.space_id);
  v_item  := coalesce(new.item_id, old.item_id);
  v_name  := coalesce(new.name, old.name);

  insert into public.activity_events (space_id, actor_id, event_type, item_id, payload)
  values (v_space, coalesce(new.updated_by, auth.uid()), v_type, v_item,
          jsonb_build_object('item_name', v_name,
                             'stock_status', coalesce(new.stock_status, old.stock_status)));
  return coalesce(new, old);
end;
$$;

drop trigger if exists items_activity on public.items;
create trigger items_activity
  after insert or update on public.items
  for each row execute function public.log_item_event();

-- Member joined (FR-NOT-01: partner joined).
create or replace function public.log_member_joined()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.role = 'editor' then
    insert into public.activity_events (space_id, actor_id, event_type, payload)
    values (new.space_id, new.user_id, 'MEMBER_JOINED',
            jsonb_build_object('joined_user', new.user_id));
  end if;
  return new;
end;
$$;

drop trigger if exists members_activity on public.space_members;
create trigger members_activity
  after insert on public.space_members
  for each row execute function public.log_member_joined();
