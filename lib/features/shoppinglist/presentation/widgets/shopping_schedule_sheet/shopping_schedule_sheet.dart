import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_entry_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_large_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_schedule_sheet/shopping_schedule_interval.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_stepper.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the window stores; zero days end the standing order.
typedef ShoppingScheduleInput = ({int days, int quantity, DateTime firstDue});

/// Opens "Regelmäßig kaufen" for [item]: how often, how many and from when.
/// [onSave] stores the choice; the window closes once it did, else it stays
/// and says so.
Future<void> showShoppingScheduleSheet(
  BuildContext context, {
  required ShoppingListItem item,
  required DateTime today,
  required Future<bool> Function(ShoppingScheduleInput input) onSave,
  String? imageUrl,
}) => showAppSheet<void>(
  context,
  builder: (_) => _ScheduleSheet(
    item: item,
    today: today,
    onSave: onSave,
    imageUrl: imageUrl,
  ),
);

class _ScheduleSheet extends StatefulWidget {
  const new({
    required this.item,
    required this.today,
    required this.onSave,
    required this.imageUrl,
  });

  final ShoppingListItem item;
  final DateTime today;
  final Future<bool> Function(ShoppingScheduleInput input) onSave;
  final String? imageUrl;

  @override
  State<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<_ScheduleSheet> {
  late final bool _scheduled = widget.item.repeatEveryDays > 0;
  late int _days = _scheduled ? widget.item.repeatEveryDays : 7;
  late bool _other = !shoppingSchedulePresets.contains(_days);
  late int _quantity =
      (_scheduled ? widget.item.repeatQuantity : widget.item.quantity).clamp(
        1,
        999,
      );

  /// The stored or picked first date; null follows the interval.
  late DateTime? _date = _scheduled ? widget.item.nextDueDate : null;
  bool _saving = false;
  bool _failed = false;

  DateTime get _firstDue =>
      _date ??
      DateTime(widget.today.year, widget.today.month, widget.today.day + _days);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final picture = ShoppingEntryPicture(
      item: widget.item,
      size: AppShopping.sheetItemDisc,
      imageUrl: widget.imageUrl,
    );
    final sentence = l10n.shoppingListScheduleComesBack(widget.item.name);
    // At large text the sentence would leave no room in the fixed header.
    final large = shoppingTextIsLarge(context);
    return AppSheet(
      title: l10n.shoppingListSchedule,
      leading: large ? null : picture,
      subtitle: large ? null : sentence,
      error: _failed ? l10n.shoppingListSaveFailed : null,
      footer: _footer(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (large) ...[Center(child: picture), Text(sentence)],
          ShoppingScheduleInterval(
            days: _days,
            other: _other,
            onPreset: (days) => setState(() {
              _days = days;
              _other = false;
            }),
            onOther: () => setState(() => _other = true),
            onDays: (days) => setState(() => _days = days),
          ),
          _howMany(context, l10n),
          _firstTime(context, l10n, below: large),
          // With the gap of the column, the room above "Speichern".
          const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _howMany(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.shoppingListScheduleHowMany,
          style: theme.textTheme.titleSmall,
        ),
        ShoppingStepper(
          decreaseLabel: l10n.shoppingListDecreaseQuantityAction,
          increaseLabel: l10n.shoppingListIncreaseQuantityAction,
          onDecrease: _quantity > 1 ? () => setState(() => _quantity--) : null,
          onIncrease: _quantity < 999
              ? () => setState(() => _quantity++)
              : null,
          child: Text(
            '$_quantity',
            style: context.graphitRegularNumberOn(theme.textTheme.titleMedium),
          ),
        ),
      ],
    );
  }

  /// The first date; [below] its words at large text, where both beside each
  /// other would break into narrow lines.
  Widget _firstTime(
    BuildContext context,
    AppLocalizations l10n, {
    required bool below,
  }) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    // German short weekdays come with a dot: "Mi., 30. Dez.".
    final date = DateFormat.MMMEd(locale)
        .format(_firstDue)
        .replaceFirst('.,', ',');
    return Material(
      color: theme.colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(l10n.shoppingListScheduleFirstTime),
        subtitle: below ? Text(date, style: theme.textTheme.titleSmall) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!below) Text(date, style: theme.textTheme.titleSmall),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: () => unawaited(_pickDate()),
      ),
    );
  }

  Widget _footer(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      FilledButton(
        onPressed: _saving
            ? null
            : () => unawaited(
                _save((days: _days, quantity: _quantity, firstDue: _firstDue)),
              ),
        child: Text(l10n.shoppingListSaveSettings),
      ),
      if (_scheduled)
        TextButton(
          onPressed: _saving
              ? null
              : () => unawaited(
                  _save((days: 0, quantity: 1, firstDue: _firstDue)),
                ),
          child: Text(
            l10n.shoppingListStopSchedule,
            textAlign: TextAlign.center,
          ),
        ),
    ],
  );

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(widget.today);
    final selected = await showDatePicker(
      context: context,
      initialDate: _firstDue.isBefore(today) ? today : _firstDue,
      currentDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 5, today.month, today.day),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _save(ShoppingScheduleInput input) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.shoppingListSaveFailed;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await widget.onSave(input);
    if (!mounted) {
      // The window is gone, so it cannot say it itself.
      if (!saved) {
        messenger.showAppSnackBar(message, tone: AppSnackBarTone.error);
      }
      return;
    }
    setState(() {
      _saving = false;
      _failed = !saved;
    });
    // A window that is on its way out must not close the sheet below it.
    if (saved && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }
}
