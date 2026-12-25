// P36: "Merken" opens the sheet "Als Fassung speichern" over the end screen
// (cookbook_new F10, F11); "Als neue Fassung" saves the cooking as an own
// Fassung and puts a line in the card's place.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> sheetOpen(WidgetTester tester) async {
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byKey(saveSheetKey), matching: find.text(text));

  Future<void> save(WidgetTester tester) =>
      tapAndIdle(tester, harness, find.text('Als neue Fassung'));

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(find.byKey(saveNameKey), name);
    await tester.pump();
  }

  testWidgets('P36: "Merken" opens the sheet with the difference line, the '
      'name "Fassung 1", only "Als neue Fassung", and the promise', (
    tester,
  ) async {
    await sheetOpen(tester);

    expect(find.byKey(saveSheetKey), findsOneWidget);
    expect(inSheet('Als Fassung speichern'), findsOneWidget);
    expect(
      inKey(saveDifferenceKey, 'Hack 400 statt 500 g · ohne Kümmel'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(saveNameKey),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      'Fassung 1',
    );
    expect(find.text('Name der Fassung'), findsWidgets);
    expect(inSheet('Als neue Fassung'), findsOneWidget);
    expect(find.textContaining('ändern'), findsNothing);
    expect(inSheet('Das Original bleibt, wie es ist.'), findsOneWidget);
  });

  testWidgets('P36: the cooked own Fassung: the sheet compares with the '
      'Original and has no "ändern" button', (tester) async {
    await openEnd(
      tester,
      harness,
      endRun(
        lines: haehnchenLines,
        versionId: 'v-haehnchen',
        change: (r) => r.weigh(lineId(hack), 400),
      ),
      saved: haehnchenVersion(),
    );
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));

    expect(
      inKey(saveDifferenceKey, '400 g Hähnchenhack statt 500 g Hack'),
      findsOneWidget,
    );
    expect(inSheet('Als neue Fassung'), findsOneWidget);
    expect(find.textContaining('ändern'), findsNothing);
  });

  testWidgets('P36: "Als neue Fassung" with "Fassung 1": saved, the sheet '
      'closes, the card gives way to the line', (tester) async {
    await sheetOpen(tester);

    await save(tester);

    final stored = await storedVersions(tester, harness);
    expect(stored.map((v) => v.name), ['Fassung 1']);
    expect(find.byKey(saveSheetKey), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(versionSavedKey),
        matching: find.text('„Fassung 1“ gespeichert. Das Original bleibt.'),
      ),
      findsOneWidget,
    );
    expect(cardTitle, findsNothing);
    expect(find.byKey(versionKeepKey), findsNothing);
    expect(find.text('Jetzt essen'), findsOneWidget);
    expect(find.text('Zum Kochbuch'), findsOneWidget);
  });

  testWidgets('P36: a typed name is the name of the Fassung', (tester) async {
    await sheetOpen(tester);

    await typeName(tester, 'Mit weniger Hack');
    await save(tester);

    expect((await storedVersions(tester, harness)).map((v) => v.name), [
      'Mit weniger Hack',
    ]);
    expect(
      find.text('„Mit weniger Hack“ gespeichert. Das Original bleibt.'),
      findsOneWidget,
    );
  });

  testWidgets('P36: an empty name saves as "Fassung 1" (F11)', (tester) async {
    await sheetOpen(tester);

    await typeName(tester, '');
    await save(tester);

    expect((await storedVersions(tester, harness)).map((v) => v.name), [
      'Fassung 1',
    ]);
  });

  for (final name in ['Original', 'Wie letztes Mal']) {
    testWidgets('P36: the name "$name" is taken: nothing is saved', (
      tester,
    ) async {
      await sheetOpen(tester);

      await typeName(tester, name);
      await save(tester);

      expect(inSheet('Diesen Namen hat schon eine Fassung.'), findsOneWidget);
      expect(await storedVersions(tester, harness), isEmpty);
      expect(find.byKey(saveSheetKey), findsOneWidget);
    });
  }

  testWidgets('P36: a name that an own Fassung has: the field starts with '
      '"Fassung 2" and the name in use is refused (F11)', (tester) async {
    await openEnd(tester, harness, changedRun(), saved: haehnchenVersion());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(saveNameKey),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      'Fassung 2',
    );

    await typeName(tester, 'mit hähnchenhack ');
    await save(tester);

    expect(inSheet('Diesen Namen hat schon eine Fassung.'), findsOneWidget);
    expect(await storedVersions(tester, harness), hasLength(1));
  });

  testWidgets('P36: the scrim closes the sheet, nothing is saved, the card '
      'stands as before', (tester) async {
    await sheetOpen(tester);

    await tester.tapAt(const Offset(200, 20));
    await harness.idle(tester);

    expect(find.byKey(saveSheetKey), findsNothing);
    expect(await storedVersions(tester, harness), isEmpty);
    expect(cardTitle, findsOneWidget);
    expect(find.byKey(versionKeepKey), findsOneWidget);
  });

  testWidgets('P36: back closes the sheet, nothing is saved', (tester) async {
    await sheetOpen(tester);

    await tester.binding.handlePopRoute();
    await harness.idle(tester);

    expect(find.byKey(saveSheetKey), findsNothing);
    expect(await storedVersions(tester, harness), isEmpty);
    expect(cardTitle, findsOneWidget);
  });
}
