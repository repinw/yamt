// K137 (Look) of lib/features/shoppinglist/CRITERIA.md (phone test finding
// 2026-12-23, #1063): in the details of an entry, name, brand and note stand
// as one block in the middle of the picture's height.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_entry_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

const _longName =
    'Griechischer Joghurt nach traditioneller Art mit zehn Prozent Fett';

Finder get _header => find.byType(ShoppingSheetHeader);

Rect _picture(WidgetTester tester) => tester.getRect(
  find.descendant(of: _header, matching: find.byType(ShoppingEntryPicture)),
);

Rect _text(WidgetTester tester, String words) =>
    tester.getRect(textIn(_header, words));

/// The cross stands in the top right corner, and name and picture keep clear
/// of it and of each other.
void _expectCrossAtTopRight(WidgetTester tester, String name) {
  final header = tester.getRect(_header);
  final cross = tester.getRect(
    find.ancestor(of: closeIconIn(_header), matching: find.byType(IconButton)),
  );
  expect(cross.top, closeTo(header.top, 1));
  expect(cross.right, closeTo(header.right, 1));
  expect(_text(tester, name).overlaps(cross), isFalse);
  expect(_text(tester, name).overlaps(_picture(tester)), isFalse);
}

Future<void> _open(
  WidgetTester tester,
  Map<String, dynamic> stored, {
  double textScale = 1,
}) async {
  await pumpListPage(tester, stored: [stored], textScale: textScale);
  await openEntrySheet(tester, stored['name'] as String);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K137: without brand and note the name stands in the middle of '
      'the picture', (tester) async {
    await _open(tester, storedEntry('Milch'));

    expect(
      _text(tester, 'Milch').center.dy,
      closeTo(_picture(tester).center.dy, 1),
    );
    _expectCrossAtTopRight(tester, 'Milch');
  });

  testWidgets('K137: name, brand and note stand as one block in the middle of '
      'the picture', (tester) async {
    await _open(
      tester,
      storedEntry(
        'Milch',
        brand: 'Berchtesgadener',
        plannedFor: (day: DateTime(2026, 11, 17), mealType: MealType.dinner),
      ),
    );
    final note = tester.getRect(keyed('shopping_list_sheet_note'));

    expect(
      (_text(tester, 'Milch').top + note.bottom) / 2,
      closeTo(_picture(tester).center.dy, 1),
    );
    _expectCrossAtTopRight(tester, 'Milch');
  });

  testWidgets('K137: beside a block taller than the picture, the picture '
      'stands in its middle and nothing is cut', (tester) async {
    await _open(tester, storedEntry(_longName), textScale: 1.3);
    final name = _text(tester, _longName);

    expect(name.height, greaterThan(_picture(tester).height));
    expect(name.center.dy, closeTo(_picture(tester).center.dy, 1));
    expectShownInFull(tester, paragraphOf(_longName, within: _header));
    _expectCrossAtTopRight(tester, _longName);
  });
}
