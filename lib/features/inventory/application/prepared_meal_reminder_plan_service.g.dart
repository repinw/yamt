// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meal_reminder_plan_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the plan refreshes share across rebuilds of
/// [preparedMealReminderPlanServiceProvider].

@ProviderFor(preparedMealPlanRefreshes)
final preparedMealPlanRefreshesProvider = PreparedMealPlanRefreshesProvider._();

/// What the plan refreshes share across rebuilds of
/// [preparedMealReminderPlanServiceProvider].

final class PreparedMealPlanRefreshesProvider
    extends
        $FunctionalProvider<
          PreparedMealPlanRefreshes,
          PreparedMealPlanRefreshes,
          PreparedMealPlanRefreshes
        >
    with $Provider<PreparedMealPlanRefreshes> {
  /// What the plan refreshes share across rebuilds of
  /// [preparedMealReminderPlanServiceProvider].
  PreparedMealPlanRefreshesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealPlanRefreshesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preparedMealPlanRefreshesHash();

  @$internal
  @override
  $ProviderElement<PreparedMealPlanRefreshes> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PreparedMealPlanRefreshes create(Ref ref) {
    return preparedMealPlanRefreshes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreparedMealPlanRefreshes value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreparedMealPlanRefreshes>(value),
    );
  }
}

String _$preparedMealPlanRefreshesHash() =>
    r'e1609a80b4ec282316fa36bade4c26378dfad2bd';

/// The reminder plans service.

@ProviderFor(preparedMealReminderPlanService)
final preparedMealReminderPlanServiceProvider =
    PreparedMealReminderPlanServiceProvider._();

/// The reminder plans service.

final class PreparedMealReminderPlanServiceProvider
    extends
        $FunctionalProvider<
          PreparedMealReminderPlanService,
          PreparedMealReminderPlanService,
          PreparedMealReminderPlanService
        >
    with $Provider<PreparedMealReminderPlanService> {
  /// The reminder plans service.
  PreparedMealReminderPlanServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealReminderPlanServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preparedMealReminderPlanServiceHash();

  @$internal
  @override
  $ProviderElement<PreparedMealReminderPlanService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PreparedMealReminderPlanService create(Ref ref) {
    return preparedMealReminderPlanService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreparedMealReminderPlanService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreparedMealReminderPlanService>(
        value,
      ),
    );
  }
}

String _$preparedMealReminderPlanServiceHash() =>
    r'ae11beb421f5d34d9a6508b3e200a3090376ada9';
