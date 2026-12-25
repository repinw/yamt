// K68: on "Wie viel nimmst du?" without the recipe's amount, "Beim Kochen
// wiegen" is the main button, and "Andere Menge" and "Alles" are quieter
// under it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';

import '../presentation/kochmodus_sheet_pump.dart';

Future<void> _open(WidgetTester tester, {String? keep}) =>
    pumpSheet<KochmodusTakeAnswer>(
      tester,
      (context) => KochmodusTakeSheet.show(
        context,
        line: keep == null ? '2 Zwiebeln' : '400 g Nudeln',
        food: '500 g Zwiebeln da',
        keep: keep,
        fromRecipe: keep != null,
        all: '500 g',
      ),
      [],
      locale: const Locale('de'),
    );

Finder _answer(KochmodusTakeAnswer answer) =>
    find.byKey(KochmodusTakeSheet.answerKey(answer));

/// The answers from the top of the sheet down.
List<KochmodusTakeAnswer> _order(WidgetTester tester) =>
    [
      for (final answer in KochmodusTakeAnswer.values)
        if (_answer(answer).evaluate().isNotEmpty) answer,
    ]..sort(
      (a, b) => tester
          .getTopLeft(_answer(a))
          .dy
          .compareTo(tester.getTopLeft(_answer(b)).dy),
    );

/// The answers that are filled buttons.
List<KochmodusTakeAnswer> _filled(WidgetTester tester) => [
  for (final answer in _order(tester))
    if (tester.widget(_answer(answer)) is FilledButton) answer,
];

void main() {
  testWidgets('K68: "Beim Kochen wiegen" is the main button, then "Andere '
      'Menge" and "500 g · alles", both quieter', (tester) async {
    await _open(tester);

    expect(_order(tester), [
      KochmodusTakeAnswer.later,
      KochmodusTakeAnswer.other,
      KochmodusTakeAnswer.all,
    ]);
    expect(_filled(tester), [KochmodusTakeAnswer.later]);
    expect(find.text('Beim Kochen wiegen'), findsOneWidget);
    expect(find.text('Andere Menge'), findsOneWidget);
    expect(find.text('500 g · alles'), findsOneWidget);
  });

  testWidgets("K68: a sheet with the recipe's amount stays as it is", (
    tester,
  ) async {
    await _open(tester, keep: '400 g');

    expect(_order(tester), [
      KochmodusTakeAnswer.recipe,
      KochmodusTakeAnswer.all,
      KochmodusTakeAnswer.other,
    ]);
    expect(_filled(tester), [
      KochmodusTakeAnswer.recipe,
      KochmodusTakeAnswer.all,
    ]);
  });
}
