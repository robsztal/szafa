# szafa

Uporządkuj swój look w jednym miejscu.

<p align="center">
  <img src="docs/demo.gif" width="300" alt="Demo: przewijanie góry, dołu i butów na sylwetce, zapis looku, losowanie, szafa i lista looków">
</p>

Szafa to aplikacja na telefon, w której układasz stroje na własnej sylwetce. Robisz sobie zdjęcia w ubraniach, zawsze w tej samej pozie, a potem przesuwasz palcem osobno górę, dół i buty. Zdjęcia zostają na telefonie: bez konta i bez chmury.

*Demo nagrano w symulatorze iPhone'a. Postać i ubrania są rysunkowe.*

## Co potrafi

- **Kreator:** przewijanie góry, dołu i butów, losowanie zestawu i blokowanie części, które mają zostać.
- **Szafa:** ubrania z kolorami, stylem i porą roku, filtry i archiwum.
- **Looki:** zapisane zestawy z podglądem, które można ponownie otworzyć w Kreatorze.
- **Dopasowanie zdjęć:** aplikacja wycina postać i wyrównuje zdjęcia do zdjęcia bazowego (Apple Vision, na urządzeniu).
- **Kopia zapasowa:** cała szafa w jednym pliku ZIP.

### Lustro (prototyp)

Zdjęcie zrobione w lustrze jest odwracane, a rękę z telefonem zastępuje odbicie wolnej ręki.

| Zdjęcie w lustrze | Po przetworzeniu |
|:---:|:---:|
| <img src="docs/lustro-przed.png" width="200" alt="Postać z telefonem w dłoni"> | <img src="docs/lustro-po.png" width="200" alt="Ta sama postać bez telefonu, z obiema rękami w dole"> |

## Stan projektu

Aplikacja we Flutterze, sprawdzana na iPhonie. Android jest zaplanowany na później. Plan i etapy: [PLAN.md](PLAN.md).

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
