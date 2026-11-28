# Словарь данных

Базовая схема [ЛР 1](schema.sql). Ограничения перечислены в том виде, в котором PostgreSQL зарегистрировал их после выполнения скрипта.

## addresses

Адреса покупателей

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `address_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор адреса |
| `user_id` | `bigint` | NOT NULL | Идентификатор пользователя |
| `city` | `text` | NOT NULL | Город |
| `street_address` | `text` | NOT NULL | Улица и дом |
| `postal_code` | `text` | NOT NULL | Почтовый индекс |

- `FOREIGN KEY (user_id) REFERENCES marketplace.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (address_id)`
- `UNIQUE (user_id, address_id)`

## cart_items

Позиции корзин

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `cart_id` | `bigint` | NOT NULL | Идентификатор корзины |
| `product_id` | `bigint` | NOT NULL | Идентификатор товара |
| `quantity` | `integer` | NOT NULL | Количество единиц |

- `CHECK ((quantity > 0))`
- `FOREIGN KEY (cart_id) REFERENCES marketplace.carts(cart_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `FOREIGN KEY (product_id) REFERENCES marketplace.products(product_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (cart_id, product_id)`

## carts

Корзины

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `cart_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор корзины |
| `user_id` | `bigint` | NOT NULL | Идентификатор пользователя |
| `created_at` | `timestamp with time zone` | NOT NULL, `DEFAULT now()` | Момент создания |

- `FOREIGN KEY (user_id) REFERENCES marketplace.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `PRIMARY KEY (cart_id)`
- `UNIQUE (user_id)`

## categories

Дерево каталога

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `category_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор категории |
| `parent_id` | `bigint` | Допускается NULL | ID родительской категории |
| `name` | `text` | NOT NULL | Отображаемое название |

- `CHECK ((parent_id < category_id))`
- `FOREIGN KEY (parent_id) REFERENCES marketplace.categories(category_id) ON UPDATE RESTRICT ON DELETE RESTRICT`
- `PRIMARY KEY (category_id)`
- `UNIQUE (name)`

## deliveries

Доставки

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `delivery_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор доставки |
| `order_id` | `bigint` | NOT NULL | Идентификатор заказа |
| `tracking_code` | `text` | NOT NULL | Номер отслеживания |
| `status` | `text` | NOT NULL, `DEFAULT 'queued'::text` | Текущий статус доставки |

- `CHECK ((status = ANY (ARRAY['queued'::text, 'shipped'::text, 'delivered'::text])))`
- `FOREIGN KEY (order_id) REFERENCES marketplace.orders(order_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (delivery_id)`
- `UNIQUE (order_id)`
- `UNIQUE (tracking_code)`

## order_items

Товары в заказах

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `order_id` | `bigint` | NOT NULL | Идентификатор заказа |
| `product_id` | `bigint` | NOT NULL | Идентификатор товара |
| `quantity` | `integer` | NOT NULL | Количество единиц |
| `unit_price` | `numeric(12,2)` | NOT NULL | Цена за единицу в момент заказа |

- `CHECK ((quantity > 0))`
- `CHECK ((unit_price > (0)::numeric))`
- `FOREIGN KEY (order_id) REFERENCES marketplace.orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `FOREIGN KEY (product_id) REFERENCES marketplace.products(product_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (order_id, product_id)`

## orders

Заказы

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `order_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор заказа |
| `user_id` | `bigint` | NOT NULL | Идентификатор пользователя |
| `address_id` | `bigint` | NOT NULL | Идентификатор адреса |
| `ordered_at` | `timestamp with time zone` | NOT NULL, `DEFAULT now()` | Момент оформления |
| `status` | `text` | NOT NULL, `DEFAULT 'draft'::text` | Текущий статус заказа |

- `CHECK ((status = ANY (ARRAY['draft'::text, 'placed'::text, 'paid'::text, 'cancelled'::text])))`
- `FOREIGN KEY (user_id, address_id) REFERENCES marketplace.addresses(user_id, address_id) ON UPDATE RESTRICT ON DELETE RESTRICT`
- `FOREIGN KEY (user_id) REFERENCES marketplace.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (order_id)`

## payments

Оплаты

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `payment_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор платежа |
| `order_id` | `bigint` | NOT NULL | Идентификатор заказа |
| `amount` | `numeric(16,2)` | NOT NULL | Сумма платежа в рублях |
| `paid_at` | `timestamp with time zone` | NOT NULL, `DEFAULT now()` | Момент платежа |

- `CHECK ((amount > (0)::numeric))`
- `FOREIGN KEY (order_id) REFERENCES marketplace.orders(order_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (payment_id)`
- `UNIQUE (order_id)`

## products

Карточки товаров

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `product_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор товара |
| `seller_id` | `bigint` | NOT NULL | Идентификатор продавца |
| `category_id` | `bigint` | NOT NULL | Идентификатор категории |
| `sku` | `text` | NOT NULL | Уникальный артикул |
| `name` | `text` | NOT NULL | Отображаемое название |
| `description` | `text` | Допускается NULL | Необязательное описание |
| `price` | `numeric(12,2)` | NOT NULL | Текущая цена в рублях |
| `active` | `boolean` | NOT NULL, `DEFAULT true` | Карточка доступна для покупки |

- `CHECK ((price > (0)::numeric))`
- `FOREIGN KEY (category_id) REFERENCES marketplace.categories(category_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `FOREIGN KEY (seller_id) REFERENCES marketplace.sellers(seller_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (product_id)`
- `UNIQUE (sku)`

## reviews

Отзывы

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `review_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор отзыва |
| `product_id` | `bigint` | NOT NULL | Идентификатор товара |
| `user_id` | `bigint` | NOT NULL | Идентификатор пользователя |
| `rating` | `smallint` | NOT NULL | Оценка от 1 до 5 |
| `comment` | `text` | Допускается NULL | Необязательный текст отзыва |
| `created_at` | `timestamp with time zone` | NOT NULL, `DEFAULT now()` | Момент создания |

- `CHECK (((rating >= 1) AND (rating <= 5)))`
- `FOREIGN KEY (product_id) REFERENCES marketplace.products(product_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `FOREIGN KEY (user_id) REFERENCES marketplace.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `PRIMARY KEY (review_id)`
- `UNIQUE (user_id, product_id)`

## sellers

Магазины

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `seller_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор продавца |
| `owner_id` | `bigint` | NOT NULL | Владелец магазина из users |
| `name` | `text` | NOT NULL | Отображаемое название |

- `FOREIGN KEY (owner_id) REFERENCES marketplace.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `PRIMARY KEY (seller_id)`
- `UNIQUE (name)`

## stock

Остатки

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `product_id` | `bigint` | NOT NULL | Идентификатор товара |
| `quantity` | `integer` | NOT NULL, `DEFAULT 0` | Количество единиц |

- `CHECK ((quantity >= 0))`
- `FOREIGN KEY (product_id) REFERENCES marketplace.products(product_id) ON UPDATE CASCADE ON DELETE CASCADE`
- `PRIMARY KEY (product_id)`

## users

Учётные записи

| Поле | Тип | NULL и значение по умолчанию | Назначение |
|---|---|---|---|
| `user_id` | `bigint` | NOT NULL, IDENTITY | Идентификатор пользователя |
| `email` | `text` | NOT NULL | Адрес электронной почты |
| `full_name` | `text` | NOT NULL | Имя пользователя |
| `created_at` | `timestamp with time zone` | NOT NULL, `DEFAULT now()` | Момент создания |

- `CHECK ((btrim(full_name) <> ''::text))`
- `PRIMARY KEY (user_id)`
- `UNIQUE (email)`

## Расширения итоговой схемы

- [ЛР 5](../lab05/logic.sql) добавляет `products.avg_rating` (`numeric(3,2)`, допускает NULL, CHECK от 1 до 5) и таблицу `price_audit`.

| Поле price_audit | Тип | Ограничение | Назначение |
|---|---|---|---|
| audit_id | bigint | IDENTITY, PK | Запись журнала |
| product_id | bigint | NOT NULL | Исторический ID товара |
| old_price | numeric(12,2) | NOT NULL | Цена до правки |
| new_price | numeric(12,2) | NOT NULL | Цена после правки |
| changed_at | timestamptz | NOT NULL, DEFAULT clock_timestamp() | Время правки |

- [ЛР 6](../lab06/attributes.sql) добавляет `products.attributes` (`jsonb`, NOT NULL, DEFAULT пустой объект, CHECK что это JSON-объект).
