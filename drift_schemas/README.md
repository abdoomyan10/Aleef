# Drift schemas

Target folder for `dart run drift_dev schema dump` outputs (SchemaVerifier).

Phase 1 uses an in-test sqlite_master verification (`test/core/database/schema_v1_test.dart`) because the dump CLI currently fails against the installed drift/drift_dev pair. Re-run dump when versions align and place `drift_schema_v1.json` here.
