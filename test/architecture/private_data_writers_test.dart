import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Private and household collections that must only be written as encrypted
/// payloads.
const _privateCollectionNames = <String>[
  'calorie_entries',
  'planned_entries',
  'calorie_settings',
  'health_weights',
  'health_weight_samples',
  'calorie_product_overrides',
  'progress_photos',
  'ai_chef_settings',
  'inventory_settings',
  'burn_week_run_state',
  'inventory_items',
  'shopping_list_items',
  'shopping_shelf_choices',
  'item_icon_choices',
  'prepared_meals',
  'prepared_meal_templates',
  'kitchen_utensils',
  'inventory_discard_events',
  'inventory_activity_events',
  'cook_runs',
  'recipe_last_cooks',
  'recipe_versions',
  'recipe_ai_pictures',
];

/// Files that encrypt what they write to the private collections.
const _allowedFiles = <String>{
  'lib/core/data/item_icon_choice_repository.dart',
  'lib/features/ai_chef/data/ai_chef_exclusions_repository.dart',
  'lib/features/auth/data/private_data_paths.dart',
  'lib/features/auth/data/user_data_key_repository.dart',
  'lib/features/calories/data/burn_week_run_state_repository.dart',
  'lib/features/calories/data/calorie_log_repository.dart',
  'lib/features/calories/data/calorie_product_cache_repository.dart',
  'lib/features/calories/data/calorie_settings_repository.dart',
  'lib/features/calories/data/planned_entry_repository.dart',
  'lib/features/inventory/data/recipe_version_repository.dart',
  'lib/features/health/data/health_weight_sample_repository.dart',
  'lib/features/health/data/firestore_manual_health_weight_repository.dart',
  'lib/features/health/data/progress_photo_repository.dart',
  'lib/features/household/data/household_key_repository.dart',
  'lib/features/inventory/data/cooked_meal_repository.dart',
  'lib/features/inventory/data/inventory_activity_event_repository.dart',
  'lib/features/inventory/data/inventory_item_store.dart',
  'lib/features/inventory/data/meal_stock_repository.dart',
  'lib/features/inventory/data/prepared_meal_store.dart',
  'lib/features/inventory/data/rest_to_stock_question_repository.dart',
  'lib/features/inventory/data/prepared_meal_template_store.dart',
  'lib/features/kitchen_utensils/data/kitchen_utensil_store.dart',
  'lib/features/recipes/data/cook_run_repository.dart',
  'lib/features/recipes/data/recipe_ai_picture_repository.dart',
  'lib/features/recipes/data/recipe_last_cook_repository.dart',
  'lib/features/settings/data/item_icon_requests_repository.dart',
  'lib/features/shoppinglist/data/shopping_list_repository.dart',
  'lib/features/shoppinglist/data/shopping_shelf_choice_repository.dart',
  'lib/features/inventory/data/firestore_inventory_calorie_entry_commit_store.dart',
  'lib/features/inventory/data/prepared_meal_calorie_entry_commit_store.dart',
};

void main() {
  test('only encrypting files name the private collections', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('.g.dart'));
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (_allowedFiles.contains(path)) continue;
      final source = file.readAsStringSync();
      for (final name in _privateCollectionNames) {
        if (source.contains("'$name'")) {
          offenders.add('$path names $name');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Private and household data must be written through a repository '
          'that encrypts it with the user data key or the household key. '
          'Add a new writer here only after it encrypts its payload.',
    );
  });
}
