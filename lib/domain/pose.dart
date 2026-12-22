import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'body.dart';
import 'tags.dart';

/// Punkty ciała. Nazwy są kluczami w bazie i w kodzie natywnym.
enum Joint {
  nose,
  neck,
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftWrist,
  rightWrist,
  leftHip,
  rightHip,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,

  /// Skrajne punkty maski: zapas, gdy nie widać samej pozy.
  maskTop,
  maskBottom,
}

/// Położenie punktów jako ułamki szerokości i wysokości kadru.
typedef Joints = Map<Joint, Point<double>>;

String encodeJoints(Joints joints) => jsonEncode({
  for (final MapEntry(key: joint, value: point) in joints.entries)
    joint.name: [point.x, point.y],
});

Joints decodeJoints(String source) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(source) as Map<String, dynamic>).entries)
    ?Joint.values.asNameMap()[key]: Point(
      ((value as List)[0] as num).toDouble(),
      (value[1] as num).toDouble(),
    ),
};

/// Przesunięcie i skala zdjęcia: `p' = scale * p + (dx, dy)`.
///
/// Przesunięcia są ułamkami szerokości i wysokości kadru.
class Placement {
  const Placement({this.scale = 1, this.dx = 0, this.dy = 0});

  static const identity = Placement();

  final double scale;
  final double dx;
  final double dy;

  bool get isIdentity => scale == 1 && dx == 0 && dy == 0;

  /// Najpierw to położenie, potem [next].
  Placement then(Placement next) => Placement(
    scale: scale * next.scale,
    dx: dx * next.scale + next.dx,
    dy: dy * next.scale + next.dy,
  );

  double toFrameY(double y) => scale * y + dy;

  double toPhotoY(double y) => (y - dy) / scale;

  /// Linie z kadru bazowego przeniesione na zdjęcie.
  BodyLines linesOnPhoto(BodyLines lines) => BodyLines.ordered(
    neck: toPhotoY(lines.neck),
    waist: toPhotoY(lines.waist),
    ankles: toPhotoY(lines.ankles),
  );
}

// Dłonie i łokcie pomijamy, bo ręce ruszają się między zdjęciami najbardziej.
const _anchors = [
  Joint.neck,
  Joint.leftShoulder,
  Joint.rightShoulder,
  Joint.leftHip,
  Joint.rightHip,
  Joint.leftKnee,
  Joint.rightKnee,
  Joint.leftAnkle,
  Joint.rightAnkle,
];

/// Dopisek w nazwie pliku zdjęcia zrobionego w lustrze.
const mirrorMark = '.lustro';

bool isMirrorPhoto(String path) => path.contains('$mirrorMark.');

/// Jak [alignPose], ale tylko dla sekcji [lane] z `bodyLanes`.
///
/// Telefon przy lustrze jest wysoko i blisko, więc nogi wychodzą krótsze niż
/// na zwykłym zdjęciu i jedna skala nie pasuje do całego ciała.
Placement alignSection(Joints photo, Joints base, Slot lane) {
  const torso = [
    Joint.neck,
    Joint.leftShoulder,
    Joint.rightShoulder,
    Joint.leftHip,
    Joint.rightHip,
  ];
  const legs = [
    Joint.leftHip,
    Joint.rightHip,
    Joint.leftKnee,
    Joint.rightKnee,
    Joint.leftAnkle,
    Joint.rightAnkle,
  ];
  final joints = lane == Slot.top ? torso : legs;
  if (!joints.every((j) => photo.containsKey(j) && base.containsKey(j))) {
    return alignPose(photo, base);
  }
  final section = _fit(joints, photo, base);
  if (section == null) return alignPose(photo, base);
  if (lane != Slot.feet) return section;
  // Same kostki nie ustalą skali, ale to one muszą trafić na swoje miejsce.
  Point<double> ankles(Joints source) =>
      (source[Joint.leftAnkle]! + source[Joint.rightAnkle]!) * 0.5;
  final from = ankles(photo);
  final to = ankles(base);
  return Placement(
    scale: section.scale,
    dx: to.x - section.scale * from.x,
    dy: to.y - section.scale * from.y,
  );
}

/// Położenie, które nakłada ciało z [photo] na ciało z [base].
Placement alignPose(Joints photo, Joints base) {
  final common = [
    for (final joint in _anchors)
      if (photo.containsKey(joint) && base.containsKey(joint)) joint,
  ];
  // Cztery punkty z samego tułowia nie ustalą dobrze skali, ale razem
  // z kolanami lub kostkami już tak.
  final legs = common.where((joint) => joint.index >= Joint.leftKnee.index);
  if (common.length >= 5 && legs.isNotEmpty) {
    return _fit(common, photo, base) ?? Placement.identity;
  }
  const mask = [Joint.maskTop, Joint.maskBottom];
  return mask.every((j) => photo.containsKey(j) && base.containsKey(j))
      ? _fit(mask, photo, base) ?? Placement.identity
      : Placement.identity;
}

