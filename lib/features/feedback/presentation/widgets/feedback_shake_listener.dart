import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/device_force.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/feedback/domain/shake_detector.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_shake_controller.dart';
import 'package:yamt/features/feedback/presentation/feedback_flow.dart';
import 'package:yamt/features/feedback/presentation/models/feedback_page_name.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_page_boundary.dart';

/// Asks for feedback when the phone is shaken (K2). Wraps every page. The
/// sensor runs only while shaking can do something (K3).
class FeedbackShakeListener extends ConsumerStatefulWidget {
  /// Creates the listener around [child].
  const new({required this.child, super.key});

  /// The app.
  final Widget child;

  @override
  ConsumerState<FeedbackShakeListener> createState() =>
      _FeedbackShakeListenerState();
}

class _FeedbackShakeListenerState extends ConsumerState<FeedbackShakeListener> {
  final GlobalKey _pageKey = GlobalKey(debugLabel: 'feedback-app');
  late final GoRouter _router = ref.read(appRouterProvider);
  late final AppLifecycleListener _lifecycle;

  StreamSubscription<DeviceForce>? _force;
  ShakeDetector _detector = const ShakeDetector();
  bool _isInForeground = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _isInForeground = state == AppLifecycleState.resumed;
        _update();
      },
    );
    _router.routerDelegate.addListener(_update);
    ref.listenManual(
      feedbackShakeControllerProvider,
      (_, _) => _update(),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_update);
    _lifecycle.dispose();
    unawaited(_force?.cancel());
    super.dispose();
  }

  /// Starts or stops the sensor.
  void _update() {
    final listens =
        _isInForeground &&
        ref.read(feedbackShakeControllerProvider) &&
        canShakeForFeedback(feedbackPagePattern(_router));
    if (listens == (_force != null)) return;
    if (!listens) {
      unawaited(_force?.cancel());
      _force = null;
      return;
    }
    _detector = const ShakeDetector();
    _force = ref
        .read(deviceForceProvider)
        .listen(
          _onForce,
          // A phone without the sensor has no shaking.
          onError: (Object error, StackTrace stackTrace) => logFailure(
            'Reading the motion sensor failed.',
            'FeedbackShakeListener',
            error,
            stackTrace,
          ),
          cancelOnError: true,
        );
  }

  void _onForce(DeviceForce reading) {
    _detector = _detector.next(reading.force, at: reading.at);
    if (!_detector.isShaken) return;
    // The listener sits above the navigator, so the question opens on it.
    final navigator = ref.read(navigatorKeyProvider).currentContext;
    if (navigator == null) return;
    unawaited(
      askForFeedback(navigator, capture: () => captureBoundary(_pageKey)),
    );
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _pageKey, child: widget.child);
}
