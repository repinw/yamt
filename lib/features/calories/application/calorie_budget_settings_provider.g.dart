// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calorie_budget_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The goal settings that budgets read.
///
/// The stored settings, whose goals follow the daily TDEE once it is
/// computed; until then the stored goals stand, so a budget never waits. It
/// fails when the daily TDEE fails to load.

@ProviderFor(calorieBudgetSettings)
final calorieBudgetSettingsProvider = CalorieBudgetSettingsProvider._();

/// The goal settings that budgets read.
///
/// The stored settings, whose goals follow the daily TDEE once it is
/// computed; until then the stored goals stand, so a budget never waits. It
/// fails when the daily TDEE fails to load.

final class CalorieBudgetSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<CalorieGoalSettings>,
          CalorieGoalSettings,
          FutureOr<CalorieGoalSettings>
        >
    with
        $FutureModifier<CalorieGoalSettings>,
        $FutureProvider<CalorieGoalSettings> {
  /// The goal settings that budgets read.
  ///
  /// The stored settings, whose goals follow the daily TDEE once it is
  /// computed; until then the stored goals stand, so a budget never waits. It
  /// fails when the daily TDEE fails to load.
  CalorieBudgetSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calorieBudgetSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calorieBudgetSettingsHash();

  @$internal
  @override
  $FutureProviderElement<CalorieGoalSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CalorieGoalSettings> create(Ref ref) {
    return calorieBudgetSettings(ref);
  }
}

String _$calorieBudgetSettingsHash() =>
    r'898059e0a70ecd97218a2bd23011fd6d81cee26e';

/// How far each goal moves with the daily TDEE, through the running week.

@ProviderFor(goalTdeeOffsetsByDay)
final goalTdeeOffsetsByDayProvider = GoalTdeeOffsetsByDayProvider._();

/// How far each goal moves with the daily TDEE, through the running week.

final class GoalTdeeOffsetsByDayProvider
    extends
        $FunctionalProvider<
          AsyncValue<GoalTdeeOffsets>,
          GoalTdeeOffsets,
          FutureOr<GoalTdeeOffsets>
        >
    with $FutureModifier<GoalTdeeOffsets>, $FutureProvider<GoalTdeeOffsets> {
  /// How far each goal moves with the daily TDEE, through the running week.
  GoalTdeeOffsetsByDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalTdeeOffsetsByDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalTdeeOffsetsByDayHash();

  @$internal
  @override
  $FutureProviderElement<GoalTdeeOffsets> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GoalTdeeOffsets> create(Ref ref) {
    return goalTdeeOffsetsByDay(ref);
  }
}

String _$goalTdeeOffsetsByDayHash() =>
    r'1d2c259a2a28e07db52ea78485ecc23fd9442d36';

/// Where the load of the daily TDEE goal offsets stands.

@ProviderFor(dailyTdeeLoad)
final dailyTdeeLoadProvider = DailyTdeeLoadProvider._();

/// Where the load of the daily TDEE goal offsets stands.

final class DailyTdeeLoadProvider
    extends $FunctionalProvider<DailyTdeeLoad, DailyTdeeLoad, DailyTdeeLoad>
    with $Provider<DailyTdeeLoad> {
  /// Where the load of the daily TDEE goal offsets stands.
  DailyTdeeLoadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyTdeeLoadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyTdeeLoadHash();

  @$internal
  @override
  $ProviderElement<DailyTdeeLoad> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DailyTdeeLoad create(Ref ref) {
    return dailyTdeeLoad(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DailyTdeeLoad value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DailyTdeeLoad>(value),
    );
  }
}

String _$dailyTdeeLoadHash() => r'9bea0a96aea3d212d7dfdc851037ab1306d2c54c';
