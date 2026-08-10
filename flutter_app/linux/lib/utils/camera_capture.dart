export 'camera_capture_stub.dart' if (dart.library.html) 'camera_capture_web.dart';

// Re-exports the platform implementation. Use `showWebCameraCaptureDialog(context)`.
// On web this opens a live camera-preview dialog with a device picker (so a
// phone acting as a virtual webcam via Iriun/EpocCam/DroidCam can be
// selected). On non-web platforms it returns null — native mobile/desktop
// builds should use image_picker's ImageSource.camera instead.
