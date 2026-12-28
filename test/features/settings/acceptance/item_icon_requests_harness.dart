// Opens the real Einstellungen page for the row "Icons für Artikel ohne Bild"
// (settings Q17 to Q21, #967). The choice of the account is a fake of the
// repository seam `ItemIconRequestsRepository`; the controller and the row
// are real.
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
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_item_icon_requests.dart';
import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';

export '../../../helpers/fake_item_icon_requests.dart';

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

/// The German words of the row (Q17).
const iconRequestsTitleDe = 'Icons für Artikel ohne Bild';
const iconRequestsSubtitleDe =
    'Dafür geht der Name des Artikels an unseren Server und an einen '
    'KI-Dienst';

/// The English words of the row (Q20).
const iconRequestsTitleEn = 'Icons for items without a picture';
const iconRequestsSubtitleEn =
    "The item's name goes to our server and an AI service for this";

/// Opens Einstellungen in [locale] with [choice] as the account's choice.
/// Returns the container, to read what the app holds.
Future<ProviderContainer> pumpSettingsWithIconRequests(
  WidgetTester tester, {
  required FakeItemIconRequests choice,
  String locale = 'de',
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  Size size = const Size(360, 640),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = FakeCalorieSettingsRepository();
  addTearDown(settings.dispose);
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(null)),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      healthConnectionServiceProvider.overrideWith((ref) => _NoHealth()),
      appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
      itemIconRequestsRepositoryProvider.overrideWith((ref) => choice),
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
  return container;
}

/// The row of the switch.
Finder get iconRequestsRow => find.byKey(SettingsPageKeys.itemIconRequestsTile);

/// The row of the rest question, which sits right above it.
Finder get restQuestionRow =>
    find.byKey(SettingsPageKeys.restToStockQuestionTile);

/// The switch of the row.
Finder get iconRequestsSwitch =>
    find.descendant(of: iconRequestsRow, matching: find.byType(Switch));

/// Whether the switch of the row shows on.
bool iconRequestsSwitchIsOn(WidgetTester tester) =>
    tester.widget<Switch>(iconRequestsSwitch).value;

/// Scrolls the row into view.
Future<void> showIconRequestsRow(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    iconRequestsRow,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// Lets the stream of the fake reach the row.
Future<void> letRowFollow(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
