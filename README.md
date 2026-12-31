# Mobile Service Manager

A desktop app for phone repair shops, built with Flutter for macOS and Windows. It records the phones customers bring in, follows each repair until delivery, and reports income and profit. All data is stored on the computer, so the app works offline.

The interface is available in English and Burmese.

## Features

**Services**
- Record the customer, phone (brand, model, IMEI, SIM and SD card), errors, technician, price, expense and remark
- Follow the repair status (In Progress, Done, Return, Free) and delivery status (In Store, Delivered)
- See the services received today, and edit one in a panel beside the list
- Warning before unsaved changes are lost

**Search**
- Quick search by invoice ID, customer name or phone number
- Filters for brand, error, technician, status and date
- Export search results to Excel or PDF

**Revenue**
- Income, expense, profit and profit margin for one date or a range, by issue date or delivery date
- Filters for brand, error and technician
- Number of services in each status

**Data**
- Lists of brands, technicians and errors
- Deleted services are kept in Trash and can be restored
- Backup to a file, and restore by merging with or replacing the current data

## Getting Started

### Requirements

- Flutter 3.47 or newer (stable channel)
- macOS: Xcode and CocoaPods, macOS 12 or newer
- Windows: Visual Studio with the "Desktop development with C++" workload

### Run

```bash
flutter pub get
flutter run -d macos     # or: flutter run -d windows
```

### Build

```bash
flutter build macos --release     # or: flutter build windows --release
```

Pushing to the `deploy` branch builds the installers on GitHub Actions: a DMG for macOS and a setup program for Windows.

### Test

```bash
flutter test
dart analyze lib test
```

Tests that need a real database run only on a Mac, after `flutter build macos` has been run once. Elsewhere they are skipped. See [test/README.md](test/README.md) for more.

To save a picture of every screen while testing:

```bash
SCREENSHOT_DIR=/path/to/folder flutter test test/screens/layout_test.dart
```

## Project Structure

```
lib/
├── main.dart            # App entry point and main window
├── core/                # Colours, text styles, theme and helpers
├── data/
│   ├── database/        # ObjectBox store
│   ├── models/          # ServiceItem, Brand, Technician, Fault, Revenue
│   ├── repositories/    # Queries and changes to the data
│   └── services/        # Backup and restore, Excel and PDF export
├── l10n/                # English and Burmese texts
└── presentation/
    ├── providers/       # Riverpod state
    ├── screens/         # One file per screen or dialog
    └── widgets/         # Shared interface parts

test/                    # Unit, widget and screen tests
tool/app_icon/           # App icon drawing and the script that exports it
```

Screens read their state from Riverpod providers, which use the repositories to reach the ObjectBox database.

A service has one brand, one technician and any number of errors, which the code calls faults.

### Main Packages

| Package | Used for |
|---|---|
| `flutter_riverpod` | State management |
| `objectbox` | Local database |
| `material_ui`, `cupertino_ui` | Interface widgets and icons |
| `excel`, `pdf` | Export |
| `firebase_core`, `firebase_analytics` | Usage statistics |

Import `material_ui` and `cupertino_ui` instead of `package:flutter/material.dart` and `package:flutter/cupertino.dart`.

## Development

### Database models

After changing a model in `lib/data/models/`, update the generated database code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Commit `lib/objectbox-model.json` together with the change. ObjectBox needs it to open existing databases.

### Texts

1. Add the text to `lib/l10n/app_en.arb` and its translation to `lib/l10n/app_my.arb`.
2. Run `flutter gen-l10n`.
3. Use it in a widget:

   ```dart
   final t = AppLocalizations.of(context)!;
   Text(t.yourNewKey);
   ```

To add a language, create `lib/l10n/app_<code>.arb` with all the texts, then add the language to the switcher in `setting_screen.dart`.

### App icon

Edit `tool/app_icon/app_icon.svg`, then export every size. This needs `rsvg-convert` (`brew install librsvg`).

```bash
python3 tool/app_icon/generate.py
```

## Contact

Soe Min Thein: [soeminthein.com](https://soeminthein.com/)
