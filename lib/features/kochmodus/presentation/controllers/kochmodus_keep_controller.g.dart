// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_keep_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The end screen's card "Als Fassung merken?" of the cooking of [target];
/// `null` without one.

@ProviderFor(KochmodusKeepController)
final kochmodusKeepControllerProvider = KochmodusKeepControllerFamily._();

/// The end screen's card "Als Fassung merken?" of the cooking of [target];
/// `null` without one.
final class KochmodusKeepControllerProvider
    extends $NotifierProvider<KochmodusKeepController, KochmodusKeep?> {
  /// The end screen's card "Als Fassung merken?" of the cooking of [target];
  /// `null` without one.
  KochmodusKeepControllerProvider._({
    required KochmodusKeepControllerFamily super.from,
    required KochmodusTarget super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusKeepControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusKeepControllerHash();

  @override
  String toString() {
    return r'kochmodusKeepControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  KochmodusKeepController create() => KochmodusKeepController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KochmodusKeep? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KochmodusKeep?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is KochmodusKeepControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusKeepControllerHash() =>
    r'27fa42dc1b3d82aea9b87bfd21528770d49d66f7';

/// The end screen's card "Als Fassung merken?" of the cooking of [target];
/// `null` without one.

final class KochmodusKeepControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          KochmodusKeepController,
          KochmodusKeep?,
          KochmodusKeep?,
          KochmodusKeep?,
          KochmodusTarget
        > {
  KochmodusKeepControllerFamily._()
    : super(
        retry: null,
        name: r'kochmodusKeepControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The end screen's card "Als Fassung merken?" of the cooking of [target];
  /// `null` without one.

  KochmodusKeepControllerProvider call(KochmodusTarget target) =>
      KochmodusKeepControllerProvider._(argument: target, from: this);

  @override
  String toString() => r'kochmodusKeepControllerProvider';
}

/// The end screen's card "Als Fassung merken?" of the cooking of [target];
/// `null` without one.

abstract class _$KochmodusKeepController extends $Notifier<KochmodusKeep?> {
  late final _$args = ref.$arg as KochmodusTarget;
  KochmodusTarget get target => _$args;

  KochmodusKeep? build(KochmodusTarget target);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KochmodusKeep?, KochmodusKeep?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KochmodusKeep?, KochmodusKeep?>,
              KochmodusKeep?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
