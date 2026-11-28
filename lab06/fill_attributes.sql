SET search_path TO marketplace, public;
UPDATE products SET attributes = CASE category_id
    WHEN 4 THEN jsonb_build_object('memory_gb', 64 + 64 * (product_id % 4), 'screen_inches', 6.5)
    WHEN 5 THEN jsonb_build_object('ram_gb', 8 + 8 * (product_id % 4), 'ssd_gb', 512)
    WHEN 6 THEN jsonb_build_object('material', 'сталь', 'pieces', 4)
    WHEN 7 THEN jsonb_build_object('power_w', 12, 'dimmable', product_id % 2 = 0)
    WHEN 8 THEN jsonb_build_object('max_load_kg', 120)
    ELSE jsonb_build_object('volume_l', 20 + product_id % 40)
END || CASE WHEN product_id % 997 = 0 THEN '{"edition":"limited"}'::jsonb ELSE '{}'::jsonb END;
ANALYZE products;
