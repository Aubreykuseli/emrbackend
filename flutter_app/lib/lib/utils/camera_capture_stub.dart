import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Not supported outside web builds — on native mobile/desktop we use
/// image_picker's ImageSource.camera instead, which talks to the real
/// device camera directly. Callers should check kIsWeb before calling this.
Future<Uint8List?> showWebCameraCaptureDialog(BuildContext context) async {
  return null;
}
