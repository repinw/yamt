// K72 (#940, user 2026-12-24, "ich nehme c"): in "Produkt ersetzen" a tap on
// a generic food opens a short question above the sheet: the two pictures
// with an arrow, "Banane durch Apfel ersetzen?", one sentence with the amount
// and the kcal, "Abbrechen" at the left, "Ersetzen" at the right. Only its
// "Ersetzen" replaces. No bar, no border, no row that stays picked.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../support/fake_search_vorrat.dart' show label;
import 'a2_support.dart' show plainSpaces;
import 'generic_pick_scenario.dart' show stockedGeneric;
import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _saveKey = Key('receipt_review_manual_save_button');
const _nameField = Key('receipt_review_manual_name_field');

InventoryItem _banane({int left = 1}) => vorratFood(
  'Banane',
  id: 'banane-1',
  left: left,
  unit: InventoryAmountUnit.piece,
);

/// A Vorrat item that names no amount at all (K73).
InventoryItem _withoutAmount(String name) => InventoryItem.create(
  id: 'ohne-menge',
  name: name,
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Aldi',
  quantity: 1,
);

final _arrows = <IconData>[
  Icons.arrow_forward,
  Icons.arrow_forward_rounded,
  Icons.arrow_forward_ios,
  Icons.arrow_forward_ios_rounded,
  Icons.arrow_right_alt,
  Icons.arrow_right_alt_rounded,
  Icons.east,
  Icons.east_rounded,
  Icons.trending_flat,
  Icons.trending_flat_rounded,
  Icons.chevron_right,
  Icons.chevron_right_rounded,
];

