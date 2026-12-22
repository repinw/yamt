import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';
import 'fake_url_launcher.dart';

export 'fake_url_launcher.dart';

class _NoHealth implements HealthConnectionService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final _routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AppRoutes.homeSettings,
    routes: buildAppRoutes(ref),
  ),
);

/// The four rows of criterion Q5: German title, English title, address (Q6).
typedef SourceRow = ({String de, String en, String url});

const sourceRows = <SourceRow>[
  (
    de: 'Open Food Facts',
    en: 'Open Food Facts',
    url: 'https://openfoodfacts.org',
  ),
  (
    de: 'Lizenz der Datenbank',
    en: 'Database license',
    url: 'https://opendatacommons.org/licenses/odbl/1.0/',
  ),
  (
    de: 'Lizenz der Inhalte',
    en: 'Contents license',
    url: 'https://opendatacommons.org/licenses/dbcl/1.0/',
  ),
  (
    de: 'Lizenz der Fotos',
    en: 'Photo license',
    url: 'https://creativecommons.org/licenses/by-sa/3.0/deed.en',
  ),
];

/// Opens the real Einstellungen page of the real app routes, in [locale], on
/// a small phone, with [fake] as the platform side of url_launcher.
Future<void> pumpSettings(
  WidgetTester tester, {
  required FakeUrlLauncher fake,
  String locale = 'de',
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) async {
  fake.install();
  addTearDown(fake.uninstall);
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeCalorieSettingsRepository();
  addTearDown(repo.dispose);
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(null)),
      calorieSettingsRepositoryProvider.overrideWithValue(repo),
      healthConnectionServiceProvider.overrideWith((ref) => _NoHealth()),
      appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: Locale(locale),
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: container.read(_routerProvider),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the page until [finder] is fully inside the screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
  bool inside() {
    if (finder.evaluate().isEmpty) return false;
    final r = tester.getRect(finder.first);
    return r.top >= 0 && r.bottom <= screen.height;
  }

  if (inside()) return;
  await tester.scrollUntilVisible(finder, 120, maxScrolls: 200);
  await tester.pumpAndSettle();
}

/// Scrolls to the row "Quellen" (or "Sources") and taps it, as the user does.
Future<void> openSources(
  WidgetTester tester, {
  String label = 'Quellen',
}) async {
  // "Quellen" sits directly above "Über die App" (Q1): scroll there first.
  final about = find.text(label == 'Quellen' ? 'Über die App' : 'About');
  await reveal(tester, about);
  final row = find.text(label);
  expect(row, findsOneWidget, reason: 'settings row "$label" is missing');
  await reveal(tester, row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}
