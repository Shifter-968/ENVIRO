BEGIN;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TYPE member_role AS ENUM ('owner','manager','editor','analyst','billing');
CREATE TYPE content_status AS ENUM ('draft','submitted','published','rejected','archived');
CREATE TYPE payment_status AS ENUM ('pending','verified','rejected','refunded');
CREATE TYPE post_kind AS ENUM ('promotion','special','competition','announcement','video');
CREATE TYPE availability_status AS ENUM ('ask_business','available','unavailable');
CREATE TABLE app_users (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 email text NOT NULL UNIQUE CHECK(email=lower(email)),
 password_hash text NOT NULL,
 email_verified_at timestamptz, is_admin boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE sessions (
 token_hash text PRIMARY KEY, user_id uuid NOT NULL REFERENCES app_users ON DELETE CASCADE,
 expires_at timestamptz NOT NULL, created_at timestamptz DEFAULT now()
);
CREATE INDEX sessions_expiry ON sessions(expires_at);
CREATE TABLE preferences (
 user_id uuid PRIMARY KEY REFERENCES app_users ON DELETE CASCADE,
 personalized boolean NOT NULL DEFAULT false, marketing boolean NOT NULL DEFAULT false,
 location_alerts boolean NOT NULL DEFAULT false, categories text[] NOT NULL DEFAULT '{}',
 saved_area text, radius_m integer NOT NULL DEFAULT 10000 CHECK(radius_m BETWEEN 1000 AND 50000),
 quiet_start time DEFAULT '21:00', quiet_end time DEFAULT '07:00', timezone text NOT NULL DEFAULT 'Africa/Mbabane',
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE consent_events (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid REFERENCES app_users ON DELETE SET NULL,
 purpose text NOT NULL, granted boolean NOT NULL, policy_version text NOT NULL, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE businesses (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL CHECK(length(name) BETWEEN 2 AND 120),
 category text NOT NULL, description text NOT NULL DEFAULT '', website text,
 logo_key text, status content_status NOT NULL DEFAULT 'draft', verified boolean NOT NULL DEFAULT false,
 country char(2) NOT NULL DEFAULT 'SZ', created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE business_members (
 business_id uuid REFERENCES businesses ON DELETE CASCADE, user_id uuid REFERENCES app_users ON DELETE CASCADE,
 role member_role NOT NULL, PRIMARY KEY(business_id,user_id)
);
CREATE INDEX member_user ON business_members(user_id);
CREATE TABLE branches (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 branch_name text NOT NULL, address text NOT NULL, phone text, whatsapp text,
 timezone text NOT NULL DEFAULT 'Africa/Mbabane', position geography(Point,4326) NOT NULL,
 published boolean NOT NULL DEFAULT false, updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id,business_id)
);
CREATE INDEX branch_geography ON branches USING gist(position);
CREATE INDEX branch_business ON branches(business_id) WHERE published;
-- Multiple intervals per day allowed. Overnight intervals must be split at midnight.
-- Store 00:00 to 24:00 as integer minute bounds, half-open [start,end).
CREATE TABLE branch_hours (
 branch_id uuid REFERENCES branches ON DELETE CASCADE, weekday smallint CHECK(weekday BETWEEN 0 AND 6),
 start_min smallint CHECK(start_min>=0 AND start_min<1440), end_min smallint CHECK(end_min>start_min AND end_min<=1440),
 PRIMARY KEY(branch_id,weekday,start_min)
);
CREATE TABLE branch_day_overrides (
 branch_id uuid REFERENCES branches ON DELETE CASCADE, local_date date NOT NULL,
 closed boolean NOT NULL DEFAULT false, PRIMARY KEY(branch_id,local_date)
);
CREATE TABLE branch_override_intervals (
 branch_id uuid, local_date date, start_min smallint CHECK(start_min>=0 AND start_min<1440),
 end_min smallint CHECK(end_min>start_min AND end_min<=1440),
 PRIMARY KEY(branch_id,local_date,start_min),
 FOREIGN KEY(branch_id,local_date) REFERENCES branch_day_overrides ON DELETE CASCADE
);
CREATE FUNCTION branch_is_open(p_branch uuid,p_timezone text,p_now timestamptz)
RETURNS boolean LANGUAGE SQL STABLE AS $$
 WITH t AS (SELECT p_now AT TIME ZONE p_timezone AS local_ts),
 v AS (SELECT local_ts::date AS d,extract(dow FROM local_ts)::int AS dow,
       (extract(hour FROM local_ts)*60+extract(minute FROM local_ts))::int AS m FROM t)
 SELECT CASE
  WHEN EXISTS(SELECT 1 FROM branch_day_overrides o,v WHERE o.branch_id=p_branch AND o.local_date=v.d AND o.closed) THEN false
  WHEN EXISTS(SELECT 1 FROM branch_day_overrides o,v WHERE o.branch_id=p_branch AND o.local_date=v.d)
   THEN EXISTS(SELECT 1 FROM branch_override_intervals h,v WHERE h.branch_id=p_branch AND h.local_date=v.d AND v.m>=h.start_min AND v.m<h.end_min)
  WHEN NOT EXISTS(SELECT 1 FROM branch_hours h WHERE h.branch_id=p_branch) THEN NULL
  ELSE EXISTS(SELECT 1 FROM branch_hours h,v WHERE h.branch_id=p_branch AND h.weekday=v.dow AND v.m>=h.start_min AND v.m<h.end_min) END;
$$;
CREATE TABLE catalogue_items (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 name text NOT NULL, description text NOT NULL DEFAULT '', sku text, media_key text,
 price_minor bigint CHECK(price_minor>=0), currency char(3) NOT NULL DEFAULT 'SZL',
 availability availability_status NOT NULL DEFAULT 'ask_business',
 active boolean NOT NULL DEFAULT true, updated_at timestamptz NOT NULL DEFAULT now(), created_at timestamptz DEFAULT now(),
 UNIQUE(id,business_id)
);
CREATE INDEX catalogue_business ON catalogue_items(business_id) WHERE active;
CREATE TABLE posts (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 branch_id uuid, kind post_kind NOT NULL, title text NOT NULL, description text NOT NULL DEFAULT '',
 status content_status NOT NULL DEFAULT 'draft', price_minor bigint CHECK(price_minor>=0),
 original_price_minor bigint CHECK(original_price_minor>=0), currency char(3) NOT NULL DEFAULT 'SZL',
 starts_at timestamptz NOT NULL DEFAULT now(), ends_at timestamptz,
 terms text, media_key text, published_at timestamptz, created_at timestamptz DEFAULT now(),
 CHECK(ends_at IS NULL OR ends_at>starts_at), CHECK(kind<>'competition' OR (terms IS NOT NULL AND ends_at IS NOT NULL)),
 FOREIGN KEY(branch_id,business_id) REFERENCES branches(id,business_id), UNIQUE(id,business_id)
);
CREATE INDEX post_public ON posts(business_id,starts_at,ends_at) WHERE status='published';
CREATE INDEX business_search ON businesses USING gin(to_tsvector('simple',name||' '||category||' '||description));
CREATE INDEX catalogue_search ON catalogue_items USING gin(to_tsvector('simple',name||' '||description));
CREATE INDEX post_search ON posts USING gin(to_tsvector('simple',title||' '||description));
CREATE TABLE saved_businesses (user_id uuid REFERENCES app_users ON DELETE CASCADE,business_id uuid REFERENCES businesses ON DELETE CASCADE,created_at timestamptz DEFAULT now(),PRIMARY KEY(user_id,business_id));
CREATE TABLE saved_posts (user_id uuid REFERENCES app_users ON DELETE CASCADE,post_id uuid REFERENCES posts ON DELETE CASCADE,created_at timestamptz DEFAULT now(),PRIMARY KEY(user_id,post_id));
CREATE TABLE follows (user_id uuid REFERENCES app_users ON DELETE CASCADE,business_id uuid REFERENCES businesses ON DELETE CASCADE,created_at timestamptz DEFAULT now(),PRIMARY KEY(user_id,business_id));
CREATE TABLE media_assets (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 object_key text UNIQUE NOT NULL,mime_type text NOT NULL,size_bytes bigint CHECK(size_bytes>0),
 status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','scanning','approved','rejected')),
 created_at timestamptz DEFAULT now()
);
CREATE TABLE campaigns (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 post_id uuid NOT NULL, status text NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','review','active','paused','ended','rejected')),
 budget_minor bigint NOT NULL CHECK(budget_minor>0), spent_minor bigint NOT NULL DEFAULT 0 CHECK(spent_minor>=0 AND spent_minor<=budget_minor),
 currency char(3) DEFAULT 'SZL', target_area text,target_radius_m integer CHECK(target_radius_m BETWEEN 1000 AND 50000),
 target_categories text[] DEFAULT '{}',starts_at timestamptz NOT NULL,ends_at timestamptz NOT NULL CHECK(ends_at>starts_at),
 FOREIGN KEY(post_id,business_id) REFERENCES posts(id,business_id)
);
CREATE TABLE engagement_events (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE, post_id uuid,
 event_type text NOT NULL CHECK(event_type IN ('profile_view','offer_view','catalogue_view','contact_click','directions_click','save','video_start','video_complete','coupon_redeem')),
 client_event_id uuid NOT NULL UNIQUE, event_day date NOT NULL DEFAULT ((now() AT TIME ZONE 'UTC')::date), created_at timestamptz DEFAULT now(),
 FOREIGN KEY(post_id,business_id) REFERENCES posts(id,business_id)
);
CREATE INDEX engagement_rollup ON engagement_events(business_id,event_day,event_type);
CREATE TABLE daily_metrics (
 business_id uuid REFERENCES businesses ON DELETE CASCADE,event_day date,event_type text,total bigint CHECK(total>=0),
 PRIMARY KEY(business_id,event_day,event_type)
);
CREATE TABLE alert_jobs (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), post_id uuid REFERENCES posts ON DELETE CASCADE,
 user_id uuid REFERENCES app_users ON DELETE CASCADE, status text DEFAULT 'queued' CHECK(status IN ('queued','sent','skipped','failed')),
 send_after timestamptz DEFAULT now(), created_at timestamptz DEFAULT now(), UNIQUE(post_id,user_id)
);
CREATE TABLE push_subscriptions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),user_id uuid REFERENCES app_users ON DELETE CASCADE,
 endpoint text UNIQUE NOT NULL, encrypted_credentials bytea NOT NULL, revoked_at timestamptz,created_at timestamptz DEFAULT now()
);
CREATE TABLE plans (
 id text PRIMARY KEY, name text NOT NULL, monthly_minor bigint NOT NULL CHECK(monthly_minor>=0),
 currency char(3) NOT NULL DEFAULT 'SZL', limits jsonb NOT NULL DEFAULT '{}', active boolean NOT NULL DEFAULT true
);
CREATE TABLE subscriptions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 plan_id text REFERENCES plans, status text NOT NULL CHECK(status IN ('trial','active','past_due','cancelled','expired')),
 provider text NOT NULL, external_subscription_id text UNIQUE, period_end timestamptz,
 created_at timestamptz DEFAULT now()
);
CREATE TABLE invoices (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 purpose text NOT NULL CHECK(purpose IN ('software','placement','creative')),
 reference text NOT NULL UNIQUE DEFAULT ('ENV-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,12))),
 amount_minor bigint NOT NULL CHECK(amount_minor>0),currency char(3) NOT NULL DEFAULT 'SZL',
 status text NOT NULL DEFAULT 'unpaid' CHECK(status IN ('unpaid','paid','void','refunded')),
 created_at timestamptz DEFAULT now(),due_at timestamptz
);
CREATE TABLE payments (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), invoice_id uuid NOT NULL REFERENCES invoices,
 provider text NOT NULL CHECK(provider IN ('momo','eft','paddle','other')),
 external_reference text NOT NULL, amount_minor bigint NOT NULL CHECK(amount_minor>0),currency char(3) NOT NULL,
 status payment_status NOT NULL DEFAULT 'pending',proof_key text, reviewed_by uuid REFERENCES app_users,
 reviewed_at timestamptz,created_at timestamptz DEFAULT now(), UNIQUE(provider,external_reference)
);
CREATE TABLE webhook_events (
 provider text NOT NULL, event_id text NOT NULL, event_type text NOT NULL, received_at timestamptz DEFAULT now(),
 processed_at timestamptz, PRIMARY KEY(provider,event_id)
);
CREATE TABLE creative_requests (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE,
 brief text NOT NULL, service_type text NOT NULL, status text NOT NULL DEFAULT 'requested' CHECK(status IN ('requested','quoted','approved','in_production','revision','delivered','cancelled')),
 quote_minor bigint CHECK(quote_minor>=0),currency char(3) DEFAULT 'SZL',deadline timestamptz,created_at timestamptz DEFAULT now()
);
CREATE TABLE reports (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), reporter_id uuid REFERENCES app_users ON DELETE SET NULL,
 business_id uuid NOT NULL REFERENCES businesses ON DELETE CASCADE, post_id uuid,
 reason text NOT NULL, status text NOT NULL DEFAULT 'open' CHECK(status IN ('open','resolved','dismissed')),
 created_at timestamptz DEFAULT now(), FOREIGN KEY(post_id,business_id) REFERENCES posts(id,business_id)
);
CREATE TABLE audit_log (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),actor_id uuid REFERENCES app_users ON DELETE SET NULL,
 business_id uuid REFERENCES businesses ON DELETE SET NULL,action text NOT NULL, target_id uuid,
 metadata jsonb NOT NULL DEFAULT '{}',created_at timestamptz DEFAULT now()
);
INSERT INTO plans(id,name,monthly_minor,limits) VALUES
('free','Free',0,'{"branches":1,"catalogue_items":10,"active_posts":2}'),
('growth','Growth',14900,'{"branches":1,"catalogue_items":100,"active_posts":12}'),
('pro','Pro',39900,'{"branches":3,"catalogue_items":500,"active_posts":40}');
COMMIT;
