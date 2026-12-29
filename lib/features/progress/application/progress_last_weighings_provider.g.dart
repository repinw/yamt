// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_last_weighings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The last weighings of [scope] that count, newest first.

@ProviderFor(progressLastWeighings)
final progressLastWeighingsProvider = ProgressLastWeighingsFamily._();

/// The last weighings of [scope] that count, newest first.

final class ProgressLastWeighingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProgressWeighing>>,
          List<ProgressWeighing>,
          FutureOr<List<ProgressWeighing>>
        >
    with
        $FutureModifier<List<ProgressWeighing>>,
        $FutureProvider<List<ProgressWeighing>> {
  /// The last weighings of [scope] that count, newest first.
  ProgressLastWeighingsProvider._({
    required ProgressLastWeighingsFamily super.from,
    required ProgressScope super.argument,
  }) : super(
         retry: null,
         name: r'progressLastWeighingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$progressLastWeighingsHash();

  @override
  String toString() {
    return r'progressLastWeighingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ProgressWeighing>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ProgressWeighing>> create(Ref ref) {
    final argument = this.argument as ProgressScope;
    return progressLastWeighings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressLastWeighingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$progressLastWeighingsHash() =>
    r'ba93e2181ce001a732f54e83907ff534f5cf8809';

/// The last weighings of [scope] that count, newest first.

final class ProgressLastWeighingsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<ProgressWeighing>>,
          ProgressScope
        > {
  ProgressLastWeighingsFamily._()
    : super(
        retry: null,
        name: r'progressLastWeighingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The last weighings of [scope] that count, newest first.

  ProgressLastWeighingsProvider call(ProgressScope scope) =>
      ProgressLastWeighingsProvider._(argument: scope, from: this);

  @override
  String toString() => r'progressLastWeighingsProvider';
}
