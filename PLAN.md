# Szafa — plan aplikacji

Aplikacja mobilna (Android + iOS) do katalogowania ubrań i składania z nich outfitów (looków).
Wszystko działa lokalnie na telefonie: bez backendu, bez konta, bez chmury.

---

## 1. Stack — decyzja

### Decyzja: **Flutter + Dart**

| Kryterium | Flutter | Expo / React Native | PWA / Capacitor | Natywnie (Swift + Kotlin) |
|---|---|---|---|---|
| Jeden kod na Android + iOS | ✅ | ✅ | ✅ | ❌ (2× praca) |
| Build iOS (Mac jest) | ✅ lokalnie (Xcode) | ✅ | ✅ | ✅ |
| Aparat, pliki, SQLite | ✅ | ✅ | ⚠️ IndexedDB w Safari bywa czyszczona | ✅ |
| Płynne gesty (swipe sekcji) | ✅ `PageView`, własny silnik renderowania | ✅ | ⚠️ | ✅ |
| Dostęp do natywnego ML (wycinanie tła, pose) | ✅ plugin przez platform channels (Pigeon) | ✅ | ❌ | ✅ |
| Rozmiar aplikacji | ~15–25 MB | ~25–35 MB | ~10 MB | ~5–10 MB |

Flutter: mniejsza aplikacja i szybszy start niż Expo, karuzele i animacje w standardzie, `drift` jako typowana baza. Natywnie ×2 odpada (podwójna praca), PWA przez kruche przechowywanie danych w Safari i brak natywnego ML.

Z Makiem: do testów na własnym iPhonie wystarczy darmowe Apple ID (build z Xcode, profil ważny 7 dni); płatne konto (99 USD/rok) dopiero do TestFlight / App Store. Android można rozwijać i na Windows, i na Macu.

### "Wszystko na frontendzie" — tak
Backend nie jest potrzebny. Dane = baza SQLite + pliki zdjęć w katalogu aplikacji. Jedyny moment, gdy coś wychodzi z telefonu, to opcjonalny feature try-on (sekcja 7).

### Biblioteki

| Cel | Pakiet |
|---|---|
| Nawigacja | `go_router` |
| Stan | `flutter_riverpod` |
| Baza | `drift` + `sqlite3_flutter_libs` (typowane zapytania, migracje, reaktywne strumienie) |
| Pliki | `path_provider` |
| Aparat | `camera` (własny ekran aparatu z przełącznikiem trybów) |
| Wybór z galerii | `image_picker` |
| Przycinanie | `image_cropper` (natywne okno przycinania) |
| Kompresja / miniatury | `flutter_image_compress` (zapis ~1200 px, WebP/JPEG ~80%) |
| Karuzele sekcji | wbudowany `PageView` (+ `HapticFeedback` przy snapie) |
| Bottom sheet z kafelkami | wbudowany `showModalBottomSheet` / `DraggableScrollableSheet` |
| Dominujący kolor (auto-sugestia) | `material_color_utilities` (kwantyzacja + scoring kolorów) |
| Fonty | pliki fontów w `assets/` (bez pobierania w runtime) |
| Detekcja pozy (podział outfitu, try-on) | `google_mlkit_pose_detection` (Android + iOS) |
| Wycinanie tła | własny plugin `background_remover`: iOS Vision `VNGenerateForegroundInstanceMaskRequest` (iOS 17+), Android ML Kit Subject Segmentation |
| Kopia zapasowa | `archive` (ZIP) + `share_plus` |
| Udostępnianie zdjęcia ze sklepu do aplikacji | `receive_sharing_intent` (etap późniejszy) |
| ID | `uuid` |

---

## 2. Model danych

### Sekcje (sloty) sylwetki — od góry
```
HEAD      nakrycie głowy
EYES      akcesoria (okulary)
NECK      szyja (szalik, apaszka, naszyjnik)
TOP       od szyi do pasa (koszulka, koszula, kurtka)
BOTTOM    od pasa w dół (spodnie, spódnica)
FEET      buty
```

Przedmiot zajmuje **jeden lub więcej** slotów — np. kombinezon / sukienka = `[TOP, BOTTOM]`. To jedno pole rozwiązuje przypadek "zajmuje górę i dół łącznie".

### Tabele

