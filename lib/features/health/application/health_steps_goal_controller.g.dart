// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_steps_goal_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's steps goal per day, saved on the device, or null without a
/// goal. Only for display: it never enters a calorie calculation.

@ProviderFor(HealthStepsGoalController)
final healthStepsGoalControllerProvider = HealthStepsGoalControllerProvider._();

/// The user's steps goal per day, saved on the device, or null without a
/// goal. Only for display: it never enters a calorie calculation.
final class HealthStepsGoalControllerProvider
    extends $NotifierProvider<HealthStepsGoalController, int?> {
  /// The user's steps goal per day, saved on the device, or null without a
  /// goal. Only for display: it never enters a calorie calculation.
  HealthStepsGoalControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthStepsGoalControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthStepsGoalControllerHash();

  @$internal
  @override
  HealthStepsGoalController create() => HealthStepsGoalController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$healthStepsGoalControllerHash() =>
    r'a2747334fa8ec12ba4b13c703d0b13f4a4bcf65a';

/// The user's steps goal per day, saved on the device, or null without a
/// goal. Only for display: it never enters a calorie calculation.

abstract class _$HealthStepsGoalController extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The day the steps goal was last set, as yyyymmdd, or null without one.
/// The run week of that day does not ask to raise the goal.

@ProviderFor(HealthStepsGoalSince)
final healthStepsGoalSinceProvider = HealthStepsGoalSinceProvider._();

/// The day the steps goal was last set, as yyyymmdd, or null without one.
/// The run week of that day does not ask to raise the goal.
final class HealthStepsGoalSinceProvider
    extends $NotifierProvider<HealthStepsGoalSince, int?> {
  /// The day the steps goal was last set, as yyyymmdd, or null without one.
  /// The run week of that day does not ask to raise the goal.
  HealthStepsGoalSinceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthStepsGoalSinceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthStepsGoalSinceHash();

  @$internal
  @override
  HealthStepsGoalSince create() => HealthStepsGoalSince();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$healthStepsGoalSinceHash() =>
    r'c38ddba5959965068a087777acebb64c7b29a92c';

/// The day the steps goal was last set, as yyyymmdd, or null without one.
/// The run week of that day does not ask to raise the goal.

abstract class _$HealthStepsGoalSince extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
