import 'dart:async';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_week_card_constants.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/domain/calorie_balance_cycle.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/calories/presentation/widgets/week_balance_menu.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_details_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_week_card/diary_week_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_week_card/diary_week_day_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The week of the goal run that holds [day] as a strip of seven day fields
/// (#911; fewer for a run that a new goal cut short), between the budget card
/// and the steps card. Each finished day's field fills like the kcal line
/// against that day's budget; with the budget card's details open, numbers
/// stand under the finished days. A tap on a day opens it in the diary. Shows
/// nothing while the mode is off or the day has no run.
class DiaryWeekCard extends ConsumerWidget {
  /// Creates the card for [day].
  const new({required this.day, this.background = true, super.key});

  /// Normalized diary day, which gets the frame.
  final DateTime day;

  /// Whether the card has its card colour; off, the strip stands on the page.
  /// The card never has side padding; the tile's `sideInset` gives it.
  final bool background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(diaryWeekBalanceProvider(day));
    if (balance == null || balance.mode == WeekBalanceMode.off) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final today = ref.watch(diaryTodayProvider);
    final showDetails = ref.watch(diaryBalanceDetailsControllerProvider);
    final bounds = ref.watch(diaryCalendarBoundsProvider);
    // The diary takes no day outside its range; it would show another one.
    VoidCallback? opener(DateTime date) => bounds.contains(date)
        ? () =>
              ref.read(diaryCalendarControllerProvider.notifier).selectDay(date)
        : null;
    void openMenu() => unawaited(showWeekBalanceMenu(context));

    return Semantics(
      container: true,
      label: l10n.weekBalanceTitle,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.diaryWeekCardMenuOpen): openMenu,
      },
      // No hairline: it sits beside the steps card, which has none
      // (user, 2026-12-06).
      child: DecoratedBox(
        key: DiaryWeekCardKeys.card,
        decoration: BoxDecoration(
          color: background ? colors.card : null,
          borderRadius: BorderRadius.circular(AppWeekCard.radius),
        ),
        child: _DayTaps(
          onTap: (index) {
            if (index < balance.days.length) {
              opener(balance.days[index].date)?.call();
            }
          },
          // The side padding of the card belongs to the tile (D36), which keeps
          // it at full size when it scales the card down.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppWeekCard.fieldGap,
              children: [
                for (final (index, field) in balance.days.indexed)
                  Expanded(
                    child: Semantics(
                      container: true,
                      button: bounds.contains(field.date),
                      selected: isSameLocalDay(field.date, day),
                      onTap: opener(field.date),
                      child: DiaryWeekDayField(
                        key: DiaryWeekCardKeys.day(index),
                        index: index,
                        day: field,
                        balance: balance,
                        today: today,
                        isShown: isSameLocalDay(field.date, day),
                        showNumber: showDetails,
                      ),
                    ),
                  ),
                // A run cut short by a new goal has fewer fields; they keep
                // the width they have with seven and start at the left.
                for (
                  var empty = balance.days.length;
                  empty < calorieGoalRunLengthDays;
                  empty += 1
                )
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes the taps on the whole height of the card and calls [onTap] with the
/// position of the nearest day. One area for all days, so the fields keep
/// their size and the gaps between them are not dead.
class _DayTaps extends StatelessWidget {
  const new({required this.onTap, required this.child});

  final ValueChanged<int> onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: (details) {
        // Each day takes half of the gaps beside it.
        const gap = AppWeekCard.fieldGap;
        final share =
            (details.localPosition.dx + gap / 2) / (constraints.maxWidth + gap);
        onTap(
          (share * calorieGoalRunLengthDays).floor().clamp(
            0,
            calorieGoalRunLengthDays - 1,
          ),
        );
      },
      child: child,
    ),
  );
}
