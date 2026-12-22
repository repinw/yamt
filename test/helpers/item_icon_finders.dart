// Finders and a fixture for the drawn icons of #967 that the acceptance tests
// of several features share. They know only the contract names: the key
// `AppItemPicture.iconKey(name)` for a drawn icon, `AppImagePlaceholder` with
// the initial for the letter, and `product_snapshot.icon` as a Vorrat item
// stores its icon. Until the builder adds `AppItemPicture`, a file that
// imports this one does not compile; that is the red of the icon tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'fake_item_icon_server.dart';

/// The override that gives the app the fake [server] as the only way to the
/// icon server.
Override iconServerOverride(FakeItemIconServer server) =>
    itemIconHttpClientProvider.overrideWithValue(server.client);

/// The drawn icon [icon] (its name as the server gives it) below [scope].
Finder iconIn(Finder scope, String icon) => find.descendant(
  of: scope,
  matching: find.byKey(AppItemPicture.iconKey(icon)),
);

/// The drawn icon [icon] anywhere on screen.
Finder iconOnScreen(String icon) => find.byKey(AppItemPicture.iconKey(icon));

/// Any drawn icon below [scope], whatever its name.
Finder anyIconIn(Finder scope) => find.descendant(
  of: scope,
  matching: find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> && key.value.startsWith('item-icon-');
  }, description: 'a drawn item icon'),
);

/// The letter placeholder with the initial [letter] below [scope].
Finder letterIn(Finder scope, String letter) => find.descendant(
  of: find.descendant(of: scope, matching: find.byType(AppImagePlaceholder)),
  matching: find.text(letter),
);

/// [item] with the stored icon [icon] at generation 1, as the Vorrat stores
/// it (`product_snapshot.icon = {name, generation}`).
InventoryItem withStoredIcon(InventoryItem item, String? icon) {
  final json = item.toJson();
  final snapshot = Map<String, dynamic>.from(
    json['product_snapshot'] as Map<String, dynamic>,
  );
  snapshot['icon'] = {'name': icon, 'generation': 1};
  return InventoryItem.fromJson({...json, 'product_snapshot': snapshot});
}

/// The method, the address and the body keys that every request to the
/// server must have: a `POST` to the one address with only `names` in the
/// body, and the names in the body, not in the address.
void expectOnlyNamesGoOut(FakeItemIconServer server) {
  for (final request in server.posts) {
    expect(request.url, FakeItemIconServer.address);
    expect(request.url.hasQuery, isFalse, reason: 'No name in the address.');
    expect(request.bodyKeys, {'names'}, reason: 'Only names in the body.');
  }
}

/// [entry] with the stored icon [icon] at generation 1 (`icon = {name,
/// generation}` at the entry, and at each food of a combined entry when
/// [onFoods] is true).
CalorieEntry entryWithIcon(
  CalorieEntry entry,
  String icon, {
  bool onFoods = false,
}) {
  final stored = ItemIcon(name: icon, generation: 1);
  if (onFoods) {
    return entry.copyWith(
      bundleComponents: [
        for (final food in entry.bundleComponents) food.withIcon(stored),
      ],
    );
  }
  return entry.copyWith(icon: stored);
}
