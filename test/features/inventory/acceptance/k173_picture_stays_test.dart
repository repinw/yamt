// K173 of lib/features/inventory/CRITERIA.md (#1055): the picture of a food
// or meal stays in its row, and the one on its page in its place, while the
// page opens and closes.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';

import 'eat_dock_harness.dart' show chili;
import 'unified_look_harness.dart';

const _headKey = Key('eat_head_image');

/// Draws the frames of a page change and calls [look] after each.
Future<void> _frames(WidgetTester tester, VoidCallback look) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    look();
  }
}

void main() {
  for (final (label, id) in [('food', 'milch'), ('meal', chili().id)]) {
    testWidgets('K173: the picture of a $label stays in its row and on its '
        'page while the page opens and closes', (tester) async {
      await pumpVorratPage(
        tester,
        items: [food('quark', 'Magerquark'), food('milch', 'Milch')],
        meals: [chili()],
      );
      // The whole piece: the picture with its kcal bar.
      final inRow = find.descendant(
        of: rowOf(id),
        matching: find.byType(AppKcalPicture),
      );
      final onPage = find.ancestor(
        of: find.byKey(_headKey),
        matching: find.byType(AppKcalPicture),
      );
      expect(
        find.descendant(of: inRow, matching: find.byKey(AppKcalPicture.barKey)),
        findsOneWidget,
      );
      final inRowPlace = tester.getRect(inRow);
      final onPagePlaces = <Rect>{};
      void bothStay() {
        if (rowOf(id).evaluate().isNotEmpty) {
          expect(tester.getRect(inRow), inRowPlace, reason: 'in the row');
          expect(
            find.descendant(
              of: inRow,
              matching: find.byKey(AppKcalPicture.barKey),
            ),
            findsOneWidget,
            reason: 'the row keeps its kcal bar',
          );
        }
        if (find.byKey(_headKey).evaluate().isNotEmpty) {
          onPagePlaces.add(tester.getRect(onPage));
        }
      }

      await tester.tap(rowOf(id));
      await _frames(tester, bothStay);
      await settle(tester);
      expect(onPage, findsOneWidget);

      Navigator.of(tester.element(onPage)).pop();
      await _frames(tester, bothStay);
      await settle(tester);
      expect(tester.getRect(inRow), inRowPlace);
      expect(onPagePlaces, hasLength(1), reason: 'on the page');
    });
  }
}
