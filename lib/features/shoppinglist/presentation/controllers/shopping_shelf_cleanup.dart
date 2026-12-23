import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';

part 'shopping_shelf_cleanup.g.dart';

/// Temporary migration, added in 3.12.0: removed in 3.15.0. Deletes the shelf
/// choices the household stored, while the list page watches it. It waits
/// for the update status, since an app below the minimum version must not
/// change stored data. It never fails and shows nothing; a delete that did not
/// happen is tried again at a later opening of the list.
@riverpod
Future<void> shoppingShelfCleanup(Ref ref) async {
  final repository = ref.watch(shoppingShelfChoiceRepositoryProvider);
  final preferences = ref.watch(appPreferencesProvider);
  final status = ref.watch(appUpdateStatusProvider).value;
  if (status == null || status is AppUpdateRequired) return;
  try {
    await repository.deleteStoredChoices(preferences);
  } on Object catch (error, stackTrace) {
    log(
      'Failed to delete the shelf choices.',
      name: 'shoppingShelfCleanup',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
