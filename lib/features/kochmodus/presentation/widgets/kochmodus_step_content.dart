import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/domain/cook_duration.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_timer_names.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portions_hint.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_sentence.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One step of the guide: its sentence with the hint on other portions above
/// it, the tiles of its lines, each time it names as a button that starts a
/// timer (a span asks which end) with the hint when timers may not ring
/// ([KochmodusTimerHint]), the lines that came in while cooking, and at the
/// bottom "Danach: …" with what comes next.
class KochmodusStepContent extends StatelessWidget {
  /// Creates the content of the step [index] of [view].
  const new({
    required this.target,
    required this.view,
    required this.index,
    super.key,
  });

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// The instruction shown.
  final int index;

  // The next instruction, or after the last one what the cooking ends with.
  String _then(AppLocalizations l10n) => index + 1 < view.guide.length
      ? l10n.kochmodusStepThen(view.guide[index + 1].text)
      : view.counted
      ? l10n.kochmodusStepThenPortion
      : l10n.kochmodusStepThenWeighPortion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
    final step = view.guide[index];
    final sentenceStyle =
        (step.text.length > AppGraphit.longSentenceLength
                ? textTheme.titleLarge?.copyWith(
                    fontSize: AppGraphit.longSentenceSize,
                    height: AppGraphit.longSentenceLineHeight,
                  )
                : textTheme.headlineSmall)
            ?.copyWith(color: colors.ink);
    final run = view.run;
    // The text of a step keeps the recipe's amounts.
    final portionsHint =
        run.portions != view.textPortions &&
        (step.uses.isNotEmpty || cookHasNumberBesidesDurations(step.text));
    String timerName(int at) => kochmodusStepTimerName(
      l10n,
      step: index + 1,
      number: at + 1,
      times: step.timerSteps.length,
    );
    // Not lazy slivers: "Danach: …" stands at the bottom of the page, right
    // above the buttons, and after the step when that fills the page.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                // Little room above: the switch leaves some already.
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (portionsHint) ...[
                      KochmodusPortionsHint(
                        key: KochmodusGuideStep.portionsHintKey,
                        basePortions: view.textPortions,
                        withTiles: step.uses.isNotEmpty,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                    KochmodusStepSentence(
                      key: KochmodusGuideStep.sentenceKey,
                      text: step.text,
                      style: sentenceStyle,
                    ),
                    if (step.uses.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xl),
                      KochmodusStepTiles(target: target, lines: step.uses),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final (at, choices) in step.timerSteps.indexed)
                          FilledButton.icon(
                            key: KochmodusGuideStep.timerKey(at),
                            onPressed: () => unawaited(
                              KochmodusActionFlow.startTimer(
                                context,
                                target,
                                name: timerName(at),
                                choices: choices,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.ink,
                              foregroundColor: colors.paper,
                            ),
                            icon: const Icon(Icons.timer_rounded),
                            label: Text(
                              l10n.kochmodusTimerStart(
                                KochmodusTimerSheet.choicesText(l10n, choices),
                              ),
                            ),
                          ),
                        OutlinedButton.icon(
                          key: KochmodusGuideStep.freeTimerKey,
                          onPressed: () => unawaited(
                            KochmodusActionFlow.startFreeTimer(
                              context,
                              target,
                              view,
                            ),
                          ),
                          icon: const Icon(Icons.timer_rounded),
                          label: Text(l10n.kochmodusTimerAction),
                        ),
                      ],
                    ),
                    if (step.timerSteps.isNotEmpty) const KochmodusTimerHint(),
                    if (view.newLines.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      // Portion clears up only the lines that are still open.
                      Text(
                        view.newLines.any((line) => line.settlement is LineOpen)
                            ? l10n.kochmodusGuideAdded
                            : l10n.kochmodusGuideAddedSettled,
                        style: muted,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final line in view.newLines)
                            InputChip(
                              key: ValueKey<String>(line.id),
                              label: Text(line.text),
                              deleteButtonTooltipMessage:
                                  l10n.kochmodusRemoveLine,
                              deleteIcon: Icon(
                                Icons.close_rounded,
                                key: KochmodusGuideStep.removeKey(line.id),
                              ),
                              onDeleted: () => unawaited(
                                KochmodusActionFlow.run(
                                  context,
                                  target,
                                  (controller) =>
                                      controller.removeLine(line.id),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: AppInsets.page,
                child: Text(
                  _then(l10n),
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
