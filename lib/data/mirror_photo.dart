import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../domain/body.dart';
import '../domain/mirror.dart';
import '../domain/pose.dart';
import 'pose_analyzer.dart';

enum MirrorHint {
  noPerson('Nie widzę całej postaci, więc tylko odwracam zdjęcie.'),
  noPhoneArm(
    'Nie widzę wyraźnie ręki z telefonem, więc tylko odwracam zdjęcie.',
  ),
  turned('Ciało jest trochę bokiem. Góra może źle pasować.'),
  hidden('Telefon zasłania środek ubrania. Trzymaj go wyżej albo z boku.');

  const MirrorHint(this.message);

  final String message;
}

/// Zdjęcie z lustra przygotowane do dalszych kroków.
class MirrorPhoto {
  const MirrorPhoto({required this.flipped, this.repaired, this.hint});

  /// Zdjęcie z zamienionymi stronami, jak zrobione przez drugą osobę.
  final String flipped;

  /// To samo z wolną ręką odbitą na stronę telefonu; null, gdy się nie da.
  final String? repaired;
  final MirrorHint? hint;
}

class MirrorProcessor {
  MirrorProcessor(this._analyzer);

  final PoseAnalyzer _analyzer;

  static const _width = 1080;

  /// Tło w miejscu po ręce; w Kreatorze i tak zostaje sama postać.
  static const _backdrop = ui.Color(0xFFE9E7E3);

  Future<MirrorPhoto> process(String photoPath) async {
    final source = await _decode(await File(photoPath).readAsBytes(), _width);
    ui.Image? flipped;
    try {
      final photo = flipped = await _draw(source.width, source.height, (
        canvas,
        size,
      ) {
        canvas
          ..translate(size.width, 0)
          ..scale(-1, 1)
          ..drawImage(source, ui.Offset.zero, ui.Paint());
      });
      final flippedPath = await _save(photo);
      final analysis = await _analyzer.analyze(flippedPath);
      final maskPng = analysis?.maskPng;
      if (analysis == null || maskPng == null) {
        return MirrorPhoto(flipped: flippedPath, hint: MirrorHint.noPerson);
      }
      final pose = MirrorPose.find(analysis.joints);
      if (pose == null) {
        return MirrorPhoto(flipped: flippedPath, hint: MirrorHint.noPhoneArm);
      }

      final (person, width, height) = await _personMask(maskPng);
      final arm = await _reflect(pose, person, width, height);
      final repaired = await _compose(photo, pose.axis, arm, width, height);
      final String repairedPath;
      try {
        repairedPath = await _save(repaired);
      } finally {
        repaired.dispose();
      }
      // Maska jest już znana, a ponowne szukanie dałoby gorszą.
      _analyzer.remember(
        repairedPath,
        PoseAnalysis(
          joints: arm.joints,
          maskPng: await encodeMask(arm.person, arm.arms, width, height),
        ),
      );
      return MirrorPhoto(
        flipped: flippedPath,
        repaired: repairedPath,
        hint: arm.hidden > 0.04
            ? MirrorHint.hidden
            : pose.isTurned
            ? MirrorHint.turned
            : null,
      );
    } finally {
      source.dispose();
      flipped?.dispose();
    }
  }

  // Osobna funkcja, bo domknięcie w [process] zabrałoby ze sobą obrazy,
  // których nie wolno przekazać do izolatu.
  static Future<ReflectedArm> _reflect(
    MirrorPose pose,
    Uint8List person,
    int width,
    int height,
  ) => Isolate.run(() => reflectFreeArm(pose, person, width, height));

  static Future<ui.Image> _compose(
    ui.Image photo,
    BodyAxis axis,
    ReflectedArm arm,
    int width,
    int height,
  ) async {
    final kept = await _alphaImage(arm.kept, width, height);
    final reflected = await _alphaImage(arm.reflected, width, height);
    try {
      return await _draw(photo.width, photo.height, (canvas, size) {
        final all = ui.Offset.zero & size;
        final maskArea = ui.Rect.fromLTWH(
          0,
          0,
          width.toDouble(),
          height.toDouble(),
        );
        void masked(ui.Image mask, ui.BlendMode mode, Float64List? transform) {
          canvas
            ..saveLayer(all, ui.Paint()..blendMode = mode)
            ..save();
          if (transform != null) canvas.transform(transform);
          canvas
            ..drawImage(
              photo,
              ui.Offset.zero,
              ui.Paint()..filterQuality = ui.FilterQuality.medium,
            )
            ..restore()
            ..drawImageRect(
              mask,
              maskArea,
              all,
              ui.Paint()
                ..blendMode = ui.BlendMode.dstIn
                ..filterQuality = ui.FilterQuality.medium,
            )
            ..restore();
        }

        canvas
          ..drawColor(_backdrop, ui.BlendMode.src)
          ..saveLayer(all, ui.Paint());
        masked(kept, ui.BlendMode.srcOver, null);
        // Krycia obu warstw się dopełniają, więc trzeba je dodać.
        masked(reflected, ui.BlendMode.plus, _reflection(axis, size));
        canvas.restore();
      });
    } finally {
      kept.dispose();
      reflected.dispose();
    }
  }

  /// Odbicie względem osi ciała w pikselach zdjęcia.
  static Float64List _reflection(BodyAxis axis, ui.Size size) {
    final toX = size.width / poseAspectRatio;
    final ox = axis.origin.x * toX;
    final oy = axis.origin.y * size.height;
    final dx = axis.direction.x * toX;
    final dy = axis.direction.y * size.height;
    final length = dx * dx + dy * dy;
    final xx = 2 * dx * dx / length - 1;
    final xy = 2 * dx * dy / length;
    final yy = 2 * dy * dy / length - 1;
    return Float64List(16)
      ..[0] = xx
      ..[1] = xy
      ..[4] = xy
      ..[5] = yy
      ..[10] = 1
      ..[12] = ox - xx * ox - xy * oy
      ..[13] = oy - xy * ox - yy * oy
      ..[15] = 1;
  }

  static Future<ui.Image> _draw(
    int width,
    int height,
    void Function(ui.Canvas canvas, ui.Size size) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(ui.Canvas(recorder), ui.Size(width.toDouble(), height.toDouble()));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  static Future<ui.Image> _decode(Uint8List bytes, [int? width]) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: width);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static Future<(Uint8List, int, int)> _personMask(Uint8List png) async {
    final image = await _decode(png);
    try {
      final pixels = (await image.toByteData())!.buffer.asUint8List();
      final person = Uint8List(image.width * image.height);
      for (var i = 0; i < person.length; i++) {
        person[i] = pixels[i * 4];
      }
      return (person, image.width, image.height);
    } finally {
      image.dispose();
    }
  }

  static Future<ui.Image> _alphaImage(Uint8List alpha, int width, int height) {
    final pixels = Uint8List(alpha.length * 4);
    for (var i = 0; i < alpha.length; i++) {
      pixels[i * 4 + 3] = alpha[i];
    }
    return imageFromPixels(pixels, width, height);
  }

  static Future<String> _save(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final path = p.join(
      Directory.systemTemp.path,
      '${const Uuid().v4()}$mirrorMark.png',
    );
    await File(path).writeAsBytes(data!.buffer.asUint8List(), flush: true);
    return path;
  }
}
