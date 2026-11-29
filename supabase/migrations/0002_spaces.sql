-- Migration 0002: spaces, membership, invite codes (FR-SPC-01…05)

create table if not exists public.spaces (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users (id) on delete cascade,
  name        text not null,
  invite_code text not null unique
              check (char_length(invite_code) = 6),
  created_at  timestamptz not null default now()
);

create table if not exists public.space_members (
  space_id uuid not null references public.spaces (id) on delete cascade,
  user_id  uuid not null references auth.users (id) on delete cascade,
  role     text not null default 'editor' check (role in ('owner', 'editor')),
  joined_at timestamptz not null default now(),
  primary key (space_id, user_id)
);

-- Owner is always a member with the owner role.
create or replace function public.handle_new_space()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.space_members (space_id, user_id, role)
  values (new.id, new.id, 'owner')
  on conflict do nothing;
  return new;
end;
$$;

drop trigger if exists on_space_created on public.spaces;
create trigger on_space_created
  after insert on public.spaces
  for each row execute function public.handle_new_space();

-- 6-char invite code generator (unambiguous alphabet).
create or replace function public.generate_invite_code()
returns text language plpgsql as $$
declare
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  code text;
begin
  loop
    code := '';
    for i in 1..6 loop
      code := code || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    exit when not exists (select 1 from public.spaces where invite_code = code);
  end loop;
  return code;
end;
$$;

alter table public.spaces
  alter column invite_code set default public.generate_invite_code();

-- Join by code: links caller to the space (FR-SPC-03), no-op if already member.
create or replace function public.join_space_by_code(p_code text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_space_id uuid;
begin
  select id into v_space_id
  from public.spaces
  where invite_code = upper(trim(p_code));

  if v_space_id is null then
    raise exception 'Invalid invite code';
  end if;

  insert into public.space_members (space_id, user_id, role)
  values (v_space_id, auth.uid(), 'editor')
  on conflict do nothing;

  return v_space_id;
end;
$$;

-- RLS: members see their spaces; editors can leave; owners manage members.
alter table public.spaces enable row level security;
alter table public.space_members enable row level security;

create policy "spaces_select_member"
  on public.spaces for select
  using (
    exists (
      select 1 from public.space_members m
      where m.space_id = spaces.id and m.user_id = auth.uid()
    )
  );

create policy "spaces_insert_self_owner"
  on public.spaces for insert
  with check (owner_id = auth.uid());

create policy "spaces_delete_owner"
  on public.spaces for delete
  using (owner_id = auth.uid());

create policy "members_select_own"
  on public.space_members for select
  using (
    user_id = auth.uid()
    or exists (
      select 1 from public.space_members m
      where m.space_id = space_members.space_id
        and m.user_id = auth.uid() and m.role = 'owner'
    )
  );

-- Editors can leave (delete own membership); owners can remove anyone (delete policy on space_members for owners).
create policy "members_delete_own_or_owner"
  on public.space_members for delete
  using (
    user_id = auth.uid()
    or exists (
      select 1 from public.space_members m
      where m.space_id = space_members.space_id
        and m.user_id = auth.uid() and m.role = 'owner'
    )
  );
