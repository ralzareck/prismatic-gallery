# prismatic-gallery

A paint and miniature tracking app for Android and iOS, ported from the native Kotlin Android app to Flutter.

## Setup

```bash
flutter pub get
flutter run
```

The catalog is bundled in `assets/catalog` and synchronized into a local sqflite database on first launch and whenever the bundled catalog changes.

## Structure

- `lib/data/local`: database, catalog seeder, entities, and DAO classes
- `lib/ui/catalog`: catalog screen, filters, and viewmodel
- `lib/ui/paint`: owned paints screen and viewmodel
- `lib/ui/theme` and `lib/ui/utils`: shared theme and controls
