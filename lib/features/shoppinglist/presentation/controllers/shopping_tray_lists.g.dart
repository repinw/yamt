// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_tray_lists.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the tray shows of the view picked, with [suggestions] of the plans
/// and the stock.

@ProviderFor(shoppingTrayLists)
final shoppingTrayListsProvider = ShoppingTrayListsFamily._();

/// What the tray shows of the view picked, with [suggestions] of the plans
/// and the stock.

final class ShoppingTrayListsProvider
    extends
        $FunctionalProvider<
          ShoppingTrayLists,
          ShoppingTrayLists,
          ShoppingTrayLists
        >
    with $Provider<ShoppingTrayLists> {
  /// What the tray shows of the view picked, with [suggestions] of the plans
  /// and the stock.
  ShoppingTrayListsProvider._({
    required ShoppingTrayListsFamily super.from,
    required ShoppingSuggestionList super.argument,
  }) : super(
         retry: null,
         name: r'shoppingTrayListsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shoppingTrayListsHash();

  @override
  String toString() {
    return r'shoppingTrayListsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ShoppingTrayLists> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ShoppingTrayLists create(Ref ref) {
    final argument = this.argument as ShoppingSuggestionList;
    return shoppingTrayLists(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShoppingTrayLists value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShoppingTrayLists>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShoppingTrayListsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shoppingTrayListsHash() => r'a2ca36a5ff09eca35854a573d0367c83bfae4f70';

/// What the tray shows of the view picked, with [suggestions] of the plans
/// and the stock.

final class ShoppingTrayListsFamily extends $Family
    with $FunctionalFamilyOverride<ShoppingTrayLists, ShoppingSuggestionList> {
  ShoppingTrayListsFamily._()
    : super(
        retry: null,
        name: r'shoppingTrayListsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the tray shows of the view picked, with [suggestions] of the plans
  /// and the stock.

  ShoppingTrayListsProvider call(ShoppingSuggestionList suggestions) =>
      ShoppingTrayListsProvider._(argument: suggestions, from: this);

  @override
  String toString() => r'shoppingTrayListsProvider';
}
