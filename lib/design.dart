import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const paper = Color(0xfffaf8f4),
    ink = Color(0xff342d2c),
    rose = Color(0xffa34259),
    pale = Color(0xfff7e9e9),
    muted = Color(0xff746d67),
    line = Color(0xffe5ded6),
    white = Color(0xfffffefd);
TextStyle serif(
  double size, {
  Color color = ink,
  bool italic = false,
  FontWeight weight = FontWeight.w500,
}) => TextStyle(
  fontFamily: 'Lora',
  fontSize: size,
  color: color,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  fontWeight: weight,
  height: 1.19,
  letterSpacing: -size * .038,
);
TextStyle label([Color color = muted]) => TextStyle(
  fontSize: 10.5,
  letterSpacing: 1.6,
  fontWeight: FontWeight.w700,
  color: color,
);
ThemeData appTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'DM Sans',
  scaffoldBackgroundColor: paper,
  colorScheme: ColorScheme.fromSeed(
    seedColor: rose,
    primary: rose,
    surface: paper,
    onSurface: ink,
  ),
  dividerColor: line,
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: line),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: ink,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),
);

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

class Photo extends StatelessWidget {
  const Photo(
    this.source, {
    super.key,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
  });
  final String source;
  final Alignment alignment;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
      color: pale,
      alignment: Alignment.center,
      child: const Icon(Icons.person_outline_rounded, color: rose, size: 48),
    );
    if (source.isEmpty) return fallback();
    Widget error(BuildContext c, Object e, StackTrace? s) => fallback();
    if (source.startsWith('data:')) {
      return Image.memory(
        base64Decode(source.split(',').last),
        fit: fit,
        alignment: alignment,
        errorBuilder: error,
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        alignment: alignment,
        errorBuilder: error,
      );
    }
    return Image.network(
      source,
      fit: fit,
      alignment: alignment,
      errorBuilder: error,
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.photo, {super.key, this.size = 42});
  final String photo;
  final double size;
  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(dimension: size, child: Photo(photo)),
  );
}

class Interest extends StatelessWidget {
  const Interest(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final icon = switch (text) {
      'Cà phê' => Icons.coffee_outlined,
      'Nhiếp ảnh' => Icons.camera_alt_outlined,
      'Du lịch' => Icons.flight_outlined,
      'Âm nhạc' => Icons.music_note_outlined,
      'Sách' => Icons.menu_book_outlined,
      'Ẩm thực' => Icons.restaurant_outlined,
      _ => Icons.local_florist_outlined,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: line),
        color: paper,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: rose),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, color: ink)),
        ],
      ),
    );
  }
}

class Botanical extends CustomPainter {
  const Botanical();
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
  bool shouldRepaint(Botanical oldDelegate) => false;
}
