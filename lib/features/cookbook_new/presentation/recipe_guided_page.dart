import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_state.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'free_cooking_discard_dialog.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_bottom_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_ingredients_step.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_name_step.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_progress.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_steps_step.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Selbst tippen": a new recipe in three pages with one question each: the
/// name and portions, the ingredients, and the optional steps. The close
/// button leaves, the back button goes one page back, and the main button of
/// a page stays locked until the page has what it asks for.
class RecipeGuidedPage extends ConsumerStatefulWidget {
  /// Creates the guided page.
  const new({super.key});

  /// Key of the close and back button.
  static const leaveKey = ValueKey<String>('recipe-guided-leave');

  /// Key of the progress bar under the title.
  static const ValueKey<String> progressKey = RecipeGuidedProgress.barKey;

  /// Key of the main button.
  static const nextKey = ValueKey<String>('recipe-guided-next');

  @override
  ConsumerState<RecipeGuidedPage> createState() => _RecipeGuidedPageState();
}

class _RecipeGuidedPageState extends ConsumerState<RecipeGuidedPage> {
  /// This page's own draft, shared with no other editor.
  final String _editorId = const Uuid().v4();
  final _name = TextEditingController();
  final _ingredient = TextEditingController();
  final _step = TextEditingController();

  /// The page shown, counted from 0.
  var _page = 0;

  RecipeEditorController get _controller =>
      ref.read(recipeEditorControllerProvider(_editorId, null).notifier);

  @override
  void dispose() {
    _name.dispose();
    _ingredient.dispose();
    _step.dispose();
    super.dispose();
  }

  void _goTo(int page) => setState(() => _page = page);

  /// Adds the typed ingredient that is not added yet, then shows page 3.
  void _toSteps() {
    if (_ingredient.text.trim().isNotEmpty) {
      _controller.addIngredients(_ingredient.text);
      _ingredient.clear();
    }
    _goTo(2);
  }

  Future<void> _save() async {
    if (_step.text.trim().isNotEmpty) {
      _controller.addLine(.steps, _step.text);
      _step.clear();
    }
    await RecipeEditorFlow.save(context, _controller, isNew: true);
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

  /// Goes one page back, or leaves from the first one, asking first when
  /// something would be lost.
  void _leave({required bool hasUnsaved}) {
    if (_page > 0) {
      _goTo(_page - 1);
    } else if (hasUnsaved) {
      unawaited(_confirmClose());
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = recipeEditorControllerProvider(_editorId, null);
    // A scan or paste names the recipe while it has no name; the field shows
    // it.
    ref.listen(provider.select((editor) => editor.value?.draft.name), (
      _,
      name,
    ) {
      if (name != null && _name.text != name) _name.text = name;
    });
    final editor = ref.watch(provider).requireValue!;
    // The main button of the last page names itself by a step that is typed
    // but not added yet too.
    return ListenableBuilder(
      listenable: _step,
      builder: (context, _) => _buildPage(context, editor),
    );
  }

  Widget _buildPage(BuildContext context, RecipeEditorState editor) {
    final l10n = AppLocalizations.of(context)!;
    final draft = editor.draft;
    final name = draft.name.trim();
    final isBusy = editor.isBusy;
    final hasUnsaved = draft.hasChanges;

    final (body, label, onNext) = switch (_page) {
      0 => (
        RecipeGuidedNameStep(
          nameController: _name,
          onNameChanged: _controller.setName,
          portions: draft.portions,
          onPortionsChanged: _controller.setPortions,
          photo: draft.photo,
          onPhoto: () =>
              unawaited(RecipeEditorFlow.pickPhoto(context, _controller)),
        ),
        l10n.cookbookGuidedToIngredients,
        name.isEmpty ? null : () => _goTo(1),
      ),
      1 => (
        RecipeGuidedIngredientsStep(
          addController: _ingredient,
          editor: editor,
          onAdd: _controller.addIngredients,
          onChanged: (index, text) => RecipeEditorFlow.editLine(
            context,
            _controller,
            draft,
            .ingredients,
            index,
            text,
          ),
          onRemove: (index) => RecipeEditorFlow.removeLine(
            context,
            _controller,
            draft,
            .ingredients,
            index,
          ),
          onMerge: _controller.mergeSplit,
          onScan: isBusy
              ? null
              : () => unawaited(RecipeEditorFlow.scan(context, _controller)),
          onPaste: isBusy
              ? null
              : () => unawaited(RecipeEditorFlow.paste(context, _controller)),
        ),
        l10n.cookbookGuidedToSteps,
        draft.ingredients.isEmpty || isBusy ? null : _toSteps,
      ),
      _ => (
        RecipeGuidedStepsStep(
          addController: _step,
          steps: draft.steps,
          onAdd: (text) => _controller.addLine(.steps, text),
          onChanged: (index, text) => RecipeEditorFlow.editLine(
            context,
            _controller,
            draft,
            .steps,
            index,
            text,
          ),
          onRemove: (index) => RecipeEditorFlow.removeLine(
            context,
            _controller,
            draft,
            .steps,
            index,
          ),
        ),
        draft.steps.isEmpty && _step.text.trim().isEmpty
            ? l10n.cookbookGuidedSaveWithoutSteps
            : l10n.recipeFromListSave,
        isBusy ? null : () => unawaited(_save()),
      ),
    };

    return PopScope(
      canPop: _page == 0 && !isBusy && !hasUnsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isBusy) _leave(hasUnsaved: hasUnsaved);
      },
      child: Scaffold(
        backgroundColor: FoodLabelColors.of(context).paper,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                title: switch (_page) {
                  0 => l10n.cookbookGuidedStep1Title,
                  1 => l10n.cookbookGuidedStep2Title(name),
                  _ => l10n.cookbookGuidedStep3Title(name),
                },
                leaveLabel: _page == 0
                    ? l10n.cookbookGuidedClose
                    : l10n.cookbookGuidedBack,
                leaveIcon: _page == 0
                    ? Icons.close_rounded
                    : Icons.arrow_back_rounded,
                onLeave: isBusy ? null : () => _leave(hasUnsaved: hasUnsaved),
              ),
              RecipeGuidedProgress(filled: _page + 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: body,
                ),
              ),
              RecipeBottomBar(
                buttonKey: RecipeGuidedPage.nextKey,
                label: label,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.title,
    required this.leaveLabel,
    required this.leaveIcon,
    required this.onLeave,
  });

  final String title;
  final String leaveLabel;
  final IconData leaveIcon;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            key: RecipeGuidedPage.leaveKey,
            tooltip: leaveLabel,
            onPressed: onLeave,
            icon: Icon(leaveIcon),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: FoodLabelColors.of(context).muted),
            ),
          ),
        ],
      ),
    );
  }
}
