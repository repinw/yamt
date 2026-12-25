import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/macro_amount_text.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_meals.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_keep_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_version_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The end screen after "In den Vorrat legen": per meal of
/// [KochmodusView.finished] the grams that go into each portion, large, the
/// count with the kcal of one and its fat, carbs and protein, and that it lies
/// in the Vorrat now, under them the card "Als Fassung merken?" when this
/// cooking has one; below "Jetzt essen", which opens the first meal's page
/// in the Vorrat, and "Zum Kochbuch".
///
/// Both leave the cooking page with a go; nothing waits for the push that
/// opened it.
class KochmodusDoneView extends ConsumerWidget {
  /// Creates the step of [view] for the cooking of [target].
  const new({required this.target, required this.view, super.key});

  /// Key of "Jetzt essen".
  static const eatKey = ValueKey<String>('kochmodus-done-eat');

  /// Key of "Zum Kochbuch".
  static const cookbookKey = ValueKey<String>('kochmodus-done-cookbook');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final keep = ref.watch(kochmodusKeepControllerProvider(target));
    final finished = view.finished;
    if (finished == null) return const SizedBox.shrink();
    final first = finished.meals.firstOrNull;
    final potOf = {
      for (final meal in view.portion.meals)
        cookMealId(view.run, meal.potId): meal.potId,
    };
    final unknownNote = kochmodusUnknownNote(
      l10n,
      view,
      kcal: finished.meals.map((meal) => meal.perServing?.kcal ?? 0).sum,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: AppInsets.pageLarge,
              child: Column(
                spacing: AppSpacing.xxl,
                children: [
                  for (final meal in finished.meals)
                    _DoneMeal(
                      meal: meal,
                      // As the table of "Fertig gekocht".
                      approximate: kochmodusMealIsApproximate(
                        view,
                        potOf[meal.id],
                      ),
                    ),
                  if (unknownNote != null)
                    Text(
                      unknownNote,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(color: colors.muted),
                    ),
                  if (finished.inCookbook)
                    Text(
                      l10n.kochmodusDoneInCookbook,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(color: colors.muted),
                    ),
                  if (keep != null)
                    KochmodusVersionCard(target: target, keep: keep),
                ],
              ),
            ),
          ),
        ),
        KochmodusStepFoot(
          children: [
            if (first != null)
              FilledButton(
                key: eatKey,
                onPressed: () =>
                    context.go(AppRoutes.homeInventoryMealPath(first.id)),
                style: KochmodusStepFoot.mainButtonStyle(context),
                child: Text(l10n.kochmodusDoneEat),
              ),
            OutlinedButton(
              key: cookbookKey,
              onPressed: () => context.go(AppRoutes.homeInventoryTemplates),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppGraphit.buttonHeight),
              ),
              child: Text(l10n.kochmodusBackToCookbook),
            ),
          ],
        ),
      ],
    );
  }
}

// One meal of the run, centered: "In jede Portion kommen" and the grams when
// it has a weight, "4 Portionen · je 488 kcal" with the macros when it has
// nutrition, and "… liegt jetzt im Vorrat.".
class _DoneMeal extends StatelessWidget {
  const new({required this.meal, required this.approximate});

  final KochmodusDoneMeal meal;
  // Whether the energy is an estimate ("≈").
  final bool approximate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final muted = textTheme.bodyLarge?.copyWith(color: colors.muted);
    final (count, name) = (meal.count, meal.name);
    final pieces = meal.serving == KochmodusServing.piece;
    final serving = meal.perServing;
    String kcalText(int kcal) => approximate
        ? l10n.eatPageApprox(number.format(kcal))
        : number.format(kcal);
    return Column(
      spacing: AppSpacing.xs,
      children: [
        if (meal.grams case final grams?) ...[
          Text(
            count == 1
                ? l10n.kochmodusDoneInOnePortion
                : l10n.kochmodusDoneInEachPortion,
            textAlign: TextAlign.center,
            style: muted,
          ),
          // Set on one line, so the number never splits from its unit; very
          // large text shrinks.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _weightText(l10n, number, grams),
              style: context
                  .graphitNumberOn(textTheme.displayLarge)
                  ?.copyWith(color: colors.ink),
            ),
          ),
        ],
        if (serving != null) ...[
          Text(
            pieces
                ? l10n.kochmodusDonePiecesKcal(count, kcalText(serving.kcal))
                : l10n.kochmodusDonePortionsKcal(count, kcalText(serving.kcal)),
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(color: colors.ink),
          ),
          _Macros(serving: serving, number: number),
        ],
        Text(
          switch (meal.serving) {
            KochmodusServing.piece => l10n.kochmodusDonePieces(count, name),
            // Without nutrition the count stands nowhere else.
            KochmodusServing.portion when serving == null =>
              l10n.kochmodusDonePortions(count, name),
            KochmodusServing.portion => l10n.kochmodusDoneMealInStock(name),
          },
          textAlign: TextAlign.center,
          style: muted,
        ),
      ],
    );
  }

  String _weightText(
    AppLocalizations l10n,
    NumberFormat number,
    ({int grams, bool estimated}) weight,
  ) {
    final text = l10n.cookAmountGrams(number.format(weight.grams));
    return weight.estimated ? l10n.kochmodusTileEstimate(text) : text;
  }
}

// Fat, carbs and protein of one serving, the grams in the macro colors. The
// carbs are written out where all three still fit on one line.
class _Macros extends StatelessWidget {
  const new({required this.serving, required this.number});

  final KochmodusPortionNutrition serving;
  final NumberFormat number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final tones = MacroGrams.textColors(context);
    final muted = textTheme.bodyMedium?.copyWith(
      color: FoodLabelColors.of(context).muted,
    );
    final amountStyle = context.graphitNumberOn(textTheme.titleMedium);
    String amount(int grams) => l10n.cookAmountGrams(number.format(grams));
    List<({String text, String amount, Color color})> macros(
      String Function(String) carbs,
    ) => [
      for (final (grams, label, color) in [
        (serving.fat, l10n.macroFatGrams, tones.fat),
        (serving.carbs, carbs, tones.carbs),
        (serving.protein, l10n.macroProteinGrams, tones.protein),
      ])
        (
          text: label(number.format(grams)),
          amount: amount(grams),
          color: color,
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final long = macros(l10n.macroCarbsGramsLong);
        var width = AppSpacing.md * (long.length - 1);
        for (final macro in long) {
          width += measureLineWidth(
            context,
            TextSpan(
              style: muted,
              children: [
                TextSpan(text: macro.amount, style: amountStyle),
                TextSpan(text: macro.text.substring(macro.amount.length)),
              ],
            ),
          );
        }
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            for (final macro
                in width <= constraints.maxWidth
                    ? long
                    : macros(l10n.macroCarbsGrams))
              MacroAmountText(
                text: macro.text,
                amount: macro.amount,
                color: macro.color,
                style: muted,
              ),
          ],
        );
      },
    );
  }
}
