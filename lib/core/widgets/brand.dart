import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(
        width: 40,
        height: 38,
        child: CustomPaint(painter: HeartMark()),
      ),
      const SizedBox(width: 8),
      Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Love '),
            TextSpan(
              text: '&',
              style: serif(22, italic: true, color: rose),
            ),
            const TextSpan(text: ' Friend'),
          ],
        ),
        style: serif(23, weight: FontWeight.w600),
      ),
    ],
  );
}

class HeartMark extends CustomPainter {
  const HeartMark();

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 44, s.height / 44);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    Path heart() => Path()
      ..moveTo(0, 7)
      ..cubicTo(-17, -4, -10, -17, -1, -10)
      ..quadraticBezierTo(1, -8, 1, -7)
      ..cubicTo(9, -18, 22, -9, 11, 2)
      ..close();
    c.save();
    c.translate(26, 23);
    c.rotate(.28);
    c.drawPath(heart(), p..color = const Color(0xffc88383));
    c.restore();
    c.translate(15, 22);
    c.rotate(-.28);
    c.drawPath(heart(), Paint()..color = paper);
    c.drawPath(heart(), p..color = rose);
  }

  @override
  bool shouldRepaint(HeartMark oldDelegate) => false;
}

class Sparkles extends StatelessWidget {
  const Sparkles({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 38,
    height: 36,
    child: CustomPaint(painter: _Stars()),
  );
}

class _Stars extends CustomPainter {
  const _Stars();

  @override
  void paint(Canvas c, Size s) {
    void star(double x, double y, double r) {
      final p = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + r * .12, y - r * .12, x + r * .74, y)
        ..quadraticBezierTo(x + r * .12, y + r * .12, x, y + r)
        ..quadraticBezierTo(x - r * .12, y + r * .12, x - r * .74, y)
        ..quadraticBezierTo(x - r * .12, y - r * .12, x, y - r);
      c.drawPath(
        p,
        Paint()
          ..color = const Color(0xffb56b79)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    star(14, 22, 11);
    star(27, 8, 5);
  }

  @override
  bool shouldRepaint(_Stars oldDelegate) => false;
}
