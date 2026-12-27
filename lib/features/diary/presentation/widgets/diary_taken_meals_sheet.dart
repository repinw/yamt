import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/calories/domain/planned_recipe_cooking.dart';
import 'package:yamt/features/inventory/application/recipe_plan_take_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Width of the amount field: three digits fit, also in big text.
const double _amountWidth = 72;

/// Asks how much was taken of each of [meals], the meals of [cooking] that
/// have something left. Resolves with what was taken, or null when the sheet
/// closes. The sheet saves nothing.
Future<List<TakenMeal>?> showDiaryTakenMealsSheet(
  BuildContext context, {
  required PlannedRecipeCooking cooking,
  required List<PreparedMeal> meals,
}) => showAppSheet<List<TakenMeal>>(
  context,
  builder: (_) => DiaryTakenMealsSheet(cooking: cooking, meals: meals),
);

/// The sheet "Wie viel hast du genommen?".
class DiaryTakenMealsSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({required this.cooking, required this.meals, super.key});

  /// Key of the sheet.
  static const sheetKey = ValueKey<String>('plan-take-sheet');

  /// Key of the values of what is chosen.
  static const valuesKey = ValueKey<String>('plan-take-values');

  /// The cooking the plan is linked to.
  final PlannedRecipeCooking cooking;

  /// The meals with at least one portion or piece left.
  final List<PreparedMeal> meals;

  @override
  State<DiaryTakenMealsSheet> createState() => _DiaryTakenMealsSheetState();
}

class _DiaryTakenMealsSheetState extends State<DiaryTakenMealsSheet> {
  late final Map<String, TextEditingController> _amounts = {
    for (final meal in widget.meals)
      meal.id: TextEditingController(text: '${_prefill(meal)}'),
  };

  /// One plan's share of the only meal; with several meals nothing, as only
  /// the cook knows what went on the plate.
  int _prefill(PreparedMeal meal) {
    if (widget.cooking.mealIds.length > 1) return 0;
    final share = (meal.totalPortions / widget.cooking.portions).round();
    return share.clamp(1, meal.remainingPortions.floor());
  }

  @override
  void dispose() {
    for (final amount in _amounts.values) {
      amount.dispose();
    }
    super.dispose();
  }

  List<TakenMeal> get _taken => [
    for (final meal in widget.meals)
      if (int.tryParse(_amounts[meal.id]!.text) case final portions?
          when portions > 0)
        (meal: meal, portions: portions),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final taken = _taken;
    final facts = takenMealFacts(taken);
    return AppSheet(
      key: DiaryTakenMealsSheet.sheetKey,
      title: l10n.diaryPlanTakeAmountTitle,
      footer: FilledButton(
        onPressed: taken.isEmpty
            ? null
            : () => Navigator.of(context).pop(taken),
        child: Text(l10n.diaryPlanLogAction),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          for (final meal in widget.meals)
            _MealRow(
              key: ValueKey<String>('plan-take-row-${meal.id}'),
              meal: meal,
              amount: _amounts[meal.id]!,
              onChanged: () => setState(() {}),
            ),
          AppMacroLine(
            key: DiaryTakenMealsSheet.valuesKey,
            kcal: facts.kcal ?? 0,
            protein: facts.protein ?? 0,
            carbs: facts.carbs ?? 0,
            fat: facts.fat ?? 0,
          ),
        ],
      ),
    );
  }
}

/// A meal with the field of what was taken of it.
class _MealRow extends StatelessWidget {
  const new({
    required this.meal,
    required this.amount,
    required this.onChanged,
    super.key,
  });

  final PreparedMeal meal;
  final TextEditingController amount;
  final VoidCallback onChanged;

  /// Lets no more be typed than is left.
  TextEditingValue _capped(TextEditingValue old, TextEditingValue next) {
    final left = meal.remainingPortions.floor();
    if ((int.tryParse(next.text) ?? 0) <= left) return next;
    return TextEditingValue(
      text: '$left',
      selection: TextSelection.collapsed(offset: '$left'.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The field drops below a name that leaves it no room, as with big text.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        children: [
          Text(meal.name, style: Theme.of(context).textTheme.titleMedium),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              SizedBox(
                width: _amountWidth,
                child: TextField(
                  key: ValueKey<String>('plan-take-amount-${meal.id}'),
                  controller: amount,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    TextInputFormatter.withFunction(_capped),
                  ],
                  // A typed number replaces the old one.
                  onTap: () => amount.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: amount.text.length,
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ),
              Text(
                meal.isServedInPieces
                    ? l10n.inventoryItemEatSheetUnitPiece
                    : l10n.eatPageMealPortions,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
