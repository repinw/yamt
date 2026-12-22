// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meals.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one live list of the Vorrat meals of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(preparedMealsProvider)`.
///
/// It watches the active household and starts the
/// old meal snapshots migration with the first list. `PreparedMealsController`
/// writes; the stream brings what it wrote. It stays loading while the
/// household key loads.

@ProviderFor(PreparedMeals)
final preparedMealsProvider = PreparedMealsProvider._();

/// The one live list of the Vorrat meals of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(preparedMealsProvider)`.
///
/// It watches the active household and starts the
/// old meal snapshots migration with the first list. `PreparedMealsController`
/// writes; the stream brings what it wrote. It stays loading while the
/// household key loads.
final class PreparedMealsProvider
    extends $AsyncNotifierProvider<PreparedMeals, List<PreparedMeal>> {
  /// The one live list of the Vorrat meals of the household. Every reader of
  /// the list, in the Vorrat and in other features, reads this provider; one
  /// retry is one `ref.invalidate(preparedMealsProvider)`.
  ///
  /// It watches the active household and starts the
  /// old meal snapshots migration with the first list. `PreparedMealsController`
  /// writes; the stream brings what it wrote. It stays loading while the
  /// household key loads.
  PreparedMealsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preparedMealsHash();

  @$internal
  @override
  PreparedMeals create() => PreparedMeals();
}

String _$preparedMealsHash() => r'f7bde03e3691d72a042c790d0864827767719fb2';

/// The one live list of the Vorrat meals of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(preparedMealsProvider)`.
///
/// It watches the active household and starts the
/// old meal snapshots migration with the first list. `PreparedMealsController`
/// writes; the stream brings what it wrote. It stays loading while the
/// household key loads.

abstract class _$PreparedMeals extends $AsyncNotifier<List<PreparedMeal>> {
  FutureOr<List<PreparedMeal>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<PreparedMeal>>, List<PreparedMeal>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<PreparedMeal>>, List<PreparedMeal>>,
              AsyncValue<List<PreparedMeal>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
