# CLAUDE.md

This file provides guidance to Claude Code when working with code in this repository.

## What This App Does

Strung is a demo app. TODO: describe what it demonstrates.

## Commands

Flutter is pinned to the `stable` channel with fvm (`.fvmrc`). Always prefix Flutter and Dart
commands with `fvm`.

```bash
fvm flutter pub get
fvm dart run build_runner build
fvm dart run build_runner watch

fvm flutter run -t lib/main.dart

fvm flutter analyze --no-fatal-infos
fvm flutter test
fvm flutter test test/path/to/test_file.dart
```

## Architecture

Feature-based Clean Architecture:

```
lib/
├── main.dart         # entrypoint; sets Endpoints.baseUrl
├── app/              # app setup, DI (app_providers.dart)
├── core/             # shared infra: network, storage, hooks, base repository
├── features/
│   └── <feature>/
│       ├── data/
│       │   ├── datasources/
│       │   ├── models/          # @MappableClass() DTOs
│       │   └── repositories/
│       ├── domain/
│       │   ├── enums/           # pure Dart enums, when needed. There is NO domain/entities/
│       │   │                    # layer; the DTOs in data/models/ ARE the domain models
│       │   └── repositories/    # abstract contracts
│       └── presentation/
│           ├── bloc/ | cubit/
│           ├── views/           # @RoutePage() screens
│           └── widgets/
└── global/           # shared UI: routes, theme, widgets, util
```

`*.mapper.dart` and `*.gr.dart` files are generated, as is anything in `lib/gen/` (created by
flutter_gen once assets are declared). Do not edit them.

`authentication` shows every layer wired together. Use it as the
pattern for new features.

## Key Files

| File | Purpose |
|---|---|
| `lib/app/app_providers.dart` | DI root |
| `lib/core/data/repositories/base_repository.dart` | `handleRequest<T>()` |
| `lib/core/network/network_provider.dart` | Dio wrapper |
| `lib/core/network/endpoints.dart` | API base URL and paths |
| `lib/global/routes/app_router.dart` | auto_route configuration |

## Critical Conventions

### Responsive Sizing (Mandatory)
Design reference 390×844. All dimensions via `context.eqH()`/`eqW()`/`eqR()`. Spacing via
`VerticalSpacing`/`HorizontalSpacing`, never raw `SizedBox`.

### Typography
Figtree is the default font for body text. Sora is for headings and buttons; the display,
headline and title styles in `AppTheme` already use it.

### Data Serialization
`dart_mappable` exclusively. `@MappableClass()` + `part 'x.mapper.dart'`. Hooks live in
`lib/core/hooks/`. Run `fvm dart run build_runner build` after any model or route change.

### State Management
BLoC for multi-step flows, Cubit for single-responsibility ops. State classes live below the
Cubit in the same file. Business logic never lives in widgets.

Register in `lib/app/app_providers.dart` in dependency order (datasource, repository, then
Bloc/Cubit), under a `// ! FEATURE_NAME` banner.

### Backend
REST via `NetworkProvider`/`Endpoints`. Paths are relative to `Endpoints.baseUrl`. Datasources
throw `ApiError`; `BaseRepository.handleRequest()` converts it to `Failure`.

### Navigation
Screens need `@RoutePage()`. Register in `lib/global/routes/app_router.dart`. Navigate with
`context.router.push(MyRoute())`.

### Shared Widget Reuse
Before adding a widget to `lib/global/widgets/`, search there for one that covers the need.
Feature-specific widgets in `lib/features/<feature>/presentation/widgets/` stay isolated to
that feature.

- **Extend in place** if an optional named parameter that defaults to the existing behavior
  closes the gap.
- **Create a new widget/variant** if it would mean touching existing call sites, changing a
  default, or adding a flag that really means "am I screen X".
- After modifying a shared widget, check its existing usages and tests.

## Testing Patterns

- Mocking: `mocktail`. Bloc/Cubit tests: `bloc_test`.
- Fixtures: `FixtureHelper.loadJsonMap('name')` reads `test/fixtures/json/name.json`.
- Mirror `lib/` in the test file structure.

## Domain-Specific Terms

TODO: fill in as the project grows.