```dart
enum Slot { head, eyes, neck, top, bottom, feet }
enum Season { spring, summer, autumn, winter }
enum Style { casual, evening, sport, business, streetwear /* ... */ }

// drift
class Items extends Table {
  TextColumn get id => text()();                      // uuid
  TextColumn get name => text().nullable()();
  TextColumn get slots => text()();                   // np. "top" lub "top,bottom"
  TextColumn get type => text().nullable()();         // podkategoria: t-shirt, jeansy, sukienka...
  TextColumn get styles => text()();                  // lista enumów
  TextColumn get seasons => text()();                 // wiele naraz
  TextColumn get colors => text()();                  // z palety ~16 nazwanych kolorów
  IntColumn get dominantColor => integer().nullable()(); // ARGB z auto-sugestii
  TextColumn get photoPath => text()();               // oryginał (przycięty), ścieżka względna
  TextColumn get cutoutPath => text().nullable()();   // PNG z wyciętym tłem
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))(); // zamiast kasowania
  DateTimeColumn get createdAt => dateTime()();
}

class Outfits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  TextColumn get photoPath => text().nullable()();    // opcjonalne zdjęcie całego looku
  DateTimeColumn get createdAt => dateTime()();
  // style / pory roku wyliczane z przedmiotów
}

class OutfitItems extends Table {                     // który przedmiot w którym slocie
  TextColumn get outfitId => text().references(Outfits, #id)();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get slot => textEnum<Slot>()();
}
```

Listy (sloty, style, pory roku, kolory) trzymane jako tekst z `TypeConverter` — przy kilkuset rzeczach filtrowanie w pamięci jest natychmiastowe, a schemat zostaje prosty.

Słowniki stylów i kolorów jako stałe w kodzie (bez edycji przez użytkownika w MVP; własne tagi — później).

### Przechowywanie
- `ApplicationDocumentsDirectory/items/{id}.webp`, `{id}_cut.png`, miniatury `{id}_thumb.webp`.
- iOS: katalog dokumentów jest w kopii iCloud urządzenia automatycznie.
- Android: Auto Backup ma limit 25 MB, więc zdjęcia się nie zmieszczą → **eksport/import kopii jako ZIP** (baza + zdjęcia) przez arkusz udostępniania. Robimy to w MVP, żeby nie stracić szafy przy zmianie telefonu.

---

## 3. Ekrany i przepływy

### 3.1 Dodawanie (tryb aparatu)
Dwa tryby przełączane na dole ekranu aparatu:

**A. Pojedyncza rzecz**
1. Zdjęcie (lub galeria) → przycięcie.
2. Automatycznie: wycięcie tła + sugestia koloru.
3. Szybki formularz w bottom sheet: slot(y) → styl → pora roku → kolor (chipsy, jedno dotknięcie każde). Nazwa opcjonalna.

**B. Cały outfit**
1. Zdjęcie całej sylwetki.
2. Aplikacja pokazuje poziome linie podziału na sekcje (głowa / szyja / pas / kostki). W MVP użytkownik przesuwa je ręcznie; później wstępnie ustawia je detekcja pozy (ML Kit Pose / Vision body pose).
3. Każdy fragment staje się osobnym przedmiotem (sekcje bez ubrania można pominąć), a całość zapisuje się też jako outfit ze zdjęciem.

### 3.2 Kreator outfitu (główny ekran)
- Pionowy stos 6 poziomych karuzel — jedna na slot.
- **Swipe w lewo/prawo** zmienia rzecz w danej sekcji (snap + lekka haptyka).
- **Tap** na sekcji → bottom sheet z siatką kafelków tej sekcji (z filtrami) → wybór.
- Gdy wybrany jest przedmiot wieloslotowy (kombinezon), karuzele TOP i BOTTOM łączą się w jedną wyższą; przesunięcie dalej rozdziela je z powrotem.
- Każdy slot można zostawić pusty (np. bez czapki).
- 🔒 **Kłódka** na sekcji: blokuje ją przy losowaniu.
- 🎲 **Losuj**: dobiera niezablokowane sekcje zgodnie z aktywnym filtrem.
- Górny pasek filtrów: pora roku, styl (zawęża zawartość karuzel).
- **Zapisz look** → nazwa opcjonalna.

