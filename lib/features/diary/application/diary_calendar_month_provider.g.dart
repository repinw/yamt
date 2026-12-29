// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_calendar_month_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the diary calendar shows of the month of [month].
///
/// Every past day is measured against the budget its card shows, so each
/// section is read from its first day, also when that lies in the month
/// before.

@ProviderFor(DiaryCalendarMonthNotifier)
final diaryCalendarMonthProvider = DiaryCalendarMonthNotifierFamily._();

/// What the diary calendar shows of the month of [month].
///
/// Every past day is measured against the budget its card shows, so each
/// section is read from its first day, also when that lies in the month
/// before.
final class DiaryCalendarMonthNotifierProvider
    extends
        $AsyncNotifierProvider<DiaryCalendarMonthNotifier, DiaryCalendarMonth> {
  /// What the diary calendar shows of the month of [month].
  ///
  /// Every past day is measured against the budget its card shows, so each
  /// section is read from its first day, also when that lies in the month
  /// before.
  DiaryCalendarMonthNotifierProvider._({
    required DiaryCalendarMonthNotifierFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryCalendarMonthProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryCalendarMonthNotifierHash();

  @override
  String toString() {
    return r'diaryCalendarMonthProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DiaryCalendarMonthNotifier create() => DiaryCalendarMonthNotifier();

  @override
  bool operator ==(Object other) {
    return other is DiaryCalendarMonthNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryCalendarMonthNotifierHash() =>
    r'592bac0326c70bd4b125854f26b305228f4d7cd3';

/// What the diary calendar shows of the month of [month].
///
/// Every past day is measured against the budget its card shows, so each
/// section is read from its first day, also when that lies in the month
/// before.

final class DiaryCalendarMonthNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          DiaryCalendarMonthNotifier,
          AsyncValue<DiaryCalendarMonth>,
          DiaryCalendarMonth,
          FutureOr<DiaryCalendarMonth>,
          DateTime
        > {
  DiaryCalendarMonthNotifierFamily._()
    : super(
        retry: null,
        name: r'diaryCalendarMonthProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the diary calendar shows of the month of [month].
  ///
  /// Every past day is measured against the budget its card shows, so each
  /// section is read from its first day, also when that lies in the month
  /// before.

  DiaryCalendarMonthNotifierProvider call(DateTime month) =>
      DiaryCalendarMonthNotifierProvider._(argument: month, from: this);

  @override
  String toString() => r'diaryCalendarMonthProvider';
}

/// What the diary calendar shows of the month of [month].
///
/// Every past day is measured against the budget its card shows, so each
/// section is read from its first day, also when that lies in the month
/// before.

abstract class _$DiaryCalendarMonthNotifier
    extends $AsyncNotifier<DiaryCalendarMonth> {
  late final _$args = ref.$arg as DateTime;
  DateTime get month => _$args;

  FutureOr<DiaryCalendarMonth> build(DateTime month);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<DiaryCalendarMonth>, DiaryCalendarMonth>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DiaryCalendarMonth>, DiaryCalendarMonth>,
              AsyncValue<DiaryCalendarMonth>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The section of the goal that holds today, or null while no goal counts.

@ProviderFor(diaryRunningSection)
final diaryRunningSectionProvider = DiaryRunningSectionProvider._();

/// The section of the goal that holds today, or null while no goal counts.

final class DiaryRunningSectionProvider
    extends
        $FunctionalProvider<
          DiaryRunningSection?,
          DiaryRunningSection?,
          DiaryRunningSection?
        >
    with $Provider<DiaryRunningSection?> {
  /// The section of the goal that holds today, or null while no goal counts.
  DiaryRunningSectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryRunningSectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryRunningSectionHash();

  @$internal
  @override
  $ProviderElement<DiaryRunningSection?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiaryRunningSection? create(Ref ref) {
    return diaryRunningSection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiaryRunningSection? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiaryRunningSection?>(value),
    );
  }
}

String _$diaryRunningSectionHash() =>
    r'a020b1858a913acf134d188d775509c48ad4d76b';
