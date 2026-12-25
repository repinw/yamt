import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/models/'
    'recipe_editor_route_args.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'free_cooking_discard_dialog.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_edit_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_form.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_flow_top_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Writes a new recipe: photo, name, portions, ingredient lines, and steps.
/// With [recipeId] it is "Bearbeiten" of that saved recipe
/// ([RecipeEditView]).
class RecipeEditorPage extends ConsumerStatefulWidget {
  /// Creates the editor; a new recipe without [recipeId].
  const new({
    this.recipeId,
    this.args = const RecipeEditorRouteArgs(),
    super.key,
  });

  /// Key of the close button.
  static const closeKey = ValueKey<String>('recipe-editor-close');

  /// Key of the retry button after a load failure.
  static const retryKey = ValueKey<String>('recipe-editor-retry');

  /// Key of "Rezept nicht gefunden".
  static const notFoundKey = ValueKey<String>('recipe-editor-not-found');

  /// The saved recipe to change; `null` for a new one.
  final String? recipeId;

  /// How a new recipe's editor starts.
  final RecipeEditorRouteArgs args;

  @override
  ConsumerState<RecipeEditorPage> createState() => _RecipeEditorPageState();
}

class _RecipeEditorPageState extends ConsumerState<RecipeEditorPage> {
  /// This editor's own draft: it never shares it with another one, such as
  /// one that a shared text opens on top.
  final String _editorId = const Uuid().v4();

  /// Whether a typed line waits in a field that adds lines. Only what
  /// depends on it listens, so typing does not rebuild the fields.
  final _hasPendingLine = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hasPendingLine.dispose();
    super.dispose();
  }

  Future<void> _confirmClose() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showFreeCookingDiscardDialog(
      context,
      title: l10n.recipeEditorDiscardTitle,
      body: l10n.recipeEditorDiscardBody,
    );
    if (discard && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recipeId = widget.recipeId;
    // A saved recipe has its own page: the lines become a Fassung.
    if (recipeId != null) return RecipeEditView(recipeId: recipeId);
    final recipeUrl = widget.args.recipeUrl;
    final sharedText = widget.args.sharedText;
    final editor = ref.watch(recipeEditorControllerProvider(_editorId));
    final isBusy = editor.isBusy;

    // A scan or a save finishes before the page closes, and leaving unsaved
    // input asks first.
    return ValueListenableBuilder<bool>(
      valueListenable: _hasPendingLine,
      child: RecipeEditorForm(
        editorId: _editorId,
        args: widget.args,
        onPendingChanged: (pending) => _hasPendingLine.value = pending,
      ),
      builder: (context, hasPendingLine, body) {
        final hasUnsaved = hasPendingLine || editor.draft.hasChanges;
        return PopScope(
          canPop: !isBusy && !hasUnsaved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !isBusy) unawaited(_confirmClose());
          },
          child: Scaffold(
            backgroundColor: FoodLabelColors.of(context).paper,
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RecipeFlowTopBar(
                    closeKey: RecipeEditorPage.closeKey,
                    onClose: isBusy
                        ? null
                        : hasUnsaved
                        ? () => unawaited(_confirmClose())
                        : () => context.pop(),
                    caption: switch (Uri.tryParse(recipeUrl ?? '')?.host) {
                      final host? when host.isNotEmpty => host.replaceFirst(
                        'www.',
                        '',
                      ),
                      _ when sharedText != null =>
                        l10n.recipeEditorSharedKicker,
                      _ => l10n.cookbookNewRecipeTitle,
                    },
                  ),
                  Expanded(child: body!),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
