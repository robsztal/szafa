import 'dart:ui';

// Nazwy wartości trafiają do bazy, więc nie zmieniaj ich bez migracji.

/// Część sylwetki, od góry. Rzecz może zajmować kilka naraz.
enum Slot {
  head('Głowa'),
  eyes('Oczy'),
  neck('Szyja'),
  top('Góra'),
  bottom('Dół'),
  feet('Buty');

  const Slot(this.label);

  final String label;

  /// Etykieta z numerem, np. `04 Góra`.
  String get numberedLabel =>
      '${(index + 1).toString().padLeft(2, '0')} $label';
}

enum Style {
  casual('Codzienny'),
  evening('Wieczorowy'),
  sport('Sportowy'),
  business('Biznesowy'),
  streetwear('Streetwear');

  const Style(this.label);

  final String label;
}

enum Season {
  spring('Wiosna'),
  summer('Lato'),
  autumn('Jesień'),
  winter('Zima');

  const Season(this.label);

  final String label;
}

enum ItemColor {
  black('Czarny', Color(0xFF111111)),
  white('Biały', Color(0xFFFFFFFF)),
  grey('Szary', Color(0xFF8E8E8E)),
  beige('Beżowy', Color(0xFFD9C3A0)),
  brown('Brązowy', Color(0xFF7A4B2A)),
  red('Czerwony', Color(0xFFD62828)),
  burgundy('Bordowy', Color(0xFF6D1A2D)),
  pink('Różowy', Color(0xFFF29CB7)),
  orange('Pomarańczowy', Color(0xFFF28C28)),
  yellow('Żółty', Color(0xFFF5CB2E)),
  green('Zielony', Color(0xFF2E8B57)),
  olive('Oliwkowy', Color(0xFF6B7036)),
  turquoise('Turkusowy', Color(0xFF2BB5B0)),
  blue('Niebieski', Color(0xFF3578E5)),
  navy('Granatowy', Color(0xFF1B2A4E)),
  purple('Fioletowy', Color(0xFF7D4CC2));

  const ItemColor(this.label, this.swatch);

  final String label;
  final Color swatch;
}
