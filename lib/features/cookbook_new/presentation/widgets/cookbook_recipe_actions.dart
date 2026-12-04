import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/home_action_entry.dart';
import 'package:yamt/features/cookbook_new/presentation/models/'
    'recipe_editor_route_args.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_idea_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_link_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Keys of the entries of the menu "Neues Rezept".
abstract final class CookbookRecipeActionKeys {
  /// Entry that scans pages of a recipe.
  static const scan = ValueKey<String>('cookbook-new-recipe-scan');

  /// Entry that pastes a list.
  static const paste = ValueKey<String>('cookbook-new-recipe-paste');

  /// Entry that starts the guided typing.
  static const type = ValueKey<String>('cookbook-new-recipe-type');

  /// Entry that reads a link.
  static const link = ValueKey<String>('cookbook-new-recipe-link');

  /// Entry that asks the AI for a recipe idea.
  static const idea = ValueKey<String>('cookbook-new-recipe-idea');
}

/// The ways to add a recipe, which the lime "Rezept" button of the Kochbuch
/// opens as the menu "Neues Rezept": scan, paste a list, type it, read a
/// link, or get an idea.
List<HomeActionSection> cookbookRecipeActions(
  BuildContext context,
  WidgetRef ref,
) {
  final l10n = AppLocalizations.of(context)!;
  void openEditor(RecipeEditorStart start) => unawaited(
    context.push(
      AppRoutes.homeRecipeNew,
      extra: RecipeEditorRouteArgs(start: start),
    ),
  );
  return [
    HomeActionSection(
      title: l10n.cookbookNewRecipeTitle,
      entries: [
        HomeActionEntry(
          key: CookbookRecipeActionKeys.scan,
          icon: Icons.document_scanner_outlined,
          title: l10n.cookbookNewRecipeScan,
          description: l10n.cookbookNewRecipeScanLine,
          onSelected: () => openEditor(RecipeEditorStart.scan),
        ),
        HomeActionEntry(
          key: CookbookRecipeActionKeys.paste,
          icon: Icons.content_paste_rounded,
          title: l10n.cookbookNewRecipePaste,
          description: l10n.cookbookNewRecipePasteLine,
          onSelected: () => openEditor(RecipeEditorStart.paste),
        ),
        HomeActionEntry(
          key: CookbookRecipeActionKeys.type,
          icon: Icons.edit_outlined,
          title: l10n.cookbookNewRecipeType,
          description: l10n.cookbookNewRecipeTypeLine,
          onSelected: () =>
              unawaited(context.push<void>(AppRoutes.homeRecipeGuided)),
        ),
        HomeActionEntry(
          key: CookbookRecipeActionKeys.link,
          icon: Icons.add_link_rounded,
          title: l10n.cookbookNewRecipeLink,
          description: l10n.cookbookNewRecipeLinkLine,
          onSelected: () => unawaited(RecipeLinkFlow.start(context, ref)),
        ),
        HomeActionEntry(
          key: CookbookRecipeActionKeys.idea,
          icon: Icons.auto_awesome_rounded,
          title: l10n.aiChefIdeaTitle,
          description: l10n.cookbookNewRecipeIdeaLine,
          onSelected: () => unawaited(RecipeIdeaFlow.start(context)),
        ),
      ],
    ),
  ];
}
