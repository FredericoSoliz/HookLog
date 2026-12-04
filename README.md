<p align="center">
  <img src="assets/branding/hooklog-icon.png" width="160" alt="HookLog icon">
</p>

<h1 align="center">HookLog</h1>

<p align="center">
  A personal fishing log for Android, built with Flutter.<br>
  <a href="https://github.com/FredericoSoliz/HookLog/releases/latest/download/hooklog.apk"><b>Download the APK</b></a>
  ·
  <a href="https://github.com/FredericoSoliz/HookLog/releases">All releases</a>
</p>

**Author:** Frederico Soliz<br>
**Course:** Mobile Application Project (PJAM) — MSc in Computer Engineering, Universidade Fernando Pessoa, 2026/27

<p align="center">
  <img src="screenshots/demo.gif" width="300" alt="HookLog demo">
</p>

## About
HookLog keeps track of where, when and how you catch fish:

- **Map** of your fishing spots and logged catches (OpenStreetMap), with filters for spots, catches and favorites;
- **Weather and marine forecast** for each spot — wind, waves, water temperature, the next hours and days, sunrise/sunset and moon phase (Open-Meteo);
- **Catch logging** with photo, species, weight, length, bait and technique, saving the weather at that moment automatically;
- **Catch journal** grouped by month, with search, filters, details and swipe to delete with undo;
- **Stats** — totals, personal records, catches per month and most caught species;
- **Settings** — metric or imperial units and light, dark or system theme.

All data is stored on the device and the app works offline; the weather falls back to the last cached forecast.

## Screenshots
| Map | Spot | Forecast |
|:---:|:---:|:---:|
| <img src="screenshots/map.png" width="240" alt="Map"> | <img src="screenshots/spot.png" width="240" alt="Spot"> | <img src="screenshots/forecast.png" width="240" alt="Forecast"> |
| **Catches** | **Catch details** | **New catch** |
| <img src="screenshots/catches.png" width="240" alt="Catches"> | <img src="screenshots/catch_detail.png" width="240" alt="Catch details"> | <img src="screenshots/catch_form.png" width="240" alt="New catch"> |
| **Stats** | **Charts** | **Settings** |
| <img src="screenshots/stats.png" width="240" alt="Stats"> | <img src="screenshots/stats_chart.png" width="240" alt="Charts"> | <img src="screenshots/settings.png" width="240" alt="Settings"> |

<p align="center">
  <img src="screenshots/dark_mode.png" width="240" alt="Dark mode"><br>
  <em>Dark mode</em>
</p>

## Architecture
The code is split into layers. Screens only talk to providers, providers use repositories and services, and only the data layer knows about SQLite or HTTP.

```
lib/
  main.dart, app.dart   start-up, providers and theme
  core/                 router, theme, constants and pure helpers (units, stats, moon phase)
  models/               Spot, CatchEntry, WeatherForecast, MarineConditions, AppSettings
  data/
    database/           SQLite schema
    repositories/       abstract repositories and their local implementations
    services/           Open-Meteo clients, location and photo storage
  providers/            ChangeNotifiers for spots, catches, weather and settings
  screens/              one folder per tab: map, weather, catches, stats, settings
  widgets/              shared widgets
```

| Area | Package |
|---|---|
| State management | `provider` |
| Navigation | `go_router` (bottom navigation with `StatefulShellRoute`) |
| HTTP | `http` |
| Persistence | `sqflite`, `shared_preferences`, `path_provider` |
| Map and location | `flutter_map`, `latlong2`, `geolocator` |
| Other | `image_picker`, `fl_chart`, `intl` |
| Testing | `flutter_test`, `mockito`, `integration_test` |

Free public APIs, no keys required: [Open-Meteo](https://open-meteo.com/) and [OpenStreetMap](https://www.openstreetmap.org/).

## Getting started
Requirements: Flutter 3.47+ and an Android emulator or device.

```bash
flutter pub get
flutter run
```

## Tests
```bash
flutter analyze                  # static analysis
flutter test                     # unit and widget tests
flutter test integration_test    # SQLite tests, needs an emulator or device
```

Unit tests cover the models, pure helpers, services, repositories and providers; widget tests cover the screens and the navigation.

## Releases
Every push to `main` runs a GitHub Actions workflow that analyzes and tests the code, builds a release APK and publishes it on the [Releases](https://github.com/FredericoSoliz/HookLog/releases) page.

## Credits
- Weather and marine data by [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
- Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors.
