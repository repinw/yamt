// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_pick_search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The search of "Welches nimmst du?" while the cook types, and whether a
/// tapped Vorrat food is still there.

@ProviderFor(KochmodusPickSearchController)
final kochmodusPickSearchControllerProvider =
    KochmodusPickSearchControllerProvider._();

/// The search of "Welches nimmst du?" while the cook types, and whether a
/// tapped Vorrat food is still there.
final class KochmodusPickSearchControllerProvider
    extends
        $NotifierProvider<KochmodusPickSearchController, KochmodusPickSearch> {
  /// The search of "Welches nimmst du?" while the cook types, and whether a
  /// tapped Vorrat food is still there.
  KochmodusPickSearchControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kochmodusPickSearchControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kochmodusPickSearchControllerHash();

  @$internal
  @override
  KochmodusPickSearchController create() => KochmodusPickSearchController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KochmodusPickSearch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KochmodusPickSearch>(value),
    );
  }
}

String _$kochmodusPickSearchControllerHash() =>
    r'9872525dee8f5f7292f2bf1a1a90df7141034cce';

/// The search of "Welches nimmst du?" while the cook types, and whether a
/// tapped Vorrat food is still there.

abstract class _$KochmodusPickSearchController
    extends $Notifier<KochmodusPickSearch> {
  KochmodusPickSearch build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KochmodusPickSearch, KochmodusPickSearch>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KochmodusPickSearch, KochmodusPickSearch>,
              KochmodusPickSearch,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The row of the plain food the list of the server knows for the line [text]
/// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
/// ("Reis, roh"); `null` when it knows none, offline, or when it does not
/// answer: the sheet then shows no card.

@ProviderFor(kochmodusPickPlainFood)
final kochmodusPickPlainFoodProvider = KochmodusPickPlainFoodFamily._();

/// The row of the plain food the list of the server knows for the line [text]
/// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
/// ("Reis, roh"); `null` when it knows none, offline, or when it does not
/// answer: the sheet then shows no card.

final class KochmodusPickPlainFoodProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProductSearchRow?>,
          ProductSearchRow?,
          FutureOr<ProductSearchRow?>
        >
    with
        $FutureModifier<ProductSearchRow?>,
        $FutureProvider<ProductSearchRow?> {
  /// The row of the plain food the list of the server knows for the line [text]
  /// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
  /// ("Reis, roh"); `null` when it knows none, offline, or when it does not
  /// answer: the sheet then shows no card.
  KochmodusPickPlainFoodProvider._({
    required KochmodusPickPlainFoodFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusPickPlainFoodProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusPickPlainFoodHash();

  @override
  String toString() {
    return r'kochmodusPickPlainFoodProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ProductSearchRow?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProductSearchRow?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return kochmodusPickPlainFood(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is KochmodusPickPlainFoodProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusPickPlainFoodHash() =>
    r'f2dfee2cc009d4c8bb6c359eeb0877247380c8eb';

/// The row of the plain food the list of the server knows for the line [text]
/// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
/// ("Reis, roh"); `null` when it knows none, offline, or when it does not
/// answer: the sheet then shows no card.

final class KochmodusPickPlainFoodFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ProductSearchRow?>,
          (String, String)
        > {
  KochmodusPickPlainFoodFamily._()
    : super(
        retry: null,
        name: r'kochmodusPickPlainFoodProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The row of the plain food the list of the server knows for the line [text]
  /// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
  /// ("Reis, roh"); `null` when it knows none, offline, or when it does not
  /// answer: the sheet then shows no card.

  KochmodusPickPlainFoodProvider call(String text, String noun) =>
      KochmodusPickPlainFoodProvider._(argument: (text, noun), from: this);

  @override
  String toString() => r'kochmodusPickPlainFoodProvider';
}
