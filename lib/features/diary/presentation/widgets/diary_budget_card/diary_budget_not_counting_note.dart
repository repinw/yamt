import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Note of a practice day or a day after the run ended: tracking works, but
/// the day counts only from the start date.
class DiaryBudgetNotCountingNote extends StatelessWidget {
  /// Creates the note.
  const new(this.notCounting, {super.key});

  /// Why the day does not count.
  final DiaryBudgetNotCounting notCounting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final date = DateFormat.MEd(Localizations.localeOf(context).toLanguageTag())
        .format(notCounting.startDate);

    return DecoratedBox(
      key: DiaryBudgetCardKeys.notCountingNote,
      decoration: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            Icon(
              Icons.spa_rounded,
              size: AppBudgetCard.chipIcon,
              color: colors.accentText,
            ),
            Expanded(
              child: Text(
                switch (notCounting) {
                  DiaryBudgetPracticeDay() => l10n.burnWeekPracticeDayBadge(
                    date,
                  ),
                  DiaryBudgetRunEnded() => l10n.diaryBudgetRunEndedNotice(date),
                },
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: AppFonts.geist,
                  fontWeight: FontWeight.w600,
                  color: colors.accentText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
