import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_confirm_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks on which days to plan the food named [name] with the arrow of the
/// eat page: the days from [today] to the last day that can be planned. The
/// day and meal come from the eat page, and so does the amount, which is
/// [kcal] calories on each day, or unknown when null. Resolves with the
/// picked days in order, or null when the sheet closes.
///
/// The sheet saves nothing, so it has no errors to show; the page that
/// opened it saves the plans.
Future<List<DateTime>?> showEatPlanDaysSheet(
  BuildContext context, {
  required String name,
  required DateTime today,
  required double? kcal,
}) {
  return showModalBottomSheet<List<DateTime>>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: FoodLabelColors.of(context).paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (_) => EatPlanDaysSheet(name: name, today: today, kcal: kcal),
  );
}

/// The sheet "Für welche Tage?": the day grid and the button that plans the
/// picked days.
class EatPlanDaysSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.name,
    required this.today,
    required this.kcal,
    super.key,
  });

  /// Key of the title.
  static const titleKey = Key('eat_plan_days_title');

  /// Key of the button that plans the picked days.
  static const confirmKey = Key('eat_plan_days_confirm');

  /// Key of the cell of [day].
  static Key dayKey(DateTime day) =>
      Key('eat_plan_days_${day.year}-${day.month}-${day.day}');

  /// The name of the food.
  final String name;

  /// The current day, the first one that can be picked.
  final DateTime today;

  /// Calories of the amount on each day, or null when unknown.
  final double? kcal;

  @override
  State<EatPlanDaysSheet> createState() => _EatPlanDaysSheetState();
}

class _EatPlanDaysSheetState extends State<EatPlanDaysSheet> {
  final _days = <DateTime>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    // The page shows the rounded calories of one day, so the sum of days
    // adds up from that number.
    final dayKcal = widget.kcal?.round();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                AppSectionHeader(title: l10n.eatPlanDaysKicker(widget.name)),
                Text(
                  l10n.eatPlanDaysTitle,
                  key: EatPlanDaysSheet.titleKey,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.ink,
                  ),
                ),
              ],
            ),
            DiaryPlanDaysGrid(
              today: dateOnly(widget.today),
              selected: _days,
              cellKey: EatPlanDaysSheet.dayKey,
              onToggle: (day) => setState(
                () => _days.contains(day) ? _days.remove(day) : _days.add(day),
              ),
            ),
            EatPageConfirmButton(
              buttonKey: EatPlanDaysSheet.confirmKey,
              label: l10n.eatPlanDaysConfirm(_days.length),
              trailing: _days.isEmpty || dayKcal == null
                  ? null
                  : l10n.eatPageKcal(dayKcal * _days.length),
              onPressed: _days.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_days.toList()..sort()),
            ),
          ],
        ),
      ),
    );
  }
}
