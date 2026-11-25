<p align="center">
  <img src="assets/branding/hooklog-icon.png" width="160" alt="HookLog icon">
</p>

<h1 align="center">HookLog</h1>

**Author:** Frederico Soliz
**Course:** Mobile Application Project (PJAM) — MSc in Computer Engineering, Universidade Fernando Pessoa, 2026/27

## About
HookLog is a personal fishing log for Android, built with Flutter. It brings together:

- **Map** of your fishing spots and logged catches (OpenStreetMap);
- **Weather and marine forecast** for each spot — wind, waves, water temperature, sunrise/sunset and moon phase (Open-Meteo);
- **Catch logging** with photo, species, weight, length, bait and technique, automatically saving the conditions at that moment;
- **Stats** — totals, personal records, catches per month and most frequent species.

All data is stored on the device and the app works offline (the weather falls back to the last cached forecast).

## Tech stack
| Area | Package |
|---|---|
| State management | `provider` |
| Navigation | `go_router` |
| HTTP | `http` |
| Persistence | `sqflite`, `shared_preferences`, `path_provider` |
| Map | `flutter_map`, `latlong2`, `geolocator` |
| Other | `image_picker`, `fl_chart`, `intl` |
| Testing | `flutter_test`, `mockito` |

Free public APIs, no keys required: [Open-Meteo](https://open-meteo.com/) and [OpenStreetMap](https://www.openstreetmap.org/).

## Getting started
Requirements: Flutter 3.47+ and an Android emulator or device.

```bash
flutter pub get
flutter run
```

Static analysis and tests:

```bash
flutter analyze
flutter test
```

## Status
🚧 Work in progress.
