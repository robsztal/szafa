# szafa
Uporządkuj swój look w jednym miejscu.

Aplikacja mobilna (Android + iOS) we Flutterze. Plan i etapy: [PLAN.md](PLAN.md).

## Uruchomienie

```bash
flutter pub get
flutter run
```

Po zmianie tabel w `lib/data/db/database.dart` wygeneruj kod bazy:

```bash
dart run build_runner build
```

## Sprawdzenie

```bash
flutter analyze
flutter test
```
