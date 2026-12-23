import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_to_weigh.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Kochen" without the guide: the lines still to weigh, then every line
/// with what it brings into the pot,
/// ignored ones dimmed, new ones dashed with "Entfernen"; "Wiegen" where
/// the weight is estimated or missing. Below: timers, voice, "Zurück" to the
/// utensils and "Fertig · Portionieren".
class KochmodusCookList extends StatelessWidget {
  /// Creates the list of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.onGo,
    super.key,
  });

  /// Key of "Fertig · Portionieren".
  static const portionKey = ValueKey<String>('kochmodus-cook-portion');

  /// Key of "Timer".
  static const timerKey = ValueKey<String>('kochmodus-cook-timer');

  /// Key of the button that turns the guide on.
  static const guideKey = ValueKey<String>('kochmodus-cook-guide');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// Opens another place of the bar.
  final ValueChanged<KochmodusPlace> onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = view.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView.builder(
            padding: AppInsets.page,
            itemCount: lines.length + 1,
            itemBuilder: (context, index) => index == 0
                ? _CookHead(target: target, view: view)
                : KochmodusCookRow(
                    key: ValueKey<String>(lines[index - 1].id),
                    target: target,
                    line: lines[index - 1],
                  ),
          ),
        ),
        KochmodusStepFoot(
          children: [
            if (view.timers.isNotEmpty)
              KochmodusTimerBar(target: target, timers: view.timers),
            KochmodusVoiceBar(target: target, view: view),
            KochmodusBackRow(
              onBack: () => onGo(kochmodusUtensilsPlace),
              main: FilledButton(
                key: portionKey,
                onPressed: () => unawaited(
                  KochmodusActionFlow.run(
                    context,
                    target,
                    (controller) => controller.toPortion(),
                  ),
                ),
                style: KochmodusStepFoot.mainButtonStyle(context),
                child: Text(
                  l10n.kochmodusToPortion,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Title, "Timer", the guide switch, the count, the lines still to weigh and
// the empty state.
class _CookHead extends StatelessWidget {
  const new({required this.target, required this.view});

  final KochmodusTarget target;
  final KochmodusView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
    final run = view.run;
    final count = view.lines.length - view.ignored.length;
    final added = view.newLines.length;
    // At a large text scale "Timer" is an icon, so the title keeps its room.
    final large =
        MediaQuery.textScalerOf(context).scale(1) > kochmodusLargeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (run.name.isNotEmpty)
                    Text(
                      l10n.kochmodusRunKicker(run.name, run.portions),
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  Text(
                    l10n.cookStepCooking,
                    style: textTheme.headlineSmall?.copyWith(color: colors.ink),
                  ),
                ],
              ),
            ),
            if (large)
              IconButton(
                key: KochmodusCookList.timerKey,
                tooltip: l10n.kochmodusTimerAction,
                onPressed: () => unawaited(
                  KochmodusActionFlow.startFreeTimer(context, target, view),
                ),
                icon: const Icon(Icons.timer_rounded),
              )
            else
              OutlinedButton.icon(
                key: KochmodusCookList.timerKey,
                onPressed: () => unawaited(
                  KochmodusActionFlow.startFreeTimer(context, target, view),
                ),
                icon: const Icon(Icons.timer_rounded),
                label: Text(l10n.kochmodusTimerAction),
              ),
          ],
        ),
        if (view.guideVisible)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: KochmodusCookList.guideKey,
              onPressed: () => unawaited(
                KochmodusActionFlow.run(
                  context,
                  target,
                  (controller) => controller.setGuide(on: true),
                ),
              ),
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(l10n.kochmodusShowGuide),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            Text(
              added == 0
                  ? l10n.kochmodusCookCount(count)
                  : l10n.kochmodusCookCountAdded(count, added),
              style: muted,
            ),
            Text(l10n.cookingGuideKeepsScreenOn, style: muted),
          ],
        ),
        if (view.toWeigh.isNotEmpty)
          KochmodusToWeigh(target: target, lines: view.toWeigh),
        if (view.lines.isEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.kochmodusCookEmptyTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(color: colors.ink),
          ),
          Text(
            l10n.kochmodusCookEmptyHint,
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
      ],
    );
  }
}
