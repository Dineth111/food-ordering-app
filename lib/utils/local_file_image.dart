import 'package:flutter/widgets.dart';

import 'local_file_image_stub.dart'
    if (dart.library.io) 'local_file_image_io.dart' as impl;

/// Builds an image widget for a locally stored file path.
///
/// On platforms without `dart:io` (e.g., web), this returns [fallback].
Widget localFileImage({
  required String path,
  required double width,
  required double height,
  BoxFit fit = BoxFit.cover,
  required Widget fallback,
}) {
  return impl.localFileImage(
    path: path,
    width: width,
    height: height,
    fit: fit,
    fallback: fallback,
  );
}
