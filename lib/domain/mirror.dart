import 'dart:math';
import 'dart:typed_data';

import 'body.dart';
import 'pose.dart';

/// Punkt z obiema osiami w tej samej jednostce (wysokość kadru).
typedef _P = Point<double>;

_P _metric(_P p) => Point(p.x * poseAspectRatio, p.y);

_P _unmetric(_P p) => Point(p.x / poseAspectRatio, p.y);

/// Oś symetrii ciała: od szyi do środka bioder.
class BodyAxis {
  BodyAxis._(this.origin, this.direction);

  /// Punkt i kierunek (długości 1) w jednostkach wysokości kadru.
  final Point<double> origin;
  final Point<double> direction;

  Point<double> _reflect(Point<double> p) {
    final v = p - origin;
    final along = v.x * direction.x + v.y * direction.y;
    return origin + direction * (2 * along) - v;
  }

  double _distance(Point<double> p) {
    final v = p - origin;
    return (v.x * direction.y - v.y * direction.x).abs();
  }
}

/// Zdjęcie z lustra, na którym widać rękę z telefonem i wolną rękę.
class MirrorPose {
  MirrorPose._(this.joints, this.axis, this.phoneOnLeft);

  /// Null, gdy nie wiadomo, którą ręką zasłonić którą.
  static MirrorPose? find(Joints joints) {
    final neck = joints[Joint.neck];
    final leftHip = joints[Joint.leftHip];
    final rightHip = joints[Joint.rightHip];
    if (neck == null || leftHip == null || rightHip == null) return null;
    if (!joints.containsKey(Joint.leftShoulder) ||
        !joints.containsKey(Joint.rightShoulder)) {
      return null;
    }

    // Jak wysoko nad łokciem jest dłoń. Dłoni za telefonem często nie widać.
    double? lift(Joint elbow, Joint wrist) {
      final e = joints[elbow];
      final w = joints[wrist];
      if (e == null) return null;
      return w == null ? double.infinity : e.y - w.y;
    }

    final left = lift(Joint.leftElbow, Joint.leftWrist);
    final right = lift(Joint.rightElbow, Joint.rightWrist);
    if (left == null || right == null) return null;
    final phoneOnLeft = left > right;
    // Telefon trzyma dłoń nad łokciem, a wolna ręka zwisa.
    if (max(left, right) < 0.01 || min(left, right) > -0.02) return null;

    final from = _metric(neck);
    final to = _metric(
      Point((leftHip.x + rightHip.x) / 2, (leftHip.y + rightHip.y) / 2),
    );
    final length = from.distanceTo(to);
    if (length < 0.05) return null;
    final wrist = phoneOnLeft ? Joint.leftWrist : Joint.rightWrist;
    return MirrorPose._(
      {
        ...joints,
        // Niewidoczna dłoń jest najpewniej za telefonem, przy twarzy.
        if (!joints.containsKey(wrist)) wrist: joints[Joint.nose] ?? neck,
      },
      BodyAxis._(from, (to - from) * (1 / length)),
      phoneOnLeft,
    );
  }

  final Joints joints;
  final BodyAxis axis;
  final bool phoneOnLeft;

  /// Ciało bokiem do lustra: odbita ręka nie trafi w ramię.
  bool get isTurned {
    final left = _metric(joints[Joint.leftShoulder]!);
    final right = _metric(joints[Joint.rightShoulder]!);
    final a = axis._distance(left);
    final b = axis._distance(right);
    final hips = _metric(joints[Joint.leftHip]!).y;
    return min(a, b) < 0.55 * max(a, b) ||
        left.distanceTo(right) < 0.45 * (hips - axis.origin.y);
  }
}

/// Maski zdjęcia z ręką odbitą na stronę telefonu.
class ReflectedArm {
  const ReflectedArm({
    required this.kept,
    required this.reflected,
    required this.person,
    required this.arms,
    required this.joints,
    required this.hidden,
  });

  /// Krycie zdjęcia i jego lustrzanego odbicia; razem dają [person].
  final Uint8List kept;
  final Uint8List reflected;

  /// Krycie postaci i udział rąk po zmianie.
  final Uint8List person;
  final Uint8List arms;
  final Joints joints;

  /// Część tułowia zasłonięta po obu stronach, więc nie do odtworzenia.
  final double hidden;
}

