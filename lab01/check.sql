SET search_path TO marketplace, public;
BEGIN;
DO $$
DECLARE
    buyer bigint;
    address bigint;
BEGIN
    INSERT INTO users (email, full_name) VALUES ('check@example.test', 'Проверка') RETURNING user_id INTO buyer;
    INSERT INTO addresses (user_id, city, street_address, postal_code)
    VALUES (buyer, 'Москва', 'Тестовый адрес', '101000') RETURNING address_id INTO address;

    BEGIN
        INSERT INTO users (email, full_name) VALUES ('check@example.test', 'Дубликат');
        RAISE EXCEPTION 'Уникальность email не проверена';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'UNIQUE отклонил повторный email';
    END;

    BEGIN
        INSERT INTO sellers (owner_id, name) VALUES (-1, 'Нет владельца');
        RAISE EXCEPTION 'Внешний ключ продавца не проверен';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'FK отклонил несуществующего владельца';
    END;

    BEGIN
        INSERT INTO orders (user_id, address_id, status) VALUES (buyer, address, 'placed');
        SET CONSTRAINTS order_requires_items IMMEDIATE;
        RAISE EXCEPTION 'Размещённый заказ без позиций прошёл проверку';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'Отложенная проверка отклонила заказ без позиций';
    END;
END;
$$;
ROLLBACK;
