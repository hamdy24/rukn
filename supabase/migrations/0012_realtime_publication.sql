-- Migration 0012: put the four streamed tables into the realtime
-- publication (fixes RealtimeSubscribeException on the tab screens).
--
-- Found by live screenshot verification 2026-12-01: Inventory, Shopping
-- and History all rendered
--   "Could not load: RealtimeSubscribeException(status: channelError,
--    ... Please check Realtime is enabled for the given connect
--    parameters: [event: *, schema: public, table: spaces, ...])"
-- instead of their lists. supabase-dart's .stream() subscribes to
-- Postgres Changes, which only delivers events for tables listed in the
-- supabase_realtime publication; public.spaces was not a member, so the
-- subscription error propagated into each screen's AsyncValue error
-- branch (spaces is watched by all three screens for the active space id).
--
-- The app streams exactly four tables (grep `.stream(`):
--   spaces           (lib/features/spaces/spaces_repository.dart:22)
--   categories       (lib/features/categories/categories_repository.dart:14)
--   items            (lib/features/inventory/inventory_repository.dart:13)
--   activity_events  (lib/features/notifications/notifications_providers.dart:56)
--
-- Idempotent: only adds tables that are not already members, so re-runs
-- and partially-enabled projects converge.

do $$
declare
  t text;
begin
  if not exists (
    select 1 from pg_publication where pubname = 'supabase_realtime'
  ) then
    raise notice 'publication supabase_realtime missing; skipping';
    return;
  end if;

  foreach t in array array['spaces', 'categories', 'items', 'activity_events']
  loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
      raise notice 'realtime: added public.%', t;
    end if;
  end loop;
end $$;
