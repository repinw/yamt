import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';

/// "Magerquark", package 500 g (as the editor of a picked food hands it over).
InventoryItem magerquark() => foundFood('Magerquark');

/// "Skyr", package 450 g.
InventoryItem skyr() =>
    foundFood('Skyr')
        .copyWith(weight: '450 g', initialAmount: 450, currentAmount: 450);

/// Finds a text that contains [words], whatever the case.
Finder textHas(String words) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? '').toLowerCase().contains(words.toLowerCase()),
  description: 'text with "$words" (any case)',
);

/// The question "Soll der Rest ... in den Vorrat?" is open.
Finder restQuestion() => textHas('Soll der Rest');

/// The switch inside the rest question.
Finder restQuestionSwitch() => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(Switch),
);

/// Eats 200 g of "Magerquark" (500 g package) and leaves the rest question
/// open.
Future<void> eatMagerquarkUntilQuestion(WidgetTester tester) =>
    startEatingStraightIntoDiary(tester, eatNowResult(magerquark(), 200));

/// Lets the snack bar "Ins Tagebuch eingetragen" of an earlier eat run out:
/// it covers the "run" button until then.
Future<void> letSnackBarRunOut(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pump(const Duration(seconds: 1));
}

/// "Nein" to the rest question leaves no rest in the Vorrat: no row holds an
/// amount (a never-stocked row with amount 0 may remain).
Future<void> expectNoRestInVorrat(DirectDiaryEatApp app) async {
  final rows = await app.vorrat.readAll();
  expect(
    rows.where((item) => item.currentAmount > 0),
    isEmpty,
    reason: 'nothing of the rest goes into the Vorrat',
  );
}

/// Taps [label] in the open question and lets the app settle.
Future<void> answerRestQuestion(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await settleDirectEat(tester);
}

/// Opens the settings page of the app over [preferences], in German.
Future<void> pumpSettings(
  WidgetTester tester,
  MemoryAppPreferences preferences,
) async {
  final settings = FakeCalorieSettingsRepository();
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(null),
        ),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
        healthConnectionServiceProvider.overrideWith(
          (ref) => _NoHealthConnection(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SettingsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _NoHealthConnection implements HealthConnectionService {
  static const _status = HealthConnectionStatus(
    platform: HealthPlatform.android,
    healthConnectAvailability: HealthConnectAvailability.available,
    permissionState: HealthPermissionState.notGranted,
    historyAccess: HealthHistoryAccess.notGranted,
  );

  @override
  Future<HealthDisconnectResult> disconnect() async =>
      HealthDisconnectResult.disconnected;

  @override
  Future<void> installHealthConnect() async {}

  @override
  Future<void> openHealthApp() async {}

  @override
  Future<void> openAppPermissionSettings() async {}

  @override
  Future<void> openHealthPermissionSettings() async {}

  @override
  Future<HealthConnectionStatus> loadStatus() async => _status;

  @override
  Future<HealthConnectionStatus> requestAuthorization() async => _status;

  @override
  Future<HealthConnectionStatus> requestHistoryAuthorization() async => _status;
}
