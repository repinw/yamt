// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_writer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The writer of the household's and the user's shopping list.

@ProviderFor(shoppingListWriter)
final shoppingListWriterProvider = ShoppingListWriterProvider._();

/// The writer of the household's and the user's shopping list.

final class ShoppingListWriterProvider
    extends
        $FunctionalProvider<
          ShoppingListWriter,
          ShoppingListWriter,
          ShoppingListWriter
        >
    with $Provider<ShoppingListWriter> {
  /// The writer of the household's and the user's shopping list.
  ShoppingListWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingListWriterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingListWriterHash();

  @$internal
  @override
  $ProviderElement<ShoppingListWriter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ShoppingListWriter create(Ref ref) {
    return shoppingListWriter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShoppingListWriter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShoppingListWriter>(value),
    );
  }
}

String _$shoppingListWriterHash() =>
    r'4a6d1ad74ecc117300393f3142874b406d75370f';
