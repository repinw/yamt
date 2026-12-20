// Acceptance tests of D7 (Rückfrage vor Datenverlust): the KI hint
// "Lieber mit KI schätzen" takes the typed name along into "Beschreibung" of
// the KI page, and never asks D5's question on the way.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_b.dart';

typedef _Input = Future<void> Function(WidgetTester tester);

String _description(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(ManualProductAiSearchPage.descriptionKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void main() {
  /// Opens the Schnelleintrag, types [input], taps the KI hint, and expects
  /// the KI page "Was isst du?" without the question of D5.
  Future<void> openKiWith(WidgetTester tester, _Input input) async {
    await pumpQuickEntryFlow(tester);
    await input(tester);
    await tester.tap(find.byKey(DiaryQuickEntryPage.aiButtonKey));
    await settleSheet(tester);
    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(find.text('Schnelleintrag verwerfen?'), findsNothing);
    expect(find.byType(DiaryQuickEntryPage), findsNothing);
    expect(find.text('Was isst du?'), findsOneWidget);
  }

  final rows = <String, ({_Input input, String description})>{
    'name Kuchen and 100 kcal': (
      input: (tester) async {
        await typeName(tester, 'Kuchen');
        await typeValue(tester, DiaryQuickEntryValue.kcal, '100');
      },
      description: 'Kuchen',
    ),
    'name Kuchen only': (
      input: (tester) => typeName(tester, 'Kuchen'),
      description: 'Kuchen',
    ),
    'name with spaces around it': (
      input: (tester) => typeName(tester, '  Kuchen  '),
      description: 'Kuchen',
    ),
    'only 100 kcal': (
      input: (tester) => typeValue(tester, DiaryQuickEntryValue.kcal, '100'),
      description: '',
    ),
    'nothing': (input: (tester) async {}, description: ''),
  };

  for (final MapEntry(:key, :value) in rows.entries) {
    testWidgets('D7: $key: Beschreibung is "${value.description}"', (
      tester,
    ) async {
      await openKiWith(tester, value.input);

      expect(_description(tester), value.description);
    });
  }

  testWidgets('D7: only the meal changed: Beschreibung empty, the food goes '
      'to that meal', (tester) async {
    final meal = otherMeal();
    await openKiWith(tester, (tester) => pickMeal(tester, meal));

    expect(_description(tester), isEmpty);
    expect(hubArgs.single.preselectedMealType, meal);
  });

  testWidgets('D7: typed kcal and macros do not go along, only the name', (
    tester,
  ) async {
    await openKiWith(tester, (tester) async {
      await typeName(tester, 'Kuchen');
      await typeValue(tester, DiaryQuickEntryValue.kcal, '100');
      await typeValue(tester, DiaryQuickEntryValue.fat, '20');
    });

    expect(_description(tester), 'Kuchen');
    expect(_description(tester), isNot(contains('100')));
    expect(_description(tester), isNot(contains('kcal')));
  });

  testWidgets('D7: the food goes to the day and meal picked on the '
      'Schnelleintrag', (tester) async {
    final meal = otherMeal();
    await openKiWith(tester, (tester) async {
      await pickMeal(tester, meal);
      await typeName(tester, 'Kuchen');
    });

    expect(_description(tester), 'Kuchen');
    expect(hubArgs.single.preselectedMealType, meal);
  });
}
