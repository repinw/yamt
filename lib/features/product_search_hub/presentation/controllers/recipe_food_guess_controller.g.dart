// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_food_guess_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Finds a food for a recipe line whose cook does not want to pick one
/// ("Egal, irgendeins"): the plain food of the search server's list, and
/// the AI only for what the list does not know. The state is loading while it
/// works and holds the error of a failed estimate.

@ProviderFor(RecipeFoodGuessController)
final recipeFoodGuessControllerProvider = RecipeFoodGuessControllerProvider._();

/// Finds a food for a recipe line whose cook does not want to pick one
/// ("Egal, irgendeins"): the plain food of the search server's list, and
/// the AI only for what the list does not know. The state is loading while it
/// works and holds the error of a failed estimate.
final class RecipeFoodGuessControllerProvider
    extends $NotifierProvider<RecipeFoodGuessController, AsyncValue<void>> {
  /// Finds a food for a recipe line whose cook does not want to pick one
  /// ("Egal, irgendeins"): the plain food of the search server's list, and
  /// the AI only for what the list does not know. The state is loading while it
  /// works and holds the error of a failed estimate.
  RecipeFoodGuessControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeFoodGuessControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeFoodGuessControllerHash();

  @$internal
  @override
  RecipeFoodGuessController create() => RecipeFoodGuessController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$recipeFoodGuessControllerHash() =>
    r'3ee4b7d7dac3f6ae8f24e1b9fcb6cff6acd29b7a';

/// Finds a food for a recipe line whose cook does not want to pick one
/// ("Egal, irgendeins"): the plain food of the search server's list, and
/// the AI only for what the list does not know. The state is loading while it
/// works and holds the error of a failed estimate.

abstract class _$RecipeFoodGuessController extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
