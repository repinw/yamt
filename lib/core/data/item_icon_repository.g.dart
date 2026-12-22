// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icon_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The client for the icon server. It reaches nothing by default: only
/// `main()` overrides it with a real one, so no test and no atlas run asks
/// the server, which keeps every unknown name for everyone.

@ProviderFor(itemIconHttpClient)
final itemIconHttpClientProvider = ItemIconHttpClientProvider._();

/// The client for the icon server. It reaches nothing by default: only
/// `main()` overrides it with a real one, so no test and no atlas run asks
/// the server, which keeps every unknown name for everyone.

final class ItemIconHttpClientProvider
    extends $FunctionalProvider<http.Client, http.Client, http.Client>
    with $Provider<http.Client> {
  /// The client for the icon server. It reaches nothing by default: only
  /// `main()` overrides it with a real one, so no test and no atlas run asks
  /// the server, which keeps every unknown name for everyone.
  ItemIconHttpClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconHttpClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconHttpClientHash();

  @$internal
  @override
  $ProviderElement<http.Client> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  http.Client create(Ref ref) {
    return itemIconHttpClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(http.Client value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<http.Client>(value),
    );
  }
}

String _$itemIconHttpClientHash() =>
    r'657f4cfdc3d7291a08a429f999190a502c7737b6';

/// Provides the icons repository.

@ProviderFor(itemIconRepository)
final itemIconRepositoryProvider = ItemIconRepositoryProvider._();

/// Provides the icons repository.

final class ItemIconRepositoryProvider
    extends
        $FunctionalProvider<
          ItemIconRepository,
          ItemIconRepository,
          ItemIconRepository
        >
    with $Provider<ItemIconRepository> {
  /// Provides the icons repository.
  ItemIconRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconRepositoryHash();

  @$internal
  @override
  $ProviderElement<ItemIconRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ItemIconRepository create(Ref ref) {
    return itemIconRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItemIconRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItemIconRepository>(value),
    );
  }
}

String _$itemIconRepositoryHash() =>
    r'3f150d1745d67e76bae316f12ae1f1d7fb36bbef';

/// The SVG text per icon name: the carried drawings, with the delivered ones
/// saved on this device over them.

@ProviderFor(itemIconDrawings)
final itemIconDrawingsProvider = ItemIconDrawingsProvider._();

/// The SVG text per icon name: the carried drawings, with the delivered ones
/// saved on this device over them.

final class ItemIconDrawingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// The SVG text per icon name: the carried drawings, with the delivered ones
  /// saved on this device over them.
  ItemIconDrawingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconDrawingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconDrawingsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return itemIconDrawings(ref);
  }
}

String _$itemIconDrawingsHash() => r'52b2e18a1a66e6f665a9620ed6d99ed328150725';

/// The name of each icon in German and English, for screen readers.

@ProviderFor(itemIconLabels)
final itemIconLabelsProvider = ItemIconLabelsProvider._();

/// The name of each icon in German and English, for screen readers.

final class ItemIconLabelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, ItemIconLabel>>,
          Map<String, ItemIconLabel>,
          FutureOr<Map<String, ItemIconLabel>>
        >
    with
        $FutureModifier<Map<String, ItemIconLabel>>,
        $FutureProvider<Map<String, ItemIconLabel>> {
  /// The name of each icon in German and English, for screen readers.
  ItemIconLabelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconLabelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconLabelsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, ItemIconLabel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, ItemIconLabel>> create(Ref ref) {
    return itemIconLabels(ref);
  }
}

String _$itemIconLabelsHash() => r'07f0ed6b696fd3aaa25bbfb7e35abcdc88be1c95';
