import 'dart:math';

import 'tags.dart';

/// Nazwa koloru z palety dla piksela RGB (0–255).
///
/// Progi są w przestrzeni Lab (jasność, nasycenie, odcień), bo odległość od
/// próbek myli biel w cieniu z szarością, a ciemny granat z czernią.
ItemColor nameColor(int r, int g, int b) {
  final (light, chroma, angle) = _lch(r, g, b);
  // Czerwienie leżą po obu stronach zera.
  final hue = angle >= 345 ? angle - 360 : angle;
  if (light < 14 && chroma < 16) return ItemColor.black;
  if (chroma < (light > 70 ? 7 : 9)) {
    if (light < 28) return ItemColor.black;
    return light > 78 ? ItemColor.white : ItemColor.grey;
  }
  switch (hue) {
    case >= 15 && < 48 when chroma >= 38 && light >= 34:
      // Od czerwieni do pomarańczu odcień przechodzi płynnie.
      return light > 68 ? ItemColor.pink : ItemColor.red;
    case < 48:
      if (light >= 58) return hue >= 40 ? ItemColor.beige : ItemColor.pink;
      if (light < 34 && chroma >= 14 && hue < 35) return ItemColor.burgundy;
      if (hue >= 30) return ItemColor.brown;
      return chroma >= 38 ? ItemColor.red : ItemColor.burgundy;
    case < 78 when chroma >= 50 && light >= 55:
      return ItemColor.orange;
    case < 100 when chroma >= 45 && light >= 60:
      return ItemColor.yellow;
    case < 100:
      if (light >= 88 && chroma < 14) return ItemColor.white;
      // Karmelowa skóra jest jaśniejsza od brązu, ale mocno nasycona.
      if (light >= (chroma >= 32 ? 64 : 56)) return ItemColor.beige;
      return hue >= 92 ? ItemColor.olive : ItemColor.brown;
    case < 125:
      if (light >= 75) {
        return chroma >= 45 ? ItemColor.yellow : ItemColor.beige;
      }
      return ItemColor.olive;
    case < 175:
      return ItemColor.green;
    case < 225:
      return ItemColor.turquoise;
    case < 302:
      return light < 32 ? ItemColor.navy : ItemColor.blue;
    default:
      return hue < 330 || light < 55 ? ItemColor.purple : ItemColor.pink;
  }
}

/// Najczęstszy kolor i ewentualnie drugi, jeśli zajmuje dużą część rzeczy.
Set<ItemColor> dominantColors(Map<ItemColor, int> votes) {
  final total = votes.values.fold(0, (sum, count) => sum + count);
  if (total == 0) return const {};
  final ranked = votes.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return {
    ranked.first.key,
    if (ranked.length > 1 && ranked[1].value >= total * 0.3) ranked[1].key,
  };
}

(double, double, double) _lch(int r, int g, int b) {
  double linear(int value) {
    final v = value / 255;
    return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  double f(double t) =>
      t > 0.008856 ? pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;

  final (lr, lg, lb) = (linear(r), linear(g), linear(b));
  final x = f((0.4124 * lr + 0.3576 * lg + 0.1805 * lb) / 0.95047);
  final y = f(0.2126 * lr + 0.7152 * lg + 0.0722 * lb);
  final z = f((0.0193 * lr + 0.1192 * lg + 0.9505 * lb) / 1.08883);
  final (a, bb) = (500 * (x - y), 200 * (y - z));
  return (116 * y - 16, sqrt(a * a + bb * bb), atan2(bb, a) * 180 / pi % 360);
}
