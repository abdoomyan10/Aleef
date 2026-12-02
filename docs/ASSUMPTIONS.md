# Assumptions — Phase 1

- Package name remains `template`; applicationId `com.example.template`.
- Demo template features (`asmaa_allah`, `counter`, `update`) were removed so analyze stays clean.
- Legacy pubspec deps (Firebase, Dio, easy_localization, injectable, …) remain unused; not removed (C5).
- Arabic UI strings live in `lib/core/l10n/ar_strings.dart` (no ARB).
- System font used (missing `Qomra` asset).
- New DI is manual `get_it` modules; injectable path is unused by the clinic bootstrap.
- `UseCase` returns `Result<T>` (not `Either`).
- `DispenseProductUseCase` attaches stock to a **draft invoice** (`invoice_items` kind=product) + FEFO movements.
- Batch `costMinor` means cost of **1.00** unit (scaled qty 100).
- Domain `Quantity` VO wraps int ×100; DB columns stay as int; repos map at the boundary via `Quantity.scaled`.
- Arabic UI font: Cairo bundled under `assets/fonts`.
- Field-visit equine rule is in `VisitKindPolicy` (wired in phase 2 UI).
- Owner debt is query-only (not stored).
- `drift_dev schema dump` CLI failed on drift/drift_dev preview mismatch; schema v1 is verified via sqlite_master + seed checks. `drift_schemas/` holds a version marker for later dumps.
- Exchange: `toBase = amountMinor * 10000 * 10^baseDecimals / (unitsPerUsdE4 * 10^fromDecimals)` with half-up integer rounding.
