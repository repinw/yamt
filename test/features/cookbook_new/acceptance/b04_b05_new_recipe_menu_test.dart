// B4-B5: the bottom-right button "Rezept" and its menu "Neues Rezept".
//
// Red for the right reason: today the button reads "Kochen" and opens a menu
// "Kochen" with "Frei kochen"; the "Neu" menu has other lines under its
// entries and no "Menü schließen".
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_sheet.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';

import 'acceptance_harness.dart';

const _entries = <(String, String)>[
  ('Scannen', 'Kochbuch- oder Zettelseite'),
  ('Liste einfügen', 'Kopierten Text einfügen'),
  ('Selbst tippen', 'Wir führen dich durch'),
  ('Aus Link', 'Rezept von einer Webseite'),
  ('Rezeptidee', 'Wir schlagen dir eins vor'),
];

/// The widget that holds the menu heading and its entries together.
Finder _menu(WidgetTester tester) {
  final heading = tester.element(textIgnoringCase('Neues Rezept'));
  final entry = tester.element(find.text('Scannen'));
  final entryAncestors = <Element>{};
  entry.visitAncestorElements((element) {
    entryAncestors.add(element);
    return true;
  });
  Element? common;
  heading.visitAncestorElements((element) {
    if (entryAncestors.contains(element)) {
      common = element;
      return false;
    }
    return true;
  });
  return find.byElementPredicate((element) => element == common);
}

void main() {
  testWidgets('B4: the button reads "Rezept"', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);

    expect(find.byType(CookbookPage), findsOneWidget);
    expect(find.byKey(HomeBottomNavBar.actionKey), findsOneWidget);
    expect(find.text('Rezept'), findsOneWidget);
  });

  testWidgets(
    'B4: the menu "Neues Rezept" lists the five ways in order, with their '
    'lines, and has "Menü schließen"',
    (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);

      await app.openNewRecipeMenu(tester);

      expect(textIgnoringCase('Neues Rezept'), findsOneWidget);
      var previousY = tester.getTopLeft(textIgnoringCase('Neues Rezept')).dy;
      for (final (title, line) in _entries) {
        expect(find.text(title), findsOneWidget, reason: 'Entry "$title".');
        expect(find.text(line), findsOneWidget, reason: 'Line of "$title".');
        final y = tester.getTopLeft(find.text(title)).dy;
        expect(y, greaterThan(previousY), reason: '"$title" is out of order.');
        expect(
          tester.getTopLeft(find.text(line)).dy,
          greaterThan(y),
          reason: 'The line of "$title" stands under it.',
        );
        previousY = y;
      }
      expect(labelled('Menü schließen'), findsOneWidget);
    },
  );

  testWidgets('B4: "Frei kochen" is not in the menu and no sheet with '
      '"Eintragen" and "Importieren" opens', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);

    await app.openNewRecipeMenu(tester);

    expect(textIgnoringCase('Neues Rezept'), findsOneWidget);
    expect(
      find.descendant(of: _menu(tester), matching: find.text('Frei kochen')),
      findsNothing,
    );
    expect(find.text('Eintragen'), findsNothing);
    expect(find.text('Importieren'), findsNothing);
  });

  group('B5: each entry starts its way', () {
    testWidgets('Scannen starts the recipe scan', (tester) async {
      final scanner = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('cunning_document_scanner'),
        (call) async {
          scanner.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('cunning_document_scanner'),
          null,
        ),
      );
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(find.text('Scannen'), findsOneWidget);

      await app.tapText(tester, 'Scannen');

      expect(scanner, contains('scanDocuments'));
    });

    testWidgets('Liste einfügen reads the clipboard', (tester) async {
      final platform = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          platform.add(call.method);
          if (call.method == 'Clipboard.getData') {
            return <String, Object?>{'text': '200 g Nudeln\n1 Dose Mais'};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(find.text('Liste einfügen'), findsOneWidget);

      await app.tapText(tester, 'Liste einfügen');

      expect(platform, contains('Clipboard.getData'));
      expect(find.text('200 g Nudeln'), findsWidgets);
    });

    testWidgets('Selbst tippen opens the guided page 1 of 3', (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(find.text('Selbst tippen'), findsOneWidget);

      await app.tapText(tester, 'Selbst tippen');

      expect(find.text('Neues Rezept · 1 von 3'), findsOneWidget);
    });

    testWidgets('Aus Link asks for the link of a web page', (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(find.text('Aus Link'), findsOneWidget);

      await app.tapText(tester, 'Aus Link');

      // lib/core/theme/CRITERIA.md M6: the hint ends with "…", not "...".
      expect(fieldWithHint('https://www.chefkoch.de/…'), findsOneWidget);
    });

    testWidgets('Rezeptidee opens the recipe idea', (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(find.text('Rezeptidee'), findsOneWidget);

      await app.tapText(tester, 'Rezeptidee');

      expect(find.byType(AiChefSheet), findsOneWidget);
    });

    testWidgets('"Menü schließen" closes the menu and starts nothing', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.openNewRecipeMenu(tester);
      expect(textIgnoringCase('Neues Rezept'), findsOneWidget);

      await app.tapLabel(tester, 'Menü schließen');

      expect(textIgnoringCase('Neues Rezept'), findsNothing);
      expect(find.text('Scannen'), findsNothing);
      expect(find.text('Neues Rezept · 1 von 3'), findsNothing);
      expect(find.byType(AiChefSheet), findsNothing);
      expect(find.byType(CookbookPage), findsOneWidget);
    });
  });
}
