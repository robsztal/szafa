import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/domain/mirror.dart';
import 'package:szafa/domain/pose.dart';
import 'package:szafa/domain/tags.dart';

/// Postać z lewą dłonią (po prawej stronie kadru) uniesioną z telefonem.
const _pose = <Joint, Point<double>>{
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
  Joint.leftKnee: Point(0.57, 0.7),
  Joint.rightKnee: Point(0.43, 0.7),
  Joint.leftAnkle: Point(0.58, 0.9),
  Joint.rightAnkle: Point(0.42, 0.9),
};

void main() {
  test('rozpoznaje rękę z telefonem, także gdy dłoni nie widać', () {
    expect(MirrorPose.find(_pose)!.phoneOnLeft, isTrue);
    expect(
      MirrorPose.find({..._pose}..remove(Joint.leftWrist))!.phoneOnLeft,
      isTrue,
    );
    // Obie ręce w dole albo obie w górze: nie ma czego odbijać.
    expect(
      MirrorPose.find({..._pose, Joint.leftWrist: const Point(0.78, 0.5)}),
      isNull,
    );
    expect(
      MirrorPose.find({..._pose, Joint.rightWrist: const Point(0.3, 0.2)}),
      isNull,
    );
    expect(MirrorPose.find(const {}), isNull);
  });

  test('ostrzega przed ciałem ustawionym bokiem', () {
    expect(MirrorPose.find(_pose)!.isTurned, isFalse);
    expect(
      MirrorPose.find({..._pose, Joint.leftShoulder: const Point(0.54, 0.21)})!
          .isTurned,
      isTrue,
    );
  });

  test('wolna ręka trafia na stronę telefonu, a uniesiona znika', () {
    const width = 90;
    const height = 160;
    final person = Uint8List(width * height);
    void fill(double x0, double y0, double x1, double y1) {
      for (var y = (y0 * height).round(); y < y1 * height; y++) {
        for (var x = (x0 * width).round(); x < x1 * width; x++) {
          person[y * width + x] = 255;
        }
      }
    }

    fill(0.36, 0.2, 0.64, 0.95); // tułów i nogi
    fill(0.2, 0.22, 0.34, 0.54); // wolna ręka
    fill(0.68, 0.08, 0.8, 0.36); // ręka z telefonem
    final arm = reflectFreeArm(MirrorPose.find(_pose)!, person, width, height);
    int at(Uint8List mask, double x, double y) =>
        mask[(y * height).floor() * width + (x * width).floor()];

    expect(at(arm.person, 0.75, 0.12), 0);
    expect(at(arm.person, 0.77, 0.48), greaterThan(250));
    expect(at(arm.arms, 0.77, 0.48), greaterThan(250));
    expect(at(arm.person, 0.23, 0.48), 255);
    // Środek tułowia i nogi zostają z prawdziwego zdjęcia.
    expect(at(arm.kept, 0.5, 0.4), 255);
    expect(at(arm.reflected, 0.5, 0.4), 0);
    expect(at(arm.kept, 0.57, 0.7), 255);
    expect(arm.joints[Joint.leftWrist]!.x, closeTo(0.78, 1e-9));
    expect(arm.joints[Joint.leftWrist]!.y, closeTo(0.5, 1e-9));
    expect(arm.hidden, lessThan(0.04));
  });

  test('sekcje pasują mimo krótszych nóg na zdjęciu z lustra', () {
    // Poniżej bioder wszystko jest o 20% mniejsze.
    final mirror = _pose.map(
      (joint, p) => MapEntry(
        joint,
        p.y <= 0.5
            ? p
            : Point(0.5 + (p.x - 0.5) * 0.8, 0.5 + (p.y - 0.5) * 0.8),
      ),
    );
    final top = alignSection(mirror, _pose, Slot.top);
    expect(top.scale, closeTo(1, 1e-9));
    expect(top.toFrameY(0.5), closeTo(0.5, 1e-9));
    final bottom = alignSection(mirror, _pose, Slot.bottom);
    expect(bottom.toFrameY(0.5), closeTo(0.5, 0.01));
    expect(bottom.toFrameY(0.82), closeTo(0.9, 0.01));
    final feet = alignSection(mirror, _pose, Slot.feet);
    expect(feet.toFrameY(0.82), closeTo(0.9, 1e-9));
  });

  test('znak lustra jest w nazwie pliku', () {
    expect(isMirrorPhoto('poses/abc$mirrorMark.jpg'), isTrue);
    expect(isMirrorPhoto('poses/abc.jpg'), isFalse);
  });
}
