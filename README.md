# Flutter Project Setup Guide

Four ready-to-run Flutter starter projects — one per state-management approach. **Each folder is a complete, independent project**: clone the repo, pick a folder, and everything (env, theme, Dio, exceptions, widgets, login flow) is already inside it. Nothing is shared between folders.

![Overview: four independent starter projects (Riverpod, BLoC, GetX, MobX) with the same features](docs/images/overview.svg)

| Folder | State management | DI |
|---|---|---|
| [`riverpod_starter/`](riverpod_starter/README.md) | flutter_riverpod 3 (`Notifier`, `FutureProvider`) | Riverpod providers |
| [`bloc_starter/`](bloc_starter/README.md) | flutter_bloc 9 (`Bloc` + `Cubit`, sealed states) | get_it |
| [`getx_starter/`](getx_starter/README.md) | GetX 4 (`GetxController`, `Obx`, GetX routing) | GetX |
| [`mobx_starter/`](mobx_starter/README.md) | MobX 2 + codegen (`Store`, `Observer`) | get_it |

Riverpod, BLoC and MobX use **go_router**; GetX uses **GetX routing** (`GetMaterialApp`, `GetPage`, bindings, middleware). All four have the same features and folder layout; only the `controllers/`, `views/*_view.dart`, `bootstrap.dart`, `app.dart`, routing and the DI file differ.

## Quick start

```bash
cd riverpod_starter
```

```bash
flutter pub get
```

```bash
flutter run -t lib/main_dev.dart
```

Log in with `emilys` / `emilyspass` (tap the demo card). Use `lib/main_offline.dart` to run with mock repositories and no network.

## How it works

### App launch & auth flow

Every flavor's `main_<flavor>.dart` calls the shared `bootstrap.dart`, which loads config and starts the app on the splash screen. From there the router sends the user to the right screen whenever the auth status changes.

![App launch and auth flow: entry points, bootstrap, splash, then root detection, login, lock or home](docs/images/launch-flow.svg)

### Feature architecture & network layer

Views talk to a controller; the controller talks to an abstract repository that is either online (Dio) or offline (dummy data). Only the controller layer changes between the four starters.

![Feature architecture: view, controller, repository, online/offline repos, and the Dio interceptor chain](docs/images/architecture.svg)

### Folder structure

![Folder structure of lib/ and the anatomy of one feature folder](docs/images/folder-structure.svg)

## What every project includes

1. **Flavors** — DEV, QA, PROD, OFFLINE: one `main_<flavor>.dart` each, a shared `bootstrap.dart`, and `Dev/Qa/Prod/OfflineConfig` classes reading prefixed keys from `.env` with fail-fast `EnvValues.require`.
2. **Theme** — Material 3 light and dark themes from one seed color, a semantic-colors `ThemeExtension`, and a persisted Light / Dark / System switch.
3. **Dio** — one client with connectivity, auth (bearer + refresh-and-retry on 401), logging (redacted) and error-mapping interceptors.
4. **Login flow** — splash → root check → session restore → login → home, with `repo.dart` (abstract) / `online_repo.dart` (Dio) / `offline_repo.dart` (dummy) per feature and runtime online/offline switching.
5. **Folder structure** — `feature/<name>/{model/{req_payload,res_payload}, controllers, views/component, repositories}`.
6. **Exceptions** — `AppException`, `ApiException`, `NetworkException`, `NoInternetException`, `VpnDetectedException`, `ErrorLogger`, `ErrorMapper`, global error handlers, and a state-management-specific error observer.
7. **Constants** — API endpoints, messages, strings, asset paths, storage keys, feature flags, dimensions.
8. **Common widgets** — animated error / success / confirm / no-internet dialogs, button with loading state, text field with password toggle, loaders, error / empty views, connectivity banner, friendly build-error widget, global snackbars.
9. **Connectivity** — real internet check (DNS, not just "connected to Wi-Fi") and configurable VPN detection / blocking.
10. **Security** — root/jailbreak detection, screen-capture protection, inactivity logout, secure token storage.
11. **Biometrics** — Face ID / Touch ID / fingerprint opt-in and a lock screen on launch.
12. **Adaptive layouts** — window size classes, hinge/fold-aware two-pane layouts for tablets, Galaxy Z Fold / Flip, Surface Duo and iPhone Duo, fold-aware orientation, and Sizer.

Each project's own README covers its files, how to add a feature, and the configuration cheat sheet.

## License

[MIT](LICENSE)
