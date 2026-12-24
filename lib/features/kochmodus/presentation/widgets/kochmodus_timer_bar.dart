import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_card.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

// The rest times show seconds.
const _tick = Duration(seconds: 1);

/// Above this text scale the Kochmodus makes room for large text: rows such
/// as the voice bar show icons, step tiles stand two in a row, and the
/// buttons of a timer stand under its time.
const kochmodusLargeText = 1.3;

/// The running timers, the soonest first, one card each
/// ([KochmodusTimerCard]). The phone buzzes once when a timer ends. The
/// soonest card stays; more cards than fit scroll below it.
class KochmodusTimerBar extends ConsumerStatefulWidget {
  /// Creates the bar of [timers] for the cooking of [target].
  const new({required this.target, required this.timers, super.key});

  /// Key of "+1 Min" of the timer [timerId].
  static ValueKey<String> extendKey(String timerId) =>
      ValueKey<String>('kochmodus-timer-extend-$timerId');

  /// Key of "Stopp", or "Fertig" once it rang, of the timer [timerId].
  static ValueKey<String> stopKey(String timerId) =>
      ValueKey<String>('kochmodus-timer-stop-$timerId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The running timers, the soonest first.
  final List<CookTimer> timers;

  @override
  ConsumerState<KochmodusTimerBar> createState() => _KochmodusTimerBarState();
}

class _KochmodusTimerBarState extends ConsumerState<KochmodusTimerBar> {
  late DateTime _now;
  Timer? _ticker;
  // The timers that buzzed already, or had rung before the bar showed
  // them: only a timer that ends while the bar shows it buzzes.
  final Set<String> _rang = {};

  @override
  void initState() {
    super.initState();
    _now = ref.read(clockProvider)();
    _rang.addAll(_endedIds(widget.timers));
    _sync();
  }

  @override
  void didUpdateWidget(KochmodusTimerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _now = ref.read(clockProvider)();
    // "+1 Min" on a timer that rang lets it buzz again when it ends.
    _rang
      ..removeWhere(
        (id) => widget.timers.any(
          (timer) => timer.id == id && timer.endsAt.isAfter(_now),
        ),
      )
      // A timer that reaches the bar after it rang, such as from a sync.
      ..addAll(
        _endedIds(
          widget.timers.where(
            (timer) => oldWidget.timers.every((old) => old.id != timer.id),
          ),
        ),
      );
    _sync();
  }

  Iterable<String> _endedIds(Iterable<CookTimer> timers) => [
    for (final timer in timers)
      if (!timer.endsAt.isAfter(_now)) timer.id,
  ];

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Ticks only while a timer runs.
  void _sync() {
    if (widget.timers.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    if (!mounted) return;
    setState(() => _now = ref.read(clockProvider)());
    for (final timer in widget.timers) {
      if (!timer.endsAt.isAfter(_now) && _rang.add(timer.id)) {
        AppHapticFeedback.heavyImpact();
      }
    }
  }

  // The height of the cards below the first before they scroll, so the list
  // or the guide above keeps its room: one more card and the top of the next;
  // at a large text only the time of the next, so no digits are cut.
  double _restHeight({required bool stacked}) {
    final card = KochmodusTimerCard.heightsOf(
      context,
      stacked: stacked,
      done: !widget.timers[1].endsAt.isAfter(_now),
    );
    return stacked ? card.time : card.all + AppSpacing.xs + AppSpacing.md;
  }

  @override
  Widget build(BuildContext context) {
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) > kochmodusLargeText;
    final cards = [
      for (final timer in widget.timers)
        KochmodusTimerCard(
          key: ValueKey<String>(timer.id),
          target: widget.target,
          timer: timer,
          left: timer.endsAt.difference(_now),
          stacked: stacked,
          extendKey: KochmodusTimerBar.extendKey(timer.id),
          stopKey: KochmodusTimerBar.stopKey(timer.id),
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        // The soonest timer always shows whole.
        ...cards.take(1),
        if (cards.length > 1)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: _restHeight(stacked: stacked),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: cards.sublist(1),
              ),
            ),
          ),
      ],
    );
  }
}
