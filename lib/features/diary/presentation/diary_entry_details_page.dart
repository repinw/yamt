import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/diary/presentation/diary_entry_delete_flow.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_flow.dart';
import 'package:yamt/features/diary/presentation/diary_move_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_dock_amount.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_ingredients.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_status_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Details of a logged diary entry, in the food label look of the eat page.
///
/// The label shows the nutrients of the eaten amount; the dock holds the
/// number, its portion list and the main button, which logs the food again
/// ("Nochmal eintragen"). Once the amount or portion changed, it saves instead
/// ("Speichern") and closes the page. The bin beside it removes the entry,
/// and "Planen" at the top plans the food again for a later day. "Verschieben"
/// beside it moves the entry to another meal or day and saves at once.
/// Every change offers an undo, and an entry logged from the inventory moves
/// or returns its stock with it.
class DiaryEntryDetailsPage extends ConsumerStatefulWidget {
  /// Creates the page for the entry with [entryId].
  const new({required this.entryId, super.key});

  /// Key of the main button: "Nochmal eintragen", or "Speichern" for a
  /// changed amount.
  static const saveButtonKey = Key('eat_dock_main_button');

  /// Key of the close button.
  static const closeButtonKey = Key('diary_entry_details_close_button');

  /// Id of the logged entry.
  final String entryId;

  @override
  ConsumerState<DiaryEntryDetailsPage> createState() =>
      _DiaryEntryDetailsPageState();
}

class _DiaryEntryDetailsPageState extends ConsumerState<DiaryEntryDetailsPage> {
  late final DiaryEntryDetailsControllerProvider _provider =
      diaryEntryDetailsControllerProvider(widget.entryId);
  final _number = EatSheetTextField();
  var _isSaving = false;

  DiaryEntryDetailsController get _controller => ref.read(_provider.notifier);

