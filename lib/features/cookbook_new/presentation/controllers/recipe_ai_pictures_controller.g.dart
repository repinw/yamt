// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ai_pictures_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gets the recipes of the Kochbuch without a picture their AI picture, one at
/// a time, in the order the Kochbuch shows them.
///
/// Each recipe is looked at once a day, and again after the list showed it
/// with a picture that is gone now. A failed read or write leaves the recipe
/// for the next time the network, the app, or the list changes. Two failed
/// pictures in a row stop it until the next day; the phone keeps the count, so
/// a restart does not end the stop, and it starts nothing before it has read
/// the count. It starts nothing while the app is hidden or offline, or on
/// emulators. It waits for the update status and stays off while the app needs
/// an update, so a raised minimum version stops the paying; an unknown or
/// failed check keeps it off.

@ProviderFor(RecipeAiPicturesController)
final recipeAiPicturesControllerProvider =
    RecipeAiPicturesControllerProvider._();

/// Gets the recipes of the Kochbuch without a picture their AI picture, one at
/// a time, in the order the Kochbuch shows them.
///
/// Each recipe is looked at once a day, and again after the list showed it
/// with a picture that is gone now. A failed read or write leaves the recipe
/// for the next time the network, the app, or the list changes. Two failed
/// pictures in a row stop it until the next day; the phone keeps the count, so
/// a restart does not end the stop, and it starts nothing before it has read
/// the count. It starts nothing while the app is hidden or offline, or on
/// emulators. It waits for the update status and stays off while the app needs
/// an update, so a raised minimum version stops the paying; an unknown or
/// failed check keeps it off.
final class RecipeAiPicturesControllerProvider
    extends $NotifierProvider<RecipeAiPicturesController, void> {
  /// Gets the recipes of the Kochbuch without a picture their AI picture, one at
  /// a time, in the order the Kochbuch shows them.
  ///
  /// Each recipe is looked at once a day, and again after the list showed it
  /// with a picture that is gone now. A failed read or write leaves the recipe
  /// for the next time the network, the app, or the list changes. Two failed
  /// pictures in a row stop it until the next day; the phone keeps the count, so
  /// a restart does not end the stop, and it starts nothing before it has read
  /// the count. It starts nothing while the app is hidden or offline, or on
  /// emulators. It waits for the update status and stays off while the app needs
  /// an update, so a raised minimum version stops the paying; an unknown or
  /// failed check keeps it off.
  RecipeAiPicturesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAiPicturesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAiPicturesControllerHash();

  @$internal
  @override
  RecipeAiPicturesController create() => RecipeAiPicturesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$recipeAiPicturesControllerHash() =>
    r'59a9c6b363ac90813993da472657377b9e713acf';

/// Gets the recipes of the Kochbuch without a picture their AI picture, one at
/// a time, in the order the Kochbuch shows them.
///
/// Each recipe is looked at once a day, and again after the list showed it
/// with a picture that is gone now. A failed read or write leaves the recipe
/// for the next time the network, the app, or the list changes. Two failed
/// pictures in a row stop it until the next day; the phone keeps the count, so
/// a restart does not end the stop, and it starts nothing before it has read
/// the count. It starts nothing while the app is hidden or offline, or on
/// emulators. It waits for the update status and stays off while the app needs
/// an update, so a raised minimum version stops the paying; an unknown or
/// failed check keeps it off.

abstract class _$RecipeAiPicturesController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
