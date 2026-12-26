import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Zutaten" of a step: every line of the cooking with its amount and name,
/// under it its state and the steps that use it, and "Wiegen" while its weight
/// is estimated or missing, or "Doch dazugeben" while it is left out. Under the
/// last line "Timer" starts a free timer, as on the cooking list. The first row
/// "Zutat dazu" opens the typing.
class KochmodusStepLines extends StatelessWidget {
  /// Creates the list of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.onAdd,
    super.key,
  });

  /// Key of "Zutat dazu".
  static const addLineKey = ValueKey<String>('kochmodus-list-add-line');

  /// Key of "Doch dazugeben" of the line [lineId].
  static ValueKey<String> addBackKey(String lineId) =>
      ValueKey<String>('kochmodus-list-add-back-$lineId');

  /// Key of "Wiegen" of the line [lineId].
  static ValueKey<String> weighKey(String lineId) =>
      ValueKey<String>('kochmodus-list-weigh-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// Opens the typing of "Zutat dazu".
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: AppInsets.page,
    itemCount: view.lines.length + 2,
    itemBuilder: (_, at) {
      if (at == 0) {
        return _AddRow(onTap: onAdd);
      }
      if (at > view.lines.length) {
        return _TimerButton(target: target, view: view);
      }
      final line = view.lines[at - 1];
      return _LineRow(
        key: ValueKey<String>(line.id),
        target: target,
        line: line,
        steps: [
          for (final (index, step) in view.guide.indexed)
            if (step.uses.any((used) => used.id == line.id)) index + 1,
        ],
      );
    },
  );
}

class _AddRow extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: AppSizes.dividerThickness,
          thickness: AppSizes.dividerThickness,
          color: colors.rule,
        ),
        MergeSemantics(
          child: Semantics(
            button: true,
            child: AppInkWell(
              key: KochmodusStepLines.addLineKey,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    SizedBox.square(
                      dimension: AppGraphit.rowTile,
                      child: AppImageSurface(
                        child: Icon(Icons.add_rounded, color: colors.ink),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.kochmodusAddLine,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TimerButton extends StatelessWidget {
  const new({required this.target, required this.view});

  final KochmodusTarget target;
  final KochmodusView view;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        key: KochmodusCookList.timerKey,
        onPressed: () => unawaited(
          KochmodusActionFlow.startFreeTimer(context, target, view),
        ),
        icon: const Icon(Icons.timer_rounded),
        label: Text(AppLocalizations.of(context)!.kochmodusTimerAction),
      ),
    ),
  );
}

class _LineRow extends StatelessWidget {
  const new({
    required this.target,
    required this.line,
    required this.steps,
    super.key,
  });

  final KochmodusTarget target;
  final KochmodusLineView line;
  final List<int> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final texts = kochmodusTileTexts(l10n, line);
    final state = [
      ?texts.weight,
      // "wiegen" is the button beside the row.
      if (texts.state != l10n.kochmodusTileWeighState) ?texts.state,
      if (steps.isNotEmpty) l10n.kochmodusLineSteps(steps.join(', ')),
    ];
    final weighable =
        !line.notCounted &&
        !line.entryMissing &&
        !line.needsOtherFood &&
        (line.weight is CookWeightEstimated ||
            line.weight is CookWeightMissing);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: AppSizes.dividerThickness,
          thickness: AppSizes.dividerThickness,
          color: colors.rule,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              KochmodusLinePicture(line: line),
              Expanded(
                // The button goes under the text where both do not fit.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          texts.title,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.ink,
                          ),
                        ),
                        if (state.isNotEmpty)
                          Text(
                            state.reduce(l10n.kochmodusCookLineSub),
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                      ],
                    ),
                    if (weighable)
                      OutlinedButton(
                        key: KochmodusStepLines.weighKey(line.id),
                        onPressed: () => unawaited(
                          KochmodusActionFlow.weigh(context, target, line),
                        ),
                        child: Text(l10n.kochmodusWeigh),
                      ),
                    if (line.leftOut)
                      OutlinedButton(
                        key: KochmodusStepLines.addBackKey(line.id),
                        onPressed: () => unawaited(
                          KochmodusActionFlow.addBack(context, target, line),
                        ),
                        child: Text(l10n.kochmodusWeighAddBackAction),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
