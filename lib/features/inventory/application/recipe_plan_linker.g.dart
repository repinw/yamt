// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_plan_linker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the recipe plans in step with what was cooked (see
/// [relinkRecipePlans]), on every change of the cookings, the Vorrat meals or
/// the recipes. It runs while the app watches it.
///
/// shortcut: only this user's own plans, and only while this device runs the
/// app; a plan of another member follows when their app runs.

@ProviderFor(RecipePlanLinker)
final recipePlanLinkerProvider = RecipePlanLinkerProvider._();

/// Keeps the recipe plans in step with what was cooked (see
/// [relinkRecipePlans]), on every change of the cookings, the Vorrat meals or
/// the recipes. It runs while the app watches it.
///
/// shortcut: only this user's own plans, and only while this device runs the
/// app; a plan of another member follows when their app runs.
final class RecipePlanLinkerProvider
    extends $NotifierProvider<RecipePlanLinker, void> {
  /// Keeps the recipe plans in step with what was cooked (see
  /// [relinkRecipePlans]), on every change of the cookings, the Vorrat meals or
  /// the recipes. It runs while the app watches it.
  ///
  /// shortcut: only this user's own plans, and only while this device runs the
  /// app; a plan of another member follows when their app runs.
  RecipePlanLinkerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipePlanLinkerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipePlanLinkerHash();

  @$internal
  @override
  RecipePlanLinker create() => RecipePlanLinker();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$recipePlanLinkerHash() => r'54b89c5ab49166d3ea3aae10ae7d1a7f085a5be7';

/// Keeps the recipe plans in step with what was cooked (see
/// [relinkRecipePlans]), on every change of the cookings, the Vorrat meals or
/// the recipes. It runs while the app watches it.
///
/// shortcut: only this user's own plans, and only while this device runs the
/// app; a plan of another member follows when their app runs.

abstract class _$RecipePlanLinker extends $Notifier<void> {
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
