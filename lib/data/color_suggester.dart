import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../domain/body.dart';
import '../domain/color_names.dart';
import '../domain/tags.dart';
import 'pose_analyzer.dart';

/// Podpowiada kolory rzeczy ze zdjęcia sylwetki.
class ColorSuggester {
  ColorSuggester(this._analyzer);

  final PoseAnalyzer _analyzer;

  static const _width = 216;
  static const _height = 384;

  /// Pusty wynik, gdy nie udało się oddzielić postaci od tła.
  Future<Map<Piece, Set<ItemColor>>> suggest(
    String photoPath,
    BodyLines lines,
    Set<Piece> pieces,
  ) async {
    final mask = (await _analyzer.analyze(photoPath))?.maskPng;
    if (mask == null) return const {};
    try {
      final photo = await _pixels(await File(photoPath).readAsBytes());
      final person = await _pixels(mask);
      return {
        for (final piece in pieces)
          piece: _colors(photo, person, _area(piece, lines)),
      };
    } on Exception {
      return const {};
    }
  }

  /// Fragment, w którym raczej nie widać skóry ani sąsiednich ubrań.
  static (double, double) _area(Piece piece, BodyLines lines) {
    final start = piece.start(lines);
    final height = piece.end(lines) - start;
    final (from, to) = switch (piece) {
      Piece.top => (0.2, 0.92),
      // Niżej mogą być gołe nogi pod spódnicą albo szortami.
      Piece.bottom => (0.08, 0.45),
      Piece.onePiece => (0.12, 0.6),
      Piece.feet => (0.15, 1.0),
    };
    return (start + from * height, start + to * height);
  }

  static Set<ItemColor> _colors(
    Uint8List photo,
    Uint8List person,
    (double, double) area,
  ) {
    final votes = <ItemColor, int>{};
    final from = (area.$1 * _height).round() * _width;
    final to = (area.$2 * _height).round().clamp(0, _height) * _width;
    for (var i = from * 4; i < to * 4; i += 4) {
      // Czerwony kanał maski to postać, zielony to ręce.
      if (person[i] < 220 || person[i + 1] > 40) continue;
      final color = nameColor(photo[i], photo[i + 1], photo[i + 2]);
      votes[color] = (votes[color] ?? 0) + 1;
    }
    return dominantColors(votes);
  }

  static Future<Uint8List> _pixels(Uint8List encoded) async {
    final codec = await ui.instantiateImageCodec(
      encoded,
      targetWidth: _width,
      targetHeight: _height,
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    try {
      return (await image.toByteData())!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}
