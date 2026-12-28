// N12 and N13 of lib/features/settings/CRITERIA.md (#1064): what "Speichern"
// does. The sheet opens through its real entry, a tap on the row
// "Nährwert-Ziele" in Einstellungen, so that a message shown after the sheet
// closed is looked at where the user sees it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';

import 'macro_goals_harness.dart';

/// The phone's storage; the next write of the macro settings throws once
/// after [failNextMacroWrite] is set.
class _FlakyPreferences implements AppPreferences {
  new(this.inner);

  final AppPreferences inner;
  bool failNextMacroWrite = false;

  /// Whether the failing write returns false instead of throwing.
  bool failByFalse = false;

  /// How long the failing write takes before it fails.
  Duration failDelay = Duration.zero;

  @override
  String? getStringSync(String key) => inner.getStringSync(key);

  @override
  int? getIntSync(String key) => inner.getIntSync(key);

  @override
  Future<String?> getString(String key) => inner.getString(key);

  @override
  Future<int?> getInt(String key) => inner.getInt(key);

  @override
  Future<bool> setString(String key, String value) async {
    if (key == macroSettingsKey && failNextMacroWrite) {
      failNextMacroWrite = false;
      await Future<void>.delayed(failDelay);
      if (failByFalse) return false;
      throw StateError('The phone could not write the macro settings.');
    }
    return await inner.setString(key, value);
  }

  @override
  Future<bool> setInt(String key, int value) => inner.setInt(key, value);

  @override
  Future<bool> remove(String key) => inner.remove(key);

  @override
  Future<Set<String>> keys() => inner.keys();
}

DiaryAcceptanceHarness _account() =>
    DiaryAcceptanceHarness(now: morningOf(runDay(0)), goalKcal: 2200);

void main() {
  group('N12', () {
    testWidgets('N12: Speichern closes the sheet and shows „Gespeichert.“ '
        'above the settings page, not covered by anything', (tester) async {
      final account = _account();
      await openSettings(tester, account);
      await openSheet(tester);
      await setProtein(tester, 2.4);

      await tapSave(tester);

      expect(sheetIsOpen(), isFalse, reason: 'the sheet closes');
      expect(find.text('Gespeichert.'), findsOneWidget);
      expect(
        find.text('Gespeichert.').hitTestable(),
        findsOneWidget,
        reason: 'the message is visible and not covered by anything',
      );
      await waitForSnackBarToPass(tester);
    });

    testWidgets('N12: English: "Saved."', (tester) async {
      final account = _account();
      await openSettings(tester, account, locale: const Locale('en'));
      await openSheet(tester);
      await setProtein(tester, 2.4);

      await tapSave(tester);

      expect(sheetIsOpen(), isFalse, reason: 'the sheet closes');
      expect(find.text('Saved.').hitTestable(), findsOneWidget);
      await waitForSnackBarToPass(tester);
    });
  });

  group('N13', () {
    Future<void> failsOnceThenWorks(
      WidgetTester tester, {
      required Locale locale,
      required String error,
      required String saved,
      bool byFalse = false,
    }) async {
      final account = _account();
      final phone = _FlakyPreferences(account.preferences)
        ..failByFalse = byFalse;
      await openSettings(tester, account, locale: locale, preferences: phone);
      await openSheet(tester);
      await tapSportSwitch(tester);
      await setProtein(tester, 2.4);
      final switchBefore = sportSwitchOn(tester);
      final proteinBefore = proteinThumb(tester);
      final fatBefore = fatThumb(tester);

      phone.failNextMacroWrite = true;
      await tapSave(tester);
      // A failed write that nobody catches is reported as an exception; the
      // criterion is about what the user sees, so it is taken off here.
      tester.takeException();

      expect(sheetIsOpen(), isTrue, reason: 'the sheet stays open');
      expect(sportSwitchOn(tester), switchBefore, reason: 'the switch');
      expect(proteinThumb(tester), proteinBefore, reason: 'the protein slider');
      expect(fatThumb(tester), fatBefore, reason: 'the fat slider');
      expect(
        sheetTexts(
          tester,
          title: locale.languageCode == 'de'
              ? sheetTitleDe
              : 'Macro Distribution',
        ),
        contains(error),
        reason: 'the error shows inside the sheet',
      );
      expect(find.text(saved), findsNothing, reason: 'no "saved" message');

      await tapSave(tester);

      expect(sheetIsOpen(), isFalse, reason: 'the second tap tries again');
      expect(find.text(saved).hitTestable(), findsOneWidget);
      expect(
        (await storedMacroSettings(
          account.preferences,
        ))?['custom_protein_multiplier'],
        2.4,
      );
      await waitForSnackBarToPass(tester);
    }

    testWidgets('N13: a failed save keeps the sheet open with the error in '
        'it, and a second tap tries again', (tester) async {
      await failsOnceThenWorks(
        tester,
        locale: const Locale('de'),
        error: 'Nährwert-Verteilung konnte nicht gespeichert werden.',
        saved: 'Gespeichert.',
      );
    });

    testWidgets('N13: the write returns false instead of throwing: the same', (
      tester,
    ) async {
      await failsOnceThenWorks(
        tester,
        locale: const Locale('de'),
        error: 'Nährwert-Verteilung konnte nicht gespeichert werden.',
        saved: 'Gespeichert.',
        byFalse: true,
      );
    });

    testWidgets('N13: the sheet is closed while saving runs and saving then '
        'fails: the error shows above the settings page', (tester) async {
      final account = _account();
      final phone = _FlakyPreferences(account.preferences)
        ..failDelay = const Duration(seconds: 2);
      await openSettings(tester, account, preferences: phone);
      await openSheet(tester);
      await setProtein(tester, 2.4);

      phone.failNextMacroWrite = true;
      final save = find.byKey(SettingsMacroGoalsSheetKeys.saveButton);
      await tester.ensureVisible(save);
      await tester.pump();
      await tester.tap(save);
      await tester.pump(const Duration(milliseconds: 100));
      // A tap outside closes the sheet while the write still runs.
      await tester.tapAt(const Offset(280, 8));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(seconds: 1));
      expect(sheetIsOpen(), isFalse, reason: 'the sheet is closed meanwhile');
      await settle(tester);
      tester.takeException();
      // The write fails inside the last pump: the message needs its frames.
      await settle(tester);

      const error = 'Nährwert-Verteilung konnte nicht gespeichert werden.';
      expect(find.text(error), findsOneWidget);
      expect(
        find.text(error).hitTestable(),
        findsOneWidget,
        reason: 'visible above the settings page, not covered',
      );
      await waitForSnackBarToPass(tester);
    });

    testWidgets('N13: English', (tester) async {
      await failsOnceThenWorks(
        tester,
        locale: const Locale('en'),
        error: 'Could not save macro distribution.',
        saved: 'Saved.',
      );
    });
  });
}
