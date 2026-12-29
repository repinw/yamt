import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_edit_draft.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_edit_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_edit_input_sheet.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_split_note.dart';
import 'package:yamt/features/inventory/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The ingredient lines of "Bearbeiten", with the note about a split line.
class RecipeEditLines extends ConsumerWidget {
  /// Creates the lines of the editor of [recipeId] and [versionId].
  const new({required this.recipeId, required this.versionId, super.key});

  /// Key of the field for a new amount.
  static const amountFieldKey = ValueKey<String>(
    'ingredient_amount_edit-field',
  );

  /// Key of the field for another food.
  static const swapFieldKey = ValueKey<String>('recipe-editor-swap-field');

  /// Key of the line at [index].
  static ValueKey<String> rowKey(int index) =>
      ValueKey<String>('recipe-editor-row-$index');

  /// Key of the amount button of the line at [index].
  static ValueKey<String> amountKey(int index) =>
      ValueKey<String>('ingredient_amount_edit-$index');

  /// Key of "Austauschen" of the line at [index].
  static ValueKey<String> swapKey(int index) =>
      ValueKey<String>('recipe-editor-swap-$index');

  /// Key of "Entfernen" of the line at [index].
  static ValueKey<String> removeKey(int index) =>
      ValueKey<String>('recipe-editor-remove-$index');

  /// The saved recipe.
  final String recipeId;

  /// The Fassung the edit starts from; `null` for the Original.
  final String? versionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final provider = recipeEditControllerProvider(recipeId, versionId);
    final edit = ref.watch(provider).requireValue!;
    RecipeEditController controller() => ref.read(provider.notifier);
    final draft = edit.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppIngredientRows(
          ingredients: [
            for (final (index, row) in draft.rows.indexed)
              _ingredient(
                l10n,
                draft,
                index,
                onAmount: () {
                  final parts = row.partsFor(draft.portions);
                  unawaited(
                    _ask(
                      context,
                      title: parts.food,
                      fieldKey: amountFieldKey,
                      initial: parts.number,
                      unit: parts.unit,
                      isNumber: true,
                      apply: (typed) => controller().change(
                        (draft) => draft.withAmount(index, typed),
                      ),
                    ),
                  );
                },
                onSwap: () => unawaited(
                  _ask(
                    context,
                    title: l10n.recipeLineSwapAction,
                    fieldKey: swapFieldKey,
                    apply: (typed) => controller().change(
                      (draft) => draft.withSwap(index, typed),
                    ),
                  ),
                ),
                onRemove: () =>
                    controller().change((draft) => draft.withoutRow(index)),
              ),
          ],
        ),
        if (edit.split case final split?)
          RecipeSplitNote(
            count: split.count,
            onMerge: () => controller().mergeSplit(),
          ),
      ],
    );
  }

  // The row of the line at [index]: its underlined amount asks for another
  // one, and "Austauschen" and "Entfernen" stand at its end.
  static AppIngredient _ingredient(
    AppLocalizations l10n,
    RecipeEditDraft draft,
    int index, {
    required VoidCallback onAmount,
    required VoidCallback onSwap,
    required VoidCallback onRemove,
  }) {
    final row = draft.rows[index];
    final parts = row.partsFor(draft.portions);
    final values = draft.nutritionOf(index);
    return AppIngredient(
      id: 'edit-$index',
      key: rowKey(index),
      name: parts.food,
      picture: RecipeLinePicture(
        line: row.textFor(draft.portions),
        icon: draft.saved.recipeLineIcons[recipeLineIconKey(row.text)],
        fillsFrame: true,
      ),
      // A line without an amount can get one.
      amount: parts.amount ?? l10n.eatPageCombineAmount,
      kcal: values?.kcal,
      fat: values?.fat,
      carbs: values?.carbs,
      protein: values?.protein,
      isEstimated: true,
      notes: [?_changeNote(l10n, draft.changeOf(index))],
      onAmountTap: onAmount,
      buttons: [
        (
          key: swapKey(index),
          icon: Icons.swap_horiz_rounded,
          tooltip: l10n.recipeLineSwapAction,
          onPressed: onSwap,
        ),
        (
          key: removeKey(index),
          icon: Icons.close_rounded,
          tooltip: l10n.cookbookRemoveAction,
          onPressed: onRemove,
        ),
      ],
    );
  }

  // "statt …" for a line that differs from the Original's.
  static String? _changeNote(
    AppLocalizations l10n,
    RecipeDifferencePart? change,
  ) => switch (change) {
    RecipeAmountChanged(:final originalAmount, :final unit) =>
      l10n.kochmodusTileReplacedState(
        unit == null ? originalAmount : '$originalAmount $unit',
      ),
    RecipeFoodSwapped(:final originalFood, originalAmount: final amount?) =>
      l10n.kochmodusTileReplacedState('$amount $originalFood'),
    RecipeFoodSwapped(:final originalFood) => l10n.recipeRowSwapped(
      originalFood,
    ),
    _ => null,
  };

  static Future<void> _ask(
    BuildContext context, {
    required String title,
    required Key fieldKey,
    required ValueChanged<String> apply,
    String initial = '',
    String? unit,
    bool isNumber = false,
  }) async {
    final typed = await showAppSheet<String>(
      context,
      builder: (context) => RecipeEditInputSheet(
        title: title,
        fieldKey: fieldKey,
        initial: initial,
        unit: unit,
        isNumber: isNumber,
      ),
    );
    if (typed != null && context.mounted) apply(typed);
  }
}
