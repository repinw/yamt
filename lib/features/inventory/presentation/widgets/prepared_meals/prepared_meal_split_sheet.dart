import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_gone_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens "Anders teilen" for [meal], which allows
/// [PreparedMealAction.split], and saves the new portions. Returns their
/// number once they are saved, or null when the sheet closes without that.
///
/// [context] is that of the meal's page: when the meal is gone or used up
/// while the sheet is open, the sheet closes together with that page.
Future<int?> showPreparedMealSplitSheet(
  BuildContext context, {
  required PreparedMeal meal,
}) {
  return showAppSheet<int>(
    context,
    builder: (_) => PreparedMealSplitSheet(
      meal: meal,
      onUsedUp: () {
        if (context.mounted) PreparedMealGoneFlow.close(context);
      },
    ),
  );
}

/// The sheet of [showPreparedMealSplitSheet]: the number of new portions,
/// what each of them holds, and the button that saves them.
class PreparedMealSplitSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for [meal].
  const new({required this.meal, required this.onUsedUp, super.key});

  /// Key of the button that takes one portion less.
  static const lessKey = Key('split_meal_less');

  /// Key of the button that takes one portion more.
  static const moreKey = Key('split_meal_more');

  /// Key of the X.
  static const closeKey = Key('split_meal_close');

  /// Key of the line that says the split was not saved.
  static const errorKey = Key('split_meal_error');

  /// The meal the sheet opens for.
  final PreparedMeal meal;

  /// Called when no portion of the meal is left while the sheet is open.
  final VoidCallback onUsedUp;

  @override
  ConsumerState<PreparedMealSplitSheet> createState() =>
      _PreparedMealSplitSheetState();
}

class _PreparedMealSplitSheetState
    extends ConsumerState<PreparedMealSplitSheet> {
  /// The stored meal as it was last seen with every portion there, so the
  /// sheet never counts from a part of it, or from a weight that the caller
  /// has not saved; saving checks the meal again.
  late PreparedMeal _meal;
  late int _portions;
  var _isSaving = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _meal =
        ref.read(livePreparedMealProvider(widget.meal.id)).value ?? widget.meal;
    _portions = math.max(1, _meal.totalPortions - 1);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(livePreparedMealProvider(widget.meal.id), (_, next) {
      final live = next.value;
      // A deleted meal closes its page itself, and this sheet with it.
      if (live == null) return;
      if (live.isDepleted) {
        widget.onUsedUp();
      } else if (live.allows(PreparedMealAction.split)) {
        setState(() => _meal = live);
      }
    });
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return AppSheet(
      title: l10n.inventorySplitTitle,
      closeButtonKey: PreparedMealSplitSheet.closeKey,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failed)
            Text(
              l10n.inventorySplitFailed,
              key: PreparedMealSplitSheet.errorKey,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          AppProgressButton(
            busy: _isSaving,
            onPressed: _portions == _meal.totalPortions ? null : _save,
            child: Text(l10n.inventorySplitAction(_portions)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: [
          Text(
            l10n.inventorySplitPortionsLeft(_meal.totalPortions),
            style: muted,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xxxl,
            children: [
              IconButton.filledTonal(
                key: PreparedMealSplitSheet.lessKey,
                tooltip: l10n.cookedPortionsLess,
                onPressed: _isSaving || _portions <= 1
                    ? null
                    : () => _choose(_portions - 1),
                icon: const Icon(Icons.remove_rounded),
              ),
              Flexible(
                child: Column(
                  children: [
                    Text(
                      '$_portions',
                      style: context.graphitNumberOn(
                        theme.textTheme.displayMedium,
                      ),
                    ),
                    Text(
                      l10n.inventorySplitPortionWord(_portions),
                      style: muted,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                key: PreparedMealSplitSheet.moreKey,
                tooltip: l10n.cookedPortionsMore,
                onPressed: _isSaving ? null : () => _choose(_portions + 1),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          _PortionValues(meal: _meal, portions: _portions),
        ],
      ),
    );
  }

  void _choose(int portions) => setState(() {
    _portions = portions;
    _failed = false;
  });

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _failed = false;
    });
    final saved = await ref
        .read(preparedMealsControllerProvider.notifier)
        .splitPreparedMeal(mealId: _meal.id, portions: _portions);
    // The cook may have closed the sheet meanwhile.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    if (saved) {
      Navigator.of(context).pop(_portions);
      return;
    }
    setState(() {
      _isSaving = false;
      _failed = true;
    });
  }
}

/// Grams, when known, and kcal of one of [portions] new portions of [meal],
/// with fat, carbs and protein below. Every portion of [meal] is there, so
/// its weight left is that of the whole meal.
class _PortionValues extends StatelessWidget {
  const new({required this.meal, required this.portions});

  final PreparedMeal meal;
  final int portions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final accents = MetricAccentColors.of(context);
    final format = NumberFormat.decimalPattern(l10n.localeName);
    String share(num total) => format.format((total / portions).round());
    final grams = meal.remainingNetWeight;
    final kcal = share(meal.totalKcal);

    return Column(
      spacing: AppSpacing.md,
      children: [
        Text(
          grams == null
              ? l10n.inventorySplitPerPortionNoWeight(kcal)
              : l10n.inventorySplitPerPortion(share(grams), kcal),
          textAlign: TextAlign.center,
          style: context.graphitNumberOn(textTheme.titleMedium),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xxl,
          children: [
            for (final (total, label, color) in [
              (meal.totalFat, l10n.macroFatGrams, accents.fat),
              (meal.totalCarbs, l10n.macroCarbsGrams, accents.carbs),
              (meal.totalProtein, l10n.macroProteinGrams, accents.protein),
            ])
              _Macro(
                color: color,
                text: label(share(total)),
                number: share(total),
              ),
          ],
        ),
      ],
    );
  }
}

/// [text], such as "21 g Fett", with its [number] in [color].
class _Macro extends StatelessWidget {
  const new({required this.text, required this.number, required this.color});

  final String text;
  final String number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = text.indexOf(number);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: number,
            style: context
                .graphitNumberOn(theme.textTheme.titleMedium)
                ?.copyWith(color: color),
          ),
          TextSpan(text: text.substring(start + number.length)),
        ],
      ),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
