import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/application/recipe_line_icons.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_edit_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_edit_form.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_flow_top_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Bearbeiten" of the saved recipe [recipeId]: it starts from the Fassung the
/// recipe page shows. Changed lines, steps, and portions become a Fassung;
/// the Original stays as it is.
class RecipeEditView extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({required this.recipeId, super.key});

  /// The saved recipe.
  final String recipeId;

  @override
  ConsumerState<RecipeEditView> createState() => _RecipeEditViewState();
}

class _RecipeEditViewState extends ConsumerState<RecipeEditView> {
  late final String? _versionId;

  @override
  void initState() {
    super.initState();
    _versionId = ref
        .read(shownRecipeProvider(widget.recipeId))
        .value
        ?.versionId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = recipeEditControllerProvider(widget.recipeId, _versionId);
    ref.watch(recipeLineIconsProvider(widget.recipeId));
    final value = ref.watch(provider);
    Widget page(Widget body) => Scaffold(
      backgroundColor: FoodLabelColors.of(context).paper,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecipeFlowTopBar(
              closeKey: RecipeEditorPage.closeKey,
              onClose: () => context.pop(),
              caption: l10n.recipeEditorEdit,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
    return value.when(
      data: (edit) => edit == null
          ? page(
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Text(
                  l10n.recipeNotFound,
                  key: RecipeEditorPage.notFoundKey,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : RecipeEditForm(recipeId: widget.recipeId, versionId: _versionId),
      error: (_, _) => page(
        AppErrorRetryView(
          retryButtonKey: RecipeEditorPage.retryKey,
          message: l10n.recipeLoadFailed,
          retryLabel: l10n.inventoryRetryAction,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
      loading: () => page(const AppLoadingView()),
    );
  }
}
