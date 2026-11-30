-- Migration 0007: batched checkout — one round trip for FR-SHP-04
-- (item update + immutable history insert), free-tier quota efficiency (NFR-03).
-- Note: FCM/pg_net dispatch becomes 0008 (originally planned as 0006).

create or replace function public.checkout_item(
  p_item_id       uuid,
  p_price         numeric,
  p_quantity      numeric,
  p_unit          text,
  p_updated_stock numeric
) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_space uuid;
begin
  select space_id into v_space
  from public.items
  where item_id = p_item_id;

  if v_space is null then
    raise exception 'Item not found';
  end if;

  -- Explicit membership check replaces RLS (definer function).
  if not exists (
    select 1 from public.space_members m
    where m.space_id = v_space and m.user_id = auth.uid()
  ) then
    raise exception 'Not a member of this space';
  end if;

  update public.items set
    stock_status            = 'IN_STOCK',
    last_purchased_price    = p_price,
    last_purchased_quantity = p_quantity,
    last_purchased_unit     = coalesce(p_unit, last_purchased_unit),
    last_purchased_date     = now(),
    remaining_quantity      = coalesce(p_updated_stock, remaining_quantity),
    updated_by              = auth.uid()
  where item_id = p_item_id;

  insert into public.purchase_history
    (item_id, space_id, price, quantity, unit, purchased_by)
  values (p_item_id, v_space, p_price, p_quantity, p_unit, auth.uid());
end;
$$;
