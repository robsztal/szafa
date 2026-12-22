import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/domain/color_names.dart';
import 'package:szafa/domain/tags.dart';

void main() {
  ItemColor name(int rgb) =>
      nameColor(rgb >> 16 & 0xFF, rgb >> 8 & 0xFF, rgb & 0xFF);

  test('każda próbka z palety ma swoją nazwę', () {
    for (final color in ItemColor.values) {
      expect(name(color.swatch.toARGB32()), color, reason: color.label);
    }
  });

  test('typowe kolory ubrań, także w cieniu', () {
    const samples = {
      0xF4F2EC: ItemColor.white,
      0xC9C8C6: ItemColor.white,
      0x6F7072: ItemColor.grey,
      0x232326: ItemColor.black,
      0x4A6A96: ItemColor.blue, // jeansy
      0xA9C6E8: ItemColor.blue, // błękitna koszula
      0x222B45: ItemColor.navy,
      0xC8B08A: ItemColor.beige,
      0xB57A4A: ItemColor.brown, // karmelowa skóra
      0x4B3426: ItemColor.brown,
      0x5A5D3A: ItemColor.olive,
      0x1F5B3C: ItemColor.green,
      0xB3202C: ItemColor.red,
      0x5C1A28: ItemColor.burgundy,
      0xF3D3DA: ItemColor.pink,
      0xC4A6E0: ItemColor.purple,
    };
    for (final MapEntry(key: rgb, value: color) in samples.entries) {
      expect(name(rgb), color, reason: rgb.toRadixString(16));
    }
  });

  test('drugi kolor liczy się dopiero przy dużym udziale', () {
    expect(dominantColors({}), isEmpty);
    expect(dominantColors({ItemColor.red: 90, ItemColor.black: 10}), {
      ItemColor.red,
    });
    expect(dominantColors({ItemColor.white: 60, ItemColor.navy: 40}), {
      ItemColor.white,
      ItemColor.navy,
    });
  });
}