### 3.3 Szafa
Siatka wszystkich przedmiotów, zakładki/filtry po slotach, stylu, porze roku, kolorze. Szczegóły przedmiotu: edycja tagów, w jakich outfitach występuje.

### 3.4 Looki
Lista zapisanych outfitów (miniatura złożona z cutoutów lub zdjęcie), otwarcie → edycja w kreatorze.

### Nawigacja (tab bar, 4 pozycje)
`Kreator` · `Szafa` · `[ + ]` aparat · `Looki`  (ustawienia/eksport w nagłówku Szafy)

---

## 4. Design

Kierunek: minimalizm w stylu Apple — dużo światła, duże nagłówki, jedna mocna barwa akcentu, techniczne/maszynowe detale w typografii.

- **Fonty:** `Inter` (lub `Geist`) do tekstu i nagłówków + `JetBrains Mono` / `Geist Mono` / `IBM Plex Mono` do etykiet, tagów, liczników, nazw sekcji (`01 HEAD`, `04 TOP`). Mono w małych rozmiarach, wersalikami, z rozstrzeleniem — to daje "maszynowy" charakter bez utraty czytelności.
- **Kolory:** tło `#FAFAFA` / ciemny `#0A0A0A`, tekst prawie czarny/biały, szarości do linii. Jeden akcent (propozycja: elektryczny pomarańcz `#FF5B1F` lub cobalt `#2F5BFF`) — tylko dla aktywnych stanów, przycisku aparatu, kłódki.
- **Zdjęcia jako bohater:** przedmioty pokazywane jako cutouty na neutralnym tle, bez ramek; karty z dużym promieniem (20–24) i delikatnym cieniem.
- **Ruch:** sprężyste przejścia (animacje Fluttera), haptyka przy snapie karuzeli, płynne łączenie karuzel TOP+BOTTOM.
- Tryb jasny i ciemny od początku (tokeny kolorów w jednym pliku).

---

## 5. Struktura projektu

```
lib/
  main.dart
  app/
    router.dart          # go_router: taby (StatefulShellRoute) + aparat, szczegóły
    theme/               # tokeny kolorów, typografia (Inter + mono), jasny/ciemny
  data/
    db/database.dart     # drift: tabele, migracje, konwertery list
    repositories/        # ItemsRepository, OutfitsRepository
    images.dart          # kompresja, miniatury, ścieżki plików
    backup.dart          # eksport/import ZIP
  domain/                # Slot, Style, Season, paleta kolorów, logika slotów wieloczęściowych
  features/
    builder/             # karuzele per slot, kłódki, losowanie
    capture/             # aparat, przycięcie, formularz tagów, podział outfitu
    wardrobe/            # siatka + filtry, szczegóły przedmiotu
    looks/               # zapisane outfity
  shared/widgets/        # Chip, Card, SectionLabel (mono), TileGrid
assets/fonts/
packages/
  background_remover/    # lokalny plugin (Pigeon): Swift (Vision) + Kotlin (ML Kit)
```

---

## 6. Etapy

| # | Etap | Efekt |
|---|---|---|
| 0 | Setup: `flutter create`, go_router, Riverpod, fonty, motyw (tokeny), uruchomienie na Androidzie i iPhonie | Pusta aplikacja z tab barem w docelowym stylu |
| 1 | Baza (drift), zapis zdjęć, aparat → przycięcie → formularz tagów | Można dodawać rzeczy |
| 2 | Szafa: siatka + filtry + edycja/archiwizacja | Można przeglądać i poprawiać |
| 3 | Kreator: karuzele per slot, swipe, tap → kafelki, sloty wieloczęściowe, zapis looku | **Główna funkcja działa** |
| 4 | Looki: lista, edycja; kłódki + losowanie + filtry w kreatorze | MVP kompletne |
| 5 | Wycinanie tła (natywny moduł), auto-kolor, eksport/import ZIP | Ładny wygląd + bezpieczeństwo danych |
| 6 | Tryb "cały outfit" z podziałem na sekcje (ręcznie, potem pose detection) | Szybkie dodawanie wielu rzeczy |
| 7 | Feature: przymierzanie (sekcja 7) | Eksperyment |

