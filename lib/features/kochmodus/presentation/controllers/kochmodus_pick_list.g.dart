// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_pick_list.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The list of the sheet of the line [lineId] of the cooking of [target], in
/// the language [localeCode]; with [keep] without the foods the line takes
/// already.

@ProviderFor(kochmodusPickList)
final kochmodusPickListProvider = KochmodusPickListFamily._();

/// The list of the sheet of the line [lineId] of the cooking of [target], in
/// the language [localeCode]; with [keep] without the foods the line takes
/// already.

final class KochmodusPickListProvider
    extends
        $FunctionalProvider<
          KochmodusPickContent,
          KochmodusPickContent,
          KochmodusPickContent
        >
    with $Provider<KochmodusPickContent> {
  /// The list of the sheet of the line [lineId] of the cooking of [target], in
  /// the language [localeCode]; with [keep] without the foods the line takes
  /// already.
  KochmodusPickListProvider._({
    required KochmodusPickListFamily super.from,
    required (KochmodusTarget, String, {bool keep, String localeCode})
    super.argument,
  }) : super(
         retry: null,
         name: r'kochmodusPickListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$kochmodusPickListHash();

  @override
  String toString() {
    return r'kochmodusPickListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<KochmodusPickContent> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  KochmodusPickContent create(Ref ref) {
    final argument =
        this.argument
            as (KochmodusTarget, String, {bool keep, String localeCode});
    return kochmodusPickList(
      ref,
      argument.$1,
      argument.$2,
      keep: argument.keep,
      localeCode: argument.localeCode,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KochmodusPickContent value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KochmodusPickContent>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is KochmodusPickListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$kochmodusPickListHash() => r'b03ca1f110f43514414e694879897782fa935441';

/// The list of the sheet of the line [lineId] of the cooking of [target], in
/// the language [localeCode]; with [keep] without the foods the line takes
/// already.

final class KochmodusPickListFamily extends $Family
    with
        $FunctionalFamilyOverride<
          KochmodusPickContent,
          (KochmodusTarget, String, {bool keep, String localeCode})
        > {
  KochmodusPickListFamily._()
    : super(
        retry: null,
        name: r'kochmodusPickListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The list of the sheet of the line [lineId] of the cooking of [target], in
  /// the language [localeCode]; with [keep] without the foods the line takes
  /// already.

  KochmodusPickListProvider call(
    KochmodusTarget target,
    String lineId, {
    required bool keep,
    required String localeCode,
  }) => KochmodusPickListProvider._(
    argument: (target, lineId, keep: keep, localeCode: localeCode),
    from: this,
  );

  @override
  String toString() => r'kochmodusPickListProvider';
}
