import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';

import 'item_icon_requests_harness.dart';

// Source: Q17, Q19 and Q20 in lib/features/settings/CRITERIA.md (#967,
// 2026-12-28). The real Einstellungen page; the account's choice is a fake
// of the repository seam (itemIconRequestsRepositoryProvider). Contract of
// the builder: SettingsPageKeys.itemIconRequestsTile, the row under the row
// "Rest-Frage nach dem Essen".

void _expectNoMessage() {
  expect(find.byType(SnackBar), findsNothing);
  expect(find.byType(MaterialBanner), findsNothing);
  expect(find.byType(AlertDialog), findsNothing);
  expect(find.byType(CircularProgressIndicator), findsNothing);
}

void main() {
  group('Q17: the row "Icons für Artikel ohne Bild"', () {
    testWidgets('Q17: the row sits directly below "Rest-Frage nach dem '
        'Essen" in "Personalisierung", with its second line and a switch', (
      tester,
    ) async {
      await pumpSettingsWithIconRequests(
        tester,
        choice: FakeItemIconRequests(initial: true),
      );
      await showIconRequestsRow(tester);

      expect(
        find.descendant(
          of: iconRequestsRow,
          matching: find.text(iconRequestsTitleDe),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: iconRequestsRow,
          matching: find.text(iconRequestsSubtitleDe),
        ),
        findsOneWidget,
      );
      expect(iconRequestsSwitch, findsOneWidget);
      final keys = [
        for (final tile in tester.widgetList<SettingsTile>(
          find.descendant(
            of: find.byKey(SettingsPageKeys.personalizationSection),
            matching: find.byType(SettingsTile),
          ),
        ))
          tile.key,
      ];
      expect(
        keys.indexOf(SettingsPageKeys.itemIconRequestsTile),
        keys.indexOf(SettingsPageKeys.restToStockQuestionTile) + 1,
        reason: 'directly below the row "Rest-Frage nach dem Essen"',
      );
      expect(
        tester.getTopLeft(iconRequestsRow).dy,
        greaterThan(tester.getTopLeft(restQuestionRow).dy),
      );
    });

    testWidgets('Q17: a new account that never touched it: on, no question, '
        'no hint, no message', (tester) async {
      await pumpSettingsWithIconRequests(
        tester,
        choice: FakeItemIconRequests(initial: true),
      );
      await showIconRequestsRow(tester);

      expect(iconRequestsSwitchIsOn(tester), isTrue);
      _expectNoMessage();
    });

    testWidgets('Q17: the row names neither the app nor any provider', (
      tester,
    ) async {
      await pumpSettingsWithIconRequests(
        tester,
        choice: FakeItemIconRequests(initial: true),
      );
      await showIconRequestsRow(tester);

      final words = [
        for (final text in tester.widgetList<Text>(
          find.descendant(of: iconRequestsRow, matching: find.byType(Text)),
        ))
          (text.data ?? '').toLowerCase(),
      ].join(' ');
      for (final forbidden in [
        'yamt',
        'gemini',
        'google',
        'openai',
        'claude',
        'anthropic',
        'firebase',
      ]) {
        expect(words, isNot(contains(forbidden)));
      }
    });

    testWidgets('Q17: I tap the switch (on): it shows off at once, the '
        'choice is saved, no save button, no message', (tester) async {
      final choice = FakeItemIconRequests(initial: true);
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);

      await tester.tap(iconRequestsSwitch);
      await tester.pump();

      expect(iconRequestsSwitchIsOn(tester), isFalse);
      await tester.pumpAndSettle();
      expect(iconRequestsSwitchIsOn(tester), isFalse);
      expect(choice.saved, [false]);
      _expectNoMessage();
      expect(find.text('Speichern'), findsNothing);
    });

    testWidgets("Q17: a tap on the row's text does the same as the switch", (
      tester,
    ) async {
      final choice = FakeItemIconRequests(initial: true);
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);

      await tester.tap(find.text(iconRequestsTitleDe));
      await tester.pump();

      expect(iconRequestsSwitchIsOn(tester), isFalse);
      await tester.pumpAndSettle();
      expect(choice.saved, [false]);
      _expectNoMessage();
    });

    testWidgets('Q17: off: the switch shows off; a tap turns it on at once', (
      tester,
    ) async {
      final choice = FakeItemIconRequests(initial: false);
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);
      expect(iconRequestsSwitchIsOn(tester), isFalse);

      await tester.tap(iconRequestsSwitch);
      await tester.pump();

      expect(iconRequestsSwitchIsOn(tester), isTrue);
      await tester.pumpAndSettle();
      expect(choice.saved, [true]);
      _expectNoMessage();
    });

    testWidgets('Q17: the choice read later (another phone turned it off) '
        'shows off', (tester) async {
      final choice = FakeItemIconRequests();
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);

      choice.emit(false);
      await letRowFollow(tester);

      expect(iconRequestsSwitchIsOn(tester), isFalse);
    });
  });

  group('Q19: a choice that cannot be saved', () {
    testWidgets('Q19: the phone is offline: the switch shows the new '
        'position at once, no message, no wait', (tester) async {
      final choice = FakeItemIconRequests(initial: true)
        ..saveHold = Completer<void>();
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);

      await tester.tap(iconRequestsSwitch);
      await tester.pump();

      expect(iconRequestsSwitchIsOn(tester), isFalse);
      expect(choice.saved, [false]);
      _expectNoMessage();
    });

    testWidgets('Q19: the account refuses the save later: the row shows '
        'again what the account holds, no message', (tester) async {
      final choice = FakeItemIconRequests(initial: true)
        ..readsOwnWrites = false;
      await pumpSettingsWithIconRequests(tester, choice: choice);
      await showIconRequestsRow(tester);
      await tester.tap(iconRequestsSwitch);
      await tester.pump();
      expect(iconRequestsSwitchIsOn(tester), isFalse);

      choice.emit(true);
      await letRowFollow(tester);

      expect(iconRequestsSwitchIsOn(tester), isTrue);
      _expectNoMessage();
    });
  });

  group('Q20: the row in English', () {
    testWidgets('Q20: title and second line in English', (tester) async {
      await pumpSettingsWithIconRequests(
        tester,
        choice: FakeItemIconRequests(initial: true),
        locale: 'en',
      );
      await showIconRequestsRow(tester);

      expect(
        find.descendant(
          of: iconRequestsRow,
          matching: find.text(iconRequestsTitleEn),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: iconRequestsRow,
          matching: find.text(iconRequestsSubtitleEn),
        ),
        findsOneWidget,
      );
    });
  });
}
