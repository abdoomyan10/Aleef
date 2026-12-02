# Known issues and legacy patterns

This backlog was recorded on 2026-09-13 during the agent-system audit.
- **Agents:** don't copy these patterns, and don't fix them unless the task asks.
- **Reviews:** don't report them as new findings.

## Legacy patterns: don't copy
| Pattern | Where | Do instead |
|---|---|---|
| Feature without data/domain layers; cubit uses `http` and `Toaster` | `lib/features/update/` | Canonical layout (`asmaa_allah`), D2, S10 |
| Domain Entity classes | `lib/features/counter/domain/entities/` | Models in domain (A3) |
| `Widget _buildX()` helper methods, 563-line screen | `lib/features/update/presentation/pages/update_screen.dart` | Widget classes (F4) |
| Hardcoded colors, font families, sizes | `lib/features/asmaa_allah/presentation/pages/asmaa_allah_screen.dart` | Theme tokens (F10) |
| `bloc: getIt<X>()` in builders + `context.read<X>()` with no provider | `tasbih_screen.dart`, `asmaa_allah_screen.dart` | `BlocProvider`/`.value` at the route root (S12, F9) |
| Duplicated drawer, screens importing each other for navigation | `asmaa_allah_screen.dart`, `tasbih_screen.dart` | Shared widget; navigation from the widget layer |
| Hardcoded user-facing strings (Arabic and English mixed) | all screens | Localization keys (F13) |
| `withOpacity` (deprecated) | 56 uses | `withValues(alpha:)` |

## Bugs and risks (fix as separate tasks)
1. **Security:** an API key is hardcoded and committed in `lib/features/asmaa_allah/data/datasources/asmaa_allah_remote_datasource.dart`. Rotate it; move it to `--dart-define`/env config.
2. **Crash:** `TasbihScreen` calls `context.read<CounterBloc>()` without an ancestor `BlocProvider`, so it throws `ProviderNotFoundException`. `CounterStarted` is never dispatched. `_resetCounter` dispatches one decrement event per count.
3. **`UpdateCubit`:**
   - bypasses `ApiClient` (uses `package:http`) and DI (`FlutterSecureStorage` created inline)
   - emits from stream callbacks without `isClosed` checks
   - shows toasts from the cubit
   - `_deleteDownloadedApk` targets a directory path
   - the Firebase event name contains spaces
   - Firebase is never initialized in `main.dart`
4. **`ApiClient`:**
   - is `@injectable` (factory) but mutates the singleton `Dio` and clears interceptors on every request
   - reads secure storage twice per request

   `LoggerInterceptor` logs request headers, including the token.
5. **`ErrorHandler` / `HandlingApiManager`:**
   - `error.message!` null-bang
   - `ErrorMessageModel.fromJson` crashes on a non-Map body
   - only status 200 counts as success (201 fails)
6. **Blocs:**
   - all Blocs are `@lazySingleton` and never closed
   - `AsmaaState` and `UpdateState` don't implement equality
   - `package:bloc` and `package:meta` are imported but aren't direct dependencies
7. **Missing assets:** `pubspec.yaml` declares only `assets/translations/`. The font `Qomra` (theme) and `Assets.assetsIconsLauncherIcon` (`assets/icons/`) are referenced, but neither the folders nor pubspec entries exist.
8. **Translations:** `assets/translations/ar.json` and `en.json` are empty (`{}`).
9. **Responsiveness:** two systems (ScreenUtil + context breakpoints). `responsive()` uses 451/1120 while `isPhone`/`isTablet` use 650/1100. `MediaQuery.of` is used where `sizeOf` would suffice.
10. **`widget_extensions.dart`:** `validate()` is a no-op, `onTap` ignores its style params, `makeRefreshable` is broken, and the radius helpers use `Clip.antiAliasWithSaveLayer`.
11. **Misplaced leftovers:**
    - `string_parser.dart` contains business strings from other apps
    - `AppDateFormatter` lives in `type_defs.dart`
12. **Dependencies that may be unused** (verify with a search before removing):
    - `http` (duplicates `dio`)
    - `font_awesome_flutter`
    - `awesome_notifications` + `firebase_messaging` (notification manager is fully commented out)
13. **Tooling:** `.fvmrc` floats on `stable` (pin an exact version). There are no tests. A `flutter analyze` run on the floating SDK updated SDK-pinned transitive versions in `pubspec.lock`.
14. **Misspelled names:** don't rename them opportunistically (`error_handeler.dart`, `api_handeler_manager.dart`, `eleavation`, `RECIEVE_TIMEOUT`).

## Analyzer baseline
`fvm flutter analyze` on 2026-09-13, after enabling the extra lints: **88 issues**.

| Rule | Count |
|---|---|
| `deprecated_member_use` | 62 |
| `prefer_const_constructors` | 8 |
| `strict_top_level_inference` | 5 |
| `depend_on_referenced_packages` | 4 |
| `unawaited_futures` | 2 |
| `prefer_const_declarations` | 2 |
| `always_declare_return_types` | 2 |
| `use_decorated_box` | 1 |
| `prefer_const_literals_to_create_immutables` | 1 |
| warning `unused_field` | 1 |

## Possible follow-ups
- Local analyzer plugin (Dart ≥ 3.10, `plugins:` with `path:`) with `avoid_widget_helper_methods` (F4), `avoid_set_state` (F1, warning) and `avoid_color_literals_in_features` (F10), so those rules move from prose to tooling.
- Dart and Flutter MCP server (`fvm dart mcp-server`) configured for Claude Code, Cursor and Copilot.
