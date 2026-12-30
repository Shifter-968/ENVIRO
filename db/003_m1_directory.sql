BEGIN;

CREATE TABLE IF NOT EXISTS area_registry (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 name text NOT NULL,
 normalized_name text NOT NULL UNIQUE,
 country char(2) NOT NULL DEFAULT 'SZ',
 position geography(Point,4326) NOT NULL,
 active boolean NOT NULL DEFAULT true
);

CREATE INDEX IF NOT EXISTS area_registry_name ON area_registry USING gin(to_tsvector('simple', name));
CREATE INDEX IF NOT EXISTS area_registry_position ON area_registry USING gist(position);

INSERT INTO area_registry(name, normalized_name, position) VALUES
 ('Mbabane', 'mbabane', ST_SetSRID(ST_MakePoint(31.1367, -26.3167), 4326)::geography),
 ('Manzini', 'manzini', ST_SetSRID(ST_MakePoint(31.1803, -26.4988), 4326)::geography),
 ('Ezulwini', 'ezulwini', ST_SetSRID(ST_MakePoint(31.1750, -26.4167), 4326)::geography)
ON CONFLICT(normalized_name) DO NOTHING;

CREATE TABLE IF NOT EXISTS account_tokens (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id uuid NOT NULL REFERENCES app_users ON DELETE CASCADE,
 purpose text NOT NULL CHECK(purpose IN ('verify_email','password_reset')),
 token_hash text NOT NULL,
 expires_at timestamptz NOT NULL,
 used_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(token_hash)
);

CREATE INDEX IF NOT EXISTS account_tokens_active
 ON account_tokens(user_id,purpose,expires_at) WHERE used_at IS NULL;

ALTER TABLE businesses
 ADD COLUMN IF NOT EXISTS website text,
 ADD COLUMN IF NOT EXISTS logo_key text;

ALTER TABLE reports
 ADD COLUMN IF NOT EXISTS details text NOT NULL DEFAULT '';

COMMIT;
