// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meal_snapshots_migration.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the stored
/// Kochbuch templates once, which notes those with a snapshot without
/// `never_stocked`, and starts the pass over them. A provider of its own that
/// `app.dart` listens to for the whole app life: the template controller is
/// auto-dispose and the Kochbuch does not use it, so a pass started there is
/// abandoned. Rebuilds with the household, because its repository does.

@ProviderFor(preparedMealTemplatesMigration)
final preparedMealTemplatesMigrationProvider =
    PreparedMealTemplatesMigrationProvider._();

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the stored
/// Kochbuch templates once, which notes those with a snapshot without
/// `never_stocked`, and starts the pass over them. A provider of its own that
/// `app.dart` listens to for the whole app life: the template controller is
/// auto-dispose and the Kochbuch does not use it, so a pass started there is
/// abandoned. Rebuilds with the household, because its repository does.

final class PreparedMealTemplatesMigrationProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the stored
  /// Kochbuch templates once, which notes those with a snapshot without
  /// `never_stocked`, and starts the pass over them. A provider of its own that
  /// `app.dart` listens to for the whole app life: the template controller is
  /// auto-dispose and the Kochbuch does not use it, so a pass started there is
  /// abandoned. Rebuilds with the household, because its repository does.
  PreparedMealTemplatesMigrationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealTemplatesMigrationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preparedMealTemplatesMigrationHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return preparedMealTemplatesMigration(ref);
  }
}

String _$preparedMealTemplatesMigrationHash() =>
    r'0d23f72b0f13a2d55282a09bd437ee0c7183dec9';
