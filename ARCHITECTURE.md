# Architecture

A layered app where dependencies point inward and the UI reaches the network
only through repositories. The presentation layer uses the **BLoC pattern**: one
`Cubit` per feature owns the state its screen renders.

```mermaid
flowchart LR
  View --> Cubit --> Repository --> DataSource --> API[(Open-Meteo)]
  Cubit -. reads .-> Domain
  Repository -. reads .-> Domain
```

## Layers

- **UI** (`lib/ui/`): Views render state and forward intent to a `Cubit`.
  Cubits hold no widget references. Shared helpers live in `ui/core/`.
- **Domain** (`lib/domain/`): backend-agnostic types shared across layers —
  models and the failure enums each feature speaks.
- **Data** (`lib/data/`): Repositories expose app-facing operations returning
  `Result` — except where the operation has no failure vocabulary, as with
  preferences, which read from a synchronous local cache and return the value
  directly. Data sources wrap one backend and are the only place that knows
  about it. One repository may span both: `LocationsRepository` serves the
  saved list from preferences without a `Result` and the device position from
  the sensor with one, rather than splitting a one-line repository off for the
  second backend.
- **Cross-cutting**: `routing/`, `l10n/`, `utils/`.

## Directory layout

```
lib/
  config/          dependency graph (get_it registrations)
  routing/         GoRouter config and route constants
  data/
    api/           the HTTP client and its failure vocabulary
    data_sources/  backend wrappers (Open-Meteo, geolocation, preferences)
    repositories/  app-facing repositories, grouped by feature
  domain/          models and failure vocabularies
  ui/
    core/          shared helpers (app shell, breakpoint, formatters)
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
  `config/dependencies.dart`. Data sources and repositories are
  `registerLazySingleton`; Cubits are `registerFactory`, so each route gets a
  fresh one. `BlocProvider` still creates the Cubit — `create: (_) => getIt<T>()`
  — because it is what calls `close()` when the subtree is disposed.
  `SharedPreferences` is awaited before `runApp` so every later read is
  synchronous and the first frame already carries the persisted theme and
  locale.
- **Routing**: `go_router`. Paths are constants in `routing/routes.dart`. There
  is no auth, so no redirect and no `refreshListenable`. `/settings` is declared
  as a child of `/` so navigating to it builds a two-page stack and the back
  arrow pops. `/search` is top-level instead, and every way in and out of it is
  a `go`: that replaces the stack, so the list is rebuilt on the way back and a
  city saved from the search is already on it. Nested, the list would survive
  underneath and go stale — and on wide layouts, where the way in is the
  sidebar, there is no `pop` to hand a result back to. The price is a push
  animation in both directions on narrow layouts. The `GoRouter` is a field of
  `_WeatherAppState`, never rebuilt:
  `MaterialApp` rebuilds on every settings change, and a fresh router would
  reset the navigation stack. Every route sits under a single `ShellRoute` that
  wraps them in `AppShell` — a shell rather than a wrapper inside each screen,
  so the sidebar lives outside the nested `Navigator` and stays put while pages
  animate. `/location` is nested under `/` like `/settings`, and carries the
  spot in the query (`?lat=&lon=`) rather than in a passed object, so a shared
  link and a browser reload both land on the same reading; coordinates that do
  not parse redirect to the list. The transition itself follows the layout: `NoTransitionPage` on wide
  layouts, where the sidebar swaps the content in place, and `MaterialPage` on
  narrow ones, where the same navigation really is a push.
- **Offline cache**: a data source, not a layer of its own.
  `WeatherCacheLocalDataSource` stores the last reading per spot in
  `SharedPreferences`, and `WeatherRepositoryImpl` writes to it on every
  success and reads from it on every failure. Because a screen has to tell a
  fresh reading from a stored one, `currentWeather` answers with a
  `WeatherReading` — the reading plus a `fromCache` flag — rather than with the
  reading alone. The cache never expires: the banner says the data is stored
  and the reading's own timestamp says how old it is, which beats replacing a
  usable screen with an error at an arbitrary hour.
- **Responsive shell** (`ui/core/app_shell.dart`): at or above 1280 the shell
  draws `RGSidebar` and caps the page at `maxWidth: 720` with 48/72 padding, so
  no screen repeats those numbers. Below it the shell is a pass-through: the
  mobile top bar differs per screen — a wordmark plus actions on the list, a
  back arrow on settings, a back arrow around the field on the search — so each
  screen owns its own under `widgets/`. The
  breakpoint reads `MediaQuery.sizeOf`, not a `LayoutBuilder`: inside the
  content column a `LayoutBuilder` measures the viewport minus the 240px
  sidebar and would flip the screen back to the mobile layout.
- **`OnResume`** (`ui/core/on_resume.dart`): runs a callback each time the app
  returns to the foreground. A permission flipped in the system settings is
  granted while the app is in the background, so coming back is the only moment
  either screen can notice — the locations list refetches, and the settings row
  rereads the permission.
- **Localization**: `gen_l10n` + ARB (`en`, `pt`, `es`, `de`). No user-facing
  string is hardcoded. The one exception is the language endonyms, which live
  on `AppLanguage` rather than in the ARB files: they are identical in every
  locale by definition, and a translator localizing "Português" would break the
  picker with nothing to catch it.
- **Design system**: every visual component comes from the external
  [`rg_design_system`](https://github.com/rodrigogaleano/rg-design-system-flutter)
  package — `RG*` widgets and tokens. Where the design mockup and the design
  system disagree, the design system wins; the deviations are listed below.

## State convention

**Default: one state class per feature, with a `status` enum and `copyWith`.**

`LocationsState` (`ui/locations/locations_state.dart`) is the first feature to
use it:

```dart
enum LocationsStatus { initial, loading, success, failure }

