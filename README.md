<p align="center">
  <img src="assets/brand/gleamlist_mark.png" width="112" height="112" alt="Gleamlist app icon">
</p>

<h1 align="center">Gleamlist</h1>

<p align="center">
  An offline shopping list for Android with on-device OCR, supermarket grouping, and interactive PDF export.
</p>

<p align="center">
  <a href="#signed-arm64-release"><img src="https://img.shields.io/badge/stable-1.4.0%2B14-12598C?style=flat-square" alt="Stable version 1.4.0+14"></a>
  <a href="#toolchain"><img src="https://img.shields.io/badge/Flutter-3.38.5-027DFD?style=flat-square&amp;logo=flutter" alt="Flutter 3.38.5"></a>
  <a href="#toolchain"><img src="https://img.shields.io/badge/Dart-3.10.4-0175C2?style=flat-square&amp;logo=dart" alt="Dart 3.10.4"></a>
  <a href="#toolchain"><img src="https://img.shields.io/badge/Android-API%2024%2B-247D4B?style=flat-square&amp;logo=android" alt="Android API 24 and above"></a>
  <a href="#signed-arm64-release"><img src="https://img.shields.io/badge/ABI-arm64--v8a-465369?style=flat-square" alt="ARM64 APK"></a>
  <a href="#data-and-privacy"><img src="https://img.shields.io/badge/processing-on--device-18796F?style=flat-square" alt="On-device processing"></a>
</p>

[GitHub](https://github.com/doctorloveapp/gleamlist) · [Quick start](#quick-start) · [Architecture](#architecture) · [Verification](#verification) · [Signed release](#signed-arm64-release)

## App preview

<table align="center">
  <tr>
    <td valign="top"><img src="docs/screenshots/home.jpg" width="320" alt="Gleamlist home screen showing the shopping list grouped by supermarket and department"></td>
    <td valign="top"><img src="docs/screenshots/settings.jpg" width="320" alt="Gleamlist settings screen"></td>
  </tr>
</table>

## What Gleamlist does

- Organize a shopping list by department and supermarket. Checked items move to the alphabetical purchase history after 24 hours, with their quantity and assignment preserved.
- Assign unassigned items directly from the list. Edit or remove an existing assignment in the product sheet. Supermarket and department reordering updates the open list.
- Import Amazon shopping-list screenshots using the bundled Italian Tesseract model. Plain text lists, such as a cropped WhatsApp message, use the same local OCR engine as a fallback. Choose merge or replace, and undo partial imports.
- Share paginated A5 PDFs with interactive AcroForm checkboxes. Checked items carry their state into the document.
- Export and restore local settings in a versioned JSON file. The interface and OCR workflow are currently in Italian.

## Quick start

Install the pinned Flutter SDK, JDK 17, and the Android SDK components below. From the project root:

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

On Windows, invoke Flutter from paths without spaces when running native build hooks. A `subst` drive for the parent containing the workspace and Flutter SDK works with this toolchain. The release script handles this mapping when needed.

## Toolchain

| Component | Project configuration |
| --- | --- |
| Flutter | Stable 3.38.5 |
| Dart | 3.10.4 · SDK range `>=3.10.4 <3.11.0` |
| JDK | 17 · verified with Microsoft OpenJDK 17.0.9 |
| Android | `minSdk 24` · `compileSdk 37` · `targetSdk 37` |
| Android build | Gradle 9.3.1 · AGP 9.1.1 · Kotlin 2.2.20 · NDK 28.2.13676358 |
| Storage | SQLite through Drift 2.32.0 |
| OCR | Tesseract4Android 4.9.0 with Italian `tessdata_fast` |

Dependency resolutions are tracked in [pubspec.lock](pubspec.lock). The release script also uses Python 3 and Android Build Tools that support `zipalign -P 16`.

## Architecture

| Path | Responsibility |
| --- | --- |
| [lib/shopping](lib/shopping) | Shared shopping projection, shopping screen, product editor and department ordering |
| [lib/settings](lib/settings) · [lib/design_system](lib/design_system) | Settings, supermarket management, accessible glass surfaces and controls |
| [lib/persistence](lib/persistence) · [drift_schemas](drift_schemas) | Transactions, learning rules, database schema and migrations |
| [lib/ocr](lib/ocr) · [lib/pdf](lib/pdf) · [lib/settings_backup](lib/settings_backup) | Local screenshot import, AcroForm export and settings backup |
| [android/app/src/main](android/app/src/main) | Native OCR, Android sharing, document picker and launcher resources |
| [lib/l10n](lib/l10n) · [test](test) | Italian resources and automated verification |

Persisted list changes flow through Drift transactions. The list and the PDF read the same ordered shopping projection. Android integration stays in adapters for document access, the native share sheet and OCR.

## Data and privacy

Shopping, OCR, PDF and local backup work offline. Update checks are enabled by default on new installs and can be turned off in Settings. When enabled, Gleamlist makes one request per cold start. The request carries no app data, account credentials or device identifier. A newer stable release can be opened in an external browser. OCR uses the bundled model, and the Android system picker grants access to the files the user selects. [GitHub release API](https://docs.github.com/en/rest/releases/releases#get-the-latest-release)

The settings backup uses the versioned UTF-8 JSON format `gleamlist.settings`. Version 2 includes the update-check preference. Restoring version 1 enables the check because the preference is absent. The backup also includes department order and overrides, supermarkets and logos, store learning, OCR mode and aliases. It excludes the shopping list, purchase states, undo history and source screenshots. Input is capped at 64 MiB. Normalized PNG logos are capped at 128 KiB and 256 × 256 pixels. Restore validates the file before applying a single transaction. If a supermarket is absent from the backup, its products lose that assignment and keep their quantities, departments and purchase states.

## Verification

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test test/stores test/shopping test/design_system
```

Run `flutter test` for the full suite covering persistence, OCR parsing, PDF export, settings backup and localization. For schema changes, regenerate the artifacts from the same Drift version used by the app:

```powershell
dart run build_runner build --force-jit
dart run drift_dev schema dump lib/persistence/app_database.dart drift_schemas
dart run drift_dev schema generate drift_schemas test/persistence/generated
```

Use [the PDF verifier](test/pdf/verify.py) with the output generated by `flutter test test/pdf`. To regenerate or check the launcher resources from the original artwork, use [the brand generator](tool/generate_brand.py) with Pillow installed.

## Signed ARM64 release

Configure the existing Gleamlist 1.0.0 signing key once in local Windows PowerShell 5.1:

```powershell
.\tool\Build-GleamlistRelease.ps1 -SaveSigningCredential
```

The script verifies the password and saves it with Windows DPAPI for the same user and PC. The key, credential and certificate fingerprint remain under `%LOCALAPPDATA%\Gleamlist\Signing`. The usual build reads the encrypted credential without a prompt:

```powershell
.\tool\Build-GleamlistRelease.ps1
```

The script writes `output/release/Gleamlist-<version>-arm64.apk` after obfuscation and verifies the dedicated signer, application ID, SDK levels, ABI, permissions, ZIP alignment and 16 KiB ELF alignment. Dart symbols stay in `build/release-symbols/<version+build>`. The release application ID is `com.danilo.gleamlist`.

Static alignment and Android runtime validation are separate checks. For a device smoke test, import a screenshot in airplane mode, verify the purchased state in a shared PDF, then export and restore settings while preserving the shopping list.

## Project practices

Follow [AGENTS.md](AGENTS.md) for scope, localization and verification. Keep lockfiles and schema snapshots under version control. The [ignore rules](.gitignore) exclude local credentials, build products, previews and private reference files. App design and development by **Dan King**.
