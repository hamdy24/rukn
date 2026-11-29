-- Migration 0003: categories + inventory items (FR-CAT-01/02, FR-INV-01…03)

create table if not exists public.categories (
  id         uuid primary key default gen_random_uuid(),
  space_id   uuid not null references public.spaces (id) on delete cascade,
  name       text not null,
  icon       text not null default 'category',
  color      text not null default '#3D5A80',
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  unique (space_id, name)
);

create table if not exists public.items (
  item_id                 uuid primary key default gen_random_uuid(),
  space_id                uuid not null references public.spaces (id) on delete cascade,
  name                    text not null,
  category_id             uuid references public.categories (id) on delete set null,
  stock_status            text not null default 'IN_STOCK'
                          check (stock_status in ('IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK')),
  priority                text not null default 'ESSENTIAL'
                          check (priority in ('URGENT', 'ESSENTIAL', 'OPTIONAL')),
  remaining_quantity      numeric,
  remaining_unit          text,
  needed_quantity         numeric,
  needed_unit             text,
  last_purchased_price    numeric,
  last_purchased_quantity numeric,
  last_purchased_unit     text,
  last_purchased_date     timestamptz,
  notes                   text,
  updated_by              uuid references auth.users (id) on delete set null,
  updated_at              timestamptz not null default now(),
  created_at              timestamptz not null default now()
);

create index if not exists items_space_status_idx
  on public.items (space_id, stock_status);
create index if not exists items_space_category_idx
  on public.items (space_id, category_id);

-- FR-CAT-01: default household categories for every new space.
create or replace function public.seed_default_categories()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.categories (space_id, name, icon, is_default) values
    (new.id, 'Groceries',            'shopping_basket', true),
    (new.id, 'Vegetables & Fruits', 'nutrition',       true),
    (new.id, 'Meat & Poultry',       'set_meal',        true),
    (new.id, 'Dairy',                'egg_alt',         true),
    (new.id, 'Cleaning Supplies',    'cleaning_services', true),
    (new.id, 'Personal Care',        'spa',             true),
    (new.id, 'Pharmacy',             'local_pharmacy',  true)
  on conflict (space_id, name) do nothing;
  return new;
end;
$$;

drop trigger if exists on_space_seeds_categories on public.spaces;
create trigger on_space_seeds_categories
  after insert on public.spaces
  for each row execute function public.seed_default_categories();

-- RLS: members read/write everything inside their spaces (FR-SPC-02: both roles full CRUD).
alter table public.categories enable row level security;
alter table public.items enable row level security;

create policy "categories_member_all" on public.categories
  for all using (
    exists (select 1 from public.space_members m
            where m.space_id = categories.space_id and m.user_id = auth.uid())
  )
  with check (
    exists (select 1 from public.space_members m
            where m.space_id = categories.space_id and m.user_id = auth.uid())
  );

create policy "items_member_all" on public.items
  for all using (
    exists (select 1 from public.space_members m
            where m.space_id = items.space_id and m.user_id = auth.uid())
  )
  with check (
    exists (select 1 from public.space_members m
            where m.space_id = items.space_id and m.user_id = auth.uid())
  );

-- keep updated_at fresh
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists items_touch on public.items;
create trigger items_touch before update on public.items
  for each row execute function public.touch_updated_at();
