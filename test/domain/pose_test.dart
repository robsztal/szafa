import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/pose.dart';

const _pose = <Joint, Point<double>>{
  Joint.nose: Point(0.5, 0.12),
  Joint.neck: Point(0.5, 0.2),
  Joint.leftShoulder: Point(0.62, 0.21),
  Joint.rightShoulder: Point(0.38, 0.21),
  Joint.leftElbow: Point(0.72, 0.36),
  Joint.rightElbow: Point(0.28, 0.36),
  Joint.leftWrist: Point(0.78, 0.5),
  Joint.rightWrist: Point(0.22, 0.5),
  Joint.leftHip: Point(0.56, 0.5),
  Joint.rightHip: Point(0.44, 0.5),
  Joint.leftKnee: Point(0.57, 0.7),
  Joint.rightKnee: Point(0.43, 0.7),
  Joint.leftAnkle: Point(0.58, 0.9),
  Joint.rightAnkle: Point(0.42, 0.9),
};

Joints _moved(double scale, double dx, double dy) => _pose.map(
  (joint, p) => MapEntry(joint, Point(scale * p.x + dx, scale * p.y + dy)),
);

void main() {
  test('dopasowanie odwraca przesunięcie i inną odległość', () {
    final placement = alignPose(_moved(0.8, 0.13, 0.07), _pose);
    expect(placement.scale, closeTo(1 / 0.8, 1e-9));
    expect(placement.dx, closeTo(-0.13 / 0.8, 1e-9));
    expect(placement.dy, closeTo(-0.07 / 0.8, 1e-9));
  });

  test('uniesiona ręka nie wpływa na dopasowanie', () {
    final photo = {..._pose, Joint.leftWrist: const Point(0.9, 0.1)};
    final placement = alignPose(photo, _pose);
    expect(placement.scale, closeTo(1, 1e-9));
    expect(placement.dx, closeTo(0, 1e-9));
  });

  test('bez pozy wystarcza zarys, a dziwny wynik jest pomijany', () {
    const base = {
      Joint.maskTop: Point(0.5, 0.1),
      Joint.maskBottom: Point(0.5, 0.9),
    };
    const smaller = {
      Joint.maskTop: Point(0.4, 0.2),
      Joint.maskBottom: Point(0.4, 0.84),
    };
    const hand = {
      Joint.maskTop: Point(0.4, 0.4),
      Joint.maskBottom: Point(0.4, 0.5),
    };
    expect(alignPose(smaller, base).scale, closeTo(1.25, 1e-9));
    expect(alignPose(hand, base).isIdentity, isTrue);
    expect(alignPose(const {}, base).isIdentity, isTrue);
  });

  test('położenia składają się w kolejności', () {
    const a = Placement(scale: 2, dx: 0.1, dy: 0.2);
    const b = Placement(scale: 0.5, dy: 0.1);
    expect(a.then(b).toFrameY(0.3), closeTo(b.toFrameY(a.toFrameY(0.3)), 1e-9));
    expect(a.toPhotoY(a.toFrameY(0.3)), closeTo(0.3, 1e-9));
  });

  test('linie z pozy są w kolejności i blisko stawów', () {
    final lines = linesFromJoints(_pose)!;
    expect(lines.neck, inInclusiveRange(0.16, 0.2));
    expect(lines.waist, inInclusiveRange(0.42, 0.5));
    expect(lines.ankles, inInclusiveRange(0.85, 0.9));
    expect(linesFromJoints(const {}), isNull);
  });

  test('linie poza kadrem wracają do dozwolonego zakresu', () {
    final lines = BodyLines.ordered(neck: -1, waist: 2, ankles: 0);
    expect(lines.neck, greaterThan(0));
    expect(lines.waist, greaterThan(lines.neck));
    expect(lines.ankles, greaterThan(lines.waist));
    expect(lines.ankles, lessThan(1));
  });

  test('dłoń poniżej pasa należy do ręki, a udo do nogi', () {
    const width = 90;
    const height = 160;
    final person = Uint8List(width * height)..fillRange(0, width * height, 255);
    final weights = armWeights(_pose, person, width, height);
    int at(double x, double y) =>
        weights[(y * height).floor() * width + (x * width).floor()];
    expect(at(0.79, 0.54), 255);
    expect(at(0.21, 0.54), 255);
    expect(at(0.60, 0.56), 0);
    expect(at(0.5, 0.35), 0);
    expect(at(0.58, 0.88), 0);
  });

  test('punkty przechodzą przez bazę bez zmian', () {
    expect(decodeJoints(encodeJoints(_pose)), _pose);
    expect(decodeJoints('{"nieznany":[0,0]}'), isEmpty);
  });
}
