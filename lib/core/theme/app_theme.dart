import 'package:material_ui/material_ui.dart';

const paper = Color(0xfffaf8f4),
    ink = Color(0xff342d2c),
    rose = Color(0xffa34259),
    pale = Color(0xfff7e9e9),
    muted = Color(0xff5e5752),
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

BoxDecoration panel() => BoxDecoration(
  color: white,
  border: Border.all(color: line),
  borderRadius: BorderRadius.circular(22),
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
