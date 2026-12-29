// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_last_cook_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches the last cookings of the household. The one listener that the
/// providers below share.

@ProviderFor(recipeLastCooks)
final recipeLastCooksProvider = RecipeLastCooksProvider._();

/// Watches the last cookings of the household. The one listener that the
/// providers below share.

final class RecipeLastCooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecipeLastCook>>,
          List<RecipeLastCook>,
          Stream<List<RecipeLastCook>>
        >
    with
        $FutureModifier<List<RecipeLastCook>>,
        $StreamProvider<List<RecipeLastCook>> {
  /// Watches the last cookings of the household. The one listener that the
  /// providers below share.
  RecipeLastCooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeLastCooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeLastCooksHash();

  @$internal
  @override
  $StreamProviderElement<List<RecipeLastCook>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecipeLastCook>> create(Ref ref) {
    return recipeLastCooks(ref);
  }
}

String _$recipeLastCooksHash() => r'aeb2d36ee29ca102563519f7bb0cea33a95a53ad';

/// The last cooking of each recipe, of whichever version was cooked last, by
/// recipe id.

@ProviderFor(newestRecipeLastCooks)
final newestRecipeLastCooksProvider = NewestRecipeLastCooksProvider._();

/// The last cooking of each recipe, of whichever version was cooked last, by
/// recipe id.

final class NewestRecipeLastCooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, RecipeLastCook>>,
          Map<String, RecipeLastCook>,
          FutureOr<Map<String, RecipeLastCook>>
        >
    with
        $FutureModifier<Map<String, RecipeLastCook>>,
        $FutureProvider<Map<String, RecipeLastCook>> {
  /// The last cooking of each recipe, of whichever version was cooked last, by
  /// recipe id.
  NewestRecipeLastCooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newestRecipeLastCooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newestRecipeLastCooksHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, RecipeLastCook>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, RecipeLastCook>> create(Ref ref) {
    return newestRecipeLastCooks(ref);
  }
}

String _$newestRecipeLastCooksHash() =>
    r'cfa7b76574f96a7127b9b91fe5664b8a09c8a68f';

/// The own last cooking of the version [versionId] of the recipe [recipeId],
/// `null` for the original; `null` while that version was never cooked.

@ProviderFor(recipeLastCook)
final recipeLastCookProvider = RecipeLastCookFamily._();

/// The own last cooking of the version [versionId] of the recipe [recipeId],
/// `null` for the original; `null` while that version was never cooked.

final class RecipeLastCookProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecipeLastCook?>,
          RecipeLastCook?,
          FutureOr<RecipeLastCook?>
        >
    with $FutureModifier<RecipeLastCook?>, $FutureProvider<RecipeLastCook?> {
  /// The own last cooking of the version [versionId] of the recipe [recipeId],
  /// `null` for the original; `null` while that version was never cooked.
  RecipeLastCookProvider._({
    required RecipeLastCookFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'recipeLastCookProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeLastCookHash();

  @override
  String toString() {
    return r'recipeLastCookProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<RecipeLastCook?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RecipeLastCook?> create(Ref ref) {
    final argument = this.argument as (String, String?);
    return recipeLastCook(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeLastCookProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeLastCookHash() => r'a3c20b64f820476cf52a544dbb527a37625fa6cc';

/// The own last cooking of the version [versionId] of the recipe [recipeId],
/// `null` for the original; `null` while that version was never cooked.

final class RecipeLastCookFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<RecipeLastCook?>,
          (String, String?)
        > {
  RecipeLastCookFamily._()
    : super(
        retry: null,
        name: r'recipeLastCookProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The own last cooking of the version [versionId] of the recipe [recipeId],
  /// `null` for the original; `null` while that version was never cooked.

  RecipeLastCookProvider call(String recipeId, String? versionId) =>
      RecipeLastCookProvider._(argument: (recipeId, versionId), from: this);

  @override
  String toString() => r'recipeLastCookProvider';
}

/// Whether the version [versionId] of the recipe [recipeId], `null` for the
/// original, has values of its own last cooking; `false` while they load.

@ProviderFor(hasCookedRecipeValues)
final hasCookedRecipeValuesProvider = HasCookedRecipeValuesFamily._();

/// Whether the version [versionId] of the recipe [recipeId], `null` for the
/// original, has values of its own last cooking; `false` while they load.

final class HasCookedRecipeValuesProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the version [versionId] of the recipe [recipeId], `null` for the
  /// original, has values of its own last cooking; `false` while they load.
  HasCookedRecipeValuesProvider._({
    required HasCookedRecipeValuesFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'hasCookedRecipeValuesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hasCookedRecipeValuesHash();

  @override
  String toString() {
    return r'hasCookedRecipeValuesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as (String, String?);
    return hasCookedRecipeValues(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HasCookedRecipeValuesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hasCookedRecipeValuesHash() =>
    r'fc20767ad48612184a7154afa69a012203b041a5';

/// Whether the version [versionId] of the recipe [recipeId], `null` for the
/// original, has values of its own last cooking; `false` while they load.

final class HasCookedRecipeValuesFamily extends $Family
    with $FunctionalFamilyOverride<bool, (String, String?)> {
  HasCookedRecipeValuesFamily._()
    : super(
        retry: null,
        name: r'hasCookedRecipeValuesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the version [versionId] of the recipe [recipeId], `null` for the
  /// original, has values of its own last cooking; `false` while they load.

  HasCookedRecipeValuesProvider call(String recipeId, String? versionId) =>
      HasCookedRecipeValuesProvider._(
        argument: (recipeId, versionId),
        from: this,
      );

  @override
  String toString() => r'hasCookedRecipeValuesProvider';
}

/// The recipe whose last cooking made the meal [mealId]; `null` for every
/// other meal, such as one of an older cooking or a combined one.

@ProviderFor(recipeOfLastCookedMeal)
final recipeOfLastCookedMealProvider = RecipeOfLastCookedMealFamily._();

/// The recipe whose last cooking made the meal [mealId]; `null` for every
/// other meal, such as one of an older cooking or a combined one.

final class RecipeOfLastCookedMealProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The recipe whose last cooking made the meal [mealId]; `null` for every
  /// other meal, such as one of an older cooking or a combined one.
  RecipeOfLastCookedMealProvider._({
    required RecipeOfLastCookedMealFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeOfLastCookedMealProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeOfLastCookedMealHash();

  @override
  String toString() {
    return r'recipeOfLastCookedMealProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    final argument = this.argument as String;
    return recipeOfLastCookedMeal(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeOfLastCookedMealProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeOfLastCookedMealHash() =>
    r'765b8ec6d4cc88c15b15f0b224b200a52aa040c9';

/// The recipe whose last cooking made the meal [mealId]; `null` for every
/// other meal, such as one of an older cooking or a combined one.

final class RecipeOfLastCookedMealFamily extends $Family
    with $FunctionalFamilyOverride<String?, String> {
  RecipeOfLastCookedMealFamily._()
    : super(
        retry: null,
        name: r'recipeOfLastCookedMealProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The recipe whose last cooking made the meal [mealId]; `null` for every
  /// other meal, such as one of an older cooking or a combined one.

  RecipeOfLastCookedMealProvider call(String mealId) =>
      RecipeOfLastCookedMealProvider._(argument: mealId, from: this);

  @override
  String toString() => r'recipeOfLastCookedMealProvider';
}
