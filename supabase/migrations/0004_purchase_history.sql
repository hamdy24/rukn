-- Migration 0004: purchase history (FR-HIS-01/02) — append-only.

create table if not exists public.purchase_history (
  history_id   uuid primary key default gen_random_uuid(),
  item_id      uuid not null references public.items (item_id) on delete cascade,
  space_id     uuid not null references public.spaces (id) on delete cascade,
  price        numeric not null check (price >= 0),
  quantity     numeric not null check (quantity > 0),
  unit         text,
  purchased_by uuid references auth.users (id) on delete set null,
  purchased_at timestamptz not null default now()
);

create index if not exists history_space_time_idx
  on public.purchase_history (space_id, purchased_at desc);
create index if not exists history_item_time_idx
  on public.purchase_history (item_id, purchased_at desc);

alter table public.purchase_history enable row level security;

create policy "history_member_select" on public.purchase_history
  for select using (
    exists (select 1 from public.space_members m
            where m.space_id = purchase_history.space_id
              and m.user_id = auth.uid())
  );

create policy "history_member_insert" on public.purchase_history
  for insert with check (
    exists (select 1 from public.space_members m
            where m.space_id = purchase_history.space_id
              and m.user_id = auth.uid())
    and purchased_by = auth.uid()
  );

-- Immutable (FR-HIS-01): no update/delete policies exist, so RLS blocks both.
