import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';

part 'prepared_meal_templates.g.dart';

/// The one live list of the cookbook templates of the household, as stored.
/// Every reader of the list reads this provider; one retry is one
/// `ref.invalidate(preparedMealTemplatesProvider)`.
/// `PreparedMealTemplateWriter` writes; the stream brings what it wrote.
@riverpod
Stream<List<PreparedMeal>> preparedMealTemplates(Ref ref) {
  // The icons of recipe lines also serve same-named items (#967).
  final icons = ref.watch(itemIconsProvider.notifier);
  return ref.watch(preparedMealTemplateRepositoryProvider).watchAll().map((
    templates,
  ) {
    // Later: a provider may not change another one while it builds.
    scheduleMicrotask(() {
      if (ref.mounted) icons.report('recipes', recipeKnownIcons(templates));
    });
    return templates;
  });
}
