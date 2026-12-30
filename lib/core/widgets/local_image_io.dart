import 'dart:io';

import 'package:material_ui/material_ui.dart';

Widget buildLocalFileImage(
  String path, {
  required BoxFit fit,
  required Alignment alignment,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) => Image.file(
  File(path),
  fit: fit,
  alignment: alignment,
  errorBuilder: errorBuilder,
);
