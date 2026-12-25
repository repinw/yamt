import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_details_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_details_state.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_dock_amount.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_action_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_components_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the user chose on the plan details page.
sealed class DiaryPlanDetailsAction {
  const new();
}

/// Eat the plan as planned.
final class DiaryPlanAccept extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new();
}

/// Remove the plan.
final class DiaryPlanRemove extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new();
}

/// Plan the food on more days.
final class DiaryPlanCopy extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new();
}

/// Save the plan with another day, meal, amount or number of portions.
final class DiaryPlanChange extends DiaryPlanDetailsAction {
  /// Creates the action for the changed [plan].
  const new(this.plan);

  /// The plan with its new day, meal, amount or portions.
  final CalorieEntry plan;
}

/// Asks whether to remove [plan] from the plan; true when the user said yes.
Future<bool> askRemoveDiaryPlan(BuildContext context, CalorieEntry plan) {
  final l10n = AppLocalizations.of(context)!;
  return askConfirmation(
    context,
    title: l10n.diaryPlanRemoveQuestion(plan.name),
    deed: l10n.diaryPlanRemoveAction,
    consequence: l10n.diaryPlanRemoveConsequence,
  );
}

/// Details of a plan, in the food label look of the entry details.
///
/// The day, meal, and the amount or portions in the dock can change; the main
/// button then saves the plan.
/// Pops with the chosen [DiaryPlanDetailsAction], or null on close. The
/// caller runs it, so its snack bar shows on the diary.
class DiaryPlanDetailsPage extends ConsumerStatefulWidget {
  /// Creates the page for [plan].
  const new({
    required this.plan,
    required this.canAccept,
    required this.today,
    super.key,
  });

  /// Key of the button that eats or saves the plan.
  static const acceptButtonKey = Key('eat_dock_main_button');

  /// Key of the line that removes the plan.
  static const removeKey = Key('diary_plan_details_remove');

  /// Key of the line that plans the food on more days.
  static const copyKey = Key('diary_plan_details_copy');

  /// Key of the close button.
  static const closeButtonKey = Key('diary_plan_details_close_button');

  /// The plan.
  final CalorieEntry plan;

  /// Whether the plan's day has come, so it can be eaten.
  final bool canAccept;

  /// The current day, for the day menu.
  final DateTime today;

  @override
  ConsumerState<DiaryPlanDetailsPage> createState() =>
      _DiaryPlanDetailsPageState();
}

class _DiaryPlanDetailsPageState extends ConsumerState<DiaryPlanDetailsPage> {
  final _number = EatSheetTextField();

  late final DiaryPlanDetailsControllerProvider _provider =
      diaryPlanDetailsControllerProvider(
        widget.plan.id,
        normalizeLocalDay(widget.plan.loggedAt),
        widget.today,
      );

  // The number shows the decimal separator of the app's language.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncNumber(ref.read(_provider));
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _syncNumber(DiaryPlanDetailsState? state) {
    if (state == null) {
      return;
    }
    syncDiaryDockNumber(
      _number,
      AppLocalizations.of(context)!,
      state.plannedPortions == null
          ? state.amount.amountText
          : state.portionsNumberText,
    );
  }

  /// The number and portion list of the dock, or null when the plan's amount
  /// cannot change.
  EatDockAmount? _dockAmount(DiaryPlanDetailsState state) {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(_provider.notifier);
    final meal = state.meal;
    final max = state.maxPortions;
    if (meal != null && max != null) {
      return diaryPlanPortionsDockAmount(
        l10n: l10n,
        meal: meal,
        max: max,
        isOverMax: state.isOverPortions,
        number: _number,
        onChanged: controller.setPortionsText,
      );
    }
    return state.amount.canEditAmount
        ? diaryEntryDockAmount(
            l10n: l10n,
            state: state.amount,
            number: _number,
            onChanged: controller.setAmountText,
            onPickPortion: controller.pickPortion,
            onSavePortion: controller.addPortion,
          )
        : null;
  }

  /// Asks whether to remove the plan, then closes the page with the removal.
  Future<void> askThenRemove(
    void Function(DiaryPlanDetailsAction action) pop,
  ) async {
    if (await askRemoveDiaryPlan(context, widget.plan) && mounted) {
      pop(const DiaryPlanRemove());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A plan eaten or removed elsewhere closes its page.
    ref.listen(_provider, (previous, next) {
      // A number that follows the plan shows in the field too.
      _syncNumber(next);
      // The page may be closing already, after its own action removed it.
      if (previous != null &&
          next == null &&
          (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    });
    final state = ref.watch(_provider);
    if (state == null) {
      // Closed above when it went away; a route on top kept it open.
      return Scaffold(appBar: AppBar());
    }
    final controller = ref.read(_provider.notifier);
    final preview = state.preview;
    final isChanged = state.isChanged;
    void pop(DiaryPlanDetailsAction action) =>
        Navigator.of(context).pop(action);
    return EatPageScaffold(
      head: diaryEntryHead(ref: ref, l10n: l10n, entry: preview),
      isDocked: true,
      dockAmount: _dockAmount(state),
      whenControl: EatWhenMenu(
        loggedAt: state.loggedAt,
        today: widget.today,
        mealType: state.mealType,
        onlyPlanDays: true,
        onMealTypeChanged: controller.setMealType,
        onDayPicked: controller.setDay,
      ),
      // A reminder has no kcal yet.
      kcal: preview.nutritionPending ? null : preview.totalKcal,
      confirmLabel: isChanged
          ? l10n.diaryPlanSaveAction
          : l10n.diaryPlanAcceptAction,
      confirmButtonKey: DiaryPlanDetailsPage.acceptButtonKey,
      onConfirm: !state.canSave
          ? null
          : isChanged
          ? () => pop(DiaryPlanChange(state.changed))
          : widget.canAccept
          ? () => pop(const DiaryPlanAccept())
          : null,
      confirmHint: isChanged || widget.canAccept
          ? null
          : l10n.diaryPlanAcceptLaterHint,
      cancelButtonKey: DiaryPlanDetailsPage.closeButtonKey,
      children: [
        if (!preview.nutritionPending)
          DiaryEntryLabelSection(
            entry: preview,
            eatenHeader: diaryPlanPortionText(l10n, preview, state.meal),
          ),
        if (preview.isBundle)
          EatComponentsList(
            initiallyExpanded: true,
            components: [
              for (final food in preview.bundleComponents)
                (
                  name: food.name,
                  amount: food.amountLabel,
                  kcal: food.totalKcal,
                ),
            ],
          ),
        EatActionCard(
          title: l10n.diaryPlanSemanticsLabel,
          actions: [
            (
              key: DiaryPlanDetailsPage.copyKey,
              icon: Icons.event_repeat_rounded,
              label: l10n.diaryPlanCopyAction,
              color: FoodLabelColors.of(context).ink,
              onPressed: () => pop(const DiaryPlanCopy()),
            ),
            (
              key: DiaryPlanDetailsPage.removeKey,
              icon: Icons.event_busy_rounded,
              label: l10n.diaryPlanRemoveAction,
              color: Theme.of(context).colorScheme.error,
              onPressed: () => unawaited(askThenRemove(pop)),
            ),
          ],
        ),
      ],
    );
  }
}
