// P36, P39, P40: the save sheet asks `onSave` and stays open while it works
// and when it does not say "saved"; a second tap in between saves once.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_names.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_save_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  Future<List<RecipeSaveChoice>> open(
    WidgetTester tester,
    Future<RecipeVersionSaveResult> Function(RecipeSaveChoice) onSave,
  ) async {
    final asked = <RecipeSaveChoice>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecipeSaveSheet(
            difference: 'Hack 400 statt 500 g',
            names: const [],
            ownName: null,
            offerNew: true,
            onSave: (choice) {
              asked.add(choice);
              return onSave(choice);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return asked;
  }

  testWidgets('P39: a second tap while the first save works asks once', (
    tester,
  ) async {
    final answer = Completer<RecipeVersionSaveResult>();
    final asked = await open(tester, (_) => answer.future);

    await tester.tap(find.text('Als neue Fassung'));
    await tester.pump();
    await tester.tap(find.text('Als neue Fassung'), warnIfMissed: false);
    await tester.pump();

    expect(asked, hasLength(1));
    expect(asked.single, (name: 'Fassung 1', asNew: true));
  });

  testWidgets('P40: "failed" keeps the sheet and the name, says so under the '
      'button, and the next tap asks again', (tester) async {
    var result = RecipeVersionSaveResult.failed;
    final asked = await open(tester, (_) async => result);
    await tester.enterText(find.byKey(RecipeSaveSheet.nameKey), 'Mit Sahne');

    await tester.tap(find.text('Als neue Fassung'));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(RecipeSaveSheet.sheetKey), findsOneWidget);
    expect(
      find.text('Wir konnten die Fassung nicht speichern.'),
      findsOneWidget,
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Mit Sahne',
    );
    result = RecipeVersionSaveResult.nameTaken;
    await tester.tap(find.text('Als neue Fassung'));
    await tester.pump();
    await tester.pump();

    expect(asked, hasLength(2));
    expect(find.text('Wir konnten die Fassung nicht speichern.'), findsNothing);
    expect(find.text('Diesen Namen hat schon eine Fassung.'), findsOneWidget);
  });
}
