# Базы данных · маркетплейс

Семь лабораторных работ по учебному пособию «МОБД». PostgreSQL 15+.

| № | Тема | Решение | Отчёт и результаты |
|---|---|---|---|
| 1 | Проектирование и DDL | [Схема](lab01/schema.sql) | [Отчёт, ER-диаграмма и словарь](lab01/REPORT.md) |
| 2 | Данные, SELECT и фильтрация | [Запросы](lab02/queries.sql) · [Генератор](lab02/seed.sql) | [Отчёт](lab02/REPORT.md) |
| 3 | JOIN, группировка, CTE и VIEW | [Запросы](lab03/queries.sql) | [Отчёт](lab03/REPORT.md) |
| 4 | Оконные функции | [Запросы](lab04/queries.sql) | [Отчёт](lab04/REPORT.md) |
| 5 | Транзакции, функции и триггеры | [Логика](lab05/logic.sql) · [Демонстрация](lab05/demo.sql) | [Отчёт](lab05/REPORT.md) |
| 6 | JSONB и индексы | [Эксперимент](lab06/benchmark.sql) | [Отчёт и планы](lab06/REPORT.md) |
| 7 | Итоговый проект | [Полная схема](lab07/schema.sql) · [Проверки](lab07/check.sql) | [Отчёт](lab07/REPORT.md) |

## Воспроизведение

В пустой учебной базе, из корня репозитория:

```shell
psql -X -U postgres -d marketplace_lab -f run.sql
```

Создайте базу `marketplace_lab` заранее через `createdb` или pgAdmin. Скрипт пересоздаёт учебную схему `marketplace` и затем выполняет все работы по порядку. Используйте отдельную учебную базу. Команда останавливается при неожиданной ошибке. Повторный запуск загружает тот же набор данных, время запросов зависит от окружения.

Если установлен Docker, ту же работу можно запустить из распакованной папки:

```shell
docker run --rm -d --name marketplace-lab -e POSTGRES_PASSWORD=local_lab postgres:16
docker exec marketplace-lab pg_isready -U postgres
docker cp . marketplace-lab:/tmp/project
docker exec marketplace-lab psql -X -U postgres -d postgres -f /tmp/project/run.sql
```

Продолжайте после сообщения `accepting connections`. Для очистки учебного контейнера после работы выполните `docker stop marketplace-lab`.
