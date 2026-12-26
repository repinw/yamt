// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_heard_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What was said or typed last while cooking the [KochmodusTarget] on the step
/// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
/// so it goes when the cook goes to another step or place.

@ProviderFor(KochmodusHeardController)
final kochmodusHeardControllerProvider = KochmodusHeardControllerFamily._();

/// What was said or typed last while cooking the [KochmodusTarget] on the step
/// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
/// so it goes when the cook goes to another step or place.
final class KochmodusHeardControllerProvider
    extends $NotifierProvider<KochmodusHeardController, KochmodusHeard?> {
  /// What was said or typed last while cooking the [KochmodusTarget] on the step
  /// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
  /// so it goes when the cook goes to another step or place.
  KochmodusHeardControllerProvider._({
    required KochmodusHeardControllerFamily super.from,
    required (KochmodusTarget, int?) super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusHeardControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusHeardControllerHash();

  @override
  String toString() {
    return r'kochmodusHeardControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  KochmodusHeardController create() => KochmodusHeardController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KochmodusHeard? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KochmodusHeard?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is KochmodusHeardControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusHeardControllerHash() =>
    r'6bc8f9baec2a7d7420cdfe09615d14f30ec77689';

/// What was said or typed last while cooking the [KochmodusTarget] on the step
/// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
/// so it goes when the cook goes to another step or place.

final class KochmodusHeardControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          KochmodusHeardController,
          KochmodusHeard?,
          KochmodusHeard?,
          KochmodusHeard?,
          (KochmodusTarget, int?)
        > {
  KochmodusHeardControllerFamily._()
    : super(
        retry: null,
        name: r'kochmodusHeardControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What was said or typed last while cooking the [KochmodusTarget] on the step
  /// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
  /// so it goes when the cook goes to another step or place.

  KochmodusHeardControllerProvider call(KochmodusTarget target, int? step) =>
      KochmodusHeardControllerProvider._(argument: (target, step), from: this);

  @override
  String toString() => r'kochmodusHeardControllerProvider';
}

/// What was said or typed last while cooking the [KochmodusTarget] on the step
/// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
/// so it goes when the cook goes to another step or place.

abstract class _$KochmodusHeardController extends $Notifier<KochmodusHeard?> {
  late final _$args = ref.$arg as (KochmodusTarget, int?);
  KochmodusTarget get target => _$args.$1;
  int? get step => _$args.$2;

  KochmodusHeard? build(KochmodusTarget target, int? step);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KochmodusHeard?, KochmodusHeard?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KochmodusHeard?, KochmodusHeard?>,
              KochmodusHeard?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
