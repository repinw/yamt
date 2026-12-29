import 'package:intl/intl.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/consumed_unit_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The amount of a logged [entry] as its diary row names it, such as "120 g"
/// or "1 von 4 Portionen". Null for an entry without an amount: a quick entry,
/// or several foods as one entry.
String? formatEntryAmount(AppLocalizations l10n, CalorieEntry entry) {
  if (entry.isQuickEntry || entry.isCombined) {
    return null;
  }
  if (entry.bundleTotalPortions case final total? when total > 0) {
    return formatMealPortions(l10n, entry.bundleConsumedPortions ?? 0, total);
  }
  return formatConsumedAmount(
    l10n,
    amount: entry.consumedAmount,
    unit: entry.consumedUnit,
    portionAmount: entry.portionAmount,
    portionLabel: entry.portionLabel,
    hasValues:
        entry.totalKcal != 0 ||
        entry.totalProtein != 0 ||
        entry.totalCarbs != 0 ||
        entry.totalFat != 0,
  );
}

/// [consumed] portions of a cooked meal of [total] portions.
String formatMealPortions(AppLocalizations l10n, num consumed, int total) =>
    l10n.caloriesBundlePortions(
      NumberFormat.decimalPattern(l10n.localeName).format(consumed),
      total,
    );

/// [amount] in [unit], counted in portions of [portionAmount] called
/// [portionLabel] where it is a count of them. Null without an amount.
///
/// Without [hasValues], a food has no nutrition values at all.
String? formatConsumedAmount(
  AppLocalizations l10n, {
  required double? amount,
  required ConsumedUnit? unit,
  required double? portionAmount,
  required String? portionLabel,
  required bool hasValues,
}) {
  if (amount == null || amount <= 0) {
    return null;
  }
  final format = NumberFormat.decimalPattern(l10n.localeName)
    ..maximumFractionDigits = 1;
  final unitName = unit?.localizedName(l10n) ?? l10n.caloriesUnitGram;
  if (portionAmount != null && portionAmount > 0 && portionLabel != null) {
    // An edited amount that is no longer a count in tenths shows grams.
    // The amount has one decimal, so 0,5 × 33,3 g reads back from 16,7 g.
    final count = (amount / portionAmount * 10).round() / 10;
    if (count > 0 && (amount - count * portionAmount).abs() <= 0.05 + 0.001) {
      // Pieces without a known weight stand as 1 g each without any value,
      // so the row names no grams.
      if (portionAmount == 1 && !hasValues) {
        return l10n.caloriesCountedPieces(
          _formatCount(count, format),
          portionLabel,
        );
      }
      return l10n.caloriesCountedPortion(
        _formatCount(count, format),
        format.format(portionAmount),
        unitName,
        portionLabel,
      );
    }
  }
  return '${format.format(amount)} $unitName';
}

String _formatCount(double count, NumberFormat format) {
  final whole = count.floor();
  if ((count - whole - 0.5).abs() < 0.001) {
    return whole == 0 ? '½' : '$whole½';
  }
  return format.format(count);
}
