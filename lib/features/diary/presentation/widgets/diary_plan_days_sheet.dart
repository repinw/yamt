import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks on which days [plan] is planned too: the days from today to the
/// last day that can be planned. Resolves with the days in order, or null
/// when the sheet closes.
Future<List<DateTime>?> showDiaryPlanDaysSheet({
  required BuildContext context,
  required CalorieEntry plan,
  required DateTime today,
}) {
  return showModalBottomSheet<List<DateTime>>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (_) => DiaryPlanDaysSheet(plan: plan, today: today),
  );
}

/// The "Auch planen für" sheet: two weeks to pick days in, and the button
/// that plans them.
class DiaryPlanDaysSheet extends StatefulWidget {
  /// Creates the sheet for [plan].
  const new({required this.plan, required this.today, super.key});

  /// Key of the button that plans the picked days.
  static const confirmKey = Key('diary_plan_days_confirm');

  /// The plan to copy.
  final CalorieEntry plan;

  /// The current day.
  final DateTime today;

  @override
  State<DiaryPlanDaysSheet> createState() => _DiaryPlanDaysSheetState();
}

class _DiaryPlanDaysSheetState extends State<DiaryPlanDaysSheet> {
  final _days = <DateTime>{};

  DateTime get _today => dateOnly(widget.today);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final kcal = widget.plan.totalKcal * _days.length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  AppSectionHeader(title: l10n.diaryPlanCopyTitle),
                  Text(widget.plan.name, style: theme.textTheme.titleLarge),
                  AppMacroLine(
                    kcal: widget.plan.totalKcal,
                    protein: widget.plan.totalProtein,
                    carbs: widget.plan.totalCarbs,
                    fat: widget.plan.totalFat,
                  ),
                ],
              ),
              DiaryPlanDaysGrid(
                today: _today,
                selected: _days,
                onToggle: (day) => setState(
                  () =>
                      _days.contains(day) ? _days.remove(day) : _days.add(day),
                ),
              ),
              FilledButton(
                key: DiaryPlanDaysSheet.confirmKey,
                onPressed: _days.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(_days.toList()..sort()),
                child: Text(
                  _days.isEmpty
                      ? l10n.diaryPlanCopyConfirm(0)
                      : l10n.diaryPlanCopyConfirmKcal(
                          _days.length,
                          kcal.round(),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
