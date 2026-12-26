// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_ticked_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The ids of the lines ticked off on "Mise en place" while cooking the
/// [KochmodusTarget]: a checklist for the cook that changes nothing in the
/// cooking. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page; it is neither stored nor shared. A line that is left out loses
/// its tick.

@ProviderFor(KochmodusTickedController)
final kochmodusTickedControllerProvider = KochmodusTickedControllerFamily._();

/// The ids of the lines ticked off on "Mise en place" while cooking the
/// [KochmodusTarget]: a checklist for the cook that changes nothing in the
/// cooking. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page; it is neither stored nor shared. A line that is left out loses
/// its tick.
final class KochmodusTickedControllerProvider
    extends $NotifierProvider<KochmodusTickedController, Set<String>> {
  /// The ids of the lines ticked off on "Mise en place" while cooking the
  /// [KochmodusTarget]: a checklist for the cook that changes nothing in the
  /// cooking. The page's `KochmodusController` listens to it, so it lasts as long
  /// as the page; it is neither stored nor shared. A line that is left out loses
  /// its tick.
  KochmodusTickedControllerProvider._({
    required KochmodusTickedControllerFamily super.from,
    required KochmodusTarget super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusTickedControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusTickedControllerHash();

  @override
  String toString() {
    return r'kochmodusTickedControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  KochmodusTickedController create() => KochmodusTickedController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is KochmodusTickedControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusTickedControllerHash() =>
    r'78337bde158be10f84bc3de396e368a57a08e57b';

/// The ids of the lines ticked off on "Mise en place" while cooking the
/// [KochmodusTarget]: a checklist for the cook that changes nothing in the
/// cooking. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page; it is neither stored nor shared. A line that is left out loses
/// its tick.

final class KochmodusTickedControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          KochmodusTickedController,
          Set<String>,
          Set<String>,
          Set<String>,
          KochmodusTarget
        > {
  KochmodusTickedControllerFamily._()
    : super(
        retry: null,
        name: r'kochmodusTickedControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ids of the lines ticked off on "Mise en place" while cooking the
  /// [KochmodusTarget]: a checklist for the cook that changes nothing in the
  /// cooking. The page's `KochmodusController` listens to it, so it lasts as long
  /// as the page; it is neither stored nor shared. A line that is left out loses
  /// its tick.

  KochmodusTickedControllerProvider call(KochmodusTarget target) =>
      KochmodusTickedControllerProvider._(argument: target, from: this);

  @override
  String toString() => r'kochmodusTickedControllerProvider';
}

/// The ids of the lines ticked off on "Mise en place" while cooking the
/// [KochmodusTarget]: a checklist for the cook that changes nothing in the
/// cooking. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page; it is neither stored nor shared. A line that is left out loses
/// its tick.

abstract class _$KochmodusTickedController extends $Notifier<Set<String>> {
  late final _$args = ref.$arg as KochmodusTarget;
  KochmodusTarget get target => _$args;

  Set<String> build(KochmodusTarget target);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
