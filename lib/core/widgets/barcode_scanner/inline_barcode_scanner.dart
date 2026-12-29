import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/barcode_scanner/barcode_scanner_overlay.dart';
import 'package:yamt/core/widgets/barcode_scanner/barcode_scanner_support.dart';
import 'package:yamt/core/widgets/barcode_scanner/barcode_scanner_torch_toggle_button.dart';
import 'package:yamt/core/widgets/barcode_scanner/inline_barcode_scanner_notice.dart';
import 'package:yamt/core/widgets/barcode_scanner/windowed_mobile_scanner.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'InlineBarcodeScanner';

/// A low camera picture that reads one barcode inside a page.
///
/// The camera runs while this widget is in the tree, its page is on top and
/// the app is in the foreground.
class InlineBarcodeScanner extends ConsumerStatefulWidget {
  /// Creates the camera picture.
  const new({required this.onScanned, super.key});

  /// Takes the barcode, once.
  final ValueChanged<String> onScanned;

  @override
  ConsumerState<InlineBarcodeScanner> createState() =>
      _InlineBarcodeScannerState();
}

class _InlineBarcodeScannerState extends ConsumerState<InlineBarcodeScanner>
    with WidgetsBindingObserver {
  static const _lockedDelay = Duration(milliseconds: 280);

  final _confirmation = BarcodeScanConfirmation();
  MobileScannerController? _controller;
  var _isLocked = false;
  var _isAsking = false;

  /// Why the camera did not start.
  MobileScannerErrorCode? _error;
  TorchState _torch = TorchState.unavailable;

  bool get _isDenied => _error == MobileScannerErrorCode.permissionDenied;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Under another page the camera is off.
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    if (!isOnTop) {
      _stop();
    } else if (_controller == null) {
      _start();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;
    // The scanner leaves a controller of its owner alone in the background.
    if (state != AppLifecycleState.resumed) {
      unawaited(controller.stop());
    } else if (_isDenied) {
      // The cook may come back from the settings of the phone.
      unawaited(_restartIfAllowed());
    } else if (controller.value.isInitialized && !controller.value.isRunning) {
      if (_error == null) _restart();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  void _start() {
    _confirmation.reset();
    _isLocked = false;
    _error = null;
    _torch = TorchState.unavailable;
    _controller = createBarcodeScannerController()..addListener(_cameraChanged);
  }

  void _stop() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
  }

  // Never rebuilds for the mere start, which the scanner reports while it is
  // being built.
  void _cameraChanged() {
    final camera = _controller?.value;
    if (camera == null) return;
    final error = camera.error?.errorCode ?? _error;
    final torch = camera.torchState;
    if (error == _error && torch == _torch) return;
    setState(() {
      _error = error;
      _torch = torch;
    });
  }

  void _restart() => setState(() {
    _stop();
    _start();
  });

  Future<void> _restartIfAllowed() async {
    if (await Permission.camera.isGranted && mounted) _restart();
  }

  Future<void> _allowCamera() async {
    if (_isAsking) return;
    _isAsking = true;
    try {
      // After a second "no" the phone reports the same as when it may not ask
      // at all. Only then the settings are the way: not right after a "no".
      final couldAsk = await Permission.camera.shouldShowRequestRationale;
      final status = await Permission.camera.request();
      if (status.isGranted) {
        if (mounted) _restart();
      } else if (status.isPermanentlyDenied && !couldAsk) {
        await openAppSettings();
      }
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (!mounted || _isLocked) return;
    final barcode = extractValidBarcodeFromCapture(capture);
    if (barcode == null ||
        !_confirmation.confirm(barcode, ref.read(clockProvider)())) {
      return;
    }
    setState(() => _isLocked = true);
    // The frame shows for a moment that it has the code.
    await Future<void>.delayed(_lockedDelay);
    if (mounted) widget.onScanned(barcode);
  }

  Future<void> _toggleTorch(MobileScannerController controller) async {
    try {
      await controller.toggleTorch();
    } on MobileScannerException catch (error, stackTrace) {
      log(
        'Toggling the lamp failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!isMobileBarcodeScanSupported()) {
      return InlineBarcodeScannerNotice(message: l10n.barcodeCameraFailed);
    }
    final controller = _controller;
    if (controller == null) {
      return const SizedBox(height: AppSizes.inlineBarcodeScannerHeight);
    }
    if (_isDenied) {
      return InlineBarcodeScannerNotice(
        message: l10n.barcodeCameraNeeded,
        actionLabel: l10n.barcodeCameraAllow,
        onAction: () => unawaited(_allowCamera()),
      );
    }
    if (_error != null) {
      return InlineBarcodeScannerNotice(message: l10n.barcodeCameraFailed);
    }
    return _picture(l10n, controller);
  }

  Widget _picture(AppLocalizations l10n, MobileScannerController controller) {
    const window = AppSizes.inlineBarcodeScanWindow;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        height: AppSizes.inlineBarcodeScannerHeight,
        width: double.infinity,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              WindowedMobileScanner(
                key: ObjectKey(controller),
                controller: controller,
                windowSize: window,
                onDetect: (capture) => unawaited(_onDetect(capture)),
              ),
              BarcodeScannerOverlay(windowSize: window, isLocked: _isLocked),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.xs,
                bottom: AppSpacing.xs,
                child: Row(
                  children: [
                    Expanded(
                      // One line, also at large text: a second one would
                      // stand in the frame.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.barcodeCameraHint,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                    BarcodeScannerTorchToggleButton(
                      isTorchOn: _torch == TorchState.on,
                      onPressed: () => unawaited(_toggleTorch(controller)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
