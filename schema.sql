-- Checker license system schema

CREATE TABLE IF NOT EXISTS apps (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  currency TEXT NOT NULL DEFAULT 'IQD',
  app_key TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL
);

-- status: unused -> issued -> activated
--         any -> blocked
CREATE TABLE IF NOT EXISTS codes (
  id TEXT PRIMARY KEY,
  app_id TEXT NOT NULL REFERENCES apps(id),
  code TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL DEFAULT 'unused',
  hwid TEXT,
  block_reason TEXT,
  activated_at TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_codes_app ON codes(app_id);
CREATE INDEX IF NOT EXISTS idx_codes_code ON codes(code);
CREATE INDEX IF NOT EXISTS idx_codes_status ON codes(status);

-- Manual for now: you record a payment yourself after FIB confirms it to you.
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY,
  code_id TEXT NOT NULL REFERENCES codes(id),
  fib_payment_id TEXT,
  amount INTEGER,
  currency TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_payments_code ON payments(code_id);

CREATE TABLE IF NOT EXISTS audit_log (
  id TEXT PRIMARY KEY,
  action TEXT NOT NULL,
  detail TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_audit_created ON audit_log(created_at);
