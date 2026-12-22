import 'package:intl/intl.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Format inventory nutrition value: a whole number without decimals, any
/// other value with one decimal, so 9.97 shows as "10.0".
String formatInventoryNutritionValue(double value) {
  return value % 1 != 0 ? value.toStringAsFixed(1) : value.toStringAsFixed(0);
}

/// The eaten amount in the header of a nutrition table, in the locale and
/// with at most one decimal, such as "178,5 g".
String formatNutritionHeaderAmount(
  AppLocalizations l10n,
  double amount,
  String unit,
) {
  final number = NumberFormat.decimalPattern(l10n.localeName)
    ..maximumFractionDigits = 1;
  return l10n.inventoryEatSheetAmountWithUnit(number.format(amount), unit);
}
