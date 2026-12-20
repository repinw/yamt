// Acceptance tests of D4 (Rückfrage vor Datenverlust) and the changed P9:
// "Zurücksetzen" in the editor of the meal shares and times asks first when
// own shares or times are saved; the times follow the question's row.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_meal_shares_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_meal_times_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_meal_shares_editor.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_b.dart';

const _sharesKey = 'diary_meal_shares_v1';
const _timesKey = 'diary_meal_times_v1';

// The standard (P8, E28): day starts 6:00, by 11:00, 16:00, 20:00, 21:00.
const _standardTimes = '360,660,960,1200,1260';
const _standardShares = '25,35,30,10';

// Own: Frühstück by 7:00.
const _ownTimes = '360,420,960,1200,1260';
const _ownShares = '30,30,30,10';

void main() {
  late ProviderContainer container;

  Future<void> pumpEditor(
    WidgetTester tester, {
    String? shares,
    String? times,
  }) async {
    final preferences = MemoryAppPreferences(
      initialStrings: {_sharesKey: ?shares, _timesKey: ?times},
    );
    container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: DiaryMealSharesEditor(targetKcal: 2000),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String times() => container.read(diaryMealTimesControllerProvider).encode();
  String shares() => container.read(diaryMealSharesControllerProvider).encode();

  Future<void> tapReset(WidgetTester tester) async {
    await tester.tap(find.byKey(DiaryMealSharesEditor.resetKey));
    await settleSheet(tester);
  }

  void expectResetQuestion(WidgetTester tester) => expectQuestion(
    tester,
    title: 'Mahlzeiten zurücksetzen?',
    deed: 'Zurücksetzen',
    sentence:
        'Wir setzen Anteile und Uhrzeiten aller Mahlzeiten auf den '
        'Standard zurück.',
    safe: safeKeep,
  );

  final owns = <String, ({String? shares, String? times})>{
    'own times': (shares: null, times: _ownTimes),
    'own shares': (shares: _ownShares, times: null),
    'own shares and times': (shares: _ownShares, times: _ownTimes),
  };

  for (final MapEntry(:key, :value) in owns.entries) {
    testWidgets('D4: reset with $key asks and changes nothing yet', (
      tester,
    ) async {
      await pumpEditor(tester, shares: value.shares, times: value.times);
      final sharesBefore = shares();
      final timesBefore = times();

      await tapReset(tester);

      expectResetQuestion(tester);
      expect(shares(), sharesBefore);
      expect(times(), timesBefore);
    });

    testWidgets(
      'D4: the deed button "Zurücksetzen" with $key brings the standard',
      (tester) async {
        await pumpEditor(tester, shares: value.shares, times: value.times);
        await tapReset(tester);
        expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');

        await tapDeed(tester);

        expect(shares(), _standardShares);
        expect(times(), _standardTimes);
      },
    );

    for (final way in QuestionWayOut.values) {
      testWidgets('D4: leaving the question by ${way.name} with $key keeps '
          'my shares and times', (tester) async {
        await pumpEditor(tester, shares: value.shares, times: value.times);
        final sharesBefore = shares();
        final timesBefore = times();
        await tapReset(tester);
        expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');

        await leaveQuestionBy(tester, way);

        expect(questionIsOpen(), isFalse, reason: 'no question');
        expect(find.byKey(DiaryMealSharesEditor.resetKey), findsOneWidget);
        expect(shares(), sharesBefore);
        expect(times(), timesBefore);
      });
    }
  }

  testWidgets('D4: P9 own times 7 / 10 / 14 / 19 / 22 come back as '
      '6 / 11 / 16 / 20 / 21 through the question', (tester) async {
    await pumpEditor(tester, times: '420,600,840,1140,1320');

    await tapReset(tester);
    expectResetQuestion(tester);
    expect(times(), '420,600,840,1140,1320');
    await tapDeed(tester);

    expect(times(), _standardTimes);
  });

  testWidgets('D4: with the standard shares and times "Zurücksetzen" acts '
      'without a question', (tester) async {
    await pumpEditor(tester);

    await tapReset(tester);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(shares(), _standardShares);
    expect(times(), _standardTimes);
  });
}
