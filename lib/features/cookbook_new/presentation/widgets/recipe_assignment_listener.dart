import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_ai_pictures_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_assignments_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Starts the background work of the Kochbuch: the filling in of the step
/// assignment of its recipes ([RecipeAssignmentsController]), of which it
/// tells the cook when the AI did not answer for a recipe that was just saved,
/// and their AI pictures ([RecipeAiPicturesController]). Wraps the app below
/// its `ScaffoldMessenger`.
class RecipeAssignmentListener extends ConsumerWidget {
  /// Creates the listener around [child].
  const new({required this.child, super.key});

  /// The key of the notice that the AI did not answer.
  static const noticeKey = ValueKey<String>('recipe-assignment-notice');

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..listen(recipeAiPicturesControllerProvider, (_, _) {})
      ..listen(recipeAssignmentsControllerProvider, (previous, next) {
        if (next.length > (previous?.length ?? 0)) {
          ScaffoldMessenger.of(context).showAppSnackBar(
            AppLocalizations.of(context)!.recipeAssignmentNoAnswer,
            tone: AppSnackBarTone.info,
            key: noticeKey,
          );
        }
      });
    return child;
  }
}
