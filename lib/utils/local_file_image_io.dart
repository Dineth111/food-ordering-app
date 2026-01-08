import 'dart:io';

import 'package:flutter/widgets.dart';

Widget localFileImage({
  required String path,
  required double width,
  required double height,
  BoxFit fit = BoxFit.cover,
  required Widget fallback,
}) {
  final file = File(path);
  if (path.isEmpty || !file.existsSync()) return fallback;

  return Image.file(
    file,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => fallback,
  );
}
