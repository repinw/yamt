import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/cook_timer_alarm_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_async_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ready_card.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Was hast du da?" of a recipe, between its recipe page and the cooking
/// page: each line from the Vorrat, onto the shopping list, or left out. The
/// cook comes back after the shopping as often as needed; once every line is
/// settled, "Kochen" replaces it with the cooking page.
class KochmodusAssignPage extends ConsumerStatefulWidget {
  /// Assigns the recipe [recipeId] for [portions] portions, the recipe's own
  /// when `null`; goes on with the household's run of it when there is one.
  /// With [line], the card asks that recipe line first. A new cooking starts
  /// with the Fassung [versionId], with the Original for `null`.
  const new({
    required this.recipeId,
    this.portions,
    this.line,
    this.versionId,
    super.key,
  });

  /// Key of "Zutat hinzufügen", under the list.
  static const ValueKey<String> addLineKey = KochmodusAssignStep.addLineKey;

  /// The recipe.
  final String recipeId;

  /// The portions asked for.
  final int? portions;

  /// The index of the recipe line the card asks first; `null` for the first
  /// line still to answer.
  final int? line;

  /// The id of the Fassung the recipe page shows.
  final String? versionId;

  @override
  ConsumerState<KochmodusAssignPage> createState() =>
      _KochmodusAssignPageState();
}

class _KochmodusAssignPageState extends ConsumerState<KochmodusAssignPage> {
  late final KochmodusTarget _target = KochmodusTarget.recipe(
    recipeId: widget.recipeId,
    portions: widget.portions,
    versionId: widget.versionId,
  );

  @override
  void initState() {
    super.initState();
    // Once, after the first frame, so a failure can show its snack bar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Cooking starts here: the timers' permissions come first.
      unawaited(
        ref.read(cookTimerAlarmControllerProvider.notifier).askPermissions(),
      );
      unawaited(
        KochmodusActionFlow.run(
          context,
          _target,
          (controller) => controller.open(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FoodLabelColors.of(context).paper,
    body: SafeArea(
      bottom: false,
      child: KochmodusAsyncView(
        target: _target,
        data: (view) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopBar(target: _target, view: view),
            Expanded(
              child: KochmodusAssignStep(
                target: _target,
                view: view,
                firstLineId: switch (widget.line) {
                  final index? => cookRecipeLineId(index),
                  null => null,
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Back, the recipe's name, "Pause", and the menu with "Verwerfen" once the
/// run is stored. With larger text the name stands below, across the page, so
/// no word of it breaks.
class _TopBar extends StatelessWidget {
  const new({required this.target, required this.view});

  final KochmodusTarget target;
  final KochmodusView view;

  // Closes the page; the run keeps its reservations.
  void _pause(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = view.run.reservations.isEmpty
        ? l10n.kochmodusPausedState
        : l10n.kochmodusAssignLaterDone;
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger.showAppSnackBar(message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final discardable = view.saved && !view.busy;
    final largeText = isLargeText(context);
    final name = Text(
      view.run.name,
      style: Theme.of(context).textTheme.titleMedium,
    );
    final pause = TextButton(
      key: KochmodusReadyCard.laterKey,
      onPressed: () => _pause(context),
      child: Text(l10n.kochmodusTopPauseAction),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: largeText
                    ? Align(
                        alignment: AlignmentDirectional.centerEnd,
                        heightFactor: 1,
                        child: pause,
                      )
                    : name,
              ),
              if (!largeText) pause,
              if (discardable)
                KochmodusDiscardMenu(
                  onDiscard: () =>
                      unawaited(KochmodusActionFlow.discard(context, target)),
                ),
            ],
          ),
          if (largeText)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: name,
            ),
        ],
      ),
    );
  }
}
