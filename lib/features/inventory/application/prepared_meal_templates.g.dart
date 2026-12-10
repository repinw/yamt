// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meal_templates.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one live list of the cookbook templates of the household, as stored.
/// Every reader of the list reads this provider; one retry is one
/// `ref.invalidate(preparedMealTemplatesProvider)`.
/// `PreparedMealTemplateWriter` writes; the stream brings what it wrote.

@ProviderFor(preparedMealTemplates)
final preparedMealTemplatesProvider = PreparedMealTemplatesProvider._();

/// The one live list of the cookbook templates of the household, as stored.
/// Every reader of the list reads this provider; one retry is one
/// `ref.invalidate(preparedMealTemplatesProvider)`.
/// `PreparedMealTemplateWriter` writes; the stream brings what it wrote.

final class PreparedMealTemplatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PreparedMeal>>,
          List<PreparedMeal>,
          Stream<List<PreparedMeal>>
        >
    with
        $FutureModifier<List<PreparedMeal>>,
        $StreamProvider<List<PreparedMeal>> {
  /// The one live list of the cookbook templates of the household, as stored.
  /// Every reader of the list reads this provider; one retry is one
  /// `ref.invalidate(preparedMealTemplatesProvider)`.
  /// `PreparedMealTemplateWriter` writes; the stream brings what it wrote.
  PreparedMealTemplatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealTemplatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preparedMealTemplatesHash();

  @$internal
  @override
  $StreamProviderElement<List<PreparedMeal>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PreparedMeal>> create(Ref ref) {
    return preparedMealTemplates(ref);
  }
}

String _$preparedMealTemplatesHash() =>
    r'801cbcbf68aee3cf4c48dfadb908bfdd01a0550d';
