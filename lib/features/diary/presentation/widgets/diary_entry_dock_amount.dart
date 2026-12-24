import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_own_portions.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Shows [text] in the [number] of a diary dock with the decimal separator of
/// the app, unless the field already holds that value.
void syncDiaryDockNumber(
  EatSheetTextField number,
  AppLocalizations l10n,
  String text,
) {
  number.syncValue(
    text.replaceFirst('.', _separator(l10n)),
    parsePositiveDecimalInput,
  );
}

/// The amount the dock of a diary entry or plan of a food enters.
EatDockAmount diaryEntryDockAmount({
  required AppLocalizations l10n,
  required DiaryEntryDetailsState state,
  required EatSheetTextField number,
  required ValueChanged<String> onChanged,
  required ValueChanged<EatPortion?> onPickPortion,
  required Future<bool> Function(String name, double amount) onSavePortion,
  required Future<bool> Function(String name) onDeletePortion,
}) {
  final portion = state.portion;
  final pieces = state.countsUnweighedPieces ? state.entry.portionLabel : null;
  final unitName =
      pieces ??
      switch (state.entry.consumedUnit) {
        ConsumedUnit.grams => l10n.eatDockGrams,
        ConsumedUnit.milliliters => l10n.eatDockMilliliters,
      };
  final unitSymbol = consumedUnitSymbol(l10n, state.entry.consumedUnit);
  String amountLabel(double amount) => l10n.inventoryEatSheetAmountWithUnit(
    formatEatNumber(amount, _separator(l10n)),
    unitSymbol,
  );
  final max = state.maxAmount;

  return EatDockAmount(
    number: number,
    onChanged: onChanged,
    autofocus: false,
    portionLabel: portion == null || pieces != null
        ? unitName
        : l10n.eatDockPickedPortion(portion.name, amountLabel(portion.amount)),
    rows: pieces != null
        ? [EatDockRow(label: unitName, isSelected: true, onPick: () {})]
        : [
            EatDockRow(
              label: unitName,
              isSelected: portion == null,
              onPick: () => onPickPortion(null),
            ),
            for (final offered in state.portions(eatPortionNames(l10n)))
              EatDockRow(
                label: l10n.eatPageMark(
                  offered.name,
                  amountLabel(offered.amount),
                ),
                isSelected: offered == portion,
                onPick: () => onPickPortion(offered),
                delete: state.canDeletePortion(offered)
                    ? (
                        name: offered.name,
                        run: () => onDeletePortion(offered.name),
                      )
                    : null,
              ),
          ],
    limitText: max != null && state.isOverStock
        ? l10n.eatDockOnlyLeft(amountLabel(max))
        : state.hasAmountError && state.amountText.trim().isNotEmpty
        ? l10n.caloriesPositiveNumberValidation
        : null,
    newPortionAmount: portion == null ? number.controller.text : '',
    newPortionUnit: unitSymbol,
    onSavePortion: pieces != null ? null : onSavePortion,
  );
}

/// The portions the dock of a plan of a cooked meal enters. A plan takes whole
/// portions, so the list has no other unit.
EatDockAmount diaryPlanPortionsDockAmount({
  required AppLocalizations l10n,
  required PreparedMeal meal,
  required int max,
  required bool isOverMax,
  required EatSheetTextField number,
  required ValueChanged<String> onChanged,
}) {
  final name = l10n.inventoryItemEatSheetDefaultPortionLabel;
  final grams = PreparedMealEatCalculator(meal).portionsToGrams(1);
  final weight = grams == null
      ? null
      : l10n.inventoryEatSheetAmountWithUnit(
          '${grams.round()}',
          l10n.caloriesUnitGram,
        );
  return EatDockAmount(
    number: number,
    onChanged: onChanged,
    autofocus: false,
    portionLabel: weight == null
        ? name
        : l10n.eatDockPickedPortion(name, weight),
    rows: [
      EatDockRow(
        label: weight == null ? name : l10n.eatPageMark(name, weight),
        isSelected: true,
        onPick: () => onChanged('1'),
      ),
    ],
    limitText: isOverMax
        ? l10n.eatDockOnlyLeft(l10n.cookPortionsLabel(max))
        : null,
    newPortionAmount: '',
    newPortionUnit: '',
    onSavePortion: null,
  );
}

String _separator(AppLocalizations l10n) =>
    NumberFormat.decimalPattern(l10n.localeName).symbols.DECIMAL_SEP;
