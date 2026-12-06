# mobx_starter — Flutter starter with MobX

A self-contained Flutter project. Everything it needs — flavors, `.env`, theme, Dio, exceptions, widgets — lives inside this folder. Copy this folder, rename the package, and start building.

**State management:** mobx 2 + flutter_mobx + mobx_codegen + get_it

## Run it

```bash
flutter pub get
```

```bash
flutter run -t lib/main_dev.dart
```

| Flavor | Entry point | Reads keys |
|---|---|---|
| DEV | `lib/main_dev.dart` (also `lib/main.dart`) | `DEV_*` |
| QA | `lib/main_qa.dart` | `QA_*` |
| PROD | `lib/main_prod.dart` | `PROD_*` |
| OFFLINE | `lib/main_offline.dart` | `OFFLINE_*` (all optional, uses mock repositories) |

VS Code users: the four flavors are in `.vscode/launch.json`.

**Demo login:** `emilys` / `emilyspass` (tap the card on the login screen). DEV/QA/PROD point to `https://dummyjson.com` by default so the online flow works out of the box; OFFLINE accepts the same account without any network.

## How it works

![App launch and auth flow: entry points, bootstrap, splash, then root detection, login, lock or home](../docs/images/launch-flow.svg)

![Feature architecture: view, controller, repository, online/offline repos, and the Dio interceptor chain](../docs/images/architecture.svg)

In this starter the controller layer is **MobX** — see the next section for its files.

## MobX-specific files

Dependency wiring: `lib/core/di/injection.dart` — get_it registrations; repositories are factories that check `OfflineModeStore`.

| File (under `lib/`) | Purpose |
|---|---|
| `core/di/injection.dart` | get_it: storage, Dio, stores, repositories, router |
| `core/exceptions/mobx_error_logger.dart` | Logs errors thrown inside reactions |
| `core/network/offline_mode_store.dart` | `OfflineModeStore` |
| `core/theme/theme_store.dart` | `ThemeStore` (persisted) |
| `core/routing/reaction_listenable.dart` | MobX reaction → GoRouter `refreshListenable` |
| `feature/login/controllers/auth_store.dart` | `AuthStore` — session state for the whole app |
| `feature/login/controllers/login_store.dart` | Form submission (`isLoading`, `error`) |
| `feature/home/controllers/home_store.dart` | Profile loading |

> Stores use **code generation**. The generated `*.g.dart` files are committed so the project runs right after cloning. After editing a store run:
>
> ```bash
> dart run build_runner build -d
> ```
>
> or keep `dart run build_runner watch -d` running.

## Biometrics

`core/security/biometric_service.dart` wraps `local_auth` (Face ID, Touch ID — including iPhone Duo — and Android fingerprint / face).

* **Settings → Biometric unlock** turns it on. Enabling requires one successful prompt; the toggle only shows when the device has biometrics enrolled.
* On the next launch with a saved session the app opens on the **lock screen** (`AuthStatus.locked`) and prompts straight away. "Use password instead" logs out.
* Logging out clears the opt-in, so the next user has to enable it again.
* Native setup is already done: `NSFaceIDUsageDescription` in `ios/Runner/Info.plist`; `MainActivity` extends `FlutterFragmentActivity` and `USE_BIOMETRIC` is declared on Android.
* Turn the whole feature off with `AppFeatures.enableBiometricLogin = false`.

## Tablets, foldables and dual screens

Layouts are chosen from the **window** size, not the device, so they follow the screen live as a foldable opens or closes, or the app enters split screen.

| File | Purpose |
|---|---|
| `core/responsive/window_size.dart` | `WindowSize` compact < 600 ≤ medium < 840 ≤ expanded < 1200 ≤ large; `context.windowSize`, `context.responsive(...)` |
| `core/responsive/fold_info.dart` | `FoldInfo.of(context)` — the hinge (Surface Duo) or half-open fold (Galaxy Z Fold "book", Z Flip "tabletop", iPhone Duo) that splits the screen |
| `shared/widgets/adaptive/two_pane_layout.dart` | `TwoPaneLayout` — panes either side of the hinge / fold, side by side on expanded windows, one pane on phones |
| `shared/widgets/adaptive/constrained_content.dart` | Centers forms and lists with a max width |
| `core/responsive/orientation_policy.dart` | Portrait-only on phone-sized windows; free rotation on tablets and unfolded foldables, re-applied on every fold / unfold |
| `core/responsive/sizer_ext.dart` | Sizer units clamped for large screens: `16.fs` (font), `5.wClamp(16, 48)`, `AppInsets.page` |

What changes per screen:

| Screen | Login | Home |
|---|---|---|
| Phone, folded foldable, Fold cover screen, iPhone Duo closed | Form only | One scrolling column |
| Small tablet / medium window | Form, centered | One centered column |
| Tablet, unfolded Fold / Fold Ultra, iPhone Duo open | Brand panel ∣ form | Profile + settings ∣ showcase + logout |
| Half-open fold or hinge | Panes placed either side of the fold | Same, split at the fold |

Dialogs, the splash, lock and root-detection screens use `DisplayFeatureSubScreen`, so they never straddle a hinge. Narrow panes drop the icons from the theme selector so labels never wrap.

**Sizer** wraps the app root (`Sizer(builder: ...)` in `app.dart`). Use the clamped helpers above rather than raw `.sp` / `.w`: raw Sizer units scale linearly and get very large on an unfolded foldable or a 13" iPad.


## Folder structure

![Folder structure of lib/ and the anatomy of one feature folder](../docs/images/folder-structure.svg)

