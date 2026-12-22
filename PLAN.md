# Szafa — plan aplikacji

Aplikacja mobilna (Android + iOS) do katalogowania ubrań i składania z nich outfitów (looków).
Wszystko działa lokalnie na telefonie: bez backendu, bez konta, bez chmury.

**Główna zasada:** ubrania fotografujemy na sobie, zawsze w tej samej pozie. Dzięki temu look składa się na własnej sylwetce, a przewijanie góry, dołu i butów wygląda jak przebieranie się.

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
| Baza | `drift` (typowane zapytania, migracje, reaktywne strumienie) |
| Pliki | `path_provider` |
| Aparat | `camera` (własny ekran aparatu z przełącznikiem trybów) |
| Wybór z galerii | `image_picker` |
| Kadrowanie zdjęć z galerii | `image_cropper` (stały kadr 9:16) |
| Kompresja / miniatury | `flutter_image_compress` (zapis 1080 px szerokości, JPEG 80%) |
| Karuzele sekcji | wbudowany `PageView` (+ `HapticFeedback` przy snapie) |
| Bottom sheet z kafelkami | wbudowany `showModalBottomSheet` / `DraggableScrollableSheet` |
| Dominujący kolor (auto-sugestia) | własne progi w przestrzeni Lab (`domain/color_names.dart`), liczone z wyciętej postaci |
| Fonty | pliki fontów w `assets/` (bez pobierania w runtime) |
| Detekcja pozy | iOS: Vision `VNDetectHumanBodyPoseRequest` (`ios/Runner/PoseAnalyzer.swift`); Android: `google_mlkit_pose_detection` (Etap 7) |
| Wycinanie tła | kanał `szafa/pose`: iOS Vision `VNGenerateForegroundInstanceMaskRequest` (iOS 17+), Android ML Kit Subject Segmentation |
| Kopia zapasowa | `archive` (ZIP) + `share_plus` + `file_selector` |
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
  TextColumn get photoPath => text()();               // pełne zdjęcie sylwetki, ścieżka względna
  RealColumn get cropTop => real().nullable()();      // pasek zdjęcia zajęty przez rzecz (ułamek wysokości)
  RealColumn get cropBottom => real().nullable()();   // null = zwykłe zdjęcie, poza kreatorem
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

class PoseTemplates extends Table {                   // zdjęcie bazowe, obowiązuje najnowsze
  TextColumn get id => text()();
  TextColumn get photoPath => text()();
  RealColumn get neck => real()();                    // linie podziału (ułamek wysokości kadru)
  RealColumn get waist => real()();
  RealColumn get ankles => real()();
  DateTimeColumn get createdAt => dateTime()();
}

