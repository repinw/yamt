import 'package:intl/intl.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _quarterGlyphs = ['¼', '½', '¾'];
const _quartersPerUnit = 4;
const _quarterTolerance = 0.000001;

/// Formats an amount with a fraction glyph, for example "1½".
///
/// Amounts without a quarter step use [formatNumber].
String formatQuickChipAmount(num value, String Function(num) formatNumber) {
  final whole = value.floor();
  final quarters = (value - whole) * _quartersPerUnit;
  final quarter = quarters.round();
  if (quarter < 1 ||
      quarter >= _quartersPerUnit ||
      (quarters - quarter).abs() > _quarterTolerance) {
    return formatNumber(value);
  }
  final glyph = _quarterGlyphs[quarter - 1];
  return whole == 0 ? glyph : '$whole$glyph';
}

/// Short unit symbol of a consumed amount, for example "g".
String consumedUnitSymbol(AppLocalizations l10n, ConsumedUnit unit) {
  return switch (unit) {
    ConsumedUnit.grams => l10n.caloriesUnitGram,
    ConsumedUnit.milliliters => l10n.caloriesUnitMilliliter,
  };
}

/// How the snack bars name [day]: "heute", "morgen", or the date.
String planDayLabel(
  AppLocalizations l10n, {
  required DateTime day,
  required DateTime today,
}) {
  final days = localDaysBetween(dateOnly(today), dateOnly(day));
  return switch (days) {
    0 => l10n.diaryPlanSavedToday,
    1 => l10n.diaryPlanSavedTomorrow,
    _ => DateFormat.MMMEd(l10n.localeName).format(day),
  };
}

/// The snack bar after a plan was saved for [day]: "Für heute geplant",
/// "Für morgen geplant", or the date.
String planSavedMessage(
  AppLocalizations l10n, {
  required DateTime day,
  required DateTime today,
}) {
  return l10n.diaryPlanSavedFor(planDayLabel(l10n, day: day, today: today));
}

/// The snack bar after plans of the food [name] were saved for [days]: the
/// day, as "Haferflocken für heute geplant", for one day, else how many days.
String plansSavedMessage(
  AppLocalizations l10n, {
  required String name,
  required List<DateTime> days,
  required DateTime today,
}) {
  return days.length == 1
      ? l10n.eatPlanDaySaved(
          name,
          planDayLabel(l10n, day: days.single, today: today),
        )
      : l10n.eatPlanDaysSaved(name, days.length);
}

/// The names the portion list gives what the food data does not name.
EatPortionNames eatPortionNames(AppLocalizations l10n) => (
  portion: l10n.inventoryItemEatSheetDefaultPortionLabel,
  piece: l10n.inventoryItemEatSheetUnitPiece,
  package: l10n.eatDockPackage,
  halfPackage: l10n.eatDockHalfPackage,
  quarterPackage: l10n.eatDockQuarterPackage,
  decimalSeparator: NumberFormat.decimalPattern(l10n.localeName)
      .symbols
      .DECIMAL_SEP,
);

/// Texts of the inventory item eat page.
extension InventoryItemEatSheetTexts on InventoryItemEatSheetState {
  /// Unit symbol of the stock, such as "g" or "Stk".
  String stockUnit(AppLocalizations l10n) {
    return calculator.inventoryAmountUnit.localizedName(l10n);
  }

  /// The stock number [amount] with the decimal mark of the language.
  String _stockNumber(int amount) => calculator
      .formatInventoryAmount(amount)
      .replaceFirst('.', names.decimalSeparator);

  /// Consumable stock with its unit, such as "180 g".
  String stockLabel(AppLocalizations l10n) {
    return l10n.inventoryEatSheetAmountWithUnit(
      _stockNumber(calculator.maxAmount),
      stockUnit(l10n),
    );
  }

  /// The stock as the line under the name gives it, such as "3 Stück im
  /// Vorrat".
  String stockLine(AppLocalizations l10n) {
    final amount = calculator.maxAmount;
    return l10n.eatPageInStock(
      calculator.inventoryAmountUnit == InventoryAmountUnit.piece
          ? l10n.inventoryEatSheetPiecesHeader(
              amount / calculator.inventoryAmountScale,
              _stockNumber(amount),
            )
          : stockLabel(l10n),
    );
  }

  /// [amount] with the unit of the amount, such as "60 g", or "2 Stück" for
  /// pieces of an unknown weight.
  String amountLabel(AppLocalizations l10n, double amount) {
    return l10n.inventoryEatSheetAmountWithUnit(
      formatNumber(amount),
      unit == null ? names.piece : consumedUnitSymbol(l10n, unit!),
    );
  }

  /// Entered amount with its unit, such as "60 g".
  String enteredAmountLabel(AppLocalizations l10n) {
    return amountLabel(l10n, total ?? 0);
  }

  /// Unit the nutrition table is calculated in.
  String nutritionUnit(AppLocalizations l10n) {
    return consumedUnitSymbol(l10n, nutritionConsumedUnit);
  }

  /// Text of the inedible part link.
  String inedibleSummary(AppLocalizations l10n) {
    if ((inedibleAmount ?? 0) <= 0) {
      return l10n.inventoryItemEatSheetInedibleAmountLabel;
    }
    return l10n.inventoryItemEatSheetInedibleAmountSummary(
      l10n.inventoryEatSheetAmountWithUnit(
        formatNumber(inedibleAmount ?? 0),
        stockUnit(l10n),
      ),
    );
  }

  /// Error text of the amount field; an amount above the stock says what is
  /// left.
  String? amountError(AppLocalizations l10n) {
    if (!errors.contains(InventoryItemEatSheetError.invalidInventoryAmount)) {
      return null;
    }
    return isOverStock
        ? l10n.inventoryAmountAboveStockMessage(stockLabel(l10n))
        : l10n.inventoryReceiptReviewInvalidNumber;
  }

  /// Error text of the inedible field.
  String? inedibleError(AppLocalizations l10n) {
    if (errors.contains(InventoryItemEatSheetError.invalidInedibleAmount)) {
      return l10n.caloriesNonNegativeNumberValidation;
    }
    if (errors.contains(InventoryItemEatSheetError.inedibleTooLarge)) {
      return l10n.inventoryItemEatSheetInedibleAmountError;
    }
    return null;
  }
}

/// [count] of portions as the eat page shows it, such as "2" or "1,5".
String formatEatCount(AppLocalizations l10n, num count) {
  return (NumberFormat.decimalPattern(l10n.localeName)
        ..maximumFractionDigits = 2
        ..turnOffGrouping())
      .format(count);
}
