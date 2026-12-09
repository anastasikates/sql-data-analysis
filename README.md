# Veterinary Clinic Analytics | PostgreSQL

An academic SQL portfolio project based on veterinary clinic database exercises from the HSE University database course. It explores clinic operations, paid revenue, outstanding balances, veterinarian workload and patient activity using relational SQL.

## Business questions

| Module | Questions and techniques |
| --- | --- |
| [01 — Exploration](sql/01_exploration.sql) | Pet demographics, service costs, missing diagnoses, city and name/phone filtering; SELECT, WHERE, DISTINCT, LIKE, GROUP BY, HAVING |
| [02 — Clinic operations](sql/02_clinic_operations.sql) | Visit details, November visits, pets without visits, veterinarian performance, owners in Moscow, debt; INNER/LEFT JOIN, anti-join, COUNT DISTINCT, FILTER, COALESCE |
| [03 — Subqueries](sql/03_subqueries.sql) | Above-average pet weight and spending, last visit, repeat visits after 120 days, cross-species experience; correlated subqueries, EXISTS, IN, INTERSECT |
| [04 — Time analysis](sql/04_time_analysis.sql) | December weekend visits, monthly revenue, hourly demand, expensive quarterly visits, tenure; EXTRACT, date_trunc, age, date ranges |
| [05 — Business KPIs](sql/05_business_kpis.sql) | Paid revenue, outstanding balances, payment rate, average visit charge, monthly demand and specialty performance |

## Relational data model

```mermaid
erDiagram
    OWNERS ||--o{ PETS : owns
    PETS ||--o{ VISITS : receives
    VETS ||--o{ VISITS : conducts
    OWNERS {
        int id PK
        varchar full_name
        varchar phone
        varchar city
        date registered
    }
    PETS {
        int id PK
        int owner_id FK
        varchar name
        varchar species
        varchar breed
        date birth_date
        numeric weight_kg
    }
    VETS {
        int id PK
        varchar full_name
        varchar specialty
        smallint experience
        date hired_at
    }
    VISITS {
        int id PK
        int pet_id FK
        int vet_id FK
        timestamp visit_date
        varchar reason
        numeric cost
        varchar diagnosis
        boolean paid
    }
```

One row in visits represents one appointment; the visit amount is not a payment transaction record. Foreign keys connect appointments to patients and clinicians.

## Selected findings from the supplied course dataset

The following aggregate figures were independently recalculated from the INSERT records in the provided course schema using a local SQLite cross-check. They are **not PostgreSQL execution outputs** and are not results for the public synthetic fixture.

| Metric | Value |
| --- | ---: |
| Owners / pets / veterinarians | 21 / 34 / 15 |
| Appointments, Aug–Dec 2024 | 101 |
| Total visit charges | RUB 239,600 |
| Paid visit charges | RUB 213,900 |
| Unpaid visit charges | RUB 25,700 |
| Unpaid appointments | 9 |
| Average appointment charge | RUB 2,372.28 |
| December weekend appointments | 9 |
| Veterinarians with no appointments | 5 |
| Dermatology average appointment charge | RUB 2,535.71 |

December recorded the highest paid charges (RUB 67,700), with 32 appointments. Five veterinarians had no recorded appointments; this does not establish that they were inactive outside the dataset. The course slides describe 100 visits, while the actual supplied INSERT records contain 101. See [aggregate snapshot](results/course_monthly_snapshot.csv).

## Reproduce locally

PostgreSQL 12+ and pgAdmin or psql. The repository includes an independently authored, deliberately small synthetic fixture with fictional labels and non-dialable phone tokens. It preserves the course schema's table and column names and includes missing diagnoses, unused clinicians, an unvisited pet, unpaid visits and a long revisit gap. It is not the original course data.

In a **new empty database**:

```bash
createdb vet_portfolio
psql -d vet_portfolio -v ON_ERROR_STOP=1 -f database/01_schema.sql
psql -d vet_portfolio -v ON_ERROR_STOP=1 -f database/02_demo_data.sql
psql -d vet_portfolio -v ON_ERROR_STOP=1 -f run_analysis.sql
psql -d vet_portfolio -v ON_ERROR_STOP=1 -f tests/demo_checks.sql
```

In pgAdmin, open and execute the two database files in order in a fresh database, then run each file under sql/ separately. The psql runner uses client-specific include commands; do not run it directly in pgAdmin. The schema setup intentionally fails if the schema already exists instead of deleting existing data. The seed is for a fresh schema only.

If you have authorised access to the original course file, load it in a separate disposable database and execute the analytical files there instead. The original course installer recreates its schema; inspect it first. Do not run synthetic fixture assertions against the course data.

## Analytical decisions and limitations

- Date ranges are half-open to include the final day regardless of appointment time. ISO weekday values 6 and 7 identify weekends.
- LEFT JOIN and COUNT of a non-null appointment key retain clinicians with zero visits; DISTINCT prevents counting the same pet once per appointment.
- Paid charges and unpaid charges are separated, not treated as actual cash-flow dates. No cost or profit data are available.
- Long revisit gaps mean elapsed time strictly greater than 120 days since the immediately preceding appointment for the same pet, with visit ID as a deterministic tie-breaker. This is not a churn label.
- The course dataset stores cat labels separately (Кот and Кошка). Species-specific comparisons preserve raw labels; the combined cat/dog example explicitly includes both.
- The historical phone exercise uses a dataset-specific first-name list because the original schema has no gender column. It is an educational string-filter example, not reliable demographic inference or a targeting recommendation. The public fixture has only non-dialable tokens; no original individual contact details or course slide credentials are published.
- Recovered historical SQL fragments were retained in substance and formatted for the portfolio. Other queries were reconstructed from the course questions; the business KPI module and public fixture are AI-assisted additions. See [query provenance](docs/query_provenance.md).
- PostgreSQL scripts were checked against the supplied schema and reviewed statically. A PostgreSQL runtime was not available here; the included fixture assertions are intended for local execution. The original aggregate figures were checked separately, as described above.

**Tools:** PostgreSQL · SQL · pgAdmin · relational modelling · business reporting.
