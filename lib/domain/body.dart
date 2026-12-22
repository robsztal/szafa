import 'tags.dart';

/// Sekcje przewijane w Kreatorze, od góry.
const bodyLanes = [Slot.top, Slot.bottom, Slot.feet];

/// Fragment kadru zajęty przez sekcję z [bodyLanes].
(double, double) laneZone(Slot lane, BodyLines lines) => switch (lane) {
  Slot.top => (lines.neck, lines.waist),
  Slot.bottom => (lines.waist, lines.ankles),
  _ => (lines.ankles, 1),
};

/// Wspólny kadr wszystkich zdjęć sylwetki (szerokość / wysokość).
const poseAspectRatio = 9 / 16;

/// Linie podziału sylwetki jako ułamek wysokości kadru, od góry.
class BodyLines {
  const BodyLines({
    required this.neck,
    required this.waist,
    required this.ankles,
  });

  static const initial = BodyLines(neck: 0.2, waist: 0.5, ankles: 0.86);

  /// Najmniejsza odległość między liniami i od krawędzi kadru.
  static const minGap = 0.04;

  final double neck;
  final double waist;
  final double ankles;

  BodyLines moveNeck(double y) => BodyLines(
    neck: y.clamp(minGap, waist - minGap),
    waist: waist,
    ankles: ankles,
  );

  BodyLines moveWaist(double y) => BodyLines(
    neck: neck,
    waist: y.clamp(neck + minGap, ankles - minGap),
    ankles: ankles,
  );

  BodyLines moveAnkles(double y) => BodyLines(
    neck: neck,
    waist: waist,
    ankles: y.clamp(waist + minGap, 1 - minGap),
  );
}

/// Fragment zdjęcia sylwetki, który staje się osobną rzeczą.
enum Piece {
  top('Góra', {Slot.top}),
  bottom('Dół', {Slot.bottom}),
  feet('Buty', {Slot.feet}),
  onePiece('Sukienka / kombinezon', {Slot.top, Slot.bottom});

  const Piece(this.label, this.slots);

  final String label;
  final Set<Slot> slots;

  double start(BodyLines lines) => switch (this) {
    top || onePiece => lines.neck,
    bottom => lines.waist,
    feet => lines.ankles,
  };

  double end(BodyLines lines) => switch (this) {
    top => lines.waist,
    bottom || onePiece => lines.ankles,
    feet => 1,
  };
}
