import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/portion_stepper.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_flow_top_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_split_note.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_cooking_edit_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cooking_edit_row.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Für dieses Kochen ändern": the amounts, portions, and lines of the running
/// cooking [runId]. Nothing changes before "Für dieses Kochen übernehmen";
/// the recipe and its Fassungen stay as they are.
class KochmodusCookingEditPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({required this.runId, super.key});

  /// Key of the close button.
  static const closeKey = ValueKey<String>('cooking-edit-close');

  /// Key of the retry button after a load failure.
  static const retryKey = ValueKey<String>('cooking-edit-retry');

  /// Key of the portion count.
  static const portionsKey = ValueKey<String>('cooking-edit-portions');

  /// Key of the minus button.
  static const lessKey = ValueKey<String>('cooking-edit-portions-less');

  /// Key of the plus button.
  static const moreKey = ValueKey<String>('cooking-edit-portions-more');

  /// The cooking.
  final String runId;

  @override
  ConsumerState<KochmodusCookingEditPage> createState() =>
      _KochmodusCookingEditPageState();
}

class _KochmodusCookingEditPageState
    extends ConsumerState<KochmodusCookingEditPage> {
  final _ingredient = TextEditingController();
  bool _isAdding = false;

  KochmodusCookingEditControllerProvider get _provider =>
      kochmodusCookingEditControllerProvider(widget.runId);

  KochmodusCookingEditController get _controller =>
      ref.read(_provider.notifier);

  @override
  void dispose() {
    _ingredient.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    // A typed line counts without its own plus.
    if (_ingredient.text.trim().isNotEmpty) {
      _controller.addIngredients(_ingredient.text);
      _ingredient.clear();
    }
    final applied = await _controller.apply();
    if (!mounted) return;
    if (!applied) {
      messenger.showAppSnackBar(
        l10n.kochmodusSaveFailed,
        tone: AppSnackBarTone.error,
      );
      // A cooking that ended meanwhile keeps the page, which says so.
    } else if (ref.read(_provider).value != null) {
      context.pop();
    }
  }

  Future<void> _askAmount(KochmodusLineView line, int portions) async {
    final choice = await KochmodusAmountSheet.show(
      context,
      line: line,
      portions: portions,
    );
    if (choice == null || !mounted) return;
    _controller.change(
      CookingAmountChange(
        line.line.id,
        choice.own,
        unit: line.parsed == null ? line.amountUnit : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(_provider);
    final edit = value.value;
    final colors = FoodLabelColors.of(context);
    final scaffold = Scaffold(
      backgroundColor: colors.paper,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecipeFlowTopBar(
              closeKey: KochmodusCookingEditPage.closeKey,
              onClose: () => Navigator.of(context).maybePop(),
              caption: l10n.recipeCookingEditTitle,
            ),
            Expanded(
              child: value.when(
                data: (edit) => edit == null
                    ? Center(child: Text(l10n.kochmodusGone))
                    : _content(l10n, edit),
                error: (_, _) => AppErrorRetryView(
                  retryButtonKey: KochmodusCookingEditPage.retryKey,
                  message: l10n.recipeLoadFailed,
                  retryLabel: l10n.inventoryRetryAction,
                  onRetry: () => ref.invalidate(_provider),
                ),
                loading: () => const AppLoadingView(),
              ),
            ),
            if (edit != null)
              AppSnackBarFloor(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: FilledButton(
                    onPressed: edit.isSaving ? null : () => unawaited(_apply()),
                    child: Text(l10n.recipeCookingEditSave),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return ListenableBuilder(
      listenable: _ingredient,
      builder: (context, child) => AppLeaveGuard(
        isDirty:
            (edit?.hasChanges ?? false) || _ingredient.text.trim().isNotEmpty,
        title: l10n.commonDiscardChangesQuestion,
        consequence: l10n.recipeEditorDiscardBody,
        child: child!,
      ),
      child: scaffold,
    );
  }

  Widget _content(AppLocalizations l10n, KochmodusCookingEdit edit) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final run = edit.view.run;
    final rests = {for (final line in run.lines) cookRestLineId(line.id)};
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.recipeCookingEditNote,
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.recipePortionsLabel,
                  style: textTheme.titleMedium?.copyWith(color: colors.ink),
                ),
              ),
              PortionStepper(
                count: run.portions,
                onChanged: (portions) =>
                    _controller.change(CookingPortionsChange(portions)),
                lessTooltip: l10n.cookedPortionsLess,
                moreTooltip: l10n.cookedPortionsMore,
                countKey: KochmodusCookingEditPage.portionsKey,
                lessKey: KochmodusCookingEditPage.lessKey,
                moreKey: KochmodusCookingEditPage.moreKey,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in edit.view.lines)
                // A line left out has left, and a rest belongs to its line.
                if (!rests.contains(line.line.id) &&
                    (line.line.settlement is! LineIgnored || line.notCounted))
                  KochmodusCookingEditRow(
                    key: ValueKey(line.line.id),
                    line: line,
                    onAmount: () => unawaited(_askAmount(line, run.portions)),
                    onRemove: () =>
                        _controller.change(CookingRemoveChange(line.line.id)),
                  ),
            ],
          ),
          if (edit.split case final split?)
            RecipeSplitNote(
              count: split.count,
              onMerge: _controller.mergeSplit,
            ),
          if (_isAdding)
            RecipeLineAddField(
              fieldKey: const ValueKey<String>('cooking-edit-add-line'),
              controller: _ingredient,
              hint: l10n.cookbookEditIngredientHint,
              addTooltip: l10n.cookbookGuidedAddIngredient,
              onAdd: _controller.addIngredients,
              autofocus: true,
            )
          else
            TextButton.icon(
              onPressed: () => setState(() => _isAdding = true),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.cookbookGuidedAddIngredient),
            ),
        ],
      ),
    );
  }
}
