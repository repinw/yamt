// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_after_plan_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the head counts the open plans of today, so it shows what is
/// left after them ("Nach Plan"). On whenever the diary opens; turning it
/// off is not saved.

@ProviderFor(DiaryAfterPlanController)
final diaryAfterPlanControllerProvider = DiaryAfterPlanControllerProvider._();

/// Whether the head counts the open plans of today, so it shows what is
/// left after them ("Nach Plan"). On whenever the diary opens; turning it
/// off is not saved.
final class DiaryAfterPlanControllerProvider
    extends $NotifierProvider<DiaryAfterPlanController, bool> {
  /// Whether the head counts the open plans of today, so it shows what is
  /// left after them ("Nach Plan"). On whenever the diary opens; turning it
  /// off is not saved.
  DiaryAfterPlanControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryAfterPlanControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryAfterPlanControllerHash();

  @$internal
  @override
  DiaryAfterPlanController create() => DiaryAfterPlanController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$diaryAfterPlanControllerHash() =>
    r'e46789f54f9ccfd6d37661be1b1963b690d0b232';

/// Whether the head counts the open plans of today, so it shows what is
/// left after them ("Nach Plan"). On whenever the diary opens; turning it
/// off is not saved.

abstract class _$DiaryAfterPlanController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The plans of [day], counted when the user counts them; null while the
/// day loads. A practice day and a scheduled restart have no "Nach Plan"
/// chip, so they offer none: the budget card and the meal headings both
/// follow this one answer.

@ProviderFor(diaryDayPlans)
final diaryDayPlansProvider = DiaryDayPlansFamily._();

/// The plans of [day], counted when the user counts them; null while the
/// day loads. A practice day and a scheduled restart have no "Nach Plan"
/// chip, so they offer none: the budget card and the meal headings both
/// follow this one answer.

final class DiaryDayPlansProvider
    extends $FunctionalProvider<DiaryDayPlans?, DiaryDayPlans?, DiaryDayPlans?>
    with $Provider<DiaryDayPlans?> {
  /// The plans of [day], counted when the user counts them; null while the
  /// day loads. A practice day and a scheduled restart have no "Nach Plan"
  /// chip, so they offer none: the budget card and the meal headings both
  /// follow this one answer.
  DiaryDayPlansProvider._({
    required DiaryDayPlansFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'diaryDayPlansProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$diaryDayPlansHash();

  @override
  String toString() {
    return r'diaryDayPlansProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DiaryDayPlans?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DiaryDayPlans? create(Ref ref) {
    final argument = this.argument as DateTime;
    return diaryDayPlans(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiaryDayPlans? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiaryDayPlans?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiaryDayPlansProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$diaryDayPlansHash() => r'867ee5baca79e0ed391d479c748401c619b2ceaa';

/// The plans of [day], counted when the user counts them; null while the
/// day loads. A practice day and a scheduled restart have no "Nach Plan"
/// chip, so they offer none: the budget card and the meal headings both
/// follow this one answer.

final class DiaryDayPlansFamily extends $Family
    with $FunctionalFamilyOverride<DiaryDayPlans?, DateTime> {
  DiaryDayPlansFamily._()
    : super(
        retry: null,
        name: r'diaryDayPlansProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The plans of [day], counted when the user counts them; null while the
  /// day loads. A practice day and a scheduled restart have no "Nach Plan"
  /// chip, so they offer none: the budget card and the meal headings both
  /// follow this one answer.

  DiaryDayPlansProvider call(DateTime day) =>
      DiaryDayPlansProvider._(argument: day, from: this);

  @override
  String toString() => r'diaryDayPlansProvider';
}
