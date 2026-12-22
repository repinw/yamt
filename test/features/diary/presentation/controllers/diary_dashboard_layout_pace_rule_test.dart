import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/data/diary_dashboard_layout_repository.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_pace_marker_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

// M36 to M39: the view "Balken" of the food list belongs to the pace marker.

class _MockUser extends Mock implements User;

const _layoutKey = 'diary_dashboard_layout_v1:anna';
const _markerKey = 'diary_pace_marker_v2';

String _layoutWith(String mode) => jsonEncode(
  DiaryDashboardLayout.initial(diaryDashboardTileSpecs)
      .withMode(DiaryTileIds.entries, mode)
      .toJson(),
);

MemoryAppPreferences _preferences({required bool markerOn, String? mode}) =>
    MemoryAppPreferences(
      initialInts: {_markerKey: markerOn ? 1 : 0},
      initialStrings: {if (mode != null) _layoutKey: _layoutWith(mode)},
    );

ProviderContainer _container(AppPreferences preferences) {
  final user = _MockUser();
  when(() => user.uid).thenReturn('anna');
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(preferences),
      authStateChangesProvider.overrideWithValue(AsyncData(user)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Reads the layout provider and keeps it alive, as the diary page does.
String _entriesMode(ProviderContainer container) => container
    .read(diaryDashboardLayoutControllerProvider)
    .tiles
    .firstWhere((t) => t.id == DiaryTileIds.entries)
    .mode;

String? _savedEntriesMode(MemoryAppPreferences preferences) {
  final raw = preferences.getStringSync(_layoutKey);
  if (raw == null) return null;
  return DiaryDashboardLayout.fromJson(jsonDecode(raw) as Map<String, dynamic>)
      .tiles
      .firstWhere((t) => t.id == DiaryTileIds.entries)
      .mode;
}

/// A repository that counts the saves it is asked for.
class _CountingRepository extends DiaryDashboardLayoutRepository {
  new(super._preferences, super._uid);

  int saves = 0;

  @override
  Future<void> saveLayout(DiaryDashboardLayout layout) {
    saves++;
    return super.saveLayout(layout);
  }
}

DiaryDashboardLayoutController _layout(ProviderContainer container) =>
    container.read(diaryDashboardLayoutControllerProvider.notifier);

DiaryPaceMarkerController _marker(ProviderContainer container) =>
    container.read(diaryPaceMarkerControllerProvider.notifier);

void main() {
  test('M36: with the marker off a stored "Balken" shows as "Liste"', () {
    final container = _container(_preferences(markerOn: false, mode: 'bars'));

    expect(_entriesMode(container), DiaryTileModes.list);
  });

  test('M36: with the marker on a stored "Balken" stays "Balken"', () {
    final container = _container(_preferences(markerOn: true, mode: 'bars'));

    expect(_entriesMode(container), DiaryTileModes.bars);
  });

  test('M36: with the marker on a stored "Liste" stays "Liste"', () {
    final container = _container(_preferences(markerOn: true, mode: 'list'));

    expect(_entriesMode(container), DiaryTileModes.list);
  });

  test('M36: a new install shows "Balken" with the marker on', () {
    final container = _container(MemoryAppPreferences());

    expect(container.read(diaryPaceMarkerControllerProvider), isTrue);
    expect(_entriesMode(container), DiaryTileModes.bars);
  });

  test(
    'M38: turning the marker off switches to "Liste" and saves it',
    () async {
      final preferences = _preferences(markerOn: true, mode: 'bars');
      final container = _container(preferences);
      final subscription = container.listen(
        diaryDashboardLayoutControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _marker(container).show(visible: false);
      await Future<void>.delayed(Duration.zero);

      expect(_entriesMode(container), DiaryTileModes.list);
      expect(_savedEntriesMode(preferences), DiaryTileModes.list);
    },
  );

  test('M38: turning the marker on again leaves the view "Liste", also '
      'after a restart', () async {
    final preferences = _preferences(markerOn: true, mode: 'bars');
    final container = _container(preferences);
    final subscription = container.listen(
      diaryDashboardLayoutControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await _marker(container).show(visible: false);
    await Future<void>.delayed(Duration.zero);

    await _marker(container).show(visible: true);
    await Future<void>.delayed(Duration.zero);

    expect(_entriesMode(container), DiaryTileModes.list);
    expect(_entriesMode(_container(preferences)), DiaryTileModes.list);
  });

  test(
    'M39: choosing "Balken" turns the marker on and saves the view',
    () async {
      final preferences = _preferences(markerOn: false, mode: 'list');
      final container = _container(preferences);
      final subscription = container.listen(
        diaryDashboardLayoutControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _layout(container)
          .setMode(DiaryTileIds.entries, DiaryTileModes.bars);
      await Future<void>.delayed(Duration.zero);

      expect(_entriesMode(container), DiaryTileModes.bars);
      expect(container.read(diaryPaceMarkerControllerProvider), isTrue);
      expect(preferences.getIntSync(_markerKey), 1);
      expect(_savedEntriesMode(preferences), DiaryTileModes.bars);
    },
  );

  test('M39: choosing "Liste" leaves the marker as it is', () async {
    final preferences = _preferences(markerOn: true, mode: 'bars');
    final container = _container(preferences);

    await _layout(container).setMode(DiaryTileIds.entries, DiaryTileModes.list);

    expect(container.read(diaryPaceMarkerControllerProvider), isTrue);
  });

  test(
    'M39: choosing a view of another tile leaves the marker as it is',
    () async {
      final container = _container(_preferences(markerOn: false, mode: 'list'));

      await _layout(container).setMode(DiaryTileIds.steps, DiaryTileModes.card);

      expect(container.read(diaryPaceMarkerControllerProvider), isFalse);
    },
  );

  test('M26: reset turns the marker on and shows "Balken"', () async {
    final preferences = _preferences(markerOn: false, mode: 'list');
    final container = _container(preferences);
    final subscription = container.listen(
      diaryDashboardLayoutControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    await _layout(container).reset();
    await Future<void>.delayed(Duration.zero);

    expect(container.read(diaryPaceMarkerControllerProvider), isTrue);
    expect(_entriesMode(container), DiaryTileModes.bars);
    expect(preferences.getIntSync(_markerKey), 1);
  });

  // M38: "Balken" does not come back by itself. A layout that arrives in
  // "bars" while the marker is off (the second account on the phone, whose
  // layout the first one's switch never saved) is shown as "Liste".
  test(
    'M38: a layout that arrives in "Balken" while the marker is off '
    'stays "Liste" after the marker is turned on and the app restarts',
    () async {
      final preferences = _preferences(markerOn: false, mode: 'bars');
      final container = _container(preferences);
      final subscription = container.listen(
        diaryDashboardLayoutControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      expect(_entriesMode(container), DiaryTileModes.list, reason: 'setup');

      await _marker(container).show(visible: true);
      await Future<void>.delayed(Duration.zero);

      expect(
        _entriesMode(_container(preferences)),
        DiaryTileModes.list,
        reason: 'after a restart the view must not come back by itself',
      );
    },
  );

  test('M38: nobody signed in and the marker off: "Liste" shows and no save '
      'is tried', () async {
    final preferences = MemoryAppPreferences(initialInts: {_markerKey: 0});
    final repository = _CountingRepository(preferences, null);
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        authStateChangesProvider.overrideWithValue(const AsyncData(null)),
        diaryDashboardLayoutRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      diaryDashboardLayoutControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    await Future<void>.delayed(Duration.zero);
    await _marker(container).show(visible: true);
    await _marker(container).show(visible: false);
    await Future<void>.delayed(Duration.zero);

    expect(_entriesMode(container), DiaryTileModes.list);
    expect(repository.saves, 0, reason: 'no save is tried without a user');
  });

  // M36: a hidden "Essensliste" that comes back never shows "Balken" while
  // the marker is off, whichever way it comes back.
  ProviderContainer watched(MemoryAppPreferences preferences) {
    final container = _container(preferences);
    final subscription = container.listen(
      diaryDashboardLayoutControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    return container;
  }

  test('M36: marker off, "Essensliste" hidden and shown again: "Liste" in '
      'the state and in the saved layout', () async {
    final preferences = _preferences(markerOn: false);
    final container = watched(preferences);

    await _layout(container).hide(DiaryTileIds.entries);
    await _layout(container).show(DiaryTileIds.entries);
    await Future<void>.delayed(Duration.zero);

    expect(_entriesMode(container), DiaryTileModes.list);
    expect(_savedEntriesMode(preferences), DiaryTileModes.list);
  });

  test('M36: "Essensliste" hidden first, then the marker off, then shown: '
      '"Liste" in the state and in the saved layout', () async {
    final preferences = _preferences(markerOn: true);
    final container = watched(preferences);

    await _layout(container).hide(DiaryTileIds.entries);
    await _marker(container).show(visible: false);
    await Future<void>.delayed(Duration.zero);
    await _layout(container).show(DiaryTileIds.entries);
    await Future<void>.delayed(Duration.zero);

    expect(_entriesMode(container), DiaryTileModes.list);
    expect(_savedEntriesMode(preferences), DiaryTileModes.list);
  });

  test('M36: marker off, "Essensliste" hidden and laid on the stack of '
      'another tile: "Liste" in the state and in the saved layout', () async {
    final preferences = _preferences(markerOn: false);
    final container = watched(preferences);
    final host = DiaryDashboardLayout.initial(diaryDashboardTileSpecs).tiles
        .firstWhere((t) => t.id != DiaryTileIds.entries)
        .id;

    await _layout(container).hide(DiaryTileIds.entries);
    await _layout(container).stackOn(host, DiaryTileIds.entries);
    await Future<void>.delayed(Duration.zero);

    String? stackedMode(DiaryDashboardLayout layout) => layout.tiles
        .firstWhere((t) => t.id == host)
        .stackModes[DiaryTileIds.entries];
    final state = container.read(diaryDashboardLayoutControllerProvider);
    expect(
      state.tiles.firstWhere((t) => t.id == host).stack,
      contains(DiaryTileIds.entries),
      reason: 'setup: it lies on the stack',
    );
    expect(stackedMode(state), DiaryTileModes.list);
    final saved = DiaryDashboardLayout.fromJson(
      jsonDecode(preferences.getStringSync(_layoutKey)!)
          as Map<String, dynamic>,
    );
    expect(stackedMode(saved), DiaryTileModes.list);
  });

  test('M36 guard: marker on, "Essensliste" hidden and shown again: '
      '"Balken"', () async {
    final preferences = _preferences(markerOn: true);
    final container = watched(preferences);

    await _layout(container).hide(DiaryTileIds.entries);
    await _layout(container).show(DiaryTileIds.entries);
    await Future<void>.delayed(Duration.zero);

    expect(_entriesMode(container), DiaryTileModes.bars);
    expect(_savedEntriesMode(preferences), DiaryTileModes.bars);
  });

  test('M36 guard: marker off, another tile hidden and shown again: its '
      'default view as before', () async {
    final container = watched(_preferences(markerOn: false));
    final other = diaryDashboardTileSpecs.firstWhere(
      (s) => s.id != DiaryTileIds.entries,
    );

    await _layout(container).hide(other.id);
    await _layout(container).show(other.id);

    expect(
      container
          .read(diaryDashboardLayoutControllerProvider)
          .tiles
          .firstWhere((t) => t.id == other.id)
          .mode,
      other.defaultMode,
    );
  });
}
