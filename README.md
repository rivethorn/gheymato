# Gheymato · قیمتو

A Flutter app for checking live gold, currency and cryptocurrency prices, with a bilingual English/Persian interface and an Android home-screen widget.

## Features

- **Three market sections** — Currency, Gold and Crypto, each shown as a grid of price cards with change values and percentages.
- **Pinned items** — long-press any card to pin it to a dedicated tab; unpin with a confirmation dialog.
- **Android home-screen widget** — a 2×2 widget that shows one price of your choice, refreshed by the app and by a background worker.
- **English & Persian** — fully localized (including RTL) via `flutter_localizations` and ARB files.
- **Light, dark and system themes**, with a configurable default tab.
- **Instant startup** — the last successful market payload is cached locally, so prices render immediately while fresh data loads in the background.
- **First-run onboarding** — a short intro shown once, then never again.
- **Graceful failure** — cached prices stay visible when a refresh fails, with a warning indicator; a dedicated "no internet" dialog appears when offline.
- **Remote controls** — the app can check for updates (including forced updates) and be remotely disabled.

## Tech stack

- [Flutter](https://flutter.dev) / Dart (`sdk: ^3.13.1`)
- `material_ui` (a Material fork used by the app) with a compatibility bridge for legacy packages
- `shared_preferences` for settings, pinned items, onboarding state and market cache
- `http` against the Curapi backend (`https://curapi.vercel.app`)
- `flutter_svg`, `google_fonts`, `lucide_icons_flutter`, `flag`, `pull_to_refresh`
- `myket_updater` for in-app update prompts
- `flutter_launcher_icons` for app icon generation

## Project structure

```
lib/
├── main.dart                 # App entry, theme/locale wiring, home shell
├── settings.dart             # Settings store, persistence and settings modal
├── models/
│   └── market_data.dart      # Gold / currency / crypto models and JSON parsing
├── services/
│   ├── market_service.dart   # Market API, disk cache, lookups
│   ├── pinned_service.dart   # Pinned items store
│   ├── onboarding_service.dart
│   ├── version_service.dart  # Update, force-update and enable/disable checks
│   ├── widget_service.dart   # MethodChannel bridge to Android widgets
│   └── error.dart
├── widgets/
│   ├── currency_screen.dart
│   ├── gold_screen.dart
│   ├── crypto_screen.dart
│   ├── pinned_screen.dart
│   ├── price_card.dart
│   ├── onboarding_screen.dart
│   ├── fade_through_tab_switcher.dart
│   └── dropdown.dart
├── l10n/                     # ARB sources and generated localizations
└── util/                     # Number formatting, connectivity helpers

android/app/src/main/kotlin/ # Widget provider, worker, configuration activity
assets/                     # Flags, coin/gold art, crypto logos
fonts/                      # Ravi (Persian typeface)
test/                       # Widget tests and generated widget icon goldens
```

## Getting started

### Requirements

- Flutter (stable channel) with Dart `^3.13.1`
- Android SDK for building/running on Android (iOS needs Xcode; web needs a browser)

### Install and run

```bash
flutter pub get
flutter gen-l10n        # regenerate localizations if you edit lib/l10n/*.arb
flutter run             # choose a connected device or emulator
```

### Build

```bash
flutter build apk          # Android APK
flutter build appbundle    # Android App Bundle
flutter build web          # Web
```

## Tests

```bash
flutter test
flutter analyze
```

The widget icons used by the Android home-screen widget are generated as golden files:

```bash
flutter test --update-goldens test/icon_golden_test.dart
```

This writes PNGs into `test/goldens/`. They must then be copied into `android/app/src/main/res/drawable-nodpi/` so the native widget (which cannot render Flutter assets or SVGs) can display them. If you add a new symbol, update both `PriceCard.iconForSymbol` in `lib/widgets/price_card.dart` and `PriceWidgetProvider.iconResFor` on the Android side.

## Localization

UI strings live in `lib/l10n/app_en.arb` and `lib/l10n/app_fa.arb`; localized Dart files are generated from them. To add a language, add a new ARB file, regenerate, and update the supported locales and language selector.

## API

Market data, update and enable/disable flags come from the Curapi service:

| Endpoint | Purpose |
| --- | --- |
| `GET /api/data` | Gold, currency and crypto prices |
| `GET /api/version` | Whether a forced update is required |
| `GET /api/enabled` | Whether the app is currently enabled |

The market payload is cached in `SharedPreferences` and shared with the Android widget through a `MethodChannel` (`gheymato/widget`).

## Disclaimer

Prices are provided for information only and may be delayed or inaccurate. Gheymato is not a financial advisor; do not rely on it for trading or investment decisions.

## License

No license has been specified for this project. All rights reserved by the author unless stated otherwise.
