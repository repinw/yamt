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

/// A row of the page: German title, English title, address (Q6, Q15) and the
/// second line (empty when the row has none).
typedef SourceRow = ({String de, String en, String url, String detail});

const sourceRows = <SourceRow>[
  (
    de: 'Open Food Facts',
    en: 'Open Food Facts',
    url: 'https://openfoodfacts.org',
    detail: '',
  ),
  (
    de: 'Lizenz der Datenbank',
    en: 'Database license',
    url: 'https://opendatacommons.org/licenses/odbl/1.0/',
    detail: 'Open Database License (ODbL) 1.0',
  ),
  (
    de: 'Lizenz der Inhalte',
    en: 'Contents license',
    url: 'https://opendatacommons.org/licenses/dbcl/1.0/',
    detail: 'Database Contents License (DbCL) 1.0',
  ),
  (
    de: 'Lizenz der Fotos',
    en: 'Photo license',
    url: 'https://creativecommons.org/licenses/by-sa/3.0/deed.en',
    detail: 'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)',
  ),
];

/// A sentence of the page in German and English.
typedef PageSentence = ({String de, String en});

/// The sentences of Q12 and Q13 (German, English).
const PageSentence plainFoodsSentence = (
  de:
      'Die Nährwerte von Lebensmitteln ohne Marke kommen aus dem '
      'Bundeslebensmittelschlüssel, die Portionsgrößen aus einer '
      'norwegischen und einer niederländischen Tabelle.',
  en:
      'The nutrition values of foods without a brand come from the '
      'Bundeslebensmittelschlüssel, the portion sizes from a Norwegian and a '
      'Dutch table.',
);
const PageSentence changeNotice = (
  de:
      'Bei einigen Lebensmitteln haben wir die Kalorien nach der Korrektur '
      'des Max Rubner-Instituts vom August 2026 neu berechnet.',
  en:
      'For some foods we recalculated the calories following the correction '
      'by the Max Rubner-Institut of August 2026.',
);

/// The four rows of criterion Q14: titles, credits and addresses (Q15).
const tableRows = <SourceRow>[
  (
    de: 'Deutsche Nährwerttabelle',
    en: 'German nutrition table',
    url: 'https://www.blsdb.de',
    detail:
        'Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), '
        'Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. '
        'DOI: 10.25826/Data20251217-134202-0',
  ),
  (
    de: 'Norwegische Portionsgrößen',
    en: 'Norwegian portion sizes',
    url: 'https://www.matvaretabellen.no',
    detail: 'Matvaretabellen, Mattilsynet, www.matvaretabellen.no',
  ),
  (
    de: 'Niederländische Portionsgrößen',
    en: 'Dutch portion sizes',
    url: 'https://portie-online.rivm.nl',
    detail:
        'Voedingseenheden en matenbestand, Portie-online versie 2026/2.1, '
        'Rijksinstituut voor Volksgezondheid en Milieu',
  ),
  (
    de: 'Lizenz der drei Tabellen',
    en: 'License of the three tables',
    url: 'https://creativecommons.org/licenses/by/4.0/deed.en',
    detail: 'Creative Commons Attribution 4.0 International (CC BY 4.0)',
  ),
];

/// All eight rows of the page, in order (Q5 then Q14).
final allRows = <SourceRow>[...sourceRows, ...tableRows];

/// Opens the real Einstellungen page of the real app routes, in [locale], on
/// a small phone, with [fake] as the platform side of url_launcher.
Future<void> pumpSettings(
  WidgetTester tester, {
  required FakeUrlLauncher fake,
  String locale = 'de',
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  Size size = const Size(360, 640),
}) async {
  fake.install();
  addTearDown(fake.uninstall);
  tester.view.physicalSize = size;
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
  final scrollable = find.byType(Scrollable).hitTestable().first;
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await tester.drag(scrollable, const Offset(0, -120));
    await tester.pump();
  }
  if (finder.evaluate().isEmpty) fail('missing on the page: $finder');
  await tester.ensureVisible(finder.first);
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
