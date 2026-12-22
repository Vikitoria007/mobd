 # База данных маркетплейса (PostgreSQL)

Репозиторий с лабораторными работами и итоговым проектом по дисциплине **«Базы данных»**.  
В качестве сквозного кейса разработана и оптимизирована база данных электронной торговой площадки `marketplace` на **PostgreSQL 15+**.

## Стек технологий
* **СУБД:** PostgreSQL 15+
* **Языки:** SQL (DDL, DML, DQL), PL/pgSQL
* **Инструменты и возможности:** ER-моделирование (IDEF1X), нормализация (3НФ), CTE и рекурсивные запросы, оконные функции, транзакции (ACID), триггеры, `JSONB`, индексы (`B-tree`, `GIN`), `EXPLAIN ANALYZE`.

## Структура репозитория

| Работа | Тема | Папка и код | Отчёт |
| :--- | :--- | :--- | :--- |
| **Лабораторная работа №1** | Проектирование и создание структуры базы данных (13 таблиц, 3НФ, DDL) | [`lab_1/schema.sql`](./lab_1/schema.sql) | [`report_1.pdf`](./lab_1/report_1.pdf) |
| **Лабораторная работа №2** | Наполнение таблиц данными (`generate_series`) и базовые запросы (`SELECT`, `WHERE`, `LIMIT/OFFSET`) | [`lab_2/seed.sql`](./lab_2/seed.sql), [`lab_2/queries.sql`](./lab_2/queries.sql) | [`report_2.pdf`](./lab_2/report_2.pdf) |
| **Лабораторная работа №3** | Многотабличные запросы (`JOIN`), агрегация, подзапросы, `CTE` и представления (`VIEW`) | [`lab_3/queries.sql`](./lab_3/queries.sql) | [`report_3.pdf`](./lab_3/report_3.pdf) |
| **Лабораторная работа №4** | Оконные функции (`ROW_NUMBER`, `RANK`, `SUM OVER`, `LAG`, `LEAD`) | [`lab_4/queries.sql`](./lab_4/queries.sql) | [`report_4.pdf`](./lab_4/report_4.pdf) |
| **Лабораторная работа №5** | Транзакции (`ACID`), функции на `PL/pgSQL` и триггеры аудита/денормализации | [`lab_5/server_logic.sql`](./lab_5/server_logic.sql) | [`report_5.pdf`](./lab_5/report_5.pdf) |
| **Лабораторная работа №6** | Тип данных `JSONB`, индексы (`B-tree`, `GIN`) и анализ планов (`EXPLAIN ANALYZE`) | [`lab_6/optimization.sql`](./lab_6/optimization.sql) | [`report_6.pdf`](./lab_6/report_6.pdf) |
| **Лабораторная работа №7** | Итоговый проект: полный цикл развёртывания и оптимизации БД маркетплейса | [`lab_7/full_project.sql`](./lab_7/full_project.sql) | [`report_7.pdf`](./lab_7/report_7.pdf) |

## Быстрый старт (развёртывание итогового проекта)
```bash
psql -c "CREATE DATABASE marketplace;"
psql -d marketplace -f lab_7/full_project.sql
```

