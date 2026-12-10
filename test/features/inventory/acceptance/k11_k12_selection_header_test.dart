import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/home_top_bar.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meal_selection_controller.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'unified_look_harness.dart';

// The header of the selection (K11, K12). Foods: Skyr and Haferflocken, plus
// ten more for the count of 12.
final List<String> _names = [
  'Skyr',
  'Haferflocken',
  for (var i = 1; i <= 10; i++) 'Zutat $i',
];

final List<InventoryItem> _items = [
  for (var i = 0; i < _names.length; i++) food('f$i', _names[i]),
];

typedef _Entry = Future<void> Function(WidgetTester tester, String id);

final _entries = <String, _Entry>{
  'long press on a row': enterSelectionByLongPress,
  'combine link on the eat page': enterSelectionFromEatPage,
};

Future<void> _toggle(WidgetTester tester, String id) async {
  await tester.ensureVisible(rowOf(id));
  await tester.tap(rowOf(id));
  await settle(tester);
}

Finder _title(String text) => find.text(text);

ThemeData get _theme => AppTheme.light();

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: way, value: enter) in _entries.entries) {
    {
      testWidgets('K11: 1 selected shows "1 ausgewählt" in full ($way)', (
        tester,
      ) async {
        await pumpVorratPage(tester, items: _items, theme: _theme);
        await enter(tester, 'f0');
        _expectFullTitle(tester, '1 ausgewählt');
      });

      testWidgets('K11: 2 selected show "2 ausgewählt" in full ($way)', (
        tester,
      ) async {
        await pumpVorratPage(tester, items: _items, theme: _theme);
        await enter(tester, 'f0');
        await _toggle(tester, 'f1');
        _expectFullTitle(tester, '2 ausgewählt');
      });

      testWidgets('K11: 12 selected show "12 ausgewählt" in full ($way)', (
        tester,
      ) async {
        await pumpVorratPage(tester, items: _items, theme: _theme);
        await enter(tester, 'f0');
        for (var i = 1; i < _items.length; i++) {
          await _toggle(tester, 'f$i');
        }
        _expectFullTitle(tester, '12 ausgewählt');
      });

      testWidgets(
        'K12: the header has a check mark and an X, and no text label ($way)',
        (tester) async {
          await pumpVorratPage(tester, items: _items, theme: _theme);
          await enter(tester, 'f0');
          await _toggle(tester, 'f1');
          final header = _headerButtons();
          expect(
            find.descendant(
              of: header,
              matching: find.byIcon(Icons.check_rounded),
            ),
            findsOneWidget,
            reason: 'a check mark combines',
          );
          expect(
            find.descendant(
              of: header,
              matching: find.byIcon(Icons.close_rounded),
            ),
            findsOneWidget,
            reason: 'an X cancels',
          );
          expect(
            find.text('Lebensmittel kombinieren'),
            findsNothing,
            reason: 'no word on the combine action',
          );
          expect(
            find.descendant(
              of: header,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Text &&
                    !(widget.data ?? '').endsWith('ausgewählt'),
                description: 'text other than the title',
              ),
            ),
            findsNothing,
            reason: 'no action in the header carries a text label',
          );
          for (final icon in [
            Icons.restaurant_rounded,
            Icons.restaurant_menu_rounded,
            Icons.merge_rounded,
            Icons.merge_type_rounded,
            Icons.call_merge_rounded,
          ]) {
            expect(
              find.byIcon(icon),
              findsNothing,
              reason: 'no cutlery or merge arrow for combining',
            );
          }
        },
      );

      testWidgets(
        'K12: the check mark goes on to combining the two foods ($way)',
        (tester) async {
          await pumpVorratPage(tester, items: _items, theme: _theme);
          await enter(tester, 'f0');
          await _toggle(tester, 'f1');
          await tester.tap(
            find.descendant(
              of: _headerButtons(),
              matching: find.byIcon(Icons.check_rounded),
            ),
          );
          await settle(tester);
          // The selection ends and the page of the combined meal opens with
          // both foods in it.
          expect(find.text('Skyr'), findsWidgets);
          expect(find.text('Haferflocken'), findsWidgets);
          expect(
            _title('2 ausgewählt'),
            findsNothing,
            reason: 'the selection header is gone once the meal page opens',
          );
        },
      );

      testWidgets('K12: the X ends the selection, nothing is combined ($way)', (
        tester,
      ) async {
        await pumpVorratPage(tester, items: _items, theme: _theme);
        await enter(tester, 'f0');
        await _toggle(tester, 'f1');
        await tester.tap(
          find.descendant(
            of: _headerButtons(),
            matching: find.byIcon(Icons.close_rounded),
          ),
        );
        await settle(tester);
        expect(_title('2 ausgewählt'), findsNothing);
        expect(rowOf('f0'), findsOneWidget, reason: 'back on the Vorrat list');
        final container = ProviderScope.containerOf(
          tester.element(rowOf('f0')),
        );
        expect(
          container
              .read(preparedMealSelectionControllerProvider)
              .isSelectionMode,
          isFalse,
        );
      });
    }
  }
}

/// The header with the title "N ausgewählt".
Finder _headerButtons() => find.byType(HomeTopBar);

void _expectFullTitle(WidgetTester tester, String title) {
  final finder = find.text(title);
  expect(finder, findsOneWidget, reason: 'the header shows "$title"');
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: '"$title" is not cut with an ellipsis',
  );
  final fontSize = paragraph.text.style?.fontSize ?? 24;
  expect(
    paragraph.size.height,
    lessThan(fontSize * 2),
    reason: '"$title" stays on one line',
  );
  expect(find.textContaining('…'), findsNothing);
}
