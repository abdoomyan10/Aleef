# Integration tests

Headless clinic flow tests (in-memory / temp-file DB) live under [`test/integration/`](../test/integration/) so they run with:

```bash
fvm flutter test test/integration/
```

Flutter’s `integration_test/` harness expects a device/emulator. These suites call repositories and use cases directly (no UI driver).
