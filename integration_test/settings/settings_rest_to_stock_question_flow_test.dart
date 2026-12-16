import 'dart:async';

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
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_rest_to_stock_dialog.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/fake_local_notifications.dart';
import '../../test/helpers/fake_rest_to_stock_question_repository.dart';

List<Override> _overrides(FakeRestToStockQuestionRepository stored) {
  final settingsRepository = FakeCalorieSettingsRepository();
  addTearDown(settingsRepository.dispose);
  return [
    restToStockQuestionRepositoryProvider.overrideWithValue(stored),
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

Widget _app(FakeRestToStockQuestionRepository stored, Widget home) =>
    ProviderScope(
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

  testWidgets('the settings row turns the rest question off and on again', (
    tester,
  ) async {
    final stored = FakeRestToStockQuestionRepository();
    await tester.pumpWidget(_app(stored, const Scaffold(body: SettingsPage())));
    await tester.pumpAndSettle();
    final tile = find.byKey(SettingsPageKeys.restToStockQuestionTile);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    // K31: the row sits in the group "Personalisierung", not in "App".
    expect(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) =>
              widget is SettingsSection && widget.title == 'Personalisierung',
        ),
        matching: tile,
      ),
      findsOneWidget,
    );

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(stored.enabled, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(stored.enabled, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dialog switch turns the rest question off for good', (
    tester,
  ) async {
    final stored = FakeRestToStockQuestionRepository();
    await tester.pumpWidget(
      _app(
        stored,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-rest-dialog'),
              onPressed: () => unawaited(
                showInventoryRestToStockDialog(
                  context,
                  container: ProviderScope.containerOf(context),
                  rest: '300 g',
                  food: 'Magerquark',
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-rest-dialog')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(inventoryRestToStockYesKey));
    await tester.pumpAndSettle();

    expect(stored.enabled, isFalse);
    expect(tester.takeException(), isNull);
  });
}
