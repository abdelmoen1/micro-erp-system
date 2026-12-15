import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/camera_tokens.dart';
import '../domain/barcode_camera.dart';

/// [BarcodeCamera] on mobile_scanner (CameraX + bundled ML Kit on Android).
class MobileScannerCamera implements BarcodeCamera {
  /// [productCodes] adds QR and Data Matrix (S3 · add a product by its code); the till keeps to
  /// retail 1D codes so a QR on a poster never interrupts a sale.
  MobileScannerCamera({bool productCodes = false})
    : _controller = MobileScannerController(
        facing: CameraFacing.back,
        // Every frame is read (the default reads one every 250 ms); repeats are dropped by the
        // till's RepeatScanGuard and by the lookup pausing after a read.
        detectionSpeed: DetectionSpeed.unrestricted,
        // 720p reads a shelf barcode well and keeps weak phones (A01, A12) at a steady frame rate;
        // the library's own Android default is 1080p.
        cameraResolution: const Size(1280, 720),
        // ML Kit zooms in by itself when a code is too small to read.
        autoZoom: true,
        // Retail 1D codes first; Code 128 for shop-printed labels.
        formats: [
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
          BarcodeFormat.code128,
          if (productCodes) ...[BarcodeFormat.qrCode, BarcodeFormat.dataMatrix],
        ],
      ) {
    _controller.addListener(_syncTorch);
    _subscription = _controller.barcodes.listen((capture) {
      for (final barcode in capture.barcodes) {
        final value = barcode.rawValue;
        if (value != null && value.trim().isNotEmpty) {
          _detections.add(value.trim());
          return;
        }
      }
    });
  }

  final MobileScannerController _controller;
  final _detections = StreamController<String>.broadcast();
  final _torch = ValueNotifier(TorchMode.unavailable);
  StreamSubscription<BarcodeCapture>? _subscription;

  void _syncTorch() {
    _torch.value = switch (_controller.value.torchState) {
      TorchState.unavailable => TorchMode.unavailable,
      TorchState.off => TorchMode.off,
      TorchState.on || TorchState.auto => TorchMode.on,
    };
  }

  @override
  Stream<String> get detections => _detections.stream;

  @override
  ValueListenable<TorchMode> get torch => _torch;

  @override
  Widget buildPreview(BuildContext context, Rect scanWindow) => _TapToFocus(
    scanWindow: scanWindow,
    onFocus: _focus,
    child: MobileScanner(
      controller: _controller,
      fit: BoxFit.cover,
      scanWindow: scanWindow,
      placeholderBuilder: (_) => const ColoredBox(color: CameraTokens.background),
      errorBuilder: (_, _) => const ColoredBox(color: CameraTokens.background),
    ),
  );

  /// [point] is 0..1 across the preview. Ignored while the camera is starting or paused.
  Future<void> _focus(Offset point) async {
    if (!_controller.value.isRunning) return;
    try {
      await _controller.setFocusPoint(point);
    } on Object {
      // Fixed-focus cameras refuse; the scan carries on with what the lens sees.
    }
  }

  @override
  Future<void> pause() => _controller.pause();

  @override
  Future<void> resume() => _controller.start();

  @override
  Future<void> toggleTorch() => _controller.toggleTorch();

  @override
  Future<void> dispose() async {
    _controller.removeListener(_syncTorch);
    await _subscription?.cancel();
    await _detections.close();
    _torch.dispose();
    await _controller.dispose();
  }
}

/// [CameraPermissions] on permission_handler.
class SystemCameraPermissions implements CameraPermissions {
  const SystemCameraPermissions();

  static CameraPermission _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted || PermissionStatus.limited => CameraPermission.granted,
    PermissionStatus.permanentlyDenied || PermissionStatus.restricted => CameraPermission.permanentlyDenied,
    _ => CameraPermission.denied,
  };

  @override
  Future<CameraPermission> status() async => _map(await Permission.camera.status);

  @override
  Future<CameraPermission> request() async => _map(await Permission.camera.request());

  @override
  Future<bool> openSettings() => openAppSettings();
}

/// Focuses where the cashier taps (a ring shows where), and on the scan window's centre once the
/// preview has a size, so a code held close is sharp before anyone taps.
class _TapToFocus extends StatefulWidget {
  const _TapToFocus({required this.scanWindow, required this.onFocus, required this.child});

  final Rect scanWindow;
  final Future<void> Function(Offset point) onFocus;
  final Widget child;

  @override
  State<_TapToFocus> createState() => _TapToFocusState();
}

class _TapToFocusState extends State<_TapToFocus> {
  Offset? _ring;
  int _taps = 0;
  Timer? _hide;
  Timer? _first;

  void _focusAt(Offset local, Size size, {bool showRing = true}) {
    if (size.isEmpty) return;
    unawaited(widget.onFocus(Offset(local.dx / size.width, local.dy / size.height)));
    if (!showRing) return;
    _hide?.cancel();
    setState(() {
      _ring = local;
      _taps++;
    });
    _hide = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _ring = null);
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    _first?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        // The camera needs a moment to run; a focus request before that is ignored.
        _first ??= Timer(const Duration(milliseconds: 1200), () {
          if (mounted) _focusAt(widget.scanWindow.center, size, showRing: false);
        });
        final ring = _ring;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => _focusAt(details.localPosition, size),
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              if (ring != null)
                Positioned(
                  left: ring.dx - 32,
                  top: ring.dy - 32,
                  width: 64,
                  height: 64,
                  child: IgnorePointer(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(_taps),
                      tween: Tween(begin: 1.35, end: 1),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                      child: DecoratedBox(
                        key: const Key('scanner.focusRing'),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
