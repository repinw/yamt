// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_tdee_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The daily TDEE and its inputs, loaded once for every reader.
///
/// The diary entries come live from the local cache first, so a reader sees
/// an unsynced entry at once, and may see an incomplete cache before the
/// server answered.

@ProviderFor(dailyTdee)
final dailyTdeeProvider = DailyTdeeProvider._();

/// The daily TDEE and its inputs, loaded once for every reader.
///
/// The diary entries come live from the local cache first, so a reader sees
/// an unsynced entry at once, and may see an incomplete cache before the
/// server answered.

final class DailyTdeeProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyTdee>,
          DailyTdee,
          FutureOr<DailyTdee>
        >
    with $FutureModifier<DailyTdee>, $FutureProvider<DailyTdee> {
  /// The daily TDEE and its inputs, loaded once for every reader.
  ///
  /// The diary entries come live from the local cache first, so a reader sees
  /// an unsynced entry at once, and may see an incomplete cache before the
  /// server answered.
  DailyTdeeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyTdeeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyTdeeHash();

  @$internal
  @override
  $FutureProviderElement<DailyTdee> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DailyTdee> create(Ref ref) {
    return dailyTdee(ref);
  }
}

String _$dailyTdeeHash() => r'f2093238cf25861c9196b6dd7260a060fa84fa79';

/// The same daily TDEE as [dailyTdeeProvider], from a server read of the diary
/// entries, for the weekly check-in, which saves what it computes.
///
/// A local entry save recomputes it through the overview revision. A failed
/// read is an error, never an empty diary.

@ProviderFor(confirmedDailyTdee)
final confirmedDailyTdeeProvider = ConfirmedDailyTdeeProvider._();

/// The same daily TDEE as [dailyTdeeProvider], from a server read of the diary
/// entries, for the weekly check-in, which saves what it computes.
///
/// A local entry save recomputes it through the overview revision. A failed
/// read is an error, never an empty diary.

final class ConfirmedDailyTdeeProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyTdee>,
          DailyTdee,
          FutureOr<DailyTdee>
        >
    with $FutureModifier<DailyTdee>, $FutureProvider<DailyTdee> {
  /// The same daily TDEE as [dailyTdeeProvider], from a server read of the diary
  /// entries, for the weekly check-in, which saves what it computes.
  ///
  /// A local entry save recomputes it through the overview revision. A failed
  /// read is an error, never an empty diary.
  ConfirmedDailyTdeeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'confirmedDailyTdeeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$confirmedDailyTdeeHash();

  @$internal
  @override
  $FutureProviderElement<DailyTdee> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DailyTdee> create(Ref ref) {
    return confirmedDailyTdee(ref);
  }
}

String _$confirmedDailyTdeeHash() =>
    r'bd4d56684f7ff6c498d31e50187de9e69aab73b4';

/// The diary entries from [startDay] on, from the local cache first.

@ProviderFor(calorieEntriesFrom)
final calorieEntriesFromProvider = CalorieEntriesFromFamily._();

/// The diary entries from [startDay] on, from the local cache first.

final class CalorieEntriesFromProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CalorieEntry>>,
          List<CalorieEntry>,
          Stream<List<CalorieEntry>>
        >
    with
        $FutureModifier<List<CalorieEntry>>,
        $StreamProvider<List<CalorieEntry>> {
  /// The diary entries from [startDay] on, from the local cache first.
  CalorieEntriesFromProvider._({
    required CalorieEntriesFromFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'calorieEntriesFromProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calorieEntriesFromHash();

  @override
  String toString() {
    return r'calorieEntriesFromProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CalorieEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CalorieEntry>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return calorieEntriesFrom(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CalorieEntriesFromProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calorieEntriesFromHash() =>
    r'ed3fc49e26712122f60ba6f61c4d6e5f7aa80d02';

/// The diary entries from [startDay] on, from the local cache first.

final class CalorieEntriesFromFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CalorieEntry>>, DateTime> {
  CalorieEntriesFromFamily._()
    : super(
        retry: null,
        name: r'calorieEntriesFromProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The diary entries from [startDay] on, from the local cache first.

  CalorieEntriesFromProvider call(DateTime startDay) =>
      CalorieEntriesFromProvider._(argument: startDay, from: this);

  @override
  String toString() => r'calorieEntriesFromProvider';
}
