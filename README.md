# Weather

A cross-platform weather app powered by [Open-Meteo](https://open-meteo.com), built on my own [design system](https://github.com/rodrigogaleano/rg-design-system-flutter).

![CI](https://github.com/rodrigogaleano/weather-flutter/actions/workflows/ci.yml/badge.svg)

**[Live demo](https://rodrigogaleano.github.io/weather-flutter/)** · **[Download APK](https://github.com/rodrigogaleano/weather-flutter/releases/latest)**

<!-- HERO GIF -->

## Features

- Current location pinned to the top of the list, with the denied and disabled permission states handled
- City search with debounce; tapping a result saves it and returns to the list
- Location detail with high/low, humidity, wind and UV, and pull to refresh
- Offline cache of the last successful forecast, surfaced with a stale data banner
- °C/°F, light/dark theme and language switched at runtime and persisted, localized in English, Português, Español, Deutsch, responsive with a sidebar on desktop

## Screens

<!-- MOBILE SCREENSHOTS -->

<!-- DESKTOP SCREENSHOTS -->

## Tech stack

- **Flutter** / **Dart**
- **[Open-Meteo](https://open-meteo.com)** — forecast + geocoding, no API key
- **flutter_bloc** state, **go_router** routing, **get_it** injection, **dio** HTTP
- **geolocator** for the current position, **shared_preferences** for storage
- My own **[rg_design_system](https://github.com/rodrigogaleano/rg-design-system-flutter)**
- **GitHub Actions** — CI on every PR, web deploy to Pages and a signed APK release on a `v*` tag

## Architecture

It follows the official [Flutter app-architecture guidelines](https://docs.flutter.dev/app-architecture).

```
lib/
├── config/          # Dependency graph (get_it registrations)
├── routing/         # go_router config + route constants
├── data/
│   ├── api/         # The HTTP client and its failure vocabulary
│   ├── data_sources/# Backend wrappers (Open-Meteo, geolocation, preferences)
│   └── repositories/# App-facing repositories, grouped by feature
├── domain/          # Models and failure vocabularies
├── ui/
│   ├── core/        # Shared helpers (app shell, breakpoint, formatters)
│   └── <feature>/   # Screen + Cubit + state, with local widgets/
├── l10n/            # ARB files + generated localizations
├── utils/           # Result
└── main.dart
```

[`ARCHITECTURE.md`](ARCHITECTURE.md) covers the layer boundaries, the state convention and the behaviour decisions behind the screens.

## Running locally

```
flutter pub get
flutter run
```
