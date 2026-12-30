BEGIN;

-- The Express API uses its database role; Supabase browser roles must not
-- bypass its authentication and authorization through the Data API.
DO $$
DECLARE
 table_name text;
 role_name text;
BEGIN
 FOREACH table_name IN ARRAY ARRAY[
  'app_users','sessions','preferences','consent_events','businesses',
  'business_members','branches','branch_hours','branch_day_overrides',
  'branch_override_intervals','catalogue_items','posts','saved_businesses',
  'saved_posts','follows','media_assets','campaigns','engagement_events',
  'daily_metrics','alert_jobs','push_subscriptions','plans','subscriptions',
  'invoices','payments','webhook_events','creative_requests','reports',
  'audit_log','area_registry','account_tokens'
 ] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',table_name);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC',table_name);
  FOREACH role_name IN ARRAY ARRAY['anon','authenticated'] LOOP
   IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname=role_name) THEN
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM %I',table_name,role_name);
   END IF;
  END LOOP;
 END LOOP;
END $$;

COMMIT;
