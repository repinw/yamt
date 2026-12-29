// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_trends_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Weight, Verbrauch, and its probable range per day of [scope], with the way
/// to the goal.

@ProviderFor(progressTrends)
final progressTrendsProvider = ProgressTrendsFamily._();

/// Weight, Verbrauch, and its probable range per day of [scope], with the way
/// to the goal.

final class ProgressTrendsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressTrends>,
          ProgressTrends,
          FutureOr<ProgressTrends>
        >
    with $FutureModifier<ProgressTrends>, $FutureProvider<ProgressTrends> {
  /// Weight, Verbrauch, and its probable range per day of [scope], with the way
  /// to the goal.
  ProgressTrendsProvider._({
    required ProgressTrendsFamily super.from,
    required ProgressScope super.argument,
  }) : super(
         retry: null,
         name: r'progressTrendsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$progressTrendsHash();

  @override
  String toString() {
    return r'progressTrendsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProgressTrends> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressTrends> create(Ref ref) {
    final argument = this.argument as ProgressScope;
    return progressTrends(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressTrendsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$progressTrendsHash() => r'12235fd0849c17a3c4d2dd337e6bf9fa5819a7de';

/// Weight, Verbrauch, and its probable range per day of [scope], with the way
/// to the goal.

final class ProgressTrendsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProgressTrends>, ProgressScope> {
  ProgressTrendsFamily._()
    : super(
        retry: null,
        name: r'progressTrendsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Weight, Verbrauch, and its probable range per day of [scope], with the way
  /// to the goal.

  ProgressTrendsProvider call(ProgressScope scope) =>
      ProgressTrendsProvider._(argument: scope, from: this);

  @override
  String toString() => r'progressTrendsProvider';
}