void main() {
  setUpAll(loadAppFonts);

  group('K72 the question says what becomes what', () {
    final rows =
        <
          String,
          ({
            InventoryItem Function() item,
            Map<String, Object?> food,
            String search,
            String tap,
            String question,
            String sentence,
          })
        >{
          'Banane 1 Stück, generic Apfel': (
            item: _banane,
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Banane durch Apfel ersetzen?',
            sentence: 'Danach steht 1 Stück Apfel im Vorrat, 58 kcal je 100 g.',
          ),
          'Apfel 6 Stück, generic Banane': (
            item: () => apfelItem(left: 6),
            food: serverBanane,
            search: 'Banane',
            tap: 'Banane',
            question: 'Apfel durch Banane ersetzen?',
            sentence:
                'Danach stehen 6 Stück Banane im Vorrat, 79 kcal je 100 g.',
          ),
          'Reis, roh 1000 g, generic Apfel': (
            item: () => vorratFood('Reis, roh', id: 'reis-1', left: 1000),
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Reis, roh durch Apfel ersetzen?',
            sentence: 'Danach steht 1 kg Apfel im Vorrat, 58 kcal je 100 g.',
          ),
          'Mehl 500 g, generic Apfel': (
            item: () => vorratFood('Mehl', id: 'mehl-1'),
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Mehl durch Apfel ersetzen?',
            sentence: 'Danach stehen 500 g Apfel im Vorrat, 58 kcal je 100 g.',
          ),
          'Reis, roh 1500 g, generic Apfel': (
            item: () => vorratFood('Reis, roh', id: 'reis-1', left: 1500),
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Reis, roh durch Apfel ersetzen?',
            sentence: 'Danach stehen 1,5 kg Apfel im Vorrat, 58 kcal je 100 g.',
          ),
          'Milch 1000 ml, generic Milch, 3,5 % Fett (a drink)': (
            item: () => vorratFood(
              'Milch',
              id: 'milch-1',
              left: 1000,
              unit: InventoryAmountUnit.milliliter,
            ),
            food: serverMilch35,
            search: 'Milch',
            tap: 'Milch, 3,5 % Fett',
            question: 'Milch durch Milch, 3,5 % Fett ersetzen?',
            sentence:
                'Danach steht 1 l Milch, 3,5 % Fett im Vorrat, '
                '62 kcal je 100 ml.',
          ),
          'Milch 250 ml, generic Milch, 3,5 % Fett': (
            item: () => vorratFood(
              'Milch',
              id: 'milch-1',
              left: 250,
              unit: InventoryAmountUnit.milliliter,
            ),
            food: serverMilch35,
            search: 'Milch',
            tap: 'Milch, 3,5 % Fett',
            question: 'Milch durch Milch, 3,5 % Fett ersetzen?',
            sentence:
                'Danach stehen 250 ml Milch, 3,5 % Fett im Vorrat, '
                '62 kcal je 100 ml.',
          ),
          'Milch 1000 ml, generic Apfel (counted in g)': (
            item: () => vorratFood(
              'Milch',
              id: 'milch-1',
              left: 1000,
              unit: InventoryAmountUnit.milliliter,
            ),
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Milch durch Apfel ersetzen?',
            sentence: 'Danach steht 1 kg Apfel im Vorrat, 58 kcal je 100 g.',
          ),
          'an item whose amount cannot be known': (
            item: () => _withoutAmount('Banane'),
            food: serverApfel,
            search: 'Apfel',
            tap: 'Apfel',
            question: 'Banane durch Apfel ersetzen?',
            sentence: 'Apfel hat 58 kcal je 100 g.',
          ),
        };
    for (final MapEntry(key: name, value: row) in rows.entries) {
      searchTest('K72: $name: the question and the sentence read as the table '
          'says, nothing is replaced', (tester) async {
        final before = row.item();
        final app = await openReplace(tester, item: before, foods: [row.food]);
        await typeSearch(tester, row.search);
        await tester.tap(find.byKey(searchFieldKey));
        await tester.pump();
        await tapRowName(tester, row.tap);

        expect(replaceQuestion, findsOneWidget);
        expectQuestion(tester, question: row.question, sentence: row.sentence);
        expect(fieldFocused(tester), isFalse, reason: 'the keyboard closed');
        expect(app.vorrat.items, [before], reason: 'a tap replaces nothing');
        expect(find.byKey(_saveKey), findsNothing, reason: 'no product form');
        expect(find.byKey(_nameField), findsNothing);
      });
    }

    searchTest('K72: the own pack Apfel (S47) asks the same question', (
      tester,
    ) async {
      final pack = await stockedGeneric(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(3, 125),
      );
      await openReplace(
        tester,
        item: _banane(),
        others: [pack],
        foods: [serverApfel],
      );
      await tapGenericRow(tester, 'Apfel');

      expectQuestion(
        tester,
        question: 'Banane durch Apfel ersetzen?',
        sentence: 'Danach steht 1 Stück Apfel im Vorrat, 58 kcal je 100 g.',
      );
    });

    searchTest('K72: a generic food in "Zuletzt" asks the same question', (
      tester,
    ) async {
      final eaten = await eatenBefore(serverApfel, name: 'Apfel', grams: 150);
      await openReplace(
        tester,
        item: _banane(),
        others: [eaten],
        foods: [serverApfel],
      );
      await typeSearch(tester, '');
      await tapRowName(tester, 'Apfel');

      expect(replaceQuestion, findsOneWidget);
      expectQuestion(
        tester,
        question: 'Banane durch Apfel ersetzen?',
        sentence: 'Danach steht 1 Stück Apfel im Vorrat, 58 kcal je 100 g.',
      );
    });

    final english =
        <
          String,
          ({InventoryItem Function() item, String question, String sentence})
        >{
          '1 piece': (
            item: _banane,
            question: 'Replace Banane with Apfel?',
            sentence:
                'Afterwards 1 piece of Apfel is in stock, 58 kcal per 100 g.',
          ),
          '6 pieces': (
            item: () => _banane(left: 6),
            question: 'Replace Banane with Apfel?',
            sentence:
                'Afterwards 6 pieces of Apfel are in stock, 58 kcal per 100 g.',
          ),
          '500 g': (
            item: () => vorratFood('Mehl', id: 'mehl-1'),
            question: 'Replace Mehl with Apfel?',
            sentence:
                'Afterwards 500 g of Apfel are in stock, 58 kcal per 100 g.',
          ),
          '1 kg': (
            item: () => vorratFood('Reis', id: 'reis-1', left: 1000),
            question: 'Replace Reis with Apfel?',
            sentence:
                'Afterwards 1 kg of Apfel is in stock, 58 kcal per 100 g.',
          ),
          'amount unknown': (
            item: () => _withoutAmount('Banane'),
            question: 'Replace Banane with Apfel?',
            sentence: 'Apfel has 58 kcal per 100 g.',
          ),
        };
    for (final MapEntry(key: name, value: row) in english.entries) {
      searchTest('K72 (English, $name): the question and its buttons', (
        tester,
      ) async {
        await openReplace(
          tester,
          item: row.item(),
          foods: [serverApfel],
          locale: const Locale('en'),
        );
        await tapGenericRow(tester, 'Apfel');

        expectQuestion(
          tester,
          question: row.question,
          sentence: row.sentence,
          cancel: 'Cancel',
          replace: 'Replace',
        );
      });
    }
  });

  group('K72 the look of the question', () {
    searchTest('K72: two pictures with an arrow between them above the '
        'question: the item at the left, the new food at the right', (
      tester,
    ) async {
      await openReplace(tester, item: _banane(), foods: [serverApfel]);
      await tapGenericRow(tester, 'Apfel');

      final pictures = find.descendant(
        of: replaceQuestion,
        matching: find.byType(AppItemPicture),
      );
      expect(pictures, findsNWidgets(2));
      final left = tester.widget<AppItemPicture>(pictures.at(0));
      final right = tester.widget<AppItemPicture>(pictures.at(1));
      expect(left.name, 'Banane', reason: 'the item first');
      expect(right.name, 'Apfel', reason: 'the new food second');
      final arrow = find.descendant(
        of: replaceQuestion,
        matching: find.byWidgetPredicate(
          (w) => w is Icon && _arrows.contains(w.icon),
        ),
      );
      expect(arrow, findsOneWidget, reason: 'one arrow between the pictures');
      final l = tester.getRect(pictures.at(0));
      final r = tester.getRect(pictures.at(1));
      final a = tester.getRect(arrow);
      expect(a.center.dx, greaterThan(l.center.dx));
      expect(a.center.dx, lessThan(r.center.dx));
      final question = tester.getRect(
        find.descendant(
          of: replaceQuestion,
          matching: find.text('Banane durch Apfel ersetzen?'),
        ),
      );
      expect(l.bottom, lessThanOrEqualTo(question.top + 1));
      expect(r.bottom, lessThanOrEqualTo(question.top + 1));
    });

    searchTest('K72: "Abbrechen" at the left, quiet; "Ersetzen" at the right, '
        'filled in the accent colour; side by side, 48 high', (tester) async {
      await openReplace(tester, item: _banane(), foods: [serverApfel]);
      await tapGenericRow(tester, 'Apfel');

      final cancel = tester.getRect(questionButton('Abbrechen'));
      final replace = tester.getRect(questionButton('Ersetzen'));
      expect(cancel.center.dx, lessThan(replace.center.dx));
      expect((cancel.top - replace.top).abs(), lessThan(1));
      expect((cancel.width - replace.width).abs(), lessThan(1));
      expect(cancel.height, greaterThanOrEqualTo(47.9));
      expect(replace.height, greaterThanOrEqualTo(47.9));
      final scheme = Theme.of(tester.element(replaceQuestion)).colorScheme;
      Color? fill(String text) => tester
          .widget<Material>(
            find
                .descendant(
                  of: questionButton(text),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color;
      expect(fill('Ersetzen'), scheme.primary);
      expect(fill('Abbrechen'), isNot(scheme.primary), reason: 'quiet');
      final cancelText = tester.widget<Text>(
        find.descendant(
          of: questionButton('Abbrechen'),
          matching: find.text('Abbrechen'),
        ),
      );
      final colour =
          cancelText.style?.color ??
          DefaultTextStyle.of(
            tester.element(
              find.descendant(
                of: questionButton('Abbrechen'),
                matching: find.text('Abbrechen'),
              ),
            ),
          ).style.color;
      expect(colour, isNot(scheme.error), reason: 'not the error colour');
    });

    for (final dark in [false, true]) {
      searchTest('K72: ${dark ? 'dark' : 'light'}: "Ersetzen" is filled in '
          'the accent colour', (tester) async {
        await openReplace(
          tester,
          item: _banane(),
          foods: [serverApfel],
          dark: dark,
        );
        await tapGenericRow(tester, 'Apfel');

        final scheme = Theme.of(tester.element(replaceQuestion)).colorScheme;
        final fill = tester
            .widget<Material>(
              find
                  .descendant(
                    of: questionButton('Ersetzen'),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .color;
        expect(fill, scheme.primary);
        expect(tester.takeException(), isNull);
      });
    }

    searchTest('K72: the question has no X, no amount field, no "Planen", '
        'no day or meal choice, no bar, no border, no picked row', (
      tester,
    ) async {
      await openReplace(tester, item: _banane(), foods: [serverApfel]);
      await tapGenericRow(tester, 'Apfel');

      expect(
        find.descendant(
          of: replaceQuestion,
          matching: find.byIcon(Icons.close),
        ),
        findsNothing,
        reason: 'no X (core widgets C9)',
      );
      expect(
        find.descendant(
          of: replaceQuestion,
          matching: find.byType(EditableText),
        ),
        findsNothing,
        reason: 'no amount field',
      );
      for (final not in ['Planen', 'Ins Tagebuch', 'Heute', 'Mittagessen']) {
        expect(
          find.descendant(of: replaceQuestion, matching: find.text(not)),
          findsNothing,
        );
      }
      expect(pickedRows(tester), isEmpty, reason: 'no border, no picked row');
      expect(rowReadAsSelected(tester, 'Apfel'), isFalse);
    });

    searchTest('K72: long names wrap, nothing is cut and no "…" (384 dp)', (
      tester,
    ) async {
      await openReplace(
        tester,
        width: 384,
        item: vorratFood(
          'Haferflocken Vollkorn Zartblatt Bio Spezial',
          id: 'hafer-1',
        ),
        foods: [serverMilch35],
      );
      await tapGenericRow(tester, 'Milch, 3,5 % Fett', search: 'Milch');

      expect(tester.takeException(), isNull);
      expectQuestion(
        tester,
        question:
            'Haferflocken Vollkorn Zartblatt Bio Spezial durch Milch, 3,5 % '
            'Fett ersetzen?',
        sentence:
            'Danach stehen 500 ml Milch, 3,5 % Fett im Vorrat, '
            '62 kcal je 100 ml.',
      );
      for (final element
          in find
              .descendant(of: replaceQuestion, matching: find.byType(Text))
              .evaluate()) {
        final text = element.widget as Text;
        expect(text.overflow, isNot(TextOverflow.ellipsis));
        final box = element.renderObject! as RenderParagraph;
        expect(box.didExceedMaxLines, isFalse, reason: 'nothing is cut');
      }
    });

    final unbroken =
        <
          String,
          ({
            InventoryItem Function() item,
            Map<String, Object?> food,
            String tap,
            List<String> parts,
          })
        >{
          '6 Stück': (
            item: () => apfelItem(left: 6),
            food: serverBanane,
            tap: 'Banane',
            parts: ['6 Stück', '79 kcal', '100 g'],
          ),
          '1,5 kg': (
            item: () => vorratFood('Reis, roh', id: 'reis-1', left: 1500),
            food: serverApfel,
            tap: 'Apfel',
            parts: ['1,5 kg', '58 kcal', '100 g'],
          ),
        };
    for (final MapEntry(key: name, value: row) in unbroken.entries) {
      searchTest('K72: $name: a number and its unit stay on one line, from '
          '384 to 320 dp and up to text size 2.0', (tester) async {
        await openReplace(
          tester,
          width: 384,
          item: row.item(),
          foods: [row.food],
        );
        await tapGenericRow(tester, row.tap);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        // Many widths and text sizes, so the line end passes every gap.
        for (var step = 0; step <= 10; step++) {
          final scale = 1 + step / 10;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          for (var width = 384; width >= 320; width -= 2) {
            tester.view.physicalSize = Size(width * 3, 900 * 3);
            await tester.pump();
            final sentence = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: replaceQuestion,
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is RichText &&
                      plainSpaces(w.text.toPlainText()).contains('kcal je 100'),
                ),
              ),
            );
            final text = plainSpaces(sentence.text.toPlainText());
            for (final part in row.parts) {
              final start = text.indexOf(part);
              expect(start, isNonNegative, reason: '"$part" in "$text"');
              final lines = sentence
                  .getBoxesForSelection(
                    TextSelection(
                      baseOffset: start,
                      extentOffset: start + part.length,
                    ),
                  )
                  .map((box) => box.top.round())
                  .toSet();
              expect(
                lines,
                hasLength(1),
                reason: '"$part" at $width dp, text size $scale',
              );
            }
          }
        }
      });
    }

    searchTest('K72: text size 2.0 on 360 dp: every word is readable, both '
        'buttons stay visible, side by side or "Ersetzen" on top', (
      tester,
    ) async {
      await openReplace(
        tester,
        width: 360,
        textScale: 2,
        item: vorratFood(
          'Haferflocken Vollkorn Zartblatt Bio Spezial',
          id: 'hafer-1',
          left: 1500,
        ),
        foods: [serverMilch35],
      );
      await tapGenericRow(tester, 'Milch, 3,5 % Fett', search: 'Milch');

      expect(tester.takeException(), isNull);
      final view = Offset.zero & tester.view.physicalSize / 3;
      final cancel = tester.getRect(questionButton('Abbrechen'));
      final replace = tester.getRect(questionButton('Ersetzen'));
      expect(view.contains(cancel.center), isTrue, reason: '"Abbrechen" seen');
      expect(view.contains(replace.center), isTrue, reason: '"Ersetzen" seen');
      expect(cancel.height, greaterThanOrEqualTo(47.9));
      expect(replace.height, greaterThanOrEqualTo(47.9));
      final stacked = (cancel.top - replace.top).abs() > 1;
      if (stacked) {
        expect(replace.top, lessThan(cancel.top), reason: '"Ersetzen" on top');
        expect((cancel.width - replace.width).abs(), lessThan(1));
      } else {
        expect(cancel.center.dx, lessThan(replace.center.dx));
      }
      for (final element
          in find
              .descendant(of: replaceQuestion, matching: find.byType(Text))
              .evaluate()) {
        expect((element.widget as Text).overflow, isNot(TextOverflow.ellipsis));
        final box = element.renderObject! as RenderParagraph;
        expect(box.didExceedMaxLines, isFalse);
      }
      await tester.tap(questionButton('Ersetzen'));
      await settle(tester);
      expect(replaceQuestion, findsNothing, reason: '"Ersetzen" was reachable');
    });

    searchTest('K72: the screen reader announces the question first; the '
        'pictures and the arrow are not read; the buttons read "Abbrechen" '
        'and "Ersetzen"', (tester) async {
      await openReplace(tester, item: _banane(), foods: [serverApfel]);
      await tapGenericRow(tester, 'Apfel');

      final node = tester.getSemantics(
        find.bySemanticsLabel('Banane durch Apfel ersetzen?').first,
      );
      final labels = <String>[];
      void walk(SemanticsNode n) {
        final data = n.getSemanticsData();
        if (data.label.isNotEmpty) labels.add(data.label);
        n.visitChildren((c) {
          walk(c);
          return true;
        });
      }

      walk(node);
      expect(labels, contains(contains('Banane durch Apfel ersetzen?')));
      expect(labels, contains(contains('Abbrechen')));
      expect(labels, contains(contains('Ersetzen')));
      expect(
        labels.where(
          (l) =>
              !l.contains('Banane durch Apfel ersetzen?') &&
              !l.contains('Danach steht') &&
              !l.contains('Abbrechen') &&
              !l.contains('Ersetzen'),
        ),
        isEmpty,
        reason: 'the pictures and the arrow read nothing: $labels',
      );
      expect(
        node.getSemanticsData().flagsCollection.namesRoute,
        isTrue,
        reason: 'the dialog is announced with its question',
      );
    });
  });

  group('K72 what I do while the question is open', () {
    searchTest('K72: "Ersetzen": the question and the sheet close, the item '
        'is the generic food, private, no editor, no "Rückgängig"', (
      tester,
    ) async {
      final app = await openReplace(
        tester,
        item: _banane(),
        foods: [serverApfel],
      );
      await tapGenericRow(tester, 'Apfel');
      await tapQuestionErsetzen(tester);

      final item = app.itemOf('banane-1');
      expect(item.name, 'Apfel');
      expect(item.genericFood?.id, 'apfel');
      expect(item.staysPrivate, isTrue);
      expect(replaceQuestion, findsNothing);
      expect(sheet, findsNothing);
      expect(itemPage, findsNothing, reason: "the item's page closed too");
      expect(find.byKey(_saveKey), findsNothing, reason: 'no product editor');
      expect(find.text('Rückgängig'), findsNothing);
    });

    searchTest('K72: "Abbrechen": only the question closes; the sheet stands '
        'with the same text and hits, the keyboard closed, nothing replaced', (
      tester,
    ) async {
      final before = _banane();
      final app = await openReplace(
        tester,
        item: before,
        foods: [serverApfel],
        hits: [skyrMilprima()],
      );
      await typeSearch(tester, 'Apfel');
      await tester.tap(find.byKey(searchFieldKey));
      await tester.pump();
      await tapRowName(tester, 'Apfel');
      await tapQuestionAbbrechen(tester);

      expect(replaceQuestion, findsNothing);
      expect(sheet, findsOneWidget, reason: 'the sheet stays');
      expect(fieldText(tester), 'Apfel');
      expect(rowHas('Apfel'), findsWidgets, reason: 'the same hits');
      expect(
        fieldFocused(tester),
        isFalse,
        reason: 'the keyboard stays closed',
      );
      expect(app.vorrat.items, [before]);
      expect(pickedRows(tester), isEmpty, reason: 'no row stays picked');
    });

    final beside = <String, Offset>{
      "on the dimmed strip of the item's page": const Offset(200, 6),
      'on the sheet far from the question': const Offset(6, 880),
    };
    for (final MapEntry(key: where, value: at) in beside.entries) {
      searchTest('K72: a tap beside the question ($where) closes only the '
          'question', (tester) async {
        final before = _banane();
        final app = await openReplace(
          tester,
          item: before,
          foods: [serverApfel],
        );
        await tapGenericRow(tester, 'Apfel');
        await tester.tapAt(at);
        await settle(tester);

        expect(replaceQuestion, findsNothing);
        expect(sheet, findsOneWidget, reason: 'the sheet stays');
        expect(fieldText(tester), 'Apfel');
        expect(app.vorrat.items, [before], reason: 'nothing replaced');
      });
    }

    searchTest("K72: the phone's back closes only the question", (
      tester,
    ) async {
      final before = _banane();
      final app = await openReplace(tester, item: before, foods: [serverApfel]);
      await tapGenericRow(tester, 'Apfel');
      await phoneBack(tester);

      expect(replaceQuestion, findsNothing);
      expect(sheet, findsOneWidget, reason: 'the sheet stays');
      expect(fieldText(tester), 'Apfel');
      expect(app.vorrat.items, [before]);
    });

    searchTest('K72: a tap on the row twice quickly opens one question', (
      tester,
    ) async {
      await openReplace(tester, item: _banane(), foods: [serverApfel]);
      await typeSearch(tester, 'Apfel');
      final title = find
          .descendant(
            of: rowHas('Apfel'),
            matching: find.textContaining('Apfel'),
          )
          .first;
      await tester.tap(title);
      await tester.tap(title);
      await settle(tester);

      expect(replaceQuestion, findsOneWidget, reason: 'one, not two');
      await tapQuestionAbbrechen(tester);
      expect(replaceQuestion, findsNothing, reason: 'no second one below');
      expect(sheet, findsOneWidget);
    });

    searchTest('K72: a tap on "Ersetzen" twice quickly replaces once', (
      tester,
    ) async {
      final app = await openReplace(
        tester,
        item: _banane(),
        foods: [serverApfel],
      );
      await tapGenericRow(tester, 'Apfel');
      final writes = app.vorrat.writes;
      await tester.tap(questionButton('Ersetzen'));
      await tester.tap(questionButton('Ersetzen'));
      await settle(tester);

      expect(app.itemOf('banane-1').name, 'Apfel');
      expect(app.vorrat.writes - writes, 1, reason: 'written once');
      expect(tester.takeException(), isNull);
    });

    searchTest('K72: the amount is unknown: "Ersetzen" closes the question '
        'and opens "Wie viel Apfel?"; closing that hands back nothing and '
        'shows the sheet as before, no question again', (tester) async {
      final unknown = _withoutAmount('Banane');
      final app = await openReplace(
        tester,
        item: unknown,
        foods: [serverApfel],
      );
      await tapGenericRow(tester, 'Apfel');
      await tapQuestionErsetzen(tester);

      expect(replaceQuestion, findsNothing);
      expect(find.text('Wie viel Apfel?'), findsOneWidget);
      expect(sheetBelow, findsOneWidget, reason: 'nothing closed yet');
      expect(app.vorrat.items, [unknown], reason: 'nothing handed back');

      await phoneBack(tester);
      expect(find.text('Wie viel Apfel?'), findsNothing);
      expect(sheet, findsOneWidget);
      expect(fieldText(tester), 'Apfel');
      expect(replaceQuestion, findsNothing, reason: 'no question again');
      expect(pickedRows(tester), isEmpty);
      expect(app.vorrat.items, [unknown], reason: 'nothing replaced');
    });
  });

  group('K72 what opens no question', () {
    searchTest('K72: a brand hit opens its form, no question', (tester) async {
      await openReplace(tester, foods: [serverApfel], hits: [skyrMilprima()]);
      await typeSearch(tester, 'Skyr');
      await tapRowName(tester, 'Milprima');

      expect(find.byKey(_saveKey), findsOneWidget);
      expect(replaceQuestion, findsNothing);
    });

    searchTest('K72: a "Zuletzt" food that is not generic opens its form, no '
        'question', (tester) async {
      await openReplace(
        tester,
        others: [
          vorratFood(
            'Birne',
            brand: 'Babylove',
            manual: true,
            nutrition: label(kcal: 48, fat: 0.1, carbs: 10, protein: 0.4),
          ),
        ],
      );
      await typeSearch(tester, '');
      await tapRowName(tester, 'Birne');

      expect(find.byKey(_saveKey), findsOneWidget);
      expect(replaceQuestion, findsNothing);
    });

    searchTest('K72: "Selbst eintragen" and "Mit KI schätzen" open no '
        'question', (tester) async {
      await openReplace(tester, foods: [serverApfel]);
      await typeSearch(tester, 'Apfel');
      await tester.tap(find.text('Selbst eintragen'));
      await settle(tester);

      expect(find.byKey(_saveKey), findsOneWidget);
      expect(replaceQuestion, findsNothing);
    });

    searchTest('K72: without a tap on a generic food no question stands and '
        'the sheet has no replace bar', (tester) async {
      await openReplace(tester, foods: [serverApfel]);
      await typeSearch(tester, 'Apfel');

      expect(replaceQuestion, findsNothing);
      expect(pickedRows(tester), isEmpty);
    });

    searchTest('K72: close the sheet with the back arrow while no question '
        'stands: nothing replaced', (tester) async {
      final before = _banane();
      final app = await openReplace(tester, item: before, foods: [serverApfel]);
      await typeSearch(tester, 'Apfel');
      await tester.tap(replaceSheetBackButton);
      await settle(tester);

      expect(sheet, findsNothing);
      expect(app.vorrat.items, [before]);
    });
  });

  searchTest('K91: the two pictures of the question have no kcal bar', (
    tester,
  ) async {
    await openReplace(tester, item: _banane(), foods: [serverApfel]);
    await typeSearch(tester, 'Apfel');
    await tapRowName(tester, 'Apfel');

    expect(replaceQuestion, findsOneWidget);
    expect(kcalBarsIn(replaceQuestion), findsNothing);
  });
}
