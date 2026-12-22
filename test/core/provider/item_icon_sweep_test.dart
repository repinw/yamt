import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';

import '../../helpers/fake_item_icon_server.dart';
import '../../helpers/memory_app_preferences.dart';

// sweepItemIcons (#967): the sweep writes onto the items only while the app is
// known to be up to date.

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

final _items = Provider<int>((ref) => 0);

/// Starts the sweep over one item "Milch" without an icon and returns what
/// the store was given.
Future<List<Map<String, ItemIconToStore>>> _sweep(
  FakeItemIconServer server,
  Override status,
) async {
  final stored = <Map<String, ItemIconToStore>>[];
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      status,
    ],
  );
  addTearDown(container.dispose);
  final keepAlive = Provider<int>((ref) {
    sweepItemIcons(
      ref,
      items: _items,
      candidates: () => [(id: 'milk', name: 'Milch', icon: null, mayAsk: true)],
      store: (icons) async => stored.add(icons),
    );
    return 0;
  });
  container.listen(keepAlive, (_, _) {});
  await _settle();
  return stored;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('up to date: the icon the server gave is written', () async {
    final server = FakeItemIconServer(answers: {'Milch': 'milch'});

    final stored = await _sweep(
      server,
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    );

    expect(server.askedNames, ['Milch']);
    expect(stored, hasLength(1));
    expect(stored.single['milk']?.name, 'Milch');
    expect(
      stored.single['milk']?.icon,
      const ItemIcon(name: 'milch', generation: 1),
    );
  });

  test('below the minimum version: it asks, but writes nothing', () async {
    final server = FakeItemIconServer(answers: {'Milch': 'milch'});

    final stored = await _sweep(
      server,
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpdateRequired()),
      ),
    );

    expect(stored, isEmpty);
  });

  test('while the status is unknown it writes nothing', () async {
    final server = FakeItemIconServer(answers: {'Milch': 'milch'});

    final stored = await _sweep(
      server,
      appUpdateStatusProvider.overrideWith(
        (ref) => StreamController<AppUpdateStatus>().stream,
      ),
    );

    expect(stored, isEmpty);
  });
}
