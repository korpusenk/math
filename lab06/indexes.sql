SET search_path TO marketplace, public;
CREATE INDEX IF NOT EXISTS ix_products_category_price ON products (category_id, price);
CREATE INDEX IF NOT EXISTS ix_orders_paid_ordered_at ON orders (ordered_at) WHERE status = 'paid';
CREATE INDEX IF NOT EXISTS ix_products_attributes ON products USING gin (attributes jsonb_path_ops);
