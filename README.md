# BookMyShow — Problem Solving Case

Database design for the BookMyShow show-listing scenario: a theatre exposes the next
7 dates, and picking a date lists every show running in that theatre with its timing.

- **P1** — entities, attributes, table structures (normalised to **BCNF**), with sample data.
- **P2** — query to list all shows for a given date at a given theatre, with timings.

## Structure

```
bookmyshow-db/
├── README.md
├── docs/
│   └── database_design.md     # the design doc: entities, attributes, BCNF proof,
│                              #   ER diagram, example rows, P1 & P2 with output
└── sql/
    ├── 01_schema.sql          # P1 — CREATE DATABASE + tables (DDL)
    ├── 02_sample_data.sql     # P1 — sample INSERTs (mirrors the screenshot)
    └── 03_p2_query.sql        # P2 — list shows for a theatre + date
```

## Run it (MySQL 8.x / MariaDB 10.x)

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p bookmyshow < sql/02_sample_data.sql
mysql -u root -p bookmyshow --table < sql/03_p2_query.sql
```

All three scripts were validated end-to-end; `03_p2_query.sql` reproduces the
screenshot's listing for *PVR Nexus on 25-Apr-2023*.

## Read first

[`docs/database_design.md`](docs/database_design.md) — full write-up including the
1NF → BCNF normalisation reasoning and the ER diagram.
