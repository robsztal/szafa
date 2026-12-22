import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/mirror_photo.dart';
import 'package:szafa/data/pose_analyzer.dart';
import 'package:szafa/domain/pose.dart';

import '../fakes.dart';

const _joints = <Joint, Point<double>>{
  Joint.nose: Point(0.5, 0.12),
  Joint.neck: Point(0.5, 0.2),
  Joint.leftShoulder: Point(0.62, 0.21),
  Joint.rightShoulder: Point(0.38, 0.21),
  Joint.leftElbow: Point(0.74, 0.34),
  Joint.rightElbow: Point(0.28, 0.36),
  Joint.leftWrist: Point(0.72, 0.2),
  Joint.rightWrist: Point(0.22, 0.5),
  Joint.leftHip: Point(0.56, 0.5),
  Joint.rightHip: Point(0.44, 0.5),
};

void main() {
  testWidgets('odwraca zdjęcie i wkleja odbitą rękę', (tester) async {
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('szafa_test');
      addTearDown(() => directory.delete(recursive: true));
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);

      // W lustrze wolna (czerwona) ręka jest po prawej stronie zdjęcia.
      final recorder = PictureRecorder();
      Canvas(recorder)
        ..drawColor(const Color(0xFF00FF00), BlendMode.src)
        ..drawRect(const Rect.fromLTRB(119, 70, 142, 173), Paint()..color = red)
        ..drawRect(const Rect.fromLTRB(36, 26, 58, 115), Paint()..color = blue);
      final image = await recorder.endRecording().toImage(180, 320);
      final png = await image.toByteData(format: ImageByteFormat.png);
      final photo = await File('${directory.path}/a.png')
          .writeAsBytes(png!.buffer.asUint8List());

      final person = Uint8List(90 * 160)..fillRange(0, 90 * 160, 255);
      final analyzer = FakePoseAnalyzer()
        ..result = PoseAnalysis(
          joints: _joints,
          maskPng: await encodeMask(person, Uint8List(90 * 160), 90, 160),
        );
      final result = await MirrorProcessor(analyzer).process(photo.path);
      addTearDown(() => File(result.flipped).delete());
      addTearDown(() => File(result.repaired!).delete());

      Future<Color> at(String path, double x, double y) async {
        final codec = await instantiateImageCodec(
          await File(path).readAsBytes(),
        );
        final decoded = (await codec.getNextFrame()).image;
        final data = (await decoded.toByteData())!;
        final i =
            ((y * decoded.height).floor() * decoded.width +
                (x * decoded.width).floor()) *
            4;
        return Color.fromARGB(
          255,
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      }

      expect(await at(result.flipped, 0.27, 0.4), red);
      expect(await at(result.flipped, 0.74, 0.2), blue);
      expect(await at(result.repaired!, 0.27, 0.4), red);
      expect(await at(result.repaired!, 0.73, 0.4), red);
      expect(await at(result.repaired!, 0.74, 0.2), isNot(blue));
      expect(analyzer.remembered.keys, [result.repaired]);
      expect(isMirrorPhoto(result.repaired!), isTrue);
    });
  });

  testWidgets('bez widocznej postaci tylko odwraca', (tester) async {
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('szafa_test');
      addTearDown(() => directory.delete(recursive: true));
      final recorder = PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xFF00FF00), BlendMode.src);
      final image = await recorder.endRecording().toImage(9, 16);
      final png = await image.toByteData(format: ImageByteFormat.png);
      final photo = await File('${directory.path}/a.png')
          .writeAsBytes(png!.buffer.asUint8List());
      final result = await MirrorProcessor(FakePoseAnalyzer())
          .process(photo.path);
      addTearDown(() => File(result.flipped).delete());
      expect(result.repaired, isNull);
      expect(result.hint, MirrorHint.noPerson);
    });
  });
}