class PosePhotos extends Table {                      // analiza zdjęcia sylwetki
  TextColumn get path => text()();
  BoolColumn get analyzed => boolean()();
  TextColumn get maskPath => text().nullable()();     // PNG: postać i udział rąk
  TextColumn get joints => text()();                  // punkty ciała (JSON)
  RealColumn get scale => real()();                   // ręczna poprawka: scale, dx, dy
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
- `ApplicationDocumentsDirectory/poses/{id}.jpg`: jedno zdjęcie sylwetki, z którego może korzystać kilka rzeczy. Paski wycinamy przy wyświetlaniu, więc linie da się poprawić bez utraty jakości.
- iOS: katalog dokumentów jest w kopii iCloud urządzenia automatycznie.
- Android: Auto Backup ma limit 25 MB, więc zdjęcia się nie zmieszczą → **eksport/import kopii jako ZIP** (baza + zdjęcia) przez arkusz udostępniania. Robimy to w MVP, żeby nie stracić szafy przy zmianie telefonu.
- Przywrócenie zastępuje całą szafę. Kopia jest najpierw w całości sprawdzana, a dane w bazie podmieniają się w jednej transakcji.

---

## 3. Ekrany i przepływy

### 3.1 Zdjęcie bazowe (raz na początku)
1. Zdjęcie całej sylwetki według obrysu: przodem, nogi lekko rozstawione, ręce odsunięte od ciała.
2. Użytkownik ustawia trzy linie: szyja, pas, kostki.
3. Zdjęcie i linie stają się szablonem dla wszystkich kolejnych. Można je zrobić ponownie z Kreatora.

### 3.2 Dodawanie ubrań
1. Aparat pokazuje półprzezroczyste zdjęcie bazowe; użytkownik staje w tej samej pozie. Samowyzwalacz 10 / 3 / 0 s, przedni lub tylny aparat, lampa wyłączona.
2. Wybór, co zapisać: góra, dół, buty albo sukienka / kombinezon. Z jednego zdjęcia może powstać kilka rzeczy.
3. Linie można przesunąć dla danej rzeczy (np. długi płaszcz).
4. Szybki formularz tagów: styl → pora roku → kolor, wszystko opcjonalne. Styl i pora roku są wspólne dla całego zdjęcia, kolor osobny dla każdej rzeczy i podpowiedziany ze zdjęcia; nazwę nadaje się w edycji.

### 3.3 Kreator outfitu (główny ekran)
- Cała sylwetka w kadrze 9:16, złożona z pasków zdjęć na zdjęciu bazowym.
- **Swipe w lewo/prawo** na górze, dole lub butach zmienia tylko tę część (snap + lekka haptyka).
- Postać jest wycięta z tła i leży na gładkim tle. Zdjęcia dopasowują się do bazowego według punktów ciała, a rękawy i dłonie zawsze należą do góry.
- Przy krótkim dole linia „Do” wyznacza jego brzeg; nogi poniżej leżą pod butami, żeby było widać cholewki.
- Pozycja 0 to ubranie ze zdjęcia bazowego.
- Sukienka przewija się razem z górą i zakrywa dół.
- **Tap** na sekcji → bottom sheet z siatką kafelków tej sekcji (z filtrami) → wybór.
- 🔒 **Kłódka** na sekcji: blokuje ją przy losowaniu.
- 🎲 **Losuj**: dobiera niezablokowane sekcje zgodnie z aktywnym filtrem.
- Filtry: styl, pora roku, kolor (ten sam arkusz co w Szafie). Założone ubrania zostają, nawet gdy nie pasują.
- **Zapisz look** → nazwa opcjonalna. Look otwarty z listy można nadpisać albo zapisać jako nowy.
- Głowa, oczy i szyja (czapka, okulary, szalik) — później; to małe fragmenty przy twarzy.

### 3.4 Szafa
Siatka wszystkich przedmiotów, zakładki/filtry po slotach, stylu, porze roku, kolorze. Szczegóły przedmiotu: edycja tagów, w jakich outfitach występuje.

### 3.5 Looki
Lista zapisanych outfitów (miniatura: złożona sylwetka), podgląd → edycja w kreatorze lub usunięcie. Sekcja bez wybranej rzeczy pokazuje aktualne zdjęcie bazowe.

### Nawigacja (tab bar, 4 pozycje)
`Kreator` · `Szafa` · `[ + ]` aparat · `Looki`  (kopia zapasowa w nagłówku Szafy)

---

## 4. Design

Kierunek: minimalizm w stylu Apple — dużo światła, duże nagłówki, jedna mocna barwa akcentu, techniczne/maszynowe detale w typografii.

- **Fonty:** `Inter` (lub `Geist`) do tekstu i nagłówków + `JetBrains Mono` / `Geist Mono` / `IBM Plex Mono` do etykiet, tagów, liczników, nazw sekcji (`01 HEAD`, `04 TOP`). Mono w małych rozmiarach, wersalikami, z rozstrzeleniem — to daje "maszynowy" charakter bez utraty czytelności.
- **Kolory:** tło `#FAFAFA` / ciemny `#0A0A0A`, tekst prawie czarny/biały, szarości do linii. Jeden akcent (propozycja: elektryczny pomarańcz `#FF5B1F` lub cobalt `#2F5BFF`) — tylko dla aktywnych stanów, przycisku aparatu, kłódki.
- **Zdjęcia jako bohater:** w Kreatorze sylwetka na całą wysokość, w Szafie pasek zdjęcia z daną rzeczą; karty z dużym promieniem (20–24) i delikatnym cieniem.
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
    images.dart          # kompresja, ścieżki plików
    backup.dart          # eksport/import ZIP
  domain/                # Slot, Style, Season, paleta kolorów, logika slotów wieloczęściowych
  features/
    builder/             # sylwetka z pasków zdjęć, kłódki, losowanie
    capture/             # aparat z nakładką, linie podziału, formularz tagów
    wardrobe/            # siatka + filtry, szczegóły przedmiotu
    looks/               # zapisane outfity
    backup/              # ekran kopii zapasowej
  shared/widgets/        # Chip, Card, SectionLabel (mono), TileGrid
assets/fonts/
```

---

## 6. Etapy

| # | Etap | Efekt |
|---|---|---|
| 0 | Setup: `flutter create`, go_router, Riverpod, fonty, motyw (tokeny) | ✅ iPhone (Android na końcu) |
| 1 | Baza (drift), zapis zdjęć, aparat, formularz tagów | ✅ |
| 2 | Prototyp: zdjęcie bazowe z liniami, nakładka i samowyzwalacz, przewijanie na sylwetce | ✅ pomysł potwierdzony na iPhonie |
| 3 | Formularz tagów w nowym przepływie; Szafa: filtry, edycja (też linii), archiwizacja | ✅ |
| 4 | Zapis looków i lista looków; tap → kafelki, kłódki, losowanie, filtry w kreatorze | ✅ |
| 5 | Jakość łączeń: wyrównanie zdjęcia do bazowego (ręcznie i detekcją pozy), wycinanie postaci z tła | ✅ na iOS (Android w Etapie 7) |
| 6 | Eksport/import ZIP, auto-kolor | ✅ na iOS (Android w Etapie 7) |
| 6a | Prototyp: tryb „Lustro” (odwrócenie, odbicie wolnej ręki na stronę telefonu, osobne dopasowanie góry i dołu) | Do oceny na prawdziwych zdjęciach |
| 7 | Uruchomienie i testy na Androidzie | Obie platformy |
| 8 | Feature: przymierzanie (sekcja 7) | Eksperyment |

Etap 5 można przesunąć wcześniej, jeśli łączenia będą przeszkadzać w codziennym użyciu.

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

**Rekomendacja:** w etapie 8 zrobić Poziom 1 (wpięty w istniejące moduły: share intent + wycinanie tła + pose). Poziom 2 jako opcjonalny eksperyment za przełącznikiem w ustawieniach, z wyraźną informacją, że zdjęcie opuszcza telefon.

---

## 8. Ryzyka / uwagi

- **Zdjęcia z lustra:** odbicie ręki wymaga pozy przodem, wolnej ręki opuszczonej i telefonu poza środkiem klatki. Rzeczy asymetryczne mogą wyjść źle, wtedy wyłącza się „Odbij rękę”. Wybór wersji zapada przed zapisem; oryginał nie jest przechowywany.
- **Powtarzalność pozy** decyduje o jakości: telefon powinien stać w tym samym miejscu, przy podobnym świetle.
- **Rzeczy przechodzące przez linię** (długie rękawy poniżej pasa, płaszcze) zostawiają fragment innego ubrania. Rękawy są rozdzielane automatycznie, dla płaszczy trzeba obniżyć linię „Do”. Dłonie oparte o uda zostawiają w spodniach ubytek.

- **Jakość wycinania tła** zależy od zdjęcia — ubranie na wieszaku/na podłodze na kontrastowym tle działa najlepiej. W aplikacji warto dać wskazówkę w trybie aparatu i zawsze zachować oryginał jako fallback.
- **ML Kit Subject Segmentation** na Androidzie pobiera model przez Google Play Services (wymaga ich obecności); Vision na iOS wymaga iOS 17+. Na starszych urządzeniach — bez wycinania, zdjęcie w zaokrąglonej karcie.
- **Rozmiar szafy:** 300 zdjęć sylwetki × kilkaset KB ≈ 100–200 MB, a jedno zdjęcie może dać kilka rzeczy. Akceptowalne; kompresja przy zapisie jest obowiązkowa.
- **Publikacja w App Store** wymaga konta Apple Developer (99 USD/rok); do testów na własnym iPhonie wystarczy build z Xcode na darmowym Apple ID.

---

## 9. Otwarte pytania

0. ~~Stack~~ — wybrany Flutter.
1. ~~Kolor akcentu~~ — na razie pomarańcz `#FF5B1F`.
2. Czy w MVP potrzebne są własne tagi (np. "praca", "wesele"), czy wystarczą stałe style?
3. ~~Czy poprawę łączeń zrobić przed zapisem looków?~~ — nie, looki były pierwsze.
4. ~~Język interfejsu~~ — na razie tylko polski.
