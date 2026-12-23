import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_large_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

// Keeps the words of one part of the summary on one line.
String _whole(String part) => part.replaceAll(' ', '\u00a0');

// Keeps only the last word of [part] with the one before it, for a part that
// may be wider than the row.
String _wholeEnd(String part) {
  final at = part.lastIndexOf(' ');
  return at < 0 ? part : part.replaceRange(at, at + 1, '\u00a0');
}

/// The schedule of [item] in words with its next date, or null without one.
/// The amount, the interval and the date never break inside.
String? shoppingScheduleSummary(BuildContext context, ShoppingListItem item) {
  final days = item.repeatEveryDays;
  if (days <= 0) return null;
  final l10n = AppLocalizations.of(context)!;
  final quantity = item.repeatQuantity;
  final summary = l10n.shoppingListScheduleSummary(
    _whole(l10n.shoppingListSchedulePieces(quantity)),
    _whole(
      l10n.shoppingListScheduleInterval(switch (days) {
        1 => 'day',
        7 => 'week',
        14 => 'twoWeeks',
        28 => 'fourWeeks',
        _ => 'other',
      }, days),
    ),
  );
  final due = item.nextDueDate;
  if (due == null) return summary;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final next = l10n.shoppingListNextDue(DateFormat.Md(locale).format(due));
  final large = shoppingTextIsLarge(context);
  return l10n.shoppingListScheduleSummary(
    summary,
    large ? _wholeEnd(next) : _whole(next),
  );
}
