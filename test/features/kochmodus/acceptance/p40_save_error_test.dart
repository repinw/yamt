// P40: a refused save keeps the sheet open with the error under its button
// (no snackbar), the field keeps the name, and a second tap can work.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

// A Kochbuch that refuses the first [refusals] saves, as when the recipe was
// deleted in the meantime.
class _Refusing extends RecipeVersionRepository {
  new(this.refusals, {required super.scope});

  int refusals;

  // How many saves reached the repository: a save that fails earlier never
  // does, and then the refusal below proves nothing.
  int attempts = 0;

  @override
  Future<void> save(RecipeVersion version) async {
    attempts++;
    if (refusals > 0) {
      refusals--;
      throw StateError('refused');
    }
    return await super.save(version);
  }
}

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<_Refusing> sheetWithRefusal(WidgetTester tester) async {
    final refusing = _Refusing(
      1,
      scope: (
        householdId: 'h1',
        firestore: harness.cook.firestore,
        cipher: harness.cook.cipher,
      ),
    );
    harness.extraOverrides = [
      recipeVersionRepositoryProvider.overrideWithValue(refusing),
    ];
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    await tester.enterText(find.byKey(saveNameKey), 'Mit weniger Hack');
    await tester.pump();
    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));
    return refusing;
  }

  testWidgets('P40: a refused save: the sheet stays, the error stands in '
      'it, the field keeps my name, no snackbar', (tester) async {
    final refusing = await sheetWithRefusal(tester);

    expect(refusing.attempts, 1);

    expect(find.byKey(saveSheetKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(saveSheetKey),
        matching: find.text('Wir konnten die Fassung nicht speichern.'),
      ),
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
      'Mit weniger Hack',
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(cardTitle, findsOneWidget);
    expect(find.text('Jetzt essen'), findsOneWidget);
  });

  testWidgets('P40: then "Als neue Fassung" again, and it works: saved, the '
      'error is gone', (tester) async {
    final refusing = await sheetWithRefusal(tester);

    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));

    expect(refusing.attempts, 2);
    expect(find.text('Wir konnten die Fassung nicht speichern.'), findsNothing);
    expect((await storedVersions(tester, harness)).map((v) => v.name), [
      'Mit weniger Hack',
    ]);
    expect(
      find.text('„Mit weniger Hack“ gespeichert. Das Original bleibt.'),
      findsOneWidget,
    );
  });

  testWidgets('P40: the error, then I close the sheet: the card stands, '
      'nothing is saved', (tester) async {
    final refusing = await sheetWithRefusal(tester);

    expect(refusing.attempts, 1);

    await tester.tapAt(const Offset(200, 20));
    await harness.idle(tester);

    expect(find.byKey(saveSheetKey), findsNothing);
    expect(cardTitle, findsOneWidget);
    expect(await storedVersions(tester, harness), isEmpty);
  });
}