/// Null, gdy wynik jest niewiarygodny.
Placement? _fit(List<Joint> joints, Joints photo, Joints base) {
  Point<double> mean(Joints source) {
    final sum = joints.fold(
      const Point<double>(0, 0),
      (sum, joint) => sum + source[joint]!,
    );
    return Point(sum.x / joints.length, sum.y / joints.length);
  }

  final from = mean(photo);
  final to = mean(base);
  var dot = 0.0;
  var norm = 0.0;
  for (final joint in joints) {
    final p = photo[joint]! - from;
    final q = base[joint]! - to;
    // Wspólna jednostka: szerokość kadru to 9/16 wysokości.
    const xx = poseAspectRatio * poseAspectRatio;
    dot += p.x * q.x * xx + p.y * q.y;
    norm += p.x * p.x * xx + p.y * p.y;
  }
  if (norm == 0) return null;
  final scale = dot / norm;
  // Taka różnica to raczej źle rozpoznana postać niż inna odległość.
  if (scale < 0.6 || scale > 1.6) return null;
  return Placement(
    scale: scale,
    dx: to.x - scale * from.x,
    dy: to.y - scale * from.y,
  );
}

/// Linie podziału odczytane z pozy albo null, gdy brakuje punktów.
BodyLines? linesFromJoints(Joints joints) {
  double? middle(Joint left, Joint right) {
    final a = joints[left] ?? joints[right];
    final b = joints[right] ?? joints[left];
    return a == null || b == null ? null : (a.y + b.y) / 2;
  }

  final neck = joints[Joint.neck]?.y;
  final hips = middle(Joint.leftHip, Joint.rightHip);
  final knees = middle(Joint.leftKnee, Joint.rightKnee);
  final ankles = middle(Joint.leftAnkle, Joint.rightAnkle);
  if (neck == null || hips == null || knees == null || ankles == null) {
    return null;
  }
  final nose = joints[Joint.nose]?.y ?? neck;
  return BodyLines.ordered(
    // Kołnierz jest nieco nad linią barków, a pas spodni nad biodrami.
    neck: neck - 0.2 * (neck - nose),
    waist: hips - 0.18 * (hips - neck),
    ankles: ankles - 0.08 * (ankles - knees),
  );
}

/// Dopisuje do [joints] skrajne punkty maski [person].
Joints withMaskBounds(Joints joints, Uint8List person, int width, int height) {
  int? top;
  var bottom = 0;
  var sum = 0;
  var count = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (person[y * width + x] < 128) continue;
      top ??= y;
      bottom = y + 1;
      sum += x;
      count++;
    }
  }
  if (top == null) return joints;
  final centre = (sum / count + 0.5) / width;
  return {
    ...joints,
    Joint.maskTop: Point(centre, top / height),
    Joint.maskBottom: Point(centre, bottom / height),
  };
}

/// Udział rąk (0–255) w każdym punkcie maski [person].
///
/// Punkt należy do ręki, gdy bliżej mu do jej kości niż do tułowia i nóg.
/// Dzięki temu rękaw poniżej pasa zostaje przy bluzie, a nie przy spodniach.
/// Z [left] liczy się tylko jedna ręka.
Uint8List armWeights(
  Joints joints,
  Uint8List person,
  int width,
  int height, {
  bool? left,
}) {
  final weights = Uint8List(width * height);
  Point<double>? at(Joint joint) {
    final point = joints[joint];
    return point == null ? null : Point(point.x * poseAspectRatio, point.y);
  }

  final arms = <(Point<double>, Point<double>)>[];
  final others = <(Point<double>, Point<double>)>[];
  for (final (isLeft, shoulder, elbow, wrist) in [
    (true, at(Joint.leftShoulder), at(Joint.leftElbow), at(Joint.leftWrist)),
    (
      false,
      at(Joint.rightShoulder),
      at(Joint.rightElbow),
      at(Joint.rightWrist),
    ),
  ]) {
    if (shoulder == null || elbow == null || wrist == null) continue;
    (left == null || left == isLeft ? arms : others)
      ..add((shoulder, elbow))
      // Dłoń przedłuża przedramię mniej więcej o połowę.
      ..add((elbow, wrist + (wrist - elbow) * 0.5));
  }

  final body = <(Point<double>, Point<double>)>[];
  void bone(Joint a, Joint b) {
    if ((at(a), at(b)) case (final from?, final to?)) body.add((from, to));
  }

  bone(Joint.neck, Joint.leftHip);
  bone(Joint.neck, Joint.rightHip);
  bone(Joint.leftHip, Joint.rightHip);
  bone(Joint.leftHip, Joint.leftKnee);
  bone(Joint.rightHip, Joint.rightKnee);
  bone(Joint.leftKnee, Joint.leftAnkle);
  bone(Joint.rightKnee, Joint.rightAnkle);
  if (arms.isEmpty || body.isEmpty) return weights;

  double nearest(
    List<(Point<double>, Point<double>)> bones,
    double x,
    double y,
  ) {
    var best = double.infinity;
    for (final (a, b) in bones) {
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final length = dx * dx + dy * dy;
      final t = length == 0
          ? 0.0
          : (((x - a.x) * dx + (y - a.y) * dy) / length).clamp(0.0, 1.0);
      final ex = x - a.x - t * dx;
      final ey = y - a.y - t * dy;
      best = min(best, ex * ex + ey * ey);
    }
    return sqrt(best);
  }

  // Tułów i nogi są grubsze od rąk.
  const bodyThickness = 1.7;
  const softness = 0.006;
  for (var row = 0; row < height; row++) {
    for (var column = 0; column < width; column++) {
      final index = row * width + column;
      if (person[index] == 0) continue;
      final x = (column + 0.5) / width * poseAspectRatio;
      final y = (row + 0.5) / height;
      final toArm = nearest(arms, x, y);
      if (others.isNotEmpty && nearest(others, x, y) < toArm) continue;
      final difference = nearest(body, x, y) / bodyThickness - toArm;
      weights[index] = ((difference / softness + 0.5).clamp(0.0, 1.0) * 255)
          .round();
    }
  }
  return weights;
}
