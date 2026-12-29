import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_question.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_shake_feedback_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';

void main() {
  testWidgets('K1: "Feedback senden" follows "Über die App" and opens the '
      'sheet', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.tap(find.byKey(HomeShellMenuButton.buttonKey));
    final entry = find.byKey(HomeMenuPanel.feedbackTileKey);

    expect(
      find.descendant(of: entry, matching: find.text('Feedback senden')),
      findsOneWidget,
    );
    final about = tester.getRect(find.text('Über die App'));
    final feedback = tester.getRect(
      find.descendant(of: entry, matching: find.text('Feedback senden')),
    );
    expect(feedback.top, greaterThanOrEqualTo(about.bottom));
    expect(
      feedback.center.dy - about.center.dy,
      lessThan(tester.getSize(entry).height * 1.5),
      reason: 'nothing stands in between',
    );

    await app.tap(entry);
    expect(sheet, findsOneWidget);
    expect(find.byType(HomeMenuPanel), findsNothing);
  });

  testWidgets('K2: shaking asks first, and "Nein" sends nothing', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.shake();

    expect(question, findsOneWidget);
    expect(find.text('Etwas klemmt?'), findsOneWidget);
    expect(find.text('Feedback senden'), findsOneWidget);
    expect(find.text('Nein'), findsOneWidget);
    expect(sheet, findsNothing);

    await app.tap(find.byKey(FeedbackShakeQuestion.declineKey));
    expect(question, findsNothing);
    expect(sheet, findsNothing);
    expect(await app.stored(), isEmpty);

    await app.openByShaking();
    expect(sheet, findsOneWidget);
  });

  group('K3: shaking on', () {
    for (final (path, asks) in const [
      (AppRoutes.homeDiary, true),
      (AppRoutes.homeInventory, true),
      (AppRoutes.homeInventoryTemplates, true),
      (AppRoutes.homeProgress, true),
      (AppRoutes.homeSettings, true),
      (AppRoutes.homeCook, false),
      (AppRoutes.homeCookRun, false),
      (AppRoutes.homeCookRunEdit, false),
      (AppRoutes.homeFreeCooking, false),
      (AppRoutes.welcome, false),
      (AppRoutes.calorieGoalSetup, false),
      (AppRoutes.updateRequired, false),
      (AppRoutes.homeSettingsRecoveryKey, false),
    ]) {
      testWidgets('K3: $path ${asks ? 'asks' : 'does nothing'}', (
        tester,
      ) async {
        final app = await FeedbackHarness.pump(
          tester,
          location: path.replaceAll(RegExp(':[a-zA-Z]+'), 'x1'),
        );
        expect(app.readsSensor, asks);
        await app.shake();
        expect(question, asks ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('K3: a pushed cooking page does nothing, back it asks again', (
      tester,
    ) async {
      final app = await FeedbackHarness.pump(tester);
      app.router.push(AppRoutes.homeFreeCooking).ignore();
      await app.settle();
      await app.shake();
      expect(question, findsNothing);

      app.router.pop();
      await app.settle();
      await app.shake();
      expect(question, findsOneWidget);
    });

    testWidgets('K3: an open question or sheet does nothing', (tester) async {
      final app = await FeedbackHarness.pump(tester);
      await app.shake();
      await app.shake();
      expect(question, findsOneWidget);

      await app.tap(find.byKey(FeedbackShakeQuestion.acceptKey));
      await app.shake();
      expect(question, findsNothing);
      expect(sheet, findsOneWidget);
    });

    testWidgets('K3: after the page went away below an open sheet it asks '
        'again', (tester) async {
      final app = await FeedbackHarness.pump(tester);
      await app.openByShaking();
      app.router.go(AppRoutes.welcome);
      await app.settle();
      expect(sheet, findsNothing);

      app.router.go(AppRoutes.homeInventory);
      await app.settle();
      await app.shake();
      expect(question, findsOneWidget);
    });

    testWidgets('K3: the app in the background does nothing', (tester) async {
      final app = await FeedbackHarness.pump(tester);
      final binding = tester.binding;
      const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ].forEach(binding.handleAppLifecycleStateChanged);
      expect(app.readsSensor, isFalse);
      const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(binding.handleAppLifecycleStateChanged);
      expect(app.readsSensor, isTrue);
    });
  });

  testWidgets('K4: the switch is on at first, turns shaking off, and stays '
      'after a restart', (tester) async {
    final phone = MemoryAppPreferences();
    Future<void> pumpRow() => tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [appPreferencesProvider.overrideWithValue(phone)],
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SettingsShakeFeedbackTile()),
        ),
      ),
    );
    final tile = find.byKey(SettingsShakeFeedbackTile.tileKey);
    bool isSwitchOn() => tester.widget<Switch>(find.byType(Switch)).value;

    await pumpRow();
    expect(
      find.descendant(of: tile, matching: find.text('Schütteln für Feedback')),
      findsOneWidget,
    );
    expect(isSwitchOn(), isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(isSwitchOn(), isFalse);

    await pumpRow();
    expect(isSwitchOn(), isFalse);

    // Another account on this phone.
    final app = await FeedbackHarness.pump(
      tester,
      uid: 'bob',
      preferences: phone,
    );
    await app.shake();
    expect(question, findsNothing);
  });
}
