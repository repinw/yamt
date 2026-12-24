// K77 (Look) (#940, round 4, part B; user 2026-12-24, "ich nehme c"): the
// sheet and the short question of K72 at text size 2.0 on a 360 dp phone, in
// light and dark, with their tap areas and screen reader labels. (The replace
// bar and the picked row's border are gone.)
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'generic_scenario.dart';
import 'k85_support.dart';
import 'r3_rows_helpers.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

Future<void> _openAsked(
  WidgetTester tester, {
  bool dark = false,
  double width = 411,
  double textScale = 1,
}) async {
  await openReplace(
    tester,
    foods: [serverBanane],
    dark: dark,
    width: width,
    textScale: textScale,
  );
  await tapGenericRow(tester, 'Banane');
}

void _expectTapArea(WidgetTester tester, Finder finder, String what) {
  final size = tester.getSize(finder.first);
  expect(size.width, greaterThanOrEqualTo(47.9), reason: '$what: width');
  expect(size.height, greaterThanOrEqualTo(47.9), reason: '$what: height');
}

void main() {
  setUpAll(loadAppFonts);

  searchTest('K77: text size 2.0 on 360 dp: the sheet shows no overflow', (
    tester,
  ) async {
    await openReplace(tester, width: 360, textScale: 2, foods: [serverApfel]);
    await typeSearch(tester, '');

    expect(tester.takeException(), isNull);
    expect(sheet, findsOneWidget);
    expect(find.text('Womit ersetzen?'), findsOneWidget);
  });

  searchTest('K77: text size 2.0 on 360 dp: the short question shows no '
      'overflow, every word stays readable, both buttons stay visible and '
      '"Ersetzen" can be tapped', (tester) async {
    await _openAsked(tester, width: 360, textScale: 2);

    expect(tester.takeException(), isNull);
    final view = Offset.zero & tester.view.physicalSize / 3;
    expect(view.contains(tester.getCenter(questionButton('Ersetzen'))), isTrue);
    expect(
      view.contains(tester.getCenter(questionButton('Abbrechen'))),
      isTrue,
    );
    for (final element
        in find
            .descendant(of: replaceQuestion, matching: find.byType(Text))
            .evaluate()) {
      expect(
        (element.renderObject! as RenderParagraph).didExceedMaxLines,
        isFalse,
        reason: 'nothing is cut',
      );
    }
    await tapQuestionErsetzen(tester);
    expect(sheet, findsNothing, reason: '"Ersetzen" was reachable');
  });

  for (final dark in [false, true]) {
    searchTest('K77: text size 2.0 on 360 dp, ${dark ? 'dark' : 'light'}: a '
        'hit row of the sheet is the row of K85 to K87, nothing cut', (
      tester,
    ) async {
      await openReplace(
        tester,
        width: 360,
        textScale: 2,
        dark: dark,
        hits: [skyrMilprima()],
      );
      await typeSearch(tester, 'Skyr');

      final row = rowWith('Milprima');
      expectBarText(tester, row, '58 kcal');
      macros(tester, row, ('0,5', '4', '10'));
      expectRowWhole(tester, row, 360);
    });
  }

  searchTest('K77: text size 2.0 on 360 dp: the form shows no overflow', (
    tester,
  ) async {
    await openReplace(tester, width: 360, textScale: 2, hits: [skyrMilprima()]);
    await tapRowName(tester, 'Milprima');

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('receipt_review_manual_save_button')),
      findsOneWidget,
    );
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    searchTest('K77: $mode: the sheet and the question show, the strip above '
        'is dimmed, no row has a border in the accent colour', (tester) async {
      await _openAsked(tester, dark: dark);

      expect(tester.takeException(), isNull);
      expect(sheet, findsOneWidget);
      expect(replaceQuestion, findsOneWidget);
      expect(pickedRows(tester), isEmpty);
      final barrier = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrier.color, isNotNull, reason: 'the question is dimmed');
      expect(barrier.color!.a, greaterThan(0));
    });
  }

  searchTest('K77: tap areas of at least 48 by 48', (tester) async {
    await _openAsked(tester);

    _expectTapArea(tester, questionButton('Ersetzen'), '"Ersetzen"');
    _expectTapArea(tester, questionButton('Abbrechen'), '"Abbrechen"');
    await tapQuestionAbbrechen(tester);
    _expectTapArea(tester, replaceSheetBackButton, 'arrow of the sheet');
  });

  searchTest('K77: screen reader labels', (tester) async {
    await _openAsked(tester);

    expect(
      find.bySemanticsLabel('Apfel durch Banane ersetzen?'),
      findsWidgets,
      reason: 'the dialog is announced with its question',
    );
    expect(find.bySemanticsLabel('Abbrechen'), findsWidgets);
    expect(find.bySemanticsLabel('Ersetzen'), findsWidgets);
    await tapQuestionAbbrechen(tester);
    expect(tester.getSemantics(replaceSheetBackButton).label, 'Zurück');
    expect(
      find
          .descendant(
            of: find.byKey(replaceSheetHandleKey),
            matching: find.byType(Semantics),
          )
          .evaluate()
          .where((e) => (e.widget as Semantics).properties.label != null),
      isEmpty,
      reason: 'the drag handle is not read on its own',
    );
  });
}
