# Query provenance

The project is based on the HSE veterinary clinic coursework and a November 2026 SQL study conversation. No lecture slides, login details, original contact records or original database installer are redistributed.

| Location | Basis |
| --- | --- |
| 02, query 6 | Historical Moscow-owner query recovered from the chat; translated aliases |
| 02, query 7 | Recovered specialty-aggregation fragment, completed against the schema |
| 03, query 1 | Recovered correlated-average query; deterministic tie-breaker added |
| 04, query 1 | User's historical December-weekend query, corrected AND/OR precedence and added sorting |
| 01, queries 8–9; 03, query 5 and distinct count | Historical assignment prompts recovered; exact final solutions unavailable, reconstructed |
| Other 01–04 queries | Reconstructed and reformatted from the course's DML, nested-query and data-type exercises |
| 05, schema, synthetic seed, assertions and documentation | New AI-assisted portfolio extension |

The original materials use Cyrillic categories (e.g. Кошка, Кот, Собака, Дерматолог), retained to maintain compatibility. The original owner table has no gender column. The name-list exercise is not a reliable gender classification.

## Validation scope

The original INSERT data was imported locally into a temporary SQLite database solely to cross-check aggregates; no personal row-level results were exported. The snapshot reports 101 appointments and RUB 213,900 of paid charges. PostgreSQL-specific scripts have been reviewed against the original schema but were not executed in PostgreSQL here. The included SQL assertions are a reproducible local smoke test for the synthetic dataset.