  // The number shows the decimal separator of the app's language.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncNumber(ref.read(_provider).value);
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.listen(_provider, (_, next) => _syncNumber(next.value));
    return ref
        .watch(_provider)
        .when(
          data: (state) => state == null
              ? DiaryEntryStatusScaffold(message: l10n.caloriesEntryNotFound)
              : PopScope<void>(canPop: !_isSaving, child: _content(state)),
          loading: () => const DiaryEntryStatusScaffold(),
          error: (_, _) =>
              DiaryEntryStatusScaffold(message: l10n.caloriesLoadFailed),
        );
  }

  Widget _content(DiaryEntryDetailsState state) {
    final l10n = AppLocalizations.of(context)!;
    final entry = state.entry;
    // An invalid number counts as changed, so nothing repeats the stored one.
    final isChanged = state.isChanged;
    final canRepeat = canRepeatCalorieEntry(entry);
    return AppLeaveGuard(
      isDirty: isChanged && !_isSaving,
      title: l10n.commonDiscardChangesQuestion,
      consequence: l10n.diaryEntryDiscardConsequence,
      child: _scaffold(state, isChanged: isChanged, canRepeat: canRepeat),
    );
  }

  Widget _scaffold(
    DiaryEntryDetailsState state, {
    required bool isChanged,
    required bool canRepeat,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final entry = state.entry;
    return EatPageScaffold(
      head: diaryEntryHead(
        context: context,
        ref: ref,
        entry: state.preview,
        isPlan: false,
      ),
      isDocked: true,
      dockAmount: state.canEditAmount
          ? diaryEntryDockAmount(
              l10n: l10n,
              state: state,
              number: _number,
              onChanged: (text) => _controller.setAmountText(text),
              onPickPortion: (portion) => _controller.pickPortion(portion),
              onSavePortion: (name, amount) =>
                  _controller.addPortion(name, amount),
              onDeletePortion: (name) => _controller.deletePortion(name),
            )
          : null,
      // The snack bars of the changes use the app's messenger, so they
      // stay on the diary after the page closes.
      whenButton: EatWhenMenu(
        buttonLabel: l10n.diaryEntryMoveAction,
        pickDayTitle: l10n.diaryMoveDayTitle,
        loggedAt: entry.loggedAt,
        today: state.today,
        mealType: entry.mealType,
        onMealTypeChanged: (type) =>
            unawaited(_move(state, () => _controller.moveToMeal(type))),
        onDayPicked: (day) =>
            unawaited(_move(state, () => _controller.moveToDay(day))),
      ),
      // A prepared meal's portions cannot repeat; its button only closes.
      confirmLabel: isChanged || !canRepeat
          ? l10n.caloriesSaveEntryAction
          : l10n.diaryEntryAgainAction,
      confirmButtonKey: DiaryEntryDetailsPage.saveButtonKey,
      onConfirm: _isSaving || !state.canSave
          ? null
          : () => unawaited(
              isChanged || !canRepeat ? _save(state) : _eatAgain(entry),
            ),
      // The icons stay while a change saves; _run ignores a second tap.
      onDelete: () => unawaited(
        _run(
          () => DiaryEntryDeleteFlow.remove(context, entry: entry),
          keepsKeyboard: true,
        ),
      ),
      onPlan: isChanged || !canRepeat
          ? null
          : () => unawaited(_planAgain(state)),
      // A change hides Plan; its place stays so the top row keeps its height.
      planHidden: isChanged && canRepeat,
      cancelButtonKey: DiaryEntryDetailsPage.closeButtonKey,
      children: [
        DiaryEntryLabelSection(entry: state.preview),
        if (entry.isBundle) DiaryEntryIngredients(entry: state.preview),
      ],
    );
  }

  void _syncNumber(DiaryEntryDetailsState? state) {
    if (state != null) {
      syncDiaryDockNumber(
        _number,
        AppLocalizations.of(context)!,
        state.amountText,
      );
    }
  }

  /// Saves the move that [start] shows, and shows the stored entry again
  /// when the save fails.
  Future<void> _move(
    DiaryEntryDetailsState state,
    DiaryEntryMove? Function() start,
  ) {
    return _run(() async {
      final move = start();
      if (move == null) {
        return;
      }
      final saved = await DiaryEntryDetailsFlow.saveChange(
        context,
        previous: move.previous,
        updated: move.updated,
        message: diaryMoveMessage(
          context,
          previousLoggedAt: move.previous.loggedAt,
          loggedAt: move.updated.loggedAt,
          mealType: move.updated.mealType,
          today: state.today,
        ),
        onUndone: _reloadAfterUndo(),
      );
      if (!saved && mounted) {
        _controller.showEntry(move.previous);
      }
    });
  }

  /// Saves the changed amount or portion and closes the page. Without a
  /// change the page only closes.
  Future<void> _save(DiaryEntryDetailsState state) {
    return _run(() async {
      final amount = state.changedAmount;
      if (amount == null && !state.isPortionChanged) {
        context.pop();
        return;
      }
      final saved = amount == null
          // Only the portion changed, so the stock stays as it is.
          ? await DiaryEntryDetailsFlow.saveChange(
              context,
              previous: state.entry,
              updated: state.counted.copyWith(
                updatedAt: ref.read(clockProvider)(),
              ),
              onUndone: _reloadAfterUndo(),
            )
          : await DiaryEntryDetailsFlow.changeAmount(
              context,
              entry: state.entry,
              counted: state.counted,
              amount: amount,
              onUndone: _reloadAfterUndo(),
            );
      if (saved && mounted) {
        context.pop();
      }
    });
  }

  Future<void> _eatAgain(CalorieEntry entry) =>
      _run(() => DiaryEntryDetailsFlow.eatAgain(context, entry: entry));

  /// Asks for the day, then plans the food again for it.
  Future<void> _planAgain(DiaryEntryDetailsState state) => _run(() async {
    final day = await showEatPlanDayPicker(
      context,
      today: state.today,
      loggedAt: addLocalDays(state.today, 1),
    );
    if (day != null && mounted) {
      FocusScope.of(context).focusedChild?.unfocus();
      await DiaryEntryDetailsFlow.planAgain(
        context,
        entry: state.entry,
        day: day,
      );
    }
  }, keepsKeyboard: true);

  /// Reloads the entry after an undo. The undo may run after the page
  /// closed, so it uses the container instead of this state's `ref`.
  VoidCallback _reloadAfterUndo() {
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = _provider;
    return () => container.invalidate(provider);
  }

  /// Runs [action] unless another one runs. The page's buttons are muted
  /// and the page stays open meanwhile. An [action] that asks first
  /// [keepsKeyboard]: a cancelled question leaves it as it was, and the deed
  /// drops it itself.
  Future<void> _run(
    Future<void> Function() action, {
    bool keepsKeyboard = false,
  }) async {
    if (_isSaving) {
      return;
    }
    if (!keepsKeyboard) FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSaving = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
