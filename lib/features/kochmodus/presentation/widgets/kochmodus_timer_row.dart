import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_timer_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/l10n/app_localizations.dart';

// The seconds of a rest time show two digits, such as "4:05".
const _secondDigits = 2;

/// One timer as a flat row of the timer card: the rest time, the name beside
/// it, then "+1 Min" and "Stopp". The row of a timer that rang is in the
/// accent color, with "Zeit ist um" and "Fertig".
class KochmodusTimerRow extends StatelessWidget {
  /// Creates the row of [timer] with [left] to go.
  const new({
    required this.target,
    required this.timer,
    required this.left,
    required this.stacked,
    required this.extendKey,
    required this.stopKey,
    super.key,
  });

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The timer.
  final CookTimer timer;

  /// The rest time, not above zero once the timer rang.
  final Duration left;

  /// Whether the buttons stand under the time, as at a large text. Without
  /// it they still do where one line is too short for them.
  final bool stacked;

  /// The key of "+1 Min".
  final Key extendKey;

  /// The key of "Stopp" or "Fertig".
  final Key stopKey;

  /// The height of a row down to the end of its time, and of the whole row
  /// with the buttons beside the time, for the card to cut no digits.
  static ({double time, double beside}) heightsOf(
    BuildContext context, {
    required bool stacked,
    required bool done,
  }) {
    final time = measureTextHeight(
      context,
      '0',
      _timeStyle(context, done: done),
    );
    final padding = _padding(stacked: stacked).top;
    return (
      time: padding + time,
      beside: padding * 2 + math.max(kMinInteractiveDimension, time),
    );
  }

  static EdgeInsets _padding({required bool stacked}) => EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: stacked ? AppSpacing.xs : AppSpacing.xxs,
  );

  static TextStyle? _timeStyle(BuildContext context, {required bool done}) {
    final textTheme = Theme.of(context).textTheme;
    return context.graphitNumberOn(
      done ? textTheme.titleMedium : textTheme.titleLarge,
    );
  }

  // Whether the buttons fit beside the time, with the time on one line and no
  // word of the name broken; long words or a narrow screen may not let them.
  bool _fitsBeside(
    BuildContext context,
    double width, {
    required String time,
    required List<String> labels,
    required bool done,
  }) {
    final textTheme = Theme.of(context).textTheme;
    var needed = [
      measureTextWidth(context, time, _timeStyle(context, done: done)),
      for (final word in timer.label.split(' '))
        measureTextWidth(context, word, textTheme.bodyMedium),
    ].reduce(math.max);
    for (final label in labels) {
      final button =
          measureTextWidth(context, label, textTheme.labelLarge) +
          AppSpacing.xs * 2;
      needed += AppSpacing.xs + math.max(kMinInteractiveDimension, button);
    }
    return needed <= width;
  }

  void _act(
    BuildContext context,
    Future<bool> Function(KochmodusTimerController timers) action,
  ) => unawaited(
    KochmodusActionFlow.run(
      context,
      target,
      (_) => action(
        ProviderScope.containerOf(
          context,
          listen: false,
        ).read(kochmodusTimerControllerProvider(target).notifier),
      ),
    ),
  );

  // Lower than other buttons, with a touch area that stays high. The colors
  // switch at once when the timer rings: a fade would show grey words on the
  // accent color.
  ButtonStyle _buttonStyle({Color? background, Color? foreground}) =>
      FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size.square(AppGraphit.chipHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ).copyWith(animationDuration: Duration.zero);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final done = left <= Duration.zero;
    final ink = done ? colors.onAccent : colors.ink;
    // The word on "Fertig", which is filled in the color of the ink on the
    // accent: the light ink on a dark fill, else the dark one.
    final onDoneButton =
        ThemeData.estimateBrightnessForColor(colors.onAccent) == Brightness.dark
        ? FoodLabelColors.dark.ink
        : FoodLabelColors.light.ink;
    final seconds = left.inSeconds;
    final time = done
        ? l10n.kochmodusTimerRungTitle
        : l10n.kochmodusTimerLeft(
            seconds ~/ Duration.secondsPerMinute,
            (seconds % Duration.secondsPerMinute).toString().padLeft(
              _secondDigits,
              '0',
            ),
          );
    final stop = done ? l10n.kochmodusTimerDoneAction : l10n.kochmodusTimerStop;
    // The name goes under the time where one line is too short.
    final head = Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          time,
          style: _timeStyle(context, done: done)?.copyWith(color: ink),
        ),
        Text(
          timer.label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: done ? ink : colors.muted),
        ),
      ],
    );
    final quiet = _buttonStyle(
      background: done
          ? colors.onAccent.withValues(alpha: AppOpacities.strongTint)
          : null,
      foreground: done ? ink : null,
    );
    final buttons = [
      FilledButton.tonal(
        key: extendKey,
        onPressed: () =>
            _act(context, (timers) => timers.extendTimer(timer.id)),
        style: quiet,
        child: Text(l10n.kochmodusTimerExtend),
      ),
      FilledButton.tonal(
        key: stopKey,
        onPressed: () => _act(context, (timers) => timers.stopTimer(timer.id)),
        // "Fertig" is dark on the accent color.
        style: done
            ? _buttonStyle(
                background: colors.onAccent,
                foreground: onDoneButton,
              )
            : quiet,
        child: Text(stop),
      ),
    ];
    final row = Padding(
      padding: _padding(stacked: stacked),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            !stacked &&
                _fitsBeside(
                  context,
                  constraints.maxWidth,
                  time: time,
                  labels: [l10n.kochmodusTimerExtend, stop],
                  done: done,
                )
            ? Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(child: head),
                  ...buttons,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  head,
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: buttons,
                  ),
                ],
              ),
      ),
    );
    return done ? ColoredBox(color: colors.accent, child: row) : row;
  }
}
