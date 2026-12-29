import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/settings_sources_page.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_link_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/fake_local_notifications.dart';

final _routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AppRoutes.homeSettings,
    routes: buildAppRoutes(ref),
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the settings row opens the sources page and back returns', (
    tester,
  ) async {
    final settingsRepository = FakeCalorieSettingsRepository();
    addTearDown(settingsRepository.dispose);
    final container = ProviderContainer(
      overrides: [
        localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
        authStateChangesProvider.overrideWithValue(
          const AsyncData<User?>(null),
        ),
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
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: container.read(_routerProvider),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Not tapped: on a real device that would open the browser and leave the
    // app. The acceptance tests of Q22 and Q23 tap it.
    final privacyRow = find.byKey(SettingsPageKeys.privacyTile);
    await tester.ensureVisible(privacyRow);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SettingsLinkTile>(privacyRow).url,
      'https://yamt.de/datenschutz-app/',
    );

    await tester.ensureVisible(find.byKey(SettingsPageKeys.sourcesTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsPageKeys.sourcesTile));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSourcesPage), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSourcesPage), findsNothing);
    expect(find.byKey(SettingsPageKeys.sourcesTile), findsOneWidget);
  });
}
