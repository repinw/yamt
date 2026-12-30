import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/diary/application/diary_provider_warmup.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_pager.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_home_shell_top_chrome.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_intro_host.dart';
import 'package:yamt/features/health/application/'
    'health_connection_actions.dart';

/// Diary content.
class DiaryPage extends ConsumerStatefulWidget {
  /// The diary page.
  const new({super.key, this.includeHomeShellChrome = false});

  /// Key used by the shell and later design tests.
  static const pageKey = ValueKey<String>('diary-page');

  /// Whether to render the home shell's day navigator.
  final bool includeHomeShellChrome;

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage>
    with WidgetsBindingObserver {
  ProviderSubscription<void>? _providerWarmupSubscription;
  bool _didQueueProviderWarmup = false;
  Timer? _nextDayTimer;

  /// When the app went to the background, or null while it is in front.
  DateTime? _leftAt;

  /// Kept so a rebuild of this page does not rebuild every day page.
  late final Widget _dayPager = const DiaryDayPager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleNextDay();
  }

  @override
  void dispose() {
    _providerWarmupSubscription?.close();
    _nextDayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = ref.read(clockProvider)();
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _leftAt ??= now;
      return;
    }
    if (state != AppLifecycleState.resumed || !mounted) {
      return;
    }
    final leftAt = _leftAt;
    _leftAt = null;
    _moveToToday();
    if (leftAt != null) {
      ref
          .read(diaryCalendarControllerProvider.notifier)
          .resumedAfterAbsence(leftAt);
    }
    ref.invalidate(healthConnectionStatusProvider);
  }

  /// Moves the diary to today's date and waits for the next midnight again,
  /// since a timer does not run while the app is suspended.
  void _moveToToday() {
    ref.read(diaryTodayProvider.notifier).refresh();
    _scheduleNextDay();
  }

  void _scheduleNextDay() {
    _nextDayTimer?.cancel();
    // ponytail: midnight only advances while DiaryPage is mounted, and resume
    // covers the rest. Move this timer into a shell-level lifecycle widget if
    // other tabs need today to change at midnight.
    _nextDayTimer = Timer(
      ref.read(diaryTodayProvider.notifier).untilNextDay(),
      _moveToToday,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedDay = ref.watch(
      diaryCalendarControllerProvider.select((state) => state.selectedDay),
    );
    final hasDashboardData = ref.watch(
      diaryDayDashboardControllerProvider(selectedDay)
          .select((state) => state.data != null),
    );
    if (hasDashboardData) {
      _queueProviderWarmup();
    }

    return DiaryIntroHost(
      isReady: hasDashboardData,
      child: ColoredBox(
        key: DiaryPage.pageKey,
        color: colors.surface,
        child: Column(
          children: [
            if (widget.includeHomeShellChrome) const DiaryHomeShellTopChrome(),
            Expanded(child: _dayPager),
          ],
        ),
      ),
    );
  }

  void _queueProviderWarmup() {
    if (_didQueueProviderWarmup) {
      return;
    }
    _didQueueProviderWarmup = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _startProviderWarmup();
    });
  }

  void _startProviderWarmup() {
    _providerWarmupSubscription ??= ref.listenManual<void>(
      diaryProviderWarmupProvider,
      _keepDiaryProviderWarm,
      fireImmediately: true,
    );
  }

  void _keepDiaryProviderWarm<T>(T? previous, T next) {}
}
