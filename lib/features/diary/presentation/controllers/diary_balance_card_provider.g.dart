// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_balance_card_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The resolved balance of [day], read by the budget card and the home
/// widget, so both show the same numbers and move to the new day together.
/// The card adds today's open plans on top when the user counts them
/// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
/// while the day's dashboard has not loaded yet.
///
/// Lives in `presentation/` because it derives from the dashboard
/// controller's state.

@ProviderFor(diaryBalanceCard)
final diaryBalanceCardProvider = DiaryBalanceCardFamily._();

/// The resolved balance of [day], read by the budget card and the home
/// widget, so both show the same numbers and move to the new day together.
/// The card adds today's open plans on top when the user counts them
/// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
/// while the day's dashboard has not loaded yet.
///
/// Lives in `presentation/` because it derives from the dashboard
/// controller's state.

final class DiaryBalanceCardProvider
    extends
        $FunctionalProvider<
          DiaryBalanceCardData?,
          DiaryBalanceCardData?,
          DiaryBalanceCardData?
        >
    with $Provider<DiaryBalanceCardData?> {
  /// The resolved balance of [day], read by the budget card and the home
  /// widget, so both show the same numbers and move to the new day together.
  /// The card adds today's open plans on top when the user counts them
  /// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
  /// while the day's dashboard has not loaded yet.
  ///
  /// Lives in `presentation/` because it derives from the dashboard
  /// controller's state.
  DiaryBalanceCardProvider._({
    required DiaryBalanceCardFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryBalanceCardProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryBalanceCardHash();

  @override
  String toString() {
    return r'diaryBalanceCardProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DiaryBalanceCardData?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiaryBalanceCardData? create(Ref ref) {
    final argument = this.argument as DateTime;
    return diaryBalanceCard(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiaryBalanceCardData? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiaryBalanceCardData?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiaryBalanceCardProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryBalanceCardHash() => r'e422579d44984b4119c06f15dce362507e04b0c9';

/// The resolved balance of [day], read by the budget card and the home
/// widget, so both show the same numbers and move to the new day together.
/// The card adds today's open plans on top when the user counts them
/// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
/// while the day's dashboard has not loaded yet.
///
/// Lives in `presentation/` because it derives from the dashboard
/// controller's state.

final class DiaryBalanceCardFamily extends $Family
    with $FunctionalFamilyOverride<DiaryBalanceCardData?, DateTime> {
  DiaryBalanceCardFamily._()
    : super(
        retry: null,
        name: r'diaryBalanceCardProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The resolved balance of [day], read by the budget card and the home
  /// widget, so both show the same numbers and move to the new day together.
  /// The card adds today's open plans on top when the user counts them
  /// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
  /// while the day's dashboard has not loaded yet.
  ///
  /// Lives in `presentation/` because it derives from the dashboard
  /// controller's state.

  DiaryBalanceCardProvider call(DateTime day) =>
      DiaryBalanceCardProvider._(argument: day, from: this);

  @override
  String toString() => r'diaryBalanceCardProvider';
}

/// First day of the run week that [day] belongs to, or null while the day's
/// balance has not loaded or the day has no run.

@ProviderFor(diaryRunWeekStart)
final diaryRunWeekStartProvider = DiaryRunWeekStartFamily._();

/// First day of the run week that [day] belongs to, or null while the day's
/// balance has not loaded or the day has no run.

final class DiaryRunWeekStartProvider
    extends $FunctionalProvider<DateTime?, DateTime?, DateTime?>
    with $Provider<DateTime?> {
  /// First day of the run week that [day] belongs to, or null while the day's
  /// balance has not loaded or the day has no run.
  DiaryRunWeekStartProvider._({
    required DiaryRunWeekStartFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryRunWeekStartProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryRunWeekStartHash();

  @override
  String toString() {
    return r'diaryRunWeekStartProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime? create(Ref ref) {
    final argument = this.argument as DateTime;
    return diaryRunWeekStart(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiaryRunWeekStartProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryRunWeekStartHash() => r'3f0ff504bb64f8173ba953c2989990118feb403b';

/// First day of the run week that [day] belongs to, or null while the day's
/// balance has not loaded or the day has no run.

final class DiaryRunWeekStartFamily extends $Family
    with $FunctionalFamilyOverride<DateTime?, DateTime> {
  DiaryRunWeekStartFamily._()
    : super(
        retry: null,
        name: r'diaryRunWeekStartProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// First day of the run week that [day] belongs to, or null while the day's
  /// balance has not loaded or the day has no run.

  DiaryRunWeekStartProvider call(DateTime day) =>
      DiaryRunWeekStartProvider._(argument: day, from: this);

  @override
  String toString() => r'diaryRunWeekStartProvider';
}

/// The week balance of the run that holds [day], or null while the day's
/// balance has not loaded or the day has no run.

@ProviderFor(diaryWeekBalance)
final diaryWeekBalanceProvider = DiaryWeekBalanceFamily._();

/// The week balance of the run that holds [day], or null while the day's
/// balance has not loaded or the day has no run.

final class DiaryWeekBalanceProvider
    extends $FunctionalProvider<WeekBalance?, WeekBalance?, WeekBalance?>
    with $Provider<WeekBalance?> {
  /// The week balance of the run that holds [day], or null while the day's
  /// balance has not loaded or the day has no run.
  DiaryWeekBalanceProvider._({
    required DiaryWeekBalanceFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryWeekBalanceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryWeekBalanceHash();

  @override
  String toString() {
    return r'diaryWeekBalanceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<WeekBalance?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeekBalance? create(Ref ref) {
    final argument = this.argument as DateTime;
    return diaryWeekBalance(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeekBalance? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeekBalance?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiaryWeekBalanceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryWeekBalanceHash() => r'5131cdffe435077402a8cad09ffcbd8ed6a2c4e2';

/// The week balance of the run that holds [day], or null while the day's
/// balance has not loaded or the day has no run.

final class DiaryWeekBalanceFamily extends $Family
    with $FunctionalFamilyOverride<WeekBalance?, DateTime> {
  DiaryWeekBalanceFamily._()
    : super(
        retry: null,
        name: r'diaryWeekBalanceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The week balance of the run that holds [day], or null while the day's
  /// balance has not loaded or the day has no run.

  DiaryWeekBalanceProvider call(DateTime day) =>
      DiaryWeekBalanceProvider._(argument: day, from: this);

  @override
  String toString() => r'diaryWeekBalanceProvider';
}

/// Whether going over a target on [day] is a miss, which shows in orange: for
/// every weight goal but gaining (K22, K23). A day that belongs to no run,
/// such as a practice day, takes the weight goal from the goal settings.

@ProviderFor(diaryOverIsMiss)
final diaryOverIsMissProvider = DiaryOverIsMissFamily._();

/// Whether going over a target on [day] is a miss, which shows in orange: for
/// every weight goal but gaining (K22, K23). A day that belongs to no run,
/// such as a practice day, takes the weight goal from the goal settings.

final class DiaryOverIsMissProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether going over a target on [day] is a miss, which shows in orange: for
  /// every weight goal but gaining (K22, K23). A day that belongs to no run,
  /// such as a practice day, takes the weight goal from the goal settings.
  DiaryOverIsMissProvider._({
    required DiaryOverIsMissFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryOverIsMissProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryOverIsMissHash();

  @override
  String toString() {
    return r'diaryOverIsMissProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as DateTime;
    return diaryOverIsMiss(ref, argument);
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
    return other is DiaryOverIsMissProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryOverIsMissHash() => r'ca806d39970ed8e46c58ee430592f904fe55c14f';

/// Whether going over a target on [day] is a miss, which shows in orange: for
/// every weight goal but gaining (K22, K23). A day that belongs to no run,
/// such as a practice day, takes the weight goal from the goal settings.

final class DiaryOverIsMissFamily extends $Family
    with $FunctionalFamilyOverride<bool, DateTime> {
  DiaryOverIsMissFamily._()
    : super(
        retry: null,
        name: r'diaryOverIsMissProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether going over a target on [day] is a miss, which shows in orange: for
  /// every weight goal but gaining (K22, K23). A day that belongs to no run,
  /// such as a practice day, takes the weight goal from the goal settings.

  DiaryOverIsMissProvider call(DateTime day) =>
      DiaryOverIsMissProvider._(argument: day, from: this);

  @override
  String toString() => r'diaryOverIsMissProvider';
}
