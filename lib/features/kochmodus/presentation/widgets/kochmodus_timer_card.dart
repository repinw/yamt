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

/// One timer as a card: the rest time large with its name under it, "+1 Min"
/// and "Stopp" beside them. A timer that rang is the same card in the accent
/// color, with "Zeit ist um" and "Fertig".
class KochmodusTimerCard extends StatelessWidget {
  /// Creates the card of [timer] with [left] to go.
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

  /// Whether the buttons stand under the time, as at a large text.
  final bool stacked;

  /// The key of "+1 Min".
  final Key extendKey;

  /// The key of "Stopp" or "Fertig".
  final Key stopKey;

  /// The height of a card down to the end of its time, and of the whole card,
  /// for the bar to cut no digits. A long name or a narrow screen can make a
  /// card higher.
  static ({double time, double all}) heightsOf(
    BuildContext context, {
    required bool stacked,
    required bool done,
  }) {
    double line(TextStyle? style) => measureTextHeight(context, '0', style);
    final time = line(_timeStyle(context, done: done));
    final texts = time + line(Theme.of(context).textTheme.bodyMedium);
    const button = AppGraphit.buttonHeight;
    final content = stacked
        ? texts + AppSpacing.xs + button
        : math.max(texts, button);
    return (time: AppSpacing.md + time, all: AppSpacing.md * 2 + content);
  }

  static TextStyle? _timeStyle(BuildContext context, {required bool done}) {
    final textTheme = Theme.of(context).textTheme;
    return context.graphitNumberOn(
      done ? textTheme.titleLarge : textTheme.headlineLarge,
    );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final done = left <= Duration.zero;
    final ink = done ? colors.onAccent : colors.ink;
    // The word on "Fertig", which is filled in the color of the ink on the
    // accent: the light ink on a dark fill, else the dark one.
    final onDoneButton =
        ThemeData.estimateBrightnessForColor(colors.onAccent) == Brightness.dark
        ? FoodLabelColors.dark.ink
        : FoodLabelColors.light.ink;
    final seconds = left.inSeconds;
    final time = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          done
              ? l10n.kochmodusTimerRungTitle
              : l10n.kochmodusTimerLeft(
                  seconds ~/ Duration.secondsPerMinute,
                  (seconds % Duration.secondsPerMinute).toString().padLeft(
                    _secondDigits,
                    '0',
                  ),
                ),
          style: _timeStyle(context, done: done)?.copyWith(color: ink),
        ),
        Text(
          timer.label,
          style: textTheme.bodyMedium?.copyWith(
            color: done ? ink : colors.muted,
          ),
        ),
      ],
    );
    const size = Size.square(AppGraphit.buttonHeight);
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.md);
    final quiet = FilledButton.styleFrom(
      backgroundColor: done
          ? colors.onAccent.withValues(alpha: AppOpacities.strongTint)
          : null,
      foregroundColor: done ? ink : null,
      minimumSize: size,
      padding: padding,
    );
    final buttons = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        FilledButton.tonal(
          key: extendKey,
          onPressed: () =>
              _act(context, (timers) => timers.extendTimer(timer.id)),
          style: quiet,
          child: Text(l10n.kochmodusTimerExtend),
        ),
        FilledButton.tonal(
          key: stopKey,
          onPressed: () =>
              _act(context, (timers) => timers.stopTimer(timer.id)),
          // "Fertig" is dark on the accent color.
          style: done
              ? FilledButton.styleFrom(
                  backgroundColor: colors.onAccent,
                  foregroundColor: onDoneButton,
                  minimumSize: size,
                  padding: padding,
                )
              : quiet,
          child: Text(
            done ? l10n.kochmodusTimerDoneAction : l10n.kochmodusTimerStop,
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: done ? colors.accent : colors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: done ? colors.accent : colors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [time, buttons],
              )
            // The buttons go under the time where one line is too short.
            : Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [time, buttons],
              ),
      ),
    );
  }
}
