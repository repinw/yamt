import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_intro_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_intro_sheet.dart';

/// Shows the sheet that explains the diary once, as soon as the diary has
/// its day and nothing stands over it. The weekly check-in, which opens
/// itself, goes first.
class DiaryIntroHost extends ConsumerStatefulWidget {
  /// Creates the host around [child], the diary.
  const new({required this.isReady, required this.child, super.key});

  /// Whether the shown day has loaded.
  final bool isReady;

  /// The diary.
  final Widget child;

  @override
  ConsumerState<DiaryIntroHost> createState() => _DiaryIntroHostState();
}

class _DiaryIntroHostState extends ConsumerState<DiaryIntroHost>
    with RouteAware {
  RouteObserver<ModalRoute<void>>? _observer;
  var _isOpen = false;

  /// Whether something that stood over the diary has closed: a check-in that
  /// opens itself had its turn then.
  var _wasUncovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another tab or page that goes away frees the diary.
    TickerMode.valuesOf(context);
    ModalRoute.isCurrentOf(context);
    _showWhenFree();
    if (_observer != null) {
      return;
    }
    // Sheets and pages cover the page around the tabs, not the tab's own.
    if (_routesOut().lastOrNull case final page?) {
      final observer = ref.read(appRouteObserverProvider)
        ..subscribe(this, page);
      _observer = observer;
    }
  }

  @override
  void didUpdateWidget(DiaryIntroHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _showWhenFree();
  }

  @override
  void dispose() {
    _observer?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _wasUncovered = true;
    _showWhenFree();
  }

  /// The pages the diary stands in, from the tab's own outwards.
  Iterable<ModalRoute<Object?>> _routesOut() sync* {
    for (
      var route = ModalRoute.of(context);
      route != null;
      route = ModalRoute.of(route.navigator!.context)
    ) {
      yield route;
    }
  }

  void _showWhenFree() {
    if (!ref.read(diaryIntroControllerProvider)) {
      return;
    }
    // After the frame, so a page or sheet that opens now stands already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isFree()) {
        unawaited(_show());
      }
    });
  }

  bool _isFree() {
    if (_isOpen ||
        !widget.isReady ||
        !ref.read(diaryIntroControllerProvider) ||
        ref.read(diaryDashboardEditControllerProvider) ||
        !TickerMode.valuesOf(context).enabled ||
        !_routesOut().every((route) => route.isCurrent)) {
      return false;
    }
    final checkIn = ref.read(calorieWeeklyCheckInDataProvider);
    return switch (checkIn) {
      AsyncValue(:final value?) => _wasUncovered || !value.shouldAutoOpen,
      AsyncError() => true,
      _ => false,
    };
  }

  Future<void> _show() async {
    _isOpen = true;
    final controller = ref.read(diaryIntroControllerProvider.notifier);
    await showDiaryIntroSheet(context);
    _isOpen = false;
    if (mounted) {
      await controller.markSeen();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(diaryIntroControllerProvider, (_, _) => _showWhenFree());
    // Once explained, there is nothing to wait for.
    if (ref.watch(diaryIntroControllerProvider)) {
      ref
        ..listen(calorieWeeklyCheckInDataProvider, (_, _) => _showWhenFree())
        ..listen(
          diaryDashboardEditControllerProvider,
          (_, _) => _showWhenFree(),
        );
    }
    return widget.child;
  }
}
