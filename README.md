![MARKETPLACE DATABASE](docs/hero.svg)

# Marketplace Database

Seven PostgreSQL laboratory assignments based on a marketplace database domain.

## Topics

- Schema design and DDL
- Data generation and filtering
- JOIN, grouping, CTE and views
- Window functions
- Transactions, functions and triggers
- JSONB and indexes
- Final database project

## Requirements

- PostgreSQL 15+
- Optional Docker

## Reproduction

Run the complete sequence from `run.sql` in a separate educational database:

```bash
psql -X -U postgres -d marketplace_lab -f run.sql
```

The repository also contains an optional Docker-based workflow in the existing instructions.

## Reports

Each laboratory contains its own report and supporting results.

## Repository structure

- `lab01/`–`lab07/` — laboratory solutions and reports
- `run.sql` — complete execution script
