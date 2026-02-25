-- Orders Service Database Initialization Script
-- PostgreSQL 15+
-- Executed automatically by docker-compose.yml on startup

-- Create tables for Orders Service MVP

-- 1. Orders table (main entity)
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered')),
  total NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);

-- 2. Order items (child entities)
CREATE TABLE IF NOT EXISTS order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id VARCHAR(255) NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  price_per_unit NUMERIC(10, 2) NOT NULL CHECK (price_per_unit > 0),
  subtotal NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- 3. Audit log (for compliance & debugging)
-- Optional: tracks key operations for compliance/GDPR
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_type VARCHAR(50) NOT NULL,       -- 'order', 'order_item'
  entity_id UUID NOT NULL,                -- order.id or order_item.id
  operation VARCHAR(20) NOT NULL,         -- 'INSERT', 'UPDATE', 'DELETE'
  customer_id UUID,                       -- masked PII in logs
  details JSONB,                          -- operation details (no sensitive data)
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_customer ON audit_logs(customer_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);

-- 4. Grant permissions
-- App user should only have necessary permissions
ALTER TABLE orders OWNER TO orders_user;
ALTER TABLE order_items OWNER TO orders_user;
ALTER TABLE audit_logs OWNER TO orders_user;

-- Seed data (optional: for testing)
-- Uncomment if you want sample data
-- INSERT INTO orders (id, customer_id, status, total)
-- VALUES (
--   '550e8400-e29b-41d4-a716-446655440000'::uuid,
--   '550e8400-e29b-41d4-a716-446655440000'::uuid,
--   'pending',
--   249.97
-- );

-- INSERT INTO order_items (order_id, product_id, quantity, price_per_unit, subtotal)
-- VALUES (
--   '550e8400-e29b-41d4-a716-446655440000'::uuid,
--   'p123',
--   2,
--   99.99,
--   199.98
-- ),
-- (
--   '550e8400-e29b-41d4-a716-446655440000'::uuid,
--   'p456',
--   1,
--   49.99,
--   49.99
-- );

-- Verify database state
-- SELECT COUNT(*) as table_count FROM information_schema.tables 
-- WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- Expected output: 4 tables (orders, order_items, audit_logs, + system tables)
