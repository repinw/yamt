import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/fake_local_notifications.dart';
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

/// A rest question is open (new or old title, any food).
Finder restQuestion() => textHas('in den Vorrat?');

/// The exact title of the open rest question, e.g.
/// "300 g Magerquark übrig – in den Vorrat?" (compared without case).
Finder restQuestionTitle(String title) => textHas(title);

/// The switch row label inside the open rest question.
Finder restQuestionSwitchLabel() => find.descendant(
  of: find.byType(AlertDialog),
  matching: textHas('Nicht mehr fragen'),
);

/// Whether the switch of the open rest question is on.
bool restQuestionSwitchIsOn(WidgetTester tester) =>
    tester.widget<Switch>(restQuestionSwitch()).value;

/// Eats 150 g of "Skyr" (450 g package) and leaves the rest question open.
Future<void> eatSkyrUntilQuestion(WidgetTester tester) =>
    startEatingStraightIntoDiary(tester, eatNowResult(skyr(), 150));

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

/// Overrides that let the settings page open inside the eat app of
/// [pumpDirectDiaryEat] (`extraOverrides`). Nothing of them holds the rest
/// question setting.
List<Override> settingsPageOverrides() {
  final settings = FakeCalorieSettingsRepository();
  addTearDown(settings.dispose);
  return [
    localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
    appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
    calorieSettingsRepositoryProvider.overrideWithValue(settings),
    healthConnectionServiceProvider.overrideWith(
      (ref) => _NoHealthConnection(),
    ),
  ];
}

/// Makes the test screen tall, so that every settings section is built.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Opens the settings page from the eat app (same providers, so the same
/// stored setting) and scrolls to the rest question row.
Future<Finder> openRestQuestionRow(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('direct_eat_settings')));
  await tester.pumpAndSettle();
  final tile = find.byKey(SettingsPageKeys.restToStockQuestionTile);
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  return tile;
}

/// The switch of the settings row [tile].
Finder rowSwitch(Finder tile) =>
    find.descendant(of: tile, matching: find.byType(Switch));

/// Leaves the settings page again.
Future<void> closeSettings(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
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
