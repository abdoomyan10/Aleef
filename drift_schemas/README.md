# Drift schemas

Outputs of `dart run drift_dev schema dump` for SchemaVerifier.

- `drift_schema_v1.json` — Phase 1
- `drift_schema_v2.json` — Phase 2 (appointments/visits/products/prescription templates)

Generate helpers:

```bash
fvm dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/drift_schema_v2.json
fvm dart run drift_dev schema generate drift_schemas/ test/generated_migrations --no-data-classes --no-companions
```
