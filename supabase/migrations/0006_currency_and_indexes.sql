-- Migration 0006: per-space currency (NFR-02) + free-tier query hardening (NFR-03).
-- Note: the FCM/pg_net dispatch migration (originally planned as 0006) is
-- deferred until the Firebase service account exists — it becomes 0008
-- (0007 is the batched checkout RPC).

-- Each space pins its currency (EGP / SAR / USD) — FRD NFR.
alter table public.spaces
  add column if not exists currency text not null default 'EGP'
  check (currency in ('EGP', 'SAR', 'USD'));

-- Composite index for the (spaceId, updatedAt) access path used by the
-- inventory list + cache refresh (plan M7 quota-efficiency item).
create index if not exists items_space_updated_idx
  on public.items (space_id, updated_at);
