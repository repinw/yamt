import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_details_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_details_state.dart';
import 'package:yamt/features/diary/presentation/diary_move_flow.dart';
import 'package:yamt/features/diary/presentation/models/diary_plan_details_action.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_dock_amount.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_ingredients.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_action_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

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
/// The amount or portions in the dock can change; the main button then saves
/// the plan. "Verschieben" moves it to another meal or day at once.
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

  /// Whether the plan's day has come when the page opens, so it can be eaten.
  final bool canAccept;

  /// The current day, for the day menu.
  final DateTime today;

  @override
  ConsumerState<DiaryPlanDetailsPage> createState() =>
      _DiaryPlanDetailsPageState();
}

class _DiaryPlanDetailsPageState extends ConsumerState<DiaryPlanDetailsPage> {
  final _number = EatSheetTextField();
  var _isMoving = false;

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
            onDeletePortion: controller.deletePortion,
          )
        : null;
  }

  /// Asks first, then closes the page with the removal.
  Future<void> askThenRemove(
    CalorieEntry plan,
    void Function(DiaryPlanDetailsAction action) pop,
  ) async {
    if (await askRemoveDiaryPlan(context, plan) && mounted) {
      pop(DiaryPlanRemove(plan));
    }
  }

  // A plan moves to today or a later day only.
  bool _canAccept(CalorieEntry plan) =>
      isSameCalendarDay(plan.loggedAt, widget.plan.loggedAt)
      ? widget.canAccept
      : isSameCalendarDay(plan.loggedAt, widget.today);

  /// Saves the move that [start] shows, or shows the stored plan on failure.
  Future<void> _move(
    CalorieEntry plan,
    DiaryEntryMove? Function(DiaryPlanDetailsController controller) start,
  ) async {
    // Saving an eaten plan again would bring it back.
    if (_isMoving ||
        ref.read(diaryPlanControllerProvider.notifier).isAccepted(plan)) {
      return;
    }
    final move = start(ref.read(_provider.notifier));
    if (move == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isMoving = true);
    try {
      final saved = await moveDiaryPlanFlow(
        context,
        move: move,
        today: widget.today,
        onUndone: () {
          // The undo may come after the page closed.
          if (mounted) {
            ref.read(_provider.notifier).showMoved(move.previous);
          }
        },
      );
      if (!saved && mounted) {
        ref.read(_provider.notifier).showStored(move.previous);
      }
    } finally {
      if (mounted) {
        setState(() => _isMoving = false);
      }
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
    final plan = state.plan;
    final canAccept = _canAccept(plan);
    final preview = state.preview;
    final isChanged = state.isChanged;
    void pop(DiaryPlanDetailsAction action) =>
        Navigator.of(context).pop(action);
    return PopScope<Object?>(
      canPop: !_isMoving,
      child: EatPageScaffold(
        head: diaryEntryHead(
          context: context,
          ref: ref,
          entry: preview,
          isPlan: true,
        ),
        isDocked: true,
        dockAmount: _dockAmount(state),
        whenButton: EatWhenMenu(
          buttonLabel: l10n.diaryEntryMoveAction,
          pickDayTitle: l10n.diaryMoveDayTitle,
          loggedAt: plan.loggedAt,
          today: widget.today,
          mealType: plan.mealType,
          onlyPlanDays: true,
          onMealTypeChanged: (type) =>
              unawaited(_move(plan, (it) => it.moveToMeal(type))),
          onDayPicked: (day) =>
              unawaited(_move(plan, (it) => it.moveToDay(day))),
        ),
        confirmLabel: isChanged
            ? l10n.diaryPlanSaveAction
            : l10n.diaryPlanAcceptAction,
        confirmButtonKey: DiaryPlanDetailsPage.acceptButtonKey,
        onConfirm: _isMoving || !state.canSave
            ? null
            : isChanged
            ? () => pop(DiaryPlanChange(plan, preview))
            : canAccept
            ? () => pop(DiaryPlanAccept(plan))
            : null,
        confirmHint: isChanged || canAccept
            ? null
            : l10n.diaryPlanAcceptFromHint(
                DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
                    .format(plan.loggedAt),
              ),
        cancelButtonKey: DiaryPlanDetailsPage.closeButtonKey,
        children: [
          if (!preview.nutritionPending)
            DiaryEntryLabelSection(
              entry: preview,
              eatenHeader: diaryPlanPortionText(l10n, preview, state.meal),
            ),
          if (preview.isBundle) DiaryEntryIngredients(entry: preview),
          EatActionCard(
            title: l10n.diaryPlanSemanticsLabel,
            actions: [
              (
                key: DiaryPlanDetailsPage.copyKey,
                icon: Icons.event_repeat_rounded,
                label: l10n.diaryPlanCopyAction,
                color: FoodLabelColors.of(context).ink,
                onPressed: () {
                  if (!_isMoving) pop(DiaryPlanCopy(plan));
                },
              ),
              (
                key: DiaryPlanDetailsPage.removeKey,
                icon: Icons.event_busy_rounded,
                label: l10n.diaryPlanRemoveAction,
                color: Theme.of(context).colorScheme.error,
                onPressed: () {
                  if (!_isMoving) unawaited(askThenRemove(plan, pop));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
