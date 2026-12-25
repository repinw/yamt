import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The card of "Vorbereiten" once nothing is left to answer. With lines
/// on the shopping list: "Fast alles da", how many, and "Erst einkaufen",
/// which pauses and goes back to the recipe page, whose snack bar opens the
/// shopping list. Else "Alles bereit" with the energy, fat, carbohydrates and
/// protein of one portion when they are known ("≈" while a line's weight is
/// only estimated, `KochmodusView.estimated`; a note while a "nicht gewogen"
/// line's value is unknown) and for how many portions, "Mit
/// Anleitung" when the recipe has instructions, and "Kochen", which goes on to
/// the cooking page.
class KochmodusReadyCard extends StatelessWidget {
  /// Creates the card of [view] for the cooking of [target].
  const new({required this.target, required this.view, super.key});

  /// Key of "Mit Anleitung".
  static const guideKey = ValueKey<String>('kochmodus-assign-guide');

  /// Key of "Pause" in the top bar.
  static const laterKey = ValueKey<String>('kochmodus-assign-later');

  /// Key of "Kochen" or "Erst einkaufen".
  static const mainKey = ValueKey<String>('kochmodus-assign-main');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  Future<void> _pause(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final paused = await KochmodusActionFlow.run(
      context,
      target,
      (controller) => controller.pauseForShopping(),
      failed: l10n.kochmodusPauseFailed,
    );
    if (!paused || !context.mounted) return;
    context.pop();
    if (messenger.mounted) {
      messenger.showAppSnackBar(
        l10n.kochmodusPausedForShopping,
        action: (
          label: l10n.kochmodusShoppingListAction,
          onPressed: () => unawaited(router.push(AppRoutes.homeShopping)),
        ),
      );
    }
  }

  // The cooking page replaces this page and opens on "Mise en place".
  Future<void> _cook(BuildContext context) async {
    final cooking = await KochmodusActionFlow.run(
      context,
      target,
      (controller) => controller.toPots(),
    );
    if (!cooking || !context.mounted) return;
    context.pushReplacement(AppRoutes.homeCookRunPath(view.run.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final toBuy = view.shopping.length;
    final buying = toBuy > 0;
    final portion = view.perPortion;
    final unknown = view.hasUnknownValue;
    final unknownNote = kochmodusUnknownNote(l10n, view, kcal: portion?.kcal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          buying
              ? l10n.kochmodusAssignAlmostTitle
              : l10n.kochmodusAssignSettledTitle,
          style: textTheme.headlineMedium?.copyWith(color: colors.ink),
        ),
        if (buying || portion == null)
          Text(
            buying
                ? l10n.kochmodusAssignToBuy(toBuy)
                : l10n.kochmodusAssignReadyText(view.run.portions),
            style: textTheme.bodyLarge?.copyWith(color: colors.muted),
          )
        else ...[
          _PortionValues(
            portion: portion,
            estimated: view.estimated.isNotEmpty || unknown,
          ),
          Text(
            l10n.kochmodusReadyPerPortion(view.run.portions),
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
        if (!buying && unknownNote != null)
          Text(
            unknownNote,
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
        if (!buying && view.guideVisible)
          AppSwitchListTile(
            key: guideKey,
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.kochmodusAssignWithGuide),
            subtitle: Text(l10n.kochmodusAssignWithGuideSub),
            value: view.run.withGuide,
            onChanged: (on) => unawaited(
              KochmodusActionFlow.run(
                context,
                target,
                (controller) => controller.setGuide(on: on),
              ),
            ),
          ),
        FilledButton(
          key: mainKey,
          onPressed: view.busy
              ? null
              : () => unawaited(buying ? _pause(context) : _cook(context)),
          style: KochmodusCardAnswers.mainStyle(context),
          child: Text(
            buying ? l10n.kochmodusAssignPause : l10n.kochmodusAssignCook,
          ),
        ),
      ],
    );
  }
}

// "598 kcal F 25 g KH 62 g E 34 g" of one portion, the grams in their fixed
// colours; a value never splits from its letter.
class _PortionValues extends StatelessWidget {
  const new({required this.portion, required this.estimated});

  final KochmodusPortionNutrition portion;
  final bool estimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tones = MacroGrams.textColors(context);
    final kcal = l10n.commonKcalValue(portion.kcal);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: keepTogether(estimated ? l10n.eatPageApprox(kcal) : kcal),
            style: textTheme.titleLarge?.copyWith(color: colors.ink),
          ),
          for (final (letter, grams, tone) in [
            (l10n.caloriesFatShortLetter, portion.fat, tones.fat),
            (l10n.macroGramsCarbsShort, portion.carbs, tones.carbs),
            (l10n.caloriesProteinShortLetter, portion.protein, tones.protein),
          ]) ...[
            const TextSpan(text: '  '),
            TextSpan(text: '$letter$noBreakSpace'),
            TextSpan(
              text: keepTogether(l10n.cookAmountGrams('$grams')),
              style: context.graphitRegularNumberOn(
                textTheme.titleMedium?.copyWith(color: tone),
              ),
            ),
          ],
        ],
      ),
      style: textTheme.titleMedium?.copyWith(color: colors.muted),
    );
  }
}
