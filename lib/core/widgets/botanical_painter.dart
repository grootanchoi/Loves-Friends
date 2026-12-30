import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class BotanicalPainter extends CustomPainter {
  const BotanicalPainter();

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100, s.height / 110);
    final p = Paint()
      ..color = const Color(0xffbd8791)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawPath(
      Path()
        ..moveTo(28, 116)
        ..quadraticBezierTo(52, 77, 76, 26),
      p,
    );
    for (final spec in [
      (50.0, 82.0, -.85),
      (57.0, 67.0, .75),
      (65.0, 49.0, -.9),
    ]) {
      c.save();
      c.translate(spec.$1, spec.$2);
      c.rotate(spec.$3);
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-10, -8, 0, -27)
          ..quadraticBezierTo(9, -13, 0, 0)
          ..moveTo(0, 0)
          ..lineTo(0, -20),
        p,
      );
      c.restore();
    }
    c.save();
    c.translate(76, 23);
    for (var i = 0; i < 8; i++) {
      c.drawOval(
        Rect.fromCenter(center: const Offset(0, -8), width: 7, height: 14),
        p,
      );
      c.rotate(math.pi / 4);
    }
    c.drawCircle(Offset.zero, 3, p);
    c.restore();
  }

  @override
  bool shouldRepaint(BotanicalPainter oldDelegate) => false;
}
