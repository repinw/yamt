// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_cooking_edit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
/// until the cook takes them. The state is `null` when there is no such run.

@ProviderFor(KochmodusCookingEditController)
final kochmodusCookingEditControllerProvider =
    KochmodusCookingEditControllerFamily._();

/// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
/// until the cook takes them. The state is `null` when there is no such run.
final class KochmodusCookingEditControllerProvider
    extends
        $AsyncNotifierProvider<
          KochmodusCookingEditController,
          KochmodusCookingEdit?
        > {
  /// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
  /// until the cook takes them. The state is `null` when there is no such run.
  KochmodusCookingEditControllerProvider._({
    required KochmodusCookingEditControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusCookingEditControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusCookingEditControllerHash();

  @override
  String toString() {
    return r'kochmodusCookingEditControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  KochmodusCookingEditController create() => KochmodusCookingEditController();

  @override
  bool operator ==(Object other) {
    return other is KochmodusCookingEditControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusCookingEditControllerHash() =>
    r'35601ecdf23f77f01534b950d54a7b2bc3bf235d';

/// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
/// until the cook takes them. The state is `null` when there is no such run.

final class KochmodusCookingEditControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          KochmodusCookingEditController,
          AsyncValue<KochmodusCookingEdit?>,
          KochmodusCookingEdit?,
          FutureOr<KochmodusCookingEdit?>,
          String
        > {
  KochmodusCookingEditControllerFamily._()
    : super(
        retry: null,
        name: r'kochmodusCookingEditControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
  /// until the cook takes them. The state is `null` when there is no such run.

  KochmodusCookingEditControllerProvider call(String runId) =>
      KochmodusCookingEditControllerProvider._(argument: runId, from: this);

  @override
  String toString() => r'kochmodusCookingEditControllerProvider';
}

/// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
/// until the cook takes them. The state is `null` when there is no such run.

abstract class _$KochmodusCookingEditController
    extends $AsyncNotifier<KochmodusCookingEdit?> {
  late final _$args = ref.$arg as String;
  String get runId => _$args;

  FutureOr<KochmodusCookingEdit?> build(String runId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<KochmodusCookingEdit?>, KochmodusCookingEdit?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<KochmodusCookingEdit?>,
                KochmodusCookingEdit?
              >,
              AsyncValue<KochmodusCookingEdit?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
