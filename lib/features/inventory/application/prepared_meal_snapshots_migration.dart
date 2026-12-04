import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_migration_pass.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_snapshot_migration.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'prepared_meal_snapshots_migration.g.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Starts the pass
/// over the stored prepared meals after [loaded], their first list, and
/// returns [loaded].
Future<List<PreparedMeal>> migrateOldMealSnapshots(
  Ref ref,
  Future<List<PreparedMeal>> loaded,
) => _start(ref, ref.read(preparedMealRepositoryProvider), loaded);

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the stored
/// Kochbuch templates once, which notes those with a snapshot without
/// `never_stocked`, and starts the pass over them. A provider of its own that
/// `app.dart` listens to for the whole app life: the template controller is
/// auto-dispose and the Kochbuch does not use it, so a pass started there is
/// abandoned. Rebuilds with the household, because its repository does.
@riverpod
Future<void> preparedMealTemplatesMigration(Ref ref) async {
  final repository = ref.watch(preparedMealTemplateRepositoryProvider);
  try {
    await _start(ref, repository, repository.readAll());
  } on Object catch (error, stackTrace) {
    log(
      'Old template snapshots stay unmigrated.',
      name: 'PreparedMealSnapshotsMigration',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// The documents that held a snapshot without `never_stocked` at the last
/// full read are repaired one by one, each in a transaction on what the
/// server holds then, which writes that field alone. A document that is gone
/// or cannot be written now (offline) is left; the next start picks it up. A
/// repository that cannot repair (the in-memory ones) is left alone.
Future<List<PreparedMeal>> _start(
  Ref ref,
  Object repository,
  Future<List<PreparedMeal>> loaded,
) {
  if (repository is OldSnapshotMigratable) {
    final migratable = repository;
    unawaited(
      runInventoryMigrationPass(
        ref,
        repository,
        name: 'PreparedMealSnapshotsMigration',
        hasWork: () async {
          await loaded;
          return migratable.oldSnapshotIds.isNotEmpty;
        },
        migrate: () async {
          for (final id in migratable.oldSnapshotIds.toList()) {
            try {
              await migratable.migrateOldSnapshots(id);
            } on Object catch (error, stackTrace) {
              log(
                'Old snapshots of $id stay unmigrated.',
                name: 'PreparedMealSnapshotsMigration',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }
        },
      ),
    );
  }
  return loaded;
}
