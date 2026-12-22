import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/pose.dart';

class PoseAnalysis {
  const PoseAnalysis({required this.joints, this.maskPng});

  final Joints joints;

  /// PNG z maską: czerwony to krycie postaci, zielony to udział rąk.
  /// Null, gdy na zdjęciu nie widać postaci.
  final Uint8List? maskPng;
}

/// Szuka postaci na zdjęciu. Liczy telefon, zdjęcie nigdzie nie wychodzi.
class PoseAnalyzer {
  static const _channel = MethodChannel('szafa/pose');

  /// To samo zdjęcie przechodzi przez kilka ekranów, zanim zostanie zapisane.
  final _recent = <String, Future<PoseAnalysis?>>{};

  /// Null oznacza, że analiza się nie udała i można ją powtórzyć później.
  Future<PoseAnalysis?> analyze(String path) {
    if (_recent[path] case final known?) return known;
    if (_recent.length >= 3) _recent.remove(_recent.keys.first);
    return _recent[path] = _analyze(path);
  }

  /// Zapamiętuje wynik policzony inaczej niż z samego zdjęcia.
  void remember(String path, PoseAnalysis analysis) =>
      _recent[path] = Future.value(analysis);

  Future<PoseAnalysis?> _analyze(String path) async {
    final Map<String, Object?>? result;
    try {
      result = await _channel.invokeMapMethod('analyze', path);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
    if (result == null) return null;

    final width = result['width']! as int;
    final height = result['height']! as int;
    final person = result['mask'] as Uint8List?;
    final names = Joint.values.asNameMap();
    final joints = <Joint, Point<double>>{
      for (final MapEntry(:key, :value) in (result['joints']! as Map).entries)
        ?names[key]: Point((value as List)[0] as double, value[1] as double),
    };
    if (person == null) return PoseAnalysis(joints: joints);

    final (arms, withBounds) = await Isolate.run(
      () => (
        armWeights(joints, person, width, height),
        withMaskBounds(joints, person, width, height),
      ),
    );
    return PoseAnalysis(
      joints: withBounds,
      maskPng: await encodeMask(person, arms, width, height),
    );
  }
}

/// PNG z kryciem postaci i udziałem rąk, zob. [PoseAnalysis.maskPng].
Future<Uint8List> encodeMask(
  Uint8List person,
  Uint8List arms,
  int width,
  int height,
) async {
  final pixels = Uint8List(width * height * 4);
  for (var i = 0; i < person.length; i++) {
    pixels[i * 4] = person[i];
    pixels[i * 4 + 1] = arms[i];
    pixels[i * 4 + 3] = 255;
  }
  final image = await imageFromPixels(pixels, width, height);
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

Future<ui.Image> imageFromPixels(Uint8List pixels, int width, int height) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

/// Maski jednego zdjęcia gotowe do rysowania; liczy się tylko krycie.
class PoseMasks {
  PoseMasks._(this.person, this.body, this.arms);

  /// Cała postać.
  final ui.Image person;

  /// Postać bez rąk.
  final ui.Image body;
  final ui.Image arms;

  static Future<PoseMasks> decode(Uint8List png) async {
    final codec = await ui.instantiateImageCodec(png);
    final source = (await codec.getNextFrame()).image;
    codec.dispose();
    final width = source.width;
    final height = source.height;
    final data = await source.toByteData();
    source.dispose();
    final pixels = data!.buffer.asUint8List();
    final person = Uint8List(pixels.length);
    final body = Uint8List(pixels.length);
    final arms = Uint8List(pixels.length);
    for (var i = 0; i < pixels.length; i += 4) {
      final alpha = pixels[i];
      final arm = alpha * pixels[i + 1] ~/ 255;
      person[i + 3] = alpha;
      arms[i + 3] = arm;
      body[i + 3] = alpha - arm;
    }
    return PoseMasks._(
      await imageFromPixels(person, width, height),
      await imageFromPixels(body, width, height),
      await imageFromPixels(arms, width, height),
    );
  }

  void dispose() {
    person.dispose();
    body.dispose();
    arms.dispose();
  }
}
