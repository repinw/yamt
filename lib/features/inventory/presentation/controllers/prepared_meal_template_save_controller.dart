import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';

part 'prepared_meal_template_save_controller.g.dart';

const _logName = 'PreparedMealTemplateSaveController';

/// Saves a Vorrat meal as a cookbook template, and undoes that save.
@riverpod
class PreparedMealTemplateSaveController
    extends _$PreparedMealTemplateSaveController {
  @override
  FutureOr<void> build() {}

  /// Saves [meal] as a new cookbook template and returns its id. Returns
  /// `null` when the meal cannot be a template or the save fails. The save
  /// finishes even when the page closes meanwhile.
  Future<String?> saveFromMeal(PreparedMeal meal) async {
    if (!meal.canBeTemplate) {
      return null;
    }
    final link = ref.keepAlive();
    try {
      final template = await ref
          .read(preparedMealTemplateWriterProvider)
          .addFromMeal(meal);
      return template.id;
    } on Object catch (error, stackTrace) {
      log(
        'Saving the meal as a template failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      link.close();
    }
  }

  /// Deletes the template [templateId] that [saveFromMeal] saved. Returns
  /// `false`, and writes nothing, when no template with that id is stored
  /// anymore or the delete fails.
  Future<bool> undoSave(String templateId) async {
    if (templateId.trim().isEmpty) {
      return false;
    }
    final link = ref.keepAlive();
    try {
      final writer = ref.read(preparedMealTemplateWriterProvider);
      final templates = await ref
          .read(preparedMealTemplateRepositoryProvider)
          .readAll();
      if (!templates.any((template) => template.id == templateId)) {
        return false;
      }
      await writer.delete(templateId);
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Undoing the template save failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      link.close();
    }
  }
}
