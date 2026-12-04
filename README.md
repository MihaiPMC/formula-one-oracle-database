# Formula One Oracle Database

An Oracle SQL and PL/SQL coursework project that models seasons, circuits, teams, drivers, cars, race results, contracts, sponsorships, and tyre allocations. The demo uses fictional people, teams, and results.

## Run the demo

Connect to an empty Oracle Database schema that can create tables, types, procedures, and triggers. Open SQLcl or SQL*Plus from the repository root and run:

```sql
@install.sql
```

The installer creates 14 tables, loads the demo, installs the PL/SQL objects, checks for compilation errors, and runs example queries. Oracle commits DDL automatically, so use a separate empty schema for a fresh run.

The result set has two drivers and two teams with 43 points each. The team report shows North Racing with one driver, 900,000 in sponsorships, and 500,000 in salaries.

| File | Contents |
| --- | --- |
| [Schema](sql/01_schema.sql) | Tables, primary and foreign keys, and date and result checks |
| [Demo data](sql/02_demo_data.sql) | One season with two races and fictional records |
| [PL/SQL](sql/03_logic.sql) | Season and team reports, budget checks, and triggers for race results and salary changes |
| [Examples](sql/04_examples.sql) | Driver standings, team standings, and a package call |

## Race results model

The diagram shows the core race-result relationships. Contracts, sponsorships, tyres, engines, and season participation are defined in the schema.

```mermaid
erDiagram
    SEZON ||--o{ GRAND_PRIX : contains
    CIRCUIT ||--o{ GRAND_PRIX : hosts
    GRAND_PRIX ||--o{ REZULTAT : records
    SOFER ||--o{ REZULTAT : earns
    MASINA ||--o{ REZULTAT : enters
    ECHIPA ||--o{ MASINA : owns
```

[Related project: F1 Fan Hub](https://github.com/MihaiPMC/F1Presentation)