class LocationsState extends Equatable {
  final LocationsStatus status;
  final CurrentWeather? current;
  final bool permissionDenied;
  final List<LocationWeather> locations;
  final WeatherFailure? failure;
}
```

`permissionDenied` arrived with geolocation and `isOffline` with the cache; it
is true when any row on screen was served from disk. A refused permission is not
a failure: with places saved the list loads
without the row on top, and only an empty list turns the flag into a screen.
`current` is the one field `copyWith` cannot clear, so `load` builds its
terminal states with the constructor — a permission revoked between two loads
has to take the row with it.
A reading that fails takes the whole load with it, so `LocationWeather` holds a
non-nullable `CurrentWeather`: the saved places share one network, and a
half-loaded list is a state no screen draws.

The driver is offline support: the app shows cached weather *while* it
revalidates, under an "offline" banner. Modelling each status as its own sealed
subclass means `Loading` cannot carry the previous list, and the design
degenerates into a `LoadingWithPreviousData` variant. A status enum keeps the
data on the state and lets `copyWith(status: loading)` preserve it.

**Exception: `SearchState` is a sealed class.** Its states — initial, results,
no matches, failure — are genuinely disjoint, and nothing needs to survive the
transition between them. Where the states share data, the status enum wins;
where they are disjoint, the sealed hierarchy does. The failure is the one the
design does not draw, and it carries the query so the retry can repeat it.

**Exception: `LocationAccessCubit` has no state class at all.** Its state is
`LocationAccess` itself — one datum with three disjoint values. It sits beside
`SettingsCubit` rather than inside it precisely because it has something to
await, which the next paragraph rules out.

**Exception: `SettingsState` carries no status.** Preferences hydrate from a
synchronous cache before the first frame, so there is no loading state that can
ever be rendered and no failure state that can occur. A status that is `ready`
in every frame is a field nothing reads.

## Design deviations

The mockup is the source of truth for layout; the design system is the source of
truth for components. Where they conflict, these are the resolutions:

1. **Empty states** use `RGText.h2` throughout, though the mockup asks for four
   different title scales. `RGEmptyState` fixes the scale.
2. **The desktop sidebar** marks the active item with the 6px square of
   `RGNavItem`, not the mockup's filled pill, so both portfolio apps read the
   same.
3. **List row padding** is `RGSpacing.md` everywhere; the mockup's 20px is not
   on the scale. Hierarchy comes from `RGListRow` vs `RGListRow.secondary`.
4. **Units and language in Settings** are `RGSelect` dropdowns, not the
   mockup's open choice lists — the design system has no row with a selected
   state. Little is lost: the `RGSelect` panel already renders the selected row
   bold with a trailing check, so the mockup's treatment moved inside the
   dropdown rather than disappearing.
5. **The desktop dark mode switch spans the full content width**, though the
   mockup caps it at 360px like the choice rows. That cap existed to give the
   open lists a nested rhythm under the wider section rule; with the lists gone
   it only left the toggle floating mid-row. The selects keep the cap and read
   as form fields.
6. **The mobile top bar carries a settings icon** the mockup does not have. Its
   list screen offers only a search icon, and no other mobile screen reaches
   settings, so the mockup leaves the screen unreachable on narrow layouts.
7. **A saved location row keeps the mobile shape on both layouts.** The desktop
   mockup folds "Updated 09:32" into the condition line and drops the `micro`
   line; the mobile one keeps them apart. `RGListRow` already carries both
   slots, so one row serves both rather than a widget that reshuffles its own
   copy by width.
8. **The load failure borrows the empty state's shape.** The mockup draws no
   error screen at all, so `RGEmptyState` carries the message plus the retry
   button — the only state on this screen that needs an action.
9. **The device position is titled "My location", not a city name.** The mockup
   puts "Tokyo" under a `MY LOCATION` overline, but the platform reports a
   coordinate and Open-Meteo has no reverse geocoder, so a name would cost a
   second API on an app that speaks one without a key. With the label in the
   title the overline only repeats it, so the row drops it.
10. **Settings carries a Permissions section** the mockup does not have. No
    screen in the design leads to the permission, so refusing it while keeping a
    saved place leaves the denial screen unreachable and the app with nowhere to
    recover. Its Location switch never flips on its own: both directions open
    the system settings, because the app can ask for the permission but only the
    OS can take it back.
11. **The denial screen carries both actions.** The mockup offers only "Search a
    city"; the screen puts it on top as the filled action and keeps "Allow
    location" under it as a text button, so a refusal can still be undone from
    the screen that reports it. The empty state takes the same search button,
    which the desktop mockup replaces with a note pointing at the sidebar — a
    note that says nothing on narrow layouts, where there is no sidebar.
12. **The search field is debounced by 300 ms and ignores a single letter.**
    Neither is in the mockup, which draws a two-letter query already resolved.
    The geocoder is a network call per keystroke otherwise, and one letter
    matches half the planet.
13. **Spacings off the 4pt scale round down to the nearest token**, the rule
    deviation 3 set for list rows. The detail screen leans on it repeatedly: its
    12, 20, 40 and 6 become `sm`, `md`, `xl` and `xs`.
14. **The wind unit renders in `caption`.** The mockup sets it at 12/18, which
    is not in the type scale, and `caption` is the nearest label size already in
    use for secondary figures. Number and unit share one `Text.rich` so they
    wrap as one line rather than overflowing beside each other.
15. **The detail screen refreshes by pulling down**, which the mockup has no
    affordance for. Reopening the screen is otherwise the only way to reread a
    place. Wide layouts get it too, through a `ScrollBehavior` that counts the
    mouse as a drag device — without it the gesture exists nowhere but on touch.
16. **The offline banner shows on the list too**, though the mockup only draws
    it on the detail screen. The list serves cached rows as readily as the
    detail does, and without the banner it presents stored readings as fresh.
17. **Any failure falls back to the cache**, not only a dropped connection. A
    malformed payload leaves the screen with nothing fresh either, and the
    distinction changes nothing it could offer.
18. **`RGDivider` sits on `outline`**, a step stronger than the `--border` the
    mockup rules the detail screen with. It is the design system's component and
    the `todo-flutter` already ships that weight; reconciling the two tokens is
    a change to the design system, not to this screen.

## Testing

Tests mirror `lib/` under `test/`, flat per feature. Coverage targets the
testable seams: cubits (via `bloc_test`, against fake repositories),
repositories (against fake data sources), the WMO condition mapping,
temperature formatting, and widget behaviour.

Widget tests are reserved for claims only the tree can prove — that a route
pops, that `MaterialApp` reacts to a Cubit — and pump the real `WeatherApp` over
`SharedPreferences.setMockInitialValues`, which exercises the DI bootstrap too.
Anything a Cubit test can assert belongs in a Cubit test.
