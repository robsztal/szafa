import 'package:material_ui/material_ui.dart';

/// Prosty obrys pozy do pierwszego zdjęcia, gdy nie ma jeszcze bazowego.
class PoseGuide extends StatelessWidget {
  const PoseGuide({super.key, this.mirror = false});

  /// Poza do lustra: jedna ręka trzyma telefon obok twarzy.
  final bool mirror;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Painter(mirror: mirror));
}

class _Painter extends CustomPainter {
  const _Painter({required this.mirror});

  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);

    final body = Path()
      ..addOval(
        Rect.fromCenter(
          center: at(0.5, 0.13),
          width: size.width * 0.17,
          height: size.height * 0.12,
        ),
      )
      ..addPolygon([
        at(0.45, 0.2), at(0.33, 0.235), at(0.19, 0.5), at(0.24, 0.515), //
        at(0.36, 0.32), at(0.37, 0.5), at(0.31, 0.9), at(0.28, 0.94),
        at(0.4, 0.94), at(0.5, 0.56), at(0.6, 0.94), at(0.72, 0.94),
        at(0.69, 0.9), at(0.63, 0.5), at(0.64, 0.32),
        if (mirror) ...[
          at(0.76, 0.37), at(0.83, 0.34), at(0.75, 0.2), at(0.68, 0.21), //
          at(0.73, 0.31),
        ] else ...[
          at(0.76, 0.515),
          at(0.81, 0.5),
        ],
        at(0.67, 0.235), at(0.55, 0.2),
      ], true);
    if (mirror) {
      body.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: at(0.71, 0.165),
            width: size.width * 0.12,
            height: size.height * 0.13,
          ),
          Radius.circular(size.width * 0.02),
        ),
      );
    }

    // Ciemny obrys pod jasnym jest widoczny na każdym tle.
    for (final (color, width) in [(Colors.black54, 6.0), (Colors.white, 2.5)]) {
      canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_Painter oldDelegate) => mirror != oldDelegate.mirror;
}
