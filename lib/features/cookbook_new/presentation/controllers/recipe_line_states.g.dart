// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_line_states.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The state of each recipe line of the cook run of the recipe [recipeId] by
/// the id of the run's line, or `null` without a cook run. Lines the cook run
/// added itself do not count.

@ProviderFor(recipeLineStates)
final recipeLineStatesProvider = RecipeLineStatesFamily._();

/// The state of each recipe line of the cook run of the recipe [recipeId] by
/// the id of the run's line, or `null` without a cook run. Lines the cook run
/// added itself do not count.

final class RecipeLineStatesProvider
    extends
        $FunctionalProvider<
          Map<String, RecipeLineState>?,
          Map<String, RecipeLineState>?,
          Map<String, RecipeLineState>?
        >
    with $Provider<Map<String, RecipeLineState>?> {
  /// The state of each recipe line of the cook run of the recipe [recipeId] by
  /// the id of the run's line, or `null` without a cook run. Lines the cook run
  /// added itself do not count.
  RecipeLineStatesProvider._({
    required RecipeLineStatesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeLineStatesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeLineStatesHash();

  @override
  String toString() {
    return r'recipeLineStatesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<String, RecipeLineState>?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, RecipeLineState>? create(Ref ref) {
    final argument = this.argument as String;
    return recipeLineStates(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, RecipeLineState>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, RecipeLineState>?>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeLineStatesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeLineStatesHash() => r'bf8d96f1ac59eab6231f47499859b7086cc96e73';

/// The state of each recipe line of the cook run of the recipe [recipeId] by
/// the id of the run's line, or `null` without a cook run. Lines the cook run
/// added itself do not count.

final class RecipeLineStatesFamily extends $Family
    with $FunctionalFamilyOverride<Map<String, RecipeLineState>?, String> {
  RecipeLineStatesFamily._()
    : super(
        retry: null,
        name: r'recipeLineStatesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The state of each recipe line of the cook run of the recipe [recipeId] by
  /// the id of the run's line, or `null` without a cook run. Lines the cook run
  /// added itself do not count.

  RecipeLineStatesProvider call(String recipeId) =>
      RecipeLineStatesProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeLineStatesProvider';
}

/// The state of each line the cooking of the recipe [recipeId] added itself,
/// by its id and in its order; a line's rest on the shopping list is not one
/// of them. Empty
/// without a cook run.

@ProviderFor(recipeAddedLineStates)
final recipeAddedLineStatesProvider = RecipeAddedLineStatesFamily._();

/// The state of each line the cooking of the recipe [recipeId] added itself,
/// by its id and in its order; a line's rest on the shopping list is not one
/// of them. Empty
/// without a cook run.

final class RecipeAddedLineStatesProvider
    extends
        $FunctionalProvider<
          Map<String, RecipeLineState>,
          Map<String, RecipeLineState>,
          Map<String, RecipeLineState>
        >
    with $Provider<Map<String, RecipeLineState>> {
  /// The state of each line the cooking of the recipe [recipeId] added itself,
  /// by its id and in its order; a line's rest on the shopping list is not one
  /// of them. Empty
  /// without a cook run.
  RecipeAddedLineStatesProvider._({
    required RecipeAddedLineStatesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeAddedLineStatesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeAddedLineStatesHash();

  @override
  String toString() {
    return r'recipeAddedLineStatesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<String, RecipeLineState>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, RecipeLineState> create(Ref ref) {
    final argument = this.argument as String;
    return recipeAddedLineStates(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, RecipeLineState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, RecipeLineState>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeAddedLineStatesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeAddedLineStatesHash() =>
    r'db3e3c6a897fb60ef7716ad4c32084cb4bcedf1b';

/// The state of each line the cooking of the recipe [recipeId] added itself,
/// by its id and in its order; a line's rest on the shopping list is not one
/// of them. Empty
/// without a cook run.

final class RecipeAddedLineStatesFamily extends $Family
    with $FunctionalFamilyOverride<Map<String, RecipeLineState>, String> {
  RecipeAddedLineStatesFamily._()
    : super(
        retry: null,
        name: r'recipeAddedLineStatesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The state of each line the cooking of the recipe [recipeId] added itself,
  /// by its id and in its order; a line's rest on the shopping list is not one
  /// of them. Empty
  /// without a cook run.

  RecipeAddedLineStatesProvider call(String recipeId) =>
      RecipeAddedLineStatesProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeAddedLineStatesProvider';
}
