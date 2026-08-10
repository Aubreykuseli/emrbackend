import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:js_util' as js_util;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Shows a dialog that:
///  1. Asks the browser for camera permission and lists every available
///     video input device — this includes any *virtual* webcam registered
///     by an app on a connected phone (Iriun Webcam, EpocCam, DroidCam,
///     etc.), since the browser can't tell those apart from a real webcam.
///  2. Lets the admin pick which camera to use from a dropdown.
///  3. Shows a live preview and captures a single JPEG frame on demand.
///
/// Returns the captured JPEG bytes, or null if the admin cancelled.
Future<Uint8List?> showWebCameraCaptureDialog(BuildContext context) {
  return showDialog<Uint8List?>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const _WebCameraCaptureDialog(),
  );
}

class _WebCameraCaptureDialog extends ConsumerStatefulWidget {
  const _WebCameraCaptureDialog();

  @override
  ConsumerState<_WebCameraCaptureDialog> createState() => _WebCameraCaptureDialogState();
}

class _WebCameraCaptureDialogState extends ConsumerState<_WebCameraCaptureDialog> {
  final String _viewId =
      'camera-capture-video-${DateTime.now().microsecondsSinceEpoch}';
  html.VideoElement? _videoElement;
  html.MediaStream? _stream;
  List<html.MediaDeviceInfo> _devices = [];
  String? _selectedDeviceId;
  String? _error;
  String? _errorTitle;
  bool _loading = true;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// Kicks off (or retries) the whole permission + device flow.
  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
      _errorTitle = null;
    });

    // getUserMedia is only available on a "secure context": https (or
    // http://localhost / http://127.0.0.1). If the app is served over
    // plain http on any other host, the browser hides the API entirely —
    // this is indistinguishable from "no camera support" but is by far
    // the most common reason a deployed (non-localhost) build fails while
    // `flutter run -d chrome` works fine.
    if (!(html.window.isSecureContext ?? false)) {
      setState(() {
        _loading = false;
        _errorTitle = AppStrings.t(ref, 'insecureConnectionTitle');
        _error = AppStrings.t(ref, 'insecureConnectionMsg');
      });
      return;
    }

    final mediaDevices = html.window.navigator.mediaDevices;
    if (mediaDevices == null) {
      setState(() {
        _loading = false;
        _errorTitle = AppStrings.t(ref, 'cameraNotSupportedTitle');
        _error = AppStrings.t(ref, 'cameraNotSupportedMsg');
      });
      return;
    }

    try {
      // Request the default camera first. Device *labels* are only
      // populated by the browser once permission has been granted, so we
      // enumerate right after this succeeds. We intentionally do NOT stop
      // this stream and immediately open a second one — reusing it as the
      // active preview stream avoids a redundant getUserMedia() call that
      // could otherwise race with browsers that only allow one prompt/grant
      // per user gesture and momentarily report a false "denied".
      final stream = await mediaDevices.getUserMedia({'video': true});

      final allDevices = await mediaDevices.enumerateDevices();
      _devices = allDevices
          .whereType<html.MediaDeviceInfo>()
          .where((d) => d.kind == 'videoinput')
          .toList();

      if (_devices.isEmpty) {
        for (final track in stream.getTracks()) {
          track.stop();
        }
        setState(() {
          _loading = false;
          _errorTitle = AppStrings.t(ref, 'noCameraFoundTitle');
          _error = AppStrings.t(ref, 'noCameraFoundGrantedMsg');
        });
        return;
      }

      _stream = stream;
      // We don't try to read the exact deviceId the browser picked for the
      // default stream back out of the track (that API varies across
      // dart:html SDK versions) — we just default the selector to the
      // first enumerated device. The live preview below always reflects
      // whatever stream is actually active, and switching the dropdown
      // requests a fresh stream for the chosen device anyway.
      _selectedDeviceId = _devices.first.deviceId;

      _videoElement = html.VideoElement()
        ..autoplay = true
        ..muted = true
        ..setAttribute('playsinline', 'true')
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover'
        ..srcObject = stream;

      // ignore: undefined_prefixed_name
      ui_web.platformViewRegistry
          .registerViewFactory(_viewId, (int viewId) => _videoElement!);

      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      final parsed = _describeError(error);
      setState(() {
        _loading = false;
        _errorTitle = parsed.title;
        _error = parsed.message;
      });
    }
  }

  /// Turns a raw JS/DOM exception into a specific, actionable message
  /// instead of a single generic "permission denied" string — most of the
  /// causes below are NOT fixed by toggling Chrome's *global* camera
  /// setting, which is what makes this bug confusing.
  ({String title, String message}) _describeError(Object error) {
    String? name;
    if (error is html.DomException) {
      name = error.name;
    } else {
      // Fall back to inspecting the JS error's `name` property, since not
      // every rejection surfaces as a typed DomException.
      try {
        name = js_util.getProperty(error, 'name') as String?;
      } catch (_) {
        name = null;
      }
    }

    switch (name) {
      case 'NotAllowedError':
      case 'PermissionDeniedError':
        return (
          title: AppStrings.t(ref, 'cameraBlockedForSiteTitle'),
          message: AppStrings.t(ref, 'cameraBlockedForSiteMsg'),
        );
      case 'NotFoundError':
      case 'DevicesNotFoundError':
        return (
          title: AppStrings.t(ref, 'noCameraFoundTitle'),
          message: AppStrings.t(ref, 'noCameraDeviceFoundMsg'),
        );
      case 'NotReadableError':
      case 'TrackStartError':
        return (
          title: AppStrings.t(ref, 'cameraAlreadyInUseTitle'),
          message: AppStrings.t(ref, 'cameraAlreadyInUseMsg'),
        );
      case 'OverconstrainedError':
      case 'ConstraintNotSatisfiedError':
        return (
          title: AppStrings.t(ref, 'cameraUnavailable'),
          message: AppStrings.t(ref, 'cameraSettingsUnsupportedMsg'),
        );
      case 'SecurityError':
        return (
          title: AppStrings.t(ref, 'blockedByPageSecurityTitle'),
          message: AppStrings.t(ref, 'blockedByPageSecurityMsg'),
        );
      case 'AbortError':
        return (
          title: AppStrings.t(ref, 'cameraStartAbortedTitle'),
          message: AppStrings.t(ref, 'cameraStartAbortedMsg'),
        );
      default:
        return (
          title: AppStrings.t(ref, 'cameraUnavailable'),
          message: AppStrings.t(ref, 'cameraUnavailableGenericMsg')
              .replaceFirst('{name}', name ?? error.toString()),
        );
    }
  }

  Future<void> _startStream(String? deviceId) async {
    final mediaDevices = html.window.navigator.mediaDevices;
    if (mediaDevices == null || deviceId == null) return;

    final constraints = {
      'video': {
        'deviceId': {'exact': deviceId},
      },
    };

    try {
      final stream = await mediaDevices.getUserMedia(constraints);
      for (final track in _stream?.getTracks() ?? const <html.MediaStreamTrack>[]) {
        track.stop();
      }
      _stream = stream;
      _videoElement?.srcObject = stream;
      if (mounted) setState(() {});
    } catch (error) {
      if (!mounted) return;
      final parsed = _describeError(error);
      setState(() {
        _errorTitle = parsed.title;
        _error = parsed.message;
      });
    }
  }

  void _stopAllTracks() {
    for (final track in _stream?.getTracks() ?? const <html.MediaStreamTrack>[]) {
      track.stop();
    }
  }

  Future<void> _capture() async {
    final video = _videoElement;
    if (video == null || video.videoWidth == 0) return;

    setState(() => _capturing = true);
    try {
      final canvas = html.CanvasElement(
        width: video.videoWidth,
        height: video.videoHeight,
      );
      canvas.context2D.drawImage(video, 0, 0);

      // Deliberately NOT using canvas.toBlob() here: dart:html's binding
      // for it returns a Future that can hang forever and never resolve
      // on some Chrome/Flutter-web engine combinations (a long-standing
      // dart:html interop bug) — that's what produced an endless spinner
      // on Capture. toDataUrl() is synchronous and has no such issue.
      final dataUrl = canvas.toDataUrl('image/jpeg', 0.9);
      final commaIndex = dataUrl.indexOf(',');
      if (commaIndex == -1) {
        throw Exception('Unexpected image data format from canvas.');
      }
      final base64Data = dataUrl.substring(commaIndex + 1);
      final bytes = base64Decode(base64Data);

      _stopAllTracks();
      if (mounted) Navigator.of(context).pop(Uint8List.fromList(bytes));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _errorTitle = AppStrings.t(ref, 'captureFailedTitle');
        _error = AppStrings.t(ref, 'captureFailedMsg');
      });
    }
  }

  @override
  void dispose() {
    _stopAllTracks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.t(ref, 'takePatientPhotoTitle')),
      content: SizedBox(
        width: 480,
        height: 440,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.videocam_off_rounded,
                            size: 40,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          if (_errorTitle != null)
                            Text(
                              _errorTitle!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          const SizedBox(height: 8),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _init,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(AppStrings.t(ref, 'tryAgainAction')),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      if (_devices.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: DropdownButtonFormField<String>(
                            value: _selectedDeviceId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: AppStrings.t(ref, 'cameraSourceLabel'),
                              // A phone running Iriun/EpocCam/DroidCam will
                              // show up here as its own named device once
                              // that app is running and the driver is
                              // installed — pick it from this list.
                            ),
                            items: _devices
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d.deviceId,
                                    child: Text(
                                      (d.label != null && d.label!.isNotEmpty)
                                          ? d.label!
                                          : AppStrings.t(ref, 'cameraNumberedLabel')
                                              .replaceFirst('{n}', '${_devices.indexOf(d) + 1}'),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) async {
                              setState(() => _selectedDeviceId = v);
                              await _startStream(v);
                            },
                          ),
                        ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: HtmlElementView(viewType: _viewId),
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _stopAllTracks();
            Navigator.of(context).pop(null);
          },
          child: Text(AppStrings.t(ref, 'cancelAction')),
        ),
        ElevatedButton.icon(
          onPressed: (_loading || _error != null || _capturing) ? null : _capture,
          icon: _capturing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.camera_alt),
          label: Text(AppStrings.t(ref, 'captureAction')),
        ),
      ],
    );
  }
}
