import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'prepared_meal_templates.g.dart';

/// The one live list of the cookbook templates of the household, as stored.
/// Every reader of the list reads this provider; one retry is one
/// `ref.invalidate(preparedMealTemplatesProvider)`.
/// `PreparedMealTemplateWriter` writes; the stream brings what it wrote.
@riverpod
Stream<List<PreparedMeal>> preparedMealTemplates(Ref ref) =>
    ref.watch(preparedMealTemplateRepositoryProvider).watchAll();
