\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off
\echo === ЛР 1. Схема ===
\ir lab01/schema.sql
\ir lab01/check.sql
\echo === ЛР 2. Данные и фильтры ===
\ir lab02/seed.sql
\ir lab02/queries.sql
\echo === ЛР 3. JOIN, аналитика и представления ===
\ir lab03/queries.sql
\echo === ЛР 4. Оконные функции ===
\ir lab04/queries.sql
\echo === ЛР 5. Транзакции, функции и триггеры ===
\ir lab05/logic.sql
\ir lab05/demo.sql
\echo === ЛР 6. JSONB и оптимизация ===
\ir lab06/benchmark.sql
\echo === ЛР 7. Проверка проекта ===
\ir lab07/check.sql
