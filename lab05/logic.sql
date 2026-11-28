BEGIN;
SET LOCAL search_path TO marketplace, public;

ALTER TABLE products ADD COLUMN IF NOT EXISTS avg_rating numeric(3,2)
    CHECK (avg_rating BETWEEN 1 AND 5);

CREATE TABLE IF NOT EXISTS price_audit (
    audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id bigint NOT NULL,
    old_price numeric(12,2) NOT NULL,
    new_price numeric(12,2) NOT NULL,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE OR REPLACE FUNCTION checkout(buyer bigint, address bigint, basket jsonb)
RETURNS bigint LANGUAGE plpgsql SET search_path = marketplace, pg_temp AS $$
DECLARE
    new_order bigint;
    item record;
    sale_price products.price%TYPE;
BEGIN
    IF jsonb_typeof(basket) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Корзина должна быть JSON-массивом';
    END IF;
    IF jsonb_array_length(basket) = 0 OR EXISTS (
        SELECT 1 FROM jsonb_to_recordset(basket) AS b(product_id bigint, quantity integer)
        WHERE b.product_id IS NULL OR b.quantity IS NULL OR b.quantity <= 0
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Нужны непустые позиции с количеством больше нуля';
    END IF;
    IF EXISTS (
        SELECT 1 FROM jsonb_to_recordset(basket) AS b(product_id bigint, quantity integer)
        GROUP BY b.product_id HAVING count(*) > 1
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Один товар должен встречаться один раз';
    END IF;

    INSERT INTO orders (user_id, address_id, status) VALUES (buyer, address, 'placed')
    RETURNING order_id INTO new_order;

    FOR item IN
        SELECT * FROM jsonb_to_recordset(basket) AS b(product_id bigint, quantity integer)
        ORDER BY b.product_id
    LOOP
        SELECT p.price INTO sale_price FROM products p WHERE p.product_id = item.product_id AND p.active;
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = 'P1001', MESSAGE = format('Товар %s недоступен', item.product_id);
        END IF;
        UPDATE stock s SET quantity = s.quantity - item.quantity
        WHERE s.product_id = item.product_id AND s.quantity >= item.quantity;
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = 'P1002', MESSAGE = format('Недостаточный остаток для товара %s', item.product_id);
        END IF;
        INSERT INTO order_items VALUES (new_order, item.product_id, item.quantity, sale_price);
    END LOOP;
    RETURN new_order;
END;
$$;

CREATE OR REPLACE FUNCTION revenue_for_seller(shop bigint, start_day date, end_day date)
RETURNS numeric LANGUAGE plpgsql STABLE SET search_path = marketplace, pg_temp AS $$
DECLARE
    total numeric;
BEGIN
    IF start_day IS NULL OR end_day IS NULL OR start_day >= end_day THEN
        RAISE EXCEPTION 'Нужен непустой период [start_day, end_day)';
    END IF;
    SELECT coalesce(sum(i.quantity * i.unit_price), 0) INTO total
    FROM order_items i JOIN products p USING (product_id) JOIN orders o USING (order_id)
    WHERE p.seller_id = shop AND o.status = 'paid'
      AND o.ordered_at >= (start_day::timestamp AT TIME ZONE 'UTC')
      AND o.ordered_at < (end_day::timestamp AT TIME ZONE 'UTC');
    RETURN total;
END;
$$;

CREATE OR REPLACE FUNCTION log_price_change()
RETURNS trigger LANGUAGE plpgsql SET search_path = marketplace, pg_temp AS $$
BEGIN
    INSERT INTO price_audit (product_id, old_price, new_price)
    VALUES (NEW.product_id, OLD.price, NEW.price);
    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER products_price_audit
AFTER UPDATE OF price ON products FOR EACH ROW
WHEN (OLD.price IS DISTINCT FROM NEW.price)
EXECUTE FUNCTION log_price_change();

CREATE OR REPLACE FUNCTION refresh_product_rating()
RETURNS trigger LANGUAGE plpgsql SET search_path = marketplace, pg_temp AS $$
DECLARE
    previous_product bigint;
    current_product bigint;
    target bigint;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        previous_product := OLD.product_id;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        current_product := NEW.product_id;
    END IF;
    FOR target IN
        SELECT DISTINCT id FROM unnest(ARRAY[previous_product, current_product]) AS u(id)
        WHERE id IS NOT NULL ORDER BY id
    LOOP
        -- Сериализуем пересчёты одного товара; NO KEY UPDATE совместим с FK-проверкой.
        PERFORM 1 FROM products p WHERE p.product_id = target FOR NO KEY UPDATE;
        UPDATE products p SET avg_rating = (
            SELECT avg(r.rating) FROM reviews r WHERE r.product_id = target
        ) WHERE p.product_id = target;
    END LOOP;
    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER reviews_rating
AFTER INSERT OR UPDATE OR DELETE ON reviews FOR EACH ROW
EXECUTE FUNCTION refresh_product_rating();

UPDATE products p SET avg_rating = r.mean_rating
FROM (SELECT product_id, avg(rating) AS mean_rating FROM reviews GROUP BY product_id) r
WHERE r.product_id = p.product_id;

-- Индекс нужен триггеру для поиска отзывов конкретного товара.
CREATE INDEX IF NOT EXISTS ix_reviews_product_id ON reviews(product_id);
COMMIT;
