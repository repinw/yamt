// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_plan_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
/// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
/// recipe's last cooking. `null` without values, so it cannot be planned. A
/// running cook run changes nothing. A last cooking that cannot be read
/// leaves the estimate.

@ProviderFor(recipePlanTarget)
final recipePlanTargetProvider = RecipePlanTargetFamily._();

/// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
/// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
/// recipe's last cooking. `null` without values, so it cannot be planned. A
/// running cook run changes nothing. A last cooking that cannot be read
/// leaves the estimate.

final class RecipePlanTargetProvider
    extends
        $FunctionalProvider<
          RecipePlanTarget?,
          RecipePlanTarget?,
          RecipePlanTarget?
        >
    with $Provider<RecipePlanTarget?> {
  /// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
  /// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
  /// recipe's last cooking. `null` without values, so it cannot be planned. A
  /// running cook run changes nothing. A last cooking that cannot be read
  /// leaves the estimate.
  RecipePlanTargetProvider._({
    required RecipePlanTargetFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'recipePlanTargetProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipePlanTargetHash();

  @override
  String toString() {
    return r'recipePlanTargetProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<RecipePlanTarget?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipePlanTarget? create(Ref ref) {
    final argument = this.argument as (String, String?);
    return recipePlanTarget(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipePlanTarget? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipePlanTarget?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipePlanTargetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipePlanTargetHash() => r'c697e771ef9522e35c5d74e75c381e3525f64284';

/// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
/// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
/// recipe's last cooking. `null` without values, so it cannot be planned. A
/// running cook run changes nothing. A last cooking that cannot be read
/// leaves the estimate.

final class RecipePlanTargetFamily extends $Family
    with $FunctionalFamilyOverride<RecipePlanTarget?, (String, String?)> {
  RecipePlanTargetFamily._()
    : super(
        retry: null,
        name: r'recipePlanTargetProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
  /// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
  /// recipe's last cooking. `null` without values, so it cannot be planned. A
  /// running cook run changes nothing. A last cooking that cannot be read
  /// leaves the estimate.

  RecipePlanTargetProvider call(String recipeId, String? versionId) =>
      RecipePlanTargetProvider._(argument: (recipeId, versionId), from: this);

  @override
  String toString() => r'recipePlanTargetProvider';
}

/// Plans the recipe [recipeId] and takes the plans back.

@ProviderFor(RecipePlanController)
final recipePlanControllerProvider = RecipePlanControllerFamily._();

/// Plans the recipe [recipeId] and takes the plans back.
final class RecipePlanControllerProvider
    extends $NotifierProvider<RecipePlanController, void> {
  /// Plans the recipe [recipeId] and takes the plans back.
  RecipePlanControllerProvider._({
    required RecipePlanControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipePlanControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipePlanControllerHash();

  @override
  String toString() {
    return r'recipePlanControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipePlanController create() => RecipePlanController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipePlanControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipePlanControllerHash() =>
    r'a02a3bdd18fa3ca9790110bce041e450f5930ef0';

/// Plans the recipe [recipeId] and takes the plans back.

final class RecipePlanControllerFamily extends $Family
    with $ClassFamilyOverride<RecipePlanController, void, void, void, String> {
  RecipePlanControllerFamily._()
    : super(
        retry: null,
        name: r'recipePlanControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Plans the recipe [recipeId] and takes the plans back.

  RecipePlanControllerProvider call(String recipeId) =>
      RecipePlanControllerProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipePlanControllerProvider';
}

/// Plans the recipe [recipeId] and takes the plans back.

abstract class _$RecipePlanController extends $Notifier<void> {
  late final _$args = ref.$arg as String;
  String get recipeId => _$args;

  void build(String recipeId);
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
    return element.handleCreate(ref, () => build(_$args));
  }
}
