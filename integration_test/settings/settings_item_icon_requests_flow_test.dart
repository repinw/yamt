import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/theme/app_themes.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/fake_item_icon_requests.dart';
import '../../test/helpers/fake_local_notifications.dart';

List<Override> _overrides(FakeItemIconRequests stored) {
  final settingsRepository = FakeCalorieSettingsRepository();
  addTearDown(settingsRepository.dispose);
  return [
    itemIconRequestsRepositoryProvider.overrideWithValue(stored),
    localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
    authStateChangesProvider.overrideWithValue(const AsyncData<User?>(null)),
    appVersionProvider.overrideWithValue(const AsyncData('3.5.0+37')),
    calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
    healthConnectionServiceProvider.overrideWithValue(
      FakeHealthConnectionService(
        const HealthConnectionStatus(
          platform: HealthPlatform.android,
          healthConnectAvailability: HealthConnectAvailability.available,
          permissionState: HealthPermissionState.notGranted,
          historyAccess: HealthHistoryAccess.notGranted,
        ),
      ),
    ),
  ];
}

Widget _app(FakeItemIconRequests stored, Widget home) => ProviderScope(
  overrides: _overrides(stored),
  child: Consumer(
    builder: (context, ref, _) {
      final themes = ref.watch(appThemesProvider);
      return MaterialApp(
        theme: themes.light,
        darkTheme: themes.dark,
        themeMode: themes.mode,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      );
    },
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the settings row turns the icon requests off and on again', (
    tester,
  ) async {
    final stored = FakeItemIconRequests(initial: true);
    const openKey = Key('open-settings');
    await tester.pumpWidget(
      _app(
        stored,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: openKey,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: SettingsPage()),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    Future<Finder> openSettings() async {
      await tester.tap(find.byKey(openKey));
      await tester.pumpAndSettle();
      final tile = find.byKey(SettingsPageKeys.itemIconRequestsTile);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      return tile;
    }

    bool isOn(Finder tile) => tester
        .widget<Switch>(
          find.descendant(of: tile, matching: find.byType(Switch)),
        )
        .value;

    var tile = await openSettings();
    expect(isOn(tile), isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(isOn(tile), isFalse);
    expect(stored.saved, [false]);

    // Leave the page and open it again: the choice is still off.
    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
    tile = await openSettings();
    expect(isOn(tile), isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(isOn(tile), isTrue);
    expect(stored.saved, [false, true]);
    expect(tester.takeException(), isNull);
  });
}