Etap 5 (wycinanie tła) można przesunąć wcześniej, jeśli od razu zależy Ci na wyglądzie z cutoutami — karuzele wyglądają z nimi dużo lepiej.

---

## 7. Feature: podstawianie ubrania ze sklepu pod sylwetkę — analiza

**Da się, w trzech poziomach jakości:**

### Poziom 1 — kolaż 2D (offline, w aplikacji) ✅ realne
- Zdjęcie produktu ze sklepu trafia do aplikacji przez **Udostępnij → Szafa** (share intent) lub zrzut ekranu / wklejony link (aplikacja pobiera `og:image` ze strony — w natywnej aplikacji nie ma problemu z CORS).
- Wycięcie tła tym samym modułem co dla własnych ubrań.
- Nałożenie na zdjęcie sylwetki użytkownika: detekcja pozy (barki, biodra, kostki) skaluje i ustawia wycinek w odpowiedniej sekcji; użytkownik może poprawić gestem (pinch/drag).
- Efekt: wiarygodny kolaż, nie fotorealizm (ubranie nie układa się na ciele). Zero kosztów, zero wysyłania danych.
- Do tego naturalnie pasuje przedmiot ze statusem "z wishlisty" — można go wrzucić do kreatora obok własnych rzeczy i sprawdzić, z czym pasuje. To prawdopodobnie największa wartość przy najmniejszym koszcie.

### Poziom 2 — generatywne przymierzanie (fotorealistyczne) ⚠️ wymaga chmury
- Modele virtual try-on (rodzina IDM-VTON / CatVTON / OOTDiffusion, komercyjne API typu FASHN, Kling Virtual Try-On, edycja obrazu w Gemini) dają realistyczny efekt: sukienka "założona" na Twoje zdjęcie.
- Na telefonie offline to dziś niepraktyczne (modele dyfuzyjne rzędu ~1 mld parametrów, kilkadziesiąt sekund–minuty na generację, setki MB).
- Wymaga wywołania API → łamie zasadę "wszystko lokalnie": klucz API, koszt rzędu centów za obraz (do sprawdzenia przy wyborze dostawcy), wysyłanie zdjęcia sylwetki na zewnętrzny serwer.
- Bez backendu da się to zrobić tylko w modelu "wklej własny klucz API" w ustawieniach (klucza nie można bezpiecznie wbudować w aplikację). Wersja dla innych użytkowników wymagałaby małego proxy (np. funkcja serverless).

### Poziom 3 — dopasowanie rozmiaru / 3D ❌ poza zakresem
Wymaga skanu ciała i danych o kroju z każdego sklepu.

**Rekomendacja:** w etapie 7 zrobić Poziom 1 (wpięty w istniejące moduły: share intent + wycinanie tła + pose). Poziom 2 jako opcjonalny eksperyment za przełącznikiem w ustawieniach, z wyraźną informacją, że zdjęcie opuszcza telefon.

---

## 8. Ryzyka / uwagi

- **Jakość wycinania tła** zależy od zdjęcia — ubranie na wieszaku/na podłodze na kontrastowym tle działa najlepiej. W aplikacji warto dać wskazówkę w trybie aparatu i zawsze zachować oryginał jako fallback.
- **ML Kit Subject Segmentation** na Androidzie pobiera model przez Google Play Services (wymaga ich obecności); Vision na iOS wymaga iOS 17+. Na starszych urządzeniach — bez wycinania, zdjęcie w zaokrąglonej karcie.
- **Rozmiar szafy:** 300 rzeczy × (~250 KB zdjęcie + ~300 KB cutout + miniatura) ≈ 200 MB. Akceptowalne; kompresja przy zapisie jest obowiązkowa.
- **Publikacja w App Store** wymaga konta Apple Developer (99 USD/rok); do testów na własnym iPhonie wystarczy build z Xcode na darmowym Apple ID.

---

## 9. Otwarte pytania

0. ~~Stack~~ — wybrany Flutter.
1. Kolor akcentu — pomarańcz, cobalt, czy coś innego?
2. Czy w MVP potrzebne są własne tagi (np. "praca", "wesele"), czy wystarczą stałe style?
3. Czy etap wycinania tła przesunąć przed kreator (lepszy wygląd od początku)?
4. Język interfejsu: tylko polski, czy od razu PL + EN?
