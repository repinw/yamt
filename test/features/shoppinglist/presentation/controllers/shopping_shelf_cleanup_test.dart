import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/app_version.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_shelf_cleanup.dart';

import '../../../../helpers/memory_app_preferences.dart';

class _RecordingChoices implements ShoppingShelfChoiceRepository {
  int deletes = 0;
  AppPreferences? lastPreferences;

  @override
  Future<void> deleteStoredChoices(AppPreferences preferences) async {
    deletes++;
    lastPreferences = preferences;
  }
}

class _FailingChoices implements ShoppingShelfChoiceRepository {
  int deletes = 0;
  bool failing = true;

  @override
  Future<void> deleteStoredChoices(AppPreferences preferences) async {
    deletes++;
    if (failing) throw StateError('nobody is signed in');
  }
}

void main() {
  late _RecordingChoices choices;
  late StreamController<AppUpdateStatus> status;
  late MemoryAppPreferences preferences;
  late ProviderContainer container;

  setUp(() {
    choices = _RecordingChoices();
    status = StreamController<AppUpdateStatus>();
    preferences = MemoryAppPreferences();
    container = ProviderContainer(
      overrides: [
        shoppingShelfChoiceRepositoryProvider.overrideWithValue(choices),
        appPreferencesProvider.overrideWithValue(preferences),
        appUpdateStatusProvider.overrideWith((ref) => status.stream),
      ],
    )..listen(shoppingShelfCleanupProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await status.close();
  });

  Future<void> answer(AppUpdateStatus value) async {
    status.add(value);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('waits while the update status is not known', () async {
    await Future<void>.delayed(Duration.zero);

    expect(choices.deletes, 0);
  });

  test('an app below the minimum version deletes nothing', () async {
    await answer(const AppUpdateRequired());

    expect(choices.deletes, 0);
  });

  test('an app that is up to date deletes the choices, with the '
      'preferences of the phone', () async {
    await answer(const AppUpToDate());

    expect(choices.deletes, 1);
    expect(choices.lastPreferences, same(preferences));
  });

  test('an app with a newer version available still deletes', () async {
    await answer(const AppUpdateAvailable(AppVersion(3, 13, 0)));

    expect(choices.deletes, 1);
  });

  test('a status that fails keeps the choices', () async {
    status.addError(StateError('offline'));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(choices.deletes, 0);
  });

  test(
    'once the status turns from required to up to date it deletes',
    () async {
      await answer(const AppUpdateRequired());
      expect(choices.deletes, 0);

      await answer(const AppUpToDate());

      expect(choices.deletes, 1);
    },
  );

  test('a delete that throws is caught, shows nothing, and is tried again at '
      'a later opening', () async {
    final failing = _FailingChoices();
    final other = ProviderContainer(
      overrides: [
        shoppingShelfChoiceRepositoryProvider.overrideWithValue(failing),
        appPreferencesProvider.overrideWithValue(preferences),
        appUpdateStatusProvider.overrideWith(
          (ref) => Stream.value(const AppUpToDate()),
        ),
      ],
    );
    addTearDown(other.dispose);

    final first = other.listen(shoppingShelfCleanupProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(failing.deletes, 1);
    expect(first.read(), isA<AsyncData<void>>(), reason: 'no error shows');
    first.close();
    await Future<void>.delayed(Duration.zero);

    failing.failing = false;
    final second = other.listen(shoppingShelfCleanupProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(failing.deletes, 2, reason: 'tried again at the next opening');
    expect(second.read(), isA<AsyncData<void>>());
  });
}
