CREATE TABLE IF NOT EXISTS orders (
  order_id TEXT PRIMARY KEY,
  customer_name TEXT,
  email TEXT,
  total NUMERIC(18,2) NOT NULL CHECK (total >= 0),
  payment_status TEXT,
  currency TEXT NOT NULL,
  sheets_status TEXT NOT NULL DEFAULT 'pending',
  notification_status TEXT NOT NULL DEFAULT 'pending',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
