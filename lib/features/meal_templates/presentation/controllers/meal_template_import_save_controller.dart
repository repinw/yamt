import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';

part 'meal_template_import_save_controller.g.dart';

/// Saves an imported recipe as a cookbook template.
@riverpod
class MealTemplateImportSaveController
    extends _$MealTemplateImportSaveController {
  @override
  FutureOr<void> build() {}

  /// Saves [importedRecipe] as a new cookbook template and returns its id.
  /// [name] and [totalPortions] win over the title and the servings of the
  /// recipe. Returns `null` when the save fails. The save finishes even when
  /// the page closes meanwhile.
  Future<String?> save({
    required PreparedMealRecipeImport importedRecipe,
    required String name,
    required int? totalPortions,
  }) async {
    final link = ref.keepAlive();
    try {
      final template = await ref
          .read(preparedMealTemplateWriterProvider)
          .addImportedRecipe(
            importedRecipe: importedRecipe,
            name: name,
            totalPortions: totalPortions,
          );
      return template.id;
    } on Object catch (error, stackTrace) {
      log(
        'Saving the imported recipe as a template failed.',
        name: 'MealTemplateImportSaveController',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      link.close();
    }
  }
}