```
lib/
├── main.dart                 # default → DEV
├── main_dev.dart / main_qa.dart / main_prod.dart / main_offline.dart
├── bootstrap.dart            # shared startup: env → config → DI → error handlers → runApp
├── app.dart                  # MaterialApp.router, theme, inactivity logout, banners
├── core/
│   ├── config/               # EnvValues, EnvConfig, Dev/Qa/Prod/OfflineConfig, AppConfig, SecurityConfig
│   ├── constants/            # ApiEndpoints, AppMessages, AppStrings, AppAssets, AppConstants, AppFeatures, StorageKeys, AppDimens
│   ├── exceptions/           # AppException, ApiException, NetworkException, NoInternetException,
│   │                         # VpnDetectedException, ErrorLogger, ErrorMapper, error_handlers
│   ├── network/              # DioClient, NetworkLogger, interceptors/ (connectivity, auth, logging, error)
│   ├── connectivity/         # ConnectivityService (internet + VPN), ConnectivityStatus
│   ├── security/             # SecurityService (root/jailbreak), BiometricService, AppGuardMixin (inactivity, screen protection, fold-aware orientation)
│   ├── storage/              # SessionStorage (flutter_secure_storage)
│   ├── theme/                # AppColors (+ semantic ThemeExtension), AppTextStyles, AppTheme (light/dark)
│   ├── responsive/           # WindowSize, FoldInfo, OrientationPolicy, Sizer helpers
│   └── routing/              # AppRoute enum, createAppRouter (go_router + auth redirects)
├── shared/
│   ├── widgets/              # adaptive/ (TwoPaneLayout, ConstrainedContent), AppButton, AppTextField, AppDialogs, AppLoader/LoadingOverlay,
│   │                         # ErrorView/EmptyView, ConnectivityBanner, CustomErrorWidget
│   └── utils/                # GlobalSnackbar, Validators
└── feature/
    ├── login/
    │   ├── model/
    │   │   ├── req_payload/  # LoginReqPayload
    │   │   ├── res_payload/  # LoginResPayload
    │   │   └── auth_status.dart
    │   ├── controllers/      # state-management specific
    │   ├── views/
    │   │   ├── login_view.dart
    │   │   ├── lock_view.dart     # biometric unlock
    │   │   └── component/    # LoginLayout, BrandPanel, LoginHeader, LoginForm, DemoCredentialsCard, BiometricLockPanel
    │   └── repositories/
    │       ├── repo.dart          # abstract LoginRepository
    │       ├── online_repo.dart   # Dio → API
    │       └── offline_repo.dart  # dummy data
    ├── home/                 # same layout: profile, settings (theme / offline toggle), widget showcase
    ├── splash/views/
    └── root_detection/views/
```

## Adding a feature (example: orders)

1. `feature/orders/model/req_payload/…` and `res_payload/…` — request / response classes with `toJson` / `fromJson`.
2. `feature/orders/repositories/repo.dart` — `abstract class OrdersRepository`.
3. `online_repo.dart` — implements it with `Dio`; wrap calls in `try { … } on DioException catch (e) { throw ErrorMapper.unwrap(e); }`.
4. `offline_repo.dart` — implements it with dummy data.
5. Add paths to `core/constants/api_endpoints.dart`, a route to `core/routing/app_route.dart` + `app_router.dart`.
6. Wire state:

```dart
// controllers/orders_store.dart
part 'orders_store.g.dart';
class OrdersStore = OrdersStoreBase with _$OrdersStore;
abstract class OrdersStoreBase with Store {
  OrdersStoreBase({required this.repository});
  final OrdersRepository Function() repository;
  @observable ObservableList<Order> orders = ObservableList();
  @action Future<void> load() async { ... }
}

// then: dart run build_runner build -d
// views/orders_view.dart
Observer(builder: (_) => ListView(children: store.orders.map(...).toList()));
```

## Configuration cheat sheet

| What | Where |
|---|---|
| Base URL, timeouts, logging, VPN blocking per flavor | `.env` (`DEV_*`, `QA_*`, `PROD_*`, `OFFLINE_*`) |
| Add a new env value | `core/config/env_config.dart` + each `*_config.dart` |
| Root/jailbreak check, inactivity timeout | `core/config/security_config.dart` (root check is on in PROD only) |
| Screen protection, VPN detection, orientation, env banner | `core/constants/app_features.dart` |
| Brand color, fonts, component styles | `core/theme/` (change `AppColors.seed` to re-skin) |
| User-facing copy | `core/constants/app_messages.dart`, `app_strings.dart` |

### VPN

* `AppFeatures.enableVpnDetection` — detect VPNs and show the amber banner.
* `<FLAVOR>_BLOCK_ON_VPN=true` in `.env` — additionally reject every API call with `VpnDetectedException` while a VPN is up.

### Dio pipeline

`ConnectivityInterceptor` (no internet / blocked VPN → fail fast) → `AuthInterceptor` (headers, bearer token, one refresh-and-retry on 401, then logout) → `LoggingInterceptor` (flavor-gated, secrets redacted, debug builds only) → `ErrorInterceptor` (attaches `ApiException` / `NetworkException`). The UI turns any error into a message with `ErrorMapper` or `AppDialogs.showErrorFrom(context, error)`.

## Security note

`.env` is bundled into the app binary. Keep only non-secret values there; inject secrets from CI with `--dart-define` or fetch them at runtime.

## Tests

```bash
flutter test
```

## License

[MIT](../LICENSE)
