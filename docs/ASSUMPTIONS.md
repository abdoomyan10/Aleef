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

# Assumptions — Phase 2

- Schema bumped to **v2** in one migration: appointment type/status/recurrence/location; visit examination/treatment; product sell price/currency, category, Rx flag, dose_mg_per_kg, concentration_mg_per_ml; prescription item duration_text; prescription template tables.
- `products.sell_currency_id` is nullable for migration safety; UI requires a currency when saving a product with a price.
- Dose calculator uses product `dose_mg_per_kg` and `concentration_mg_per_ml` when set; the clinician may override both in the calculator UI. Output volume uses Quantity ×100 (ml). Disclaimer: assistant reference only.
- Appointment `is_completed` is kept for v1 compatibility; v2 writes `status` and mirrors completed ↔ `is_completed`.
- Recurrence rules stored as JSON text in `recurrence_rule`: `{"freq":"weekly"|"every_n_days","interval":N,"until":"ISO8601"}`. Occurrences materialised as independent rows within a 90-day horizon.
- Conflict check ignores `cancelled` appointments; adjacent (touching) intervals are allowed; overlapping intervals conflict unless type is `emergency` with explicit override.
- Field appointments (`location_id`) and visit `kind=field` require `species.is_equine`.
- Travel fee on a field visit adds an `invoice_items` row with `kind=travel` on the visit's draft invoice.
- Stock invariant: for each batch, `qty_remaining == SUM(stock_movements.qty_delta)` (soft-deleted batches excluded from overview).
- New packages (approved with Phase 2 plan): `share_plus`, `image_picker`, `flutter_image_compress`. Weight chart uses CustomPainter (no `fl_chart`). Calendar UI is custom (no calendar package).
- Appointment duration defaults and morning digest hour live in `settings` keys (`appointment_duration_*_min`, `morning_digest_hour`).
- Before opening a file DB whose `user_version` is below the target schema, `SqliteDatabaseOpener` copies a `.bak` beside the DB file.
- Appointment form: pick owner then patient via searchable lists (with add-owner / add-patient pushes); edit mode loads via `GetAppointmentUseCase` and saves with `excludeId` on conflict check; reminders still refresh through `SaveAppointmentUseCase` → `rebuildAll()`.

# Assumptions — Gentle Sky theme

- Design tokens live in `AppTokens` (`ThemeExtension`); `AppTheme.spacing*` / radii / durations are numeric proxies of the same values.
- ColorScheme is built explicitly from tokens (no `ColorScheme.fromSeed`). ThemeMode remains `system`.
- Status colors: scheduled=primary, attended=success, completed=textSecondary, cancelled=errorSoft, noShow=warm, emergency=error+icon, expiring=warning, expired=error.
- `SpeciesAvatar` maps `isEquine` → horse-like pet icon; Arabic/English name hints (قط/cat, كلب/dog, طائر/bird) otherwise default pets outline.
- `ThemeGalleryScreen` is debug-only (`kDebugMode` route `/debug/theme` + More link); not shipped in release navigation.
- Soft shadows are omitted in long list rows (`SoftCard(elevated: false)` / list tiles).
- Gallery review PNGs live under `docs/theme/`; widget goldens under `test/core/theme/golden/goldens/`.

# Assumptions — Demo seed + integration tests

- `DemoDataSeeder` is debug-only (More page under `kDebugMode`); never runs on app create. Assumes reference `seedDatabase` already populated currencies/species/vaccines/settings.
- `clearClinicData` deletes operational tables and keeps reference tables (currencies, exchange_rates, species, breeds, vaccines, vaccine_schedule_rules, settings, expense_categories).
- Headless clinic flow tests live in `test/integration/` (in-memory DB + temp file for reopen). The SDK `integration_test` package is listed for future device runs; CI uses `fvm flutter test test/integration/` because the `integration_test/` harness needs a device. Notifications use `FakeReminderScheduler` (no platform channels).

# Assumptions — Today shell redesign

- `doctor_name` setting is optional: greeting is generic when missing; when present the header shows `د. …`.
- Due-vaccine cards stay hidden on Today (no list-dues use case wired in the UI yet). Stock alerts come from `ListStockOverview` (low / expiring* / expired only).
- Shell FAB quick-add routes: appointment `/appointments/new`, visit+patient `/owners`, owner `/owners/new`, receive stock `/inventory`, dose calculator `/pharmacy/dose-calculator`.
- Marking «لم يحضر» reuses `GetAppointment` + `SaveAppointment` with `status: noShow` (no dedicated use case).
- Appointment location name is omitted when no location lookup API is available; a field chip/icon still shows when `locationId != null`.
- Today screenshots: `docs/screens/today/`; goldens under `test/features/appointments/presentation/goldens/`.

# Assumptions — Owners / patients redesign

- UI-only: no schema/UseCase/DI additions. List enrichment (patient avatars, species filter, search by animal/microchip) aggregates `ListOwners` + `ListPatientsByOwner` + `ListSpecies` in `OwnersListCubit` (N+1 acceptable for small/medium clinics).
- Hidden (no source): call/WhatsApp (`url_launcher` absent), owner address/currency, debt filter, account section, photo/camera, allergies CRUD, deceased/status/soft-delete patient, vaccine action, standalone weight entry, location picker on patient form (`listLocations` has no use case), map open button (no `map_url`).
- Locations on owner detail: unique `Location` rows from `GetPatient` for that owner's patients only (name/address text).
- Next appointment on patient overview: `ListAppointments` 90-day range filtered by `patientId` in cubit.
- Age helpers: `PatientAge` pure functions; birthDate wired through existing `SavePatientParams`.
- Screenshots: `docs/screens/owners-patients/`; goldens under `test/features/owners|patients/presentation/goldens/`.
