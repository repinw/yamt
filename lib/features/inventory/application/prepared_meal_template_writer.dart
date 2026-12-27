import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';

part 'prepared_meal_template_writer.g.dart';

/// The writer that adds, deletes, and restores cookbook templates.
@riverpod
PreparedMealTemplateWriter preparedMealTemplateWriter(Ref ref) =>
    PreparedMealTemplateWriter(
      repository: ref.watch(preparedMealTemplateRepositoryProvider),
      clock: ref.watch(clockProvider),
    );

/// Adds, deletes, and restores cookbook templates.
class PreparedMealTemplateWriter {
  /// Creates the writer.
  const new({required this._repository, required this._clock});

  static const _uuid = Uuid();

  final PreparedMealTemplateRepository _repository;
  final DateTime Function() _clock;

  /// Saves [meal] as a new cookbook template with its ingredients and
  /// amounts, and returns the template. [id] is its id when the caller needs
  /// it before the save. Throws when the save fails.
  Future<PreparedMeal> addFromMeal(PreparedMeal meal, {String? id}) async {
    final template = meal.asTemplate(id: id ?? _uuid.v4(), now: _clock());
    if (!await _repository.save(template)) {
      throw StateError('The cookbook template was not saved.');
    }
    return template;
  }

  /// Saves [importedRecipe] as a new cookbook template without nutrition and
  /// returns the template. [name] and [totalPortions] win over the title and
  /// the servings of the recipe. Throws when the save fails.
  Future<PreparedMeal> addImportedRecipe({
    required PreparedMealRecipeImport importedRecipe,
    String name = '',
    int? totalPortions,
  }) async {
    final resolvedName = _resolveRecipeTemplateName(
      name: name,
      importedTitle: importedRecipe.title,
      recipeUrl: importedRecipe.recipeUrl,
    );
    if (resolvedName == null) {
      throw ArgumentError.value(
        importedRecipe.recipeUrl,
        'importedRecipe.recipeUrl',
        'The recipe has no name, no title, and no readable address.',
      );
    }
    final portions = _resolveRecipeTemplatePortions(
      requestedPortions: totalPortions,
      importedServings: importedRecipe.servings,
    );
    final now = _clock();
    final template = PreparedMeal(
      id: _uuid.v4(),
      name: resolvedName,
      imageUrl: importedRecipe.imageUrl,
      recipeUrl: importedRecipe.recipeUrl,
      recipeIngredients: importedRecipe.ingredients,
      recipeInstructions: importedRecipe.instructions,
      totalPortions: portions,
      remainingPortions: portions,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      createdAt: now,
      updatedAt: now,
      components: const [],
    );
    if (!await _repository.save(template)) {
      throw StateError('The cookbook template was not saved.');
    }
    return template;
  }

  /// Deletes the template [templateId] alone. Throws when it is not
  /// deleted.
  Future<void> delete(String templateId) async {
    if (!await _repository.delete(templateId)) {
      throw StateError('The cookbook template was not deleted.');
    }
  }

  /// Writes [template] back, for the undo of a delete. Throws when it is not
  /// saved.
  Future<void> restore(PreparedMeal template) async {
    if (!await _repository.save(template)) {
      throw StateError('The cookbook template was not restored.');
    }
  }

  /// Pins [template] to the top of the Kochbuch for the household, or takes
  /// the pin off, without waiting for the server. Nothing else of the
  /// template changes. Throws when it is not saved.
  Future<void> setPinned(PreparedMeal template, {required bool pinned}) async {
    final changed = template.copyWith(pinned: pinned ? true : null);
    if (!await _repository.save(changed)) {
      throw StateError('The pin of the cookbook template was not saved.');
    }
  }
}

/// The name that a cookbook template gets from an imported recipe: the
/// trimmed [name], else the trimmed [importedTitle], else a title made from
/// the last usable path segment of [recipeUrl], else its host. `null` when
/// [recipeUrl] cannot be parsed.
String? _resolveRecipeTemplateName({
  required String name,
  required String importedTitle,
  required String recipeUrl,
}) {
  final trimmedName = name.trim();
  if (trimmedName.isNotEmpty) {
    return trimmedName;
  }
  final trimmedImportedTitle = importedTitle.trim();
  if (trimmedImportedTitle.isNotEmpty) {
    return trimmedImportedTitle;
  }

  final uri = Uri.tryParse(recipeUrl);
  if (uri == null) {
    return null;
  }
  for (final segment in uri.pathSegments.reversed) {
    final title = _titleFromPathSegment(segment);
    if (title != null) {
      return title;
    }
  }
  return uri.host;
}

/// The portions of a cookbook template from an imported recipe: the
/// requested ones when positive, else the imported servings when positive,
/// else one.
int _resolveRecipeTemplatePortions({
  required int? requestedPortions,
  required int importedServings,
}) {
  if (requestedPortions != null && requestedPortions > 0) {
    return requestedPortions;
  }
  if (importedServings > 0) {
    return importedServings;
  }
  return 1;
}

String? _titleFromPathSegment(String segment) {
  final trimmedSegment = Uri.decodeComponent(segment).trim();
  if (trimmedSegment.isEmpty) {
    return null;
  }

  final withoutExtension = trimmedSegment.replaceFirst(
    RegExp(r'\.[A-Za-z0-9]+$'),
    '',
  );
  final withoutSeparators = withoutExtension
      .replaceAll(RegExp('[-_]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (withoutSeparators.isEmpty ||
      RegExp(r'^\d+$').hasMatch(withoutSeparators)) {
    return null;
  }
  if (withoutSeparators.length < 2) {
    return null;
  }

  return withoutSeparators.split(' ').map(capitalizeFirst).join(' ');
}
