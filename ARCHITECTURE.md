# Architecture

A layered app where dependencies point inward and the UI reaches the network
only through repositories. The presentation layer uses the **BLoC pattern**: one
`Cubit` per feature owns the state its screen renders.

```mermaid
flowchart LR
  View --> Cubit --> Repository --> Service --> API[(Open-Meteo)]
  Cubit -. reads .-> Domain
  Repository -. reads .-> Domain
```

## Layers

- **UI** (`lib/ui/`): Views render state and forward intent to a `Cubit`.
  Cubits hold no widget references. Shared helpers live in `ui/core/`.
- **Domain** (`lib/domain/`): backend-agnostic types shared across layers —
  models and the failure enums each feature speaks.
- **Data** (`lib/data/`): Repositories expose app-facing operations returning
  `Result`. Services wrap one backend and are the only place that knows about
  it.
- **Cross-cutting**: `routing/`, `l10n/`, `utils/`.

## Directory layout

```
lib/
  config/          dependency graph (get_it registrations)
  routing/         GoRouter config and route constants
  data/
    services/      backend wrappers (Open-Meteo, geolocation, preferences)
    repositories/  app-facing repositories, grouped by feature
  domain/          models and failure vocabularies
  ui/
    core/          shared helpers (app scaffold, formatters)
    <feature>/     one folder per feature (see below)
  l10n/            ARB files + generated localizations
  utils/           Result
  main.dart
```

### Feature folders

Each feature keeps its screen and its Cubit at the folder root, and reserves
`widgets/` for local sub-widgets:

```
ui/locations/
  locations_screen.dart
  locations_cubit.dart
  locations_state.dart
  widgets/
```

Keeping the trio adjacent improves discoverability and mirrors the flat `test/`
layout.

## Building blocks

- **`Result<T, F>`** (`utils/result.dart`): typed success/failure; nothing is
  thrown across a layer boundary. The failure type is the feature's own domain
  enum, so a Cubit switches on it without a wrapper exception or a downcast.
- **Dependency injection**: `get_it`. The object graph is declared once in
  `config/dependencies.dart`. Services and repositories are
  `registerLazySingleton`; Cubits are `registerFactory`, so each route gets a
  fresh one. `BlocProvider` still creates the Cubit — `create: (_) => getIt<T>()`
  — because it is what calls `close()` when the subtree is disposed.
- **Routing**: `go_router`. Paths are constants in `routing/routes.dart`. There
  is no auth, so no redirect and no `refreshListenable`.
- **Localization**: `gen_l10n` + ARB (`en`, `pt`, `es`, `de`). No user-facing
  string is hardcoded.
- **Design system**: every visual component comes from the external
  [`rg_design_system`](https://github.com/rodrigogaleano/rg-design-system-flutter)
  package — `RG*` widgets and tokens.

## State convention

**Default: one state class per feature, with a `status` enum and `copyWith`.**

```dart
enum LocationsStatus { initial, loading, success, failure, permissionDenied }

class LocationsState extends Equatable {
  final LocationsStatus status;
  final List<LocationWeather> locations;
  final WeatherFailure? failure;
  final bool isOffline;
}
```

The driver is offline support: the app shows cached weather *while* it
revalidates, under an "offline" banner. Modelling each status as its own sealed
subclass means `Loading` cannot carry the previous list, and the design
degenerates into a `LoadingWithPreviousData` variant. A status enum keeps the
data on the state and lets `copyWith(status: loading)` preserve it.

**Exception: `SearchState` is a sealed class.** Its three states — initial,
results, no matches — are genuinely disjoint, and nothing needs to survive the
transition between them. Where the states share data, the status enum wins;
where they are disjoint, the sealed hierarchy does.

## Testing

Tests mirror `lib/` under `test/`, flat per feature. Coverage targets the
testable seams: cubits (via `bloc_test`, against fake repositories),
repositories (against fake services), the WMO condition mapping, temperature
formatting, and widget behaviour against fake cubits.
