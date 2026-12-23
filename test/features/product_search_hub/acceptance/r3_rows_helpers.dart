// Helpers of the acceptance tests of round 3 about rows (#940, K12 to K19,
// K50, K54, K57, K60): what stands at the right end of a row, the pencil of
// K19, the columns of K57.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

var _count = 0;

/// A search hit as the server sends it; [per100Ml] says its values are per
/// 100 ml (S66). Every hit gets a code of its own.
OffProductSearchResult foodHit(
  String name, {
  String? brand,
  String? size,
  GlobalFoodNutrition? nutrition,
  bool per100Ml = false,
  String? code,
  double? serving,
}) => OffProductSearchResult(
  code: code ?? 'r3-${_count++}',
  name: name,
  brand: brand,
  servingSize: serving == null ? null : '${serving.round()} g',
  servingQuantity: serving,
  servingQuantityUnit: serving == null ? null : 'g',
  packageWeight: size,
  score: 1,
  nutrition: nutrition,
  per100Ml: per100Ml,
);

/// The row that holds a text with [text] (or with [or]) in it, however the
/// page writes name and brand.
Finder rowWith(String text, {String? or}) => find.byWidgetPredicate((widget) {
  final key = widget.key;
  if (key is! ValueKey<String> || !key.value.startsWith('search_row_')) {
    return false;
  }
  final inside = find.byWidget(widget);
  return [text, ?or].any(
    (part) => find
        .descendant(of: inside, matching: find.textContaining(part))
        .evaluate()
        .isNotEmpty,
  );
}, description: 'the food row that shows "$text"');

/// What stands in [row] when its [names] (name, brand), the kcal and the
/// values F, KH and E are taken away: the right end of the second line
/// (K50), or "Nährwerte fehlen" (K19). Empty when nothing stands there.
String rightEnd(WidgetTester tester, Finder row, List<String> names) {
  var text = rowText(tester, row);
  for (final name in names) {
    text = text.replaceAll(name, '');
  }
  text = text
      .replaceAll(RegExp(r'[\d.,]+ kcal'), '')
      .replaceAll(RegExp(r'(?<![A-Za-z])(F|KH|E) [\d,]+'), '');
  // The letter that stands in the place of a picture.
  text = text.replaceAll(
    RegExp(r'(?<![\wÄÖÜäöüß])[A-ZÄÖÜ](?![\wÄÖÜäöüß])'),
    '',
  );
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

final Set<IconData> _pencils = <IconData>{
  Icons.edit,
  Icons.edit_outlined,
  Icons.edit_rounded,
  Icons.edit_sharp,
  Icons.mode_edit,
  Icons.mode_edit_outlined,
  Icons.mode_edit_outline,
  Icons.mode_edit_outline_rounded,
  Icons.edit_note,
  Icons.edit_note_rounded,
  Icons.create,
  Icons.create_outlined,
  Icons.drive_file_rename_outline,
  Icons.drive_file_rename_outline_rounded,
};

/// The pencil of K19 inside [row].
Finder pencilIn(Finder row) => find.descendant(
  of: row,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && _pencils.contains(widget.icon),
    description: 'a pencil icon',
  ),
);

/// Whether the text [finder] finds stands on one line.
bool onOneLine(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder.first);
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  expect(boxes, isNotEmpty, reason: 'the text has a place');
  return {for (final box in boxes) box.top.round()}.length == 1;
}

/// The left edge on the screen of the first [letters] ("F", "KH", "E") that
/// stand in front of a value inside [row], whether the values are one text
/// or three.
double columnX(WidgetTester tester, Finder row, String letters) {
  final pattern = RegExp('(?<![A-Za-z])$letters(?= [\\d–])');
  final paragraphs = find.descendant(of: row, matching: find.byType(RichText));
  for (var i = 0; i < paragraphs.evaluate().length; i++) {
    final paragraph = tester.renderObject<RenderParagraph>(paragraphs.at(i));
    final plain = paragraph.text.toPlainText();
    final match = pattern.firstMatch(plain);
    if (match == null) continue;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: match.start, extentOffset: match.end),
    );
    expect(boxes, isNotEmpty, reason: 'the place of "$letters" in "$plain"');
    return paragraph.localToGlobal(Offset(boxes.first.left, 0)).dx;
  }
  fail('no "$letters" with a value in the row');
}

/// Confirms the page of a food while something is collected: its main
/// button reads "Hinzufügen" (K52, S78) and puts the food on the list.
Future<void> confirmByAdding(WidgetTester tester) async {
  expect(
    find.text('Hinzufügen'),
    findsOneWidget,
    reason: 'the main button of the page says "Hinzufügen" while collecting',
  );
  await tester.tap(find.text('Hinzufügen'));
  await settle(tester);
}
