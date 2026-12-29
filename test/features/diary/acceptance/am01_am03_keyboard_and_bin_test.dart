import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../inventory/acceptance/eat_head_handles.dart';
import 'am_harness.dart';

// Sources: AM1 and AM3 in lib/features/diary/CRITERIA.md, section
// "Essen-Seite aus dem Tagebuch" (#1062): from the diary the keyboard stays
// closed until I tap the number; the bin stands left of the main button, also
// with the keyboard open.

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'AM1 / K139: the entry "Haferflocken" 60 g: the number "60" with "Gramm" '
    'in the dock, no keyboard, the number not selected, the main button '
    '"Nochmal eintragen"',
    (tester) async {
      await openEntry(tester, haferflocken());
      expectDock(tester);
      expect(numberText(tester), '60');
      expect(portionFieldText(tester), 'Gramm');
      expect(
        keyboardOpen(tester),
        isFalse,
        reason: 'the keyboard stays closed',
      );
      expect(
        numberSelected(tester),
        isFalse,
        reason: 'the number is not selected',
      );
      expect(mainText(tester), 'Nochmal eintragen');
    },
  );

  testWidgets('AM1: a tap on the number opens the keyboard and selects the '
      'whole number', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    await tapNumber(tester);
    expect(keyboardOpen(tester), isTrue);
    expect(numberSelected(tester), isTrue);
  });

  testWidgets('AM1: I type 80: the main button reads "Speichern" with the kcal '
      'of 80 g, "Planen" goes away', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    expect(find.text('Planen'), findsOneWidget);
    await tapNumber(tester);
    await typeNumber(tester, '80');

    expect(numberText(tester), '80');
    expect(mainText(tester), contains('Speichern'));
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    expect(stripText(tester, eatHeadStrip), '298 kcal');
    expect(find.text('Planen'), findsNothing);
  });

  testWidgets('AM1: X with the changed amount asks first (D6)', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    await tapNumber(tester);
    await typeNumber(tester, '80');
    await tester.tap(closeButton);
    await dockSettle(tester);

    expect(find.text('Änderungen verwerfen?'), findsOneWidget);
    expect(find.text('Verwerfen'), findsOneWidget);
    expect(find.text('Weiter bearbeiten'), findsOneWidget);
  });

  testWidgets('AM1: a plan opens with the keyboard closed and the number not '
      'selected', (tester) async {
    await openEntry(tester, plannedHaferflocken());
    expectDock(tester);
    expect(numberText(tester), '60');
    expect(keyboardOpen(tester), isFalse);
    expect(numberSelected(tester), isFalse);
  });

  testWidgets('AM3: with the keyboard open the bin stands left of the main '
      'button in the dock', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    await tapNumber(tester);
    expect(keyboardOpen(tester), isTrue);
    final dock = find.byKey(eatDockKey);
    expect(
      find.descendant(of: dock, matching: find.byKey(eatDockBinKey)),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.byKey(eatDockBinKey)).right,
      lessThanOrEqualTo(tester.getRect(mainButton).left + 1),
    );
  });

  testWidgets('AM3: a tap on the bin closes the keyboard and the question of '
      'D2 shows', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    await tapNumber(tester);
    await tester.tap(find.byKey(eatDockBinKey));
    await dockSettle(tester);

    expect(keyboardOpen(tester), isFalse);
    expect(find.text('Haferflocken entfernen?'), findsWidgets);
  });

  testWidgets('AM3: the same holds with the keyboard closed', (tester) async {
    await openEntry(tester, haferflocken());
    expectDock(tester);
    expect(keyboardOpen(tester), isFalse);
    expect(find.byKey(eatDockBinKey), findsOneWidget);
    expect(
      tester.getRect(find.byKey(eatDockBinKey)).right,
      lessThanOrEqualTo(tester.getRect(mainButton).left + 1),
    );
    await tester.tap(find.byKey(eatDockBinKey));
    await dockSettle(tester);
    expect(find.text('Haferflocken entfernen?'), findsWidgets);
  });
}