/// Zastępuje rękę z telefonem i to, co zasłania, odbiciem drugiej strony.
ReflectedArm reflectFreeArm(
  MirrorPose pose,
  Uint8List person,
  int width,
  int height,
) {
  final joints = pose.joints;
  final axis = pose.axis;
  final free = armWeights(
    joints,
    person,
    width,
    height,
    left: !pose.phoneOnLeft,
  );
  final phone = armWeights(
    joints,
    person,
    width,
    height,
    left: pose.phoneOnLeft,
  );

  _P at(Joint joint) => _metric(joints[joint]!);
  (_P, _P, _P) arm({required bool left}) => left
      ? (at(Joint.leftShoulder), at(Joint.leftElbow), at(Joint.leftWrist))
      : (at(Joint.rightShoulder), at(Joint.rightElbow), at(Joint.rightWrist));
  final (freeShoulder, freeElbow, freeWrist) = arm(left: !pose.phoneOnLeft);
  final (shoulder, elbow, wrist) = arm(left: pose.phoneOnLeft);
  final hand = wrist + (wrist - elbow) * 0.3;
  final shoulders = shoulder.distanceTo(freeShoulder);

  _P centre(int column, int row) =>
      Point((column + 0.5) / width * poseAspectRatio, (row + 0.5) / height);

  // Grubość rękawa mierzymy na wolnej ręce: ta sama bluza, ten sam materiał.
  final distances = <double>[];
  for (var row = 0; row < height; row += 2) {
    for (var column = 0; column < width; column += 2) {
      final i = row * width + column;
      if (free[i] < 128 || person[i] < 128) continue;
      final p = centre(column, row);
      distances.add(
        min(
          _toSegment(p, freeShoulder, freeElbow),
          _toSegment(p, freeElbow, freeWrist),
        ),
      );
    }
  }
  distances.sort();
  final sleeve = distances.isEmpty
      ? 0.03
      : distances[(distances.length * 0.92).floor()].clamp(0.02, 0.07);

  // Telefon przed twarzą zostaje: odbita połowa twarzy wygląda gorzej.
  final nose = joints[Joint.nose];
  final headHeight = nose == null ? 0.0 : axis.origin.y - nose.y;
  bool inHead(_P p) {
    if (nose == null || headHeight <= 0) return false;
    final v = p - _metric(nose);
    final x = v.x / (0.6 * headHeight);
    final y = v.y / (1.1 * headHeight);
    return x * x + y * y < 1;
  }

  const softness = 0.008;
  double inside(double radius, double distance) =>
      ((radius - distance) / softness + 0.5).clamp(0.0, 1.0);

  final covered = Float32List(width * height);
  for (var row = 0; row < height; row++) {
    for (var column = 0; column < width; column++) {
      final p = centre(column, row);
      if (inHead(p)) continue;
      final i = row * width + column;
      covered[i] = [
        phone[i] / 255,
        inside(sleeve, _toSegment(p, shoulder, elbow)),
        inside(sleeve, _toSegment(p, elbow, hand)),
        // Dłoń razem z telefonem.
        inside(0.43 * shoulders, p.distanceTo(hand)),
      ].reduce(max);
    }
  }

  double sample(List<num> values, _P p) {
    final x = p.x / poseAspectRatio * width - 0.5;
    final y = p.y * height - 0.5;
    final x0 = x.floor();
    final y0 = y.floor();
    double value(int column, int row) =>
        column < 0 || row < 0 || column >= width || row >= height
        ? 0
        : values[row * width + column].toDouble();
    final fx = x - x0;
    final fy = y - y0;
    return (value(x0, y0) * (1 - fx) + value(x0 + 1, y0) * fx) * (1 - fy) +
        (value(x0, y0 + 1) * (1 - fx) + value(x0 + 1, y0 + 1) * fx) * fy;
  }

  final kept = Uint8List(width * height);
  final reflected = Uint8List(width * height);
  final newPerson = Uint8List(width * height);
  final newArms = Uint8List(width * height);
  final hips = max(at(Joint.leftHip).y, at(Joint.rightHip).y);
  var torso = 0;
  var hidden = 0;
  for (var row = 0; row < height; row++) {
    for (var column = 0; column < width; column++) {
      final i = row * width + column;
      final p = centre(column, row);
      final source = axis._reflect(p);
      final sourceCovered = sample(covered, source);
      if (p.y > axis.origin.y && p.y < hips && person[i] > 128) {
        torso++;
        if (covered[i] > 0.5 && sourceCovered > 0.5) hidden++;
      }
      final sourceArm = sample(free, source) / 255;
      final weight = inHead(p)
          ? 0.0
          : max(covered[i], sourceArm) * (1 - sourceCovered);
      final here = person[i] * (1 - weight);
      final there = weight == 0 ? 0.0 : sample(person, source) * weight;
      final total = here + there;
      kept[i] = here.round();
      reflected[i] = there.round();
      newPerson[i] = min(255, kept[i] + reflected[i]);
      if (total > 0) {
        newArms[i] = ((here * free[i] + there * sourceArm * 255) / total)
            .round();
      }
    }
  }

  _P mirrored(_P p) => _unmetric(axis._reflect(p));
  return ReflectedArm(
    kept: kept,
    reflected: reflected,
    person: newPerson,
    arms: newArms,
    joints: withMaskBounds(
      {
        ...joints,
        pose.phoneOnLeft ? Joint.leftElbow : Joint.rightElbow: mirrored(
          freeElbow,
        ),
        pose.phoneOnLeft ? Joint.leftWrist : Joint.rightWrist: mirrored(
          freeWrist,
        ),
      },
      newPerson,
      width,
      height,
    ),
    hidden: torso == 0 ? 0 : hidden / torso,
  );
}

double _toSegment(_P p, _P a, _P b) {
  final d = b - a;
  final v = p - a;
  final length = d.x * d.x + d.y * d.y;
  final t = length == 0
      ? 0.0
      : ((v.x * d.x + v.y * d.y) / length).clamp(0.0, 1.0);
  return v.distanceTo(d * t);
}
