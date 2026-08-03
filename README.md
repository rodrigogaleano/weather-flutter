# Weather

A cross-platform weather app powered by [Open-Meteo](https://open-meteo.com), built on my own [design system](https://github.com/rodrigogaleano/rg-design-system-flutter).

![CI](https://github.com/rodrigogaleano/weather-flutter/actions/workflows/ci.yml/badge.svg)

**[Live demo](https://rodrigogaleano.github.io/weather-flutter/)** · **[Download APK](https://github.com/rodrigogaleano/weather-flutter/releases/latest)**

<img width="250" src="https://github.com/user-attachments/assets/db6207ca-c8c4-416b-9b8a-e5bc802d0f2f" />


## Features

- Current location pinned to the top of the list, with the denied and disabled permission states handled
- City search with debounce; tapping a result saves it and returns to the list
- Location detail with high/low, humidity, wind and UV, and pull to refresh
- Offline cache of the last successful forecast, surfaced with a stale data banner
- °C/°F, light/dark theme and language switched at runtime and persisted, localized in English, Português, Español, Deutsch, responsive with a sidebar on desktop

## Screens

<img width="250" src="https://github.com/user-attachments/assets/2f0ff17e-2e79-4680-81bb-d83565f2834f" />
<img width="250" src="https://github.com/user-attachments/assets/7730f4fa-b9d4-4ac4-90c7-e85ae4035491" />
<img width="250" src="https://github.com/user-attachments/assets/e62eba1a-8fa6-499e-8936-f7c400c74c96" />
<img width="250" src="https://github.com/user-attachments/assets/f491453c-bec8-46df-8aef-87da4694e97f" />
<img width="250" src="https://github.com/user-attachments/assets/d956ec7b-fe81-4e68-864d-2ae6c8d6fb7d" />
<img width="250" src="https://github.com/user-attachments/assets/4e5e4671-8f1a-4afc-9e81-bfa89b7cc388" />
<img width="250" src="https://github.com/user-attachments/assets/e90c99c5-a9de-4698-be9f-e1bb0c556e32" />
<img width="250" src="https://github.com/user-attachments/assets/57f7e3d4-d3fb-48c2-b58c-38430f274116" />
<img width="250" src="https://github.com/user-attachments/assets/15851f90-ac11-4d21-b668-fba12cf9fcb5" />

<img width="1000" src="https://github.com/user-attachments/assets/af4e8ade-f27c-41dc-85b3-42a5067ca41d" />
<img width="1000" src="https://github.com/user-attachments/assets/3a81319f-383c-4b10-8a13-3e645b0f53ef" />
<img width="1000" src="https://github.com/user-attachments/assets/66a262ba-5ea1-4b76-b32b-8a1897e82444" />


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
