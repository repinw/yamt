// B36: the picture at the left of a card in the row is as high as its card.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_picture.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _long =
    'Hack-Spitzkohl-Pfanne mit Reis, gerösteten Zwiebeln, Joghurt-Minz-Soße '
    'und knusprigen Kichererbsen aus dem Ofen';

/// The width and the least height of the picture, as B36 names them.
const double _width = 100;
const double _leastHeight = 106;

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  required String name,
  double textScale = 1,
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe('sha', name, kcal: 324),
      listVorlage('por', 'Porridge'),
    ],
  );
  app.listOptions(textScale: textScale);
  await app.seedLastCooks(tester, [
    lastCookOf('sha', cookedAt: DateTime.utc(2026, 12, 22), kcal: 351),
  ]);
  return app;
}

void _expectPictureFillsCard(
  WidgetTester tester,
  String id, {
  bool widthMayGrow = false,
}) {
  final card = tester.getRect(find.byKey(ListKeys.card(id)));
  final picture = tester.getRect(find.byKey(ListKeys.cardPicture(id)));
  expect(picture.top, card.top, reason: 'top edge of "$id"');
  expect(picture.bottom, card.bottom, reason: 'bottom edge of "$id"');
  expect(picture.left, card.left, reason: 'left edge of "$id"');
  if (widthMayGrow) {
    // At a large text size the bar needs more than the least width.
    expect(
      picture.width,
      greaterThanOrEqualTo(_width),
      reason: 'width of "$id"',
    );
    final bar = find.descendant(
      of: find.byKey(ListKeys.card(id)),
      matching: find.byKey(AppKcalPicture.barKey),
    );
    if (bar.evaluate().isNotEmpty) {
      expect(tester.getSize(bar).width, picture.width, reason: 'bar of "$id"');
    }
  } else {
    expect(picture.width, _width, reason: 'width of "$id"');
  }
}

/// The room between the icons of the picture of [id] and its side edges.
({double left, double right}) _sideMargins(WidgetTester tester, String id) {
  final picture = find.byKey(ListKeys.cardPicture(id));
  final icons = find.descendant(
    of: picture,
    matching: find.byType(RecipeLinePicture),
  );
  expect(icons, findsWidgets, reason: 'the icons of "$id"');
  final rects = [
    for (var i = 0; i < icons.evaluate().length; i++)
      tester.getRect(icons.at(i)),
  ];
  final around = rects.reduce((a, b) => a.expandToInclude(b));
  final edges = tester.getRect(picture);
  return (left: around.left - edges.left, right: edges.right - around.right);
}

/// Checks the recipe card and, in its row, the Vorlage card. The texts must
/// make the cards higher than the picture's least height.
Future<void> _expectBothRowsFilled(
  WidgetTester tester,
  CookbookAcceptance app, {
  bool widthMayGrow = false,
}) async {
  for (final (row, id) in [
    (CardRow.recent, 'sha'),
    (CardRow.templates, 'por'),
  ]) {
    await app.chooseRow(tester, row);
    expect(
      tester.getSize(find.byKey(ListKeys.card(id))).height,
      greaterThan(_leastHeight),
      reason: 'the texts make the card of "$id" higher than the picture',
    );
    _expectPictureFillsCard(tester, id, widthMayGrow: widthMayGrow);
  }
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('B36: with a long name the picture of a recipe card and of a '
      'Vorlage card reaches from the top to the bottom edge', (tester) async {
    final app = await _open(tester, name: _long);
    await app.start(tester);

    await _expectBothRowsFilled(tester, app);
  });

  testWidgets('B36: at text size 2.0 the picture of a recipe card and of a '
      'Vorlage card reaches from the top to the bottom edge', (tester) async {
    final app = await _open(tester, name: 'Shakshuka', textScale: 2);
    await app.start(tester);
    tester.view.physicalSize = const Size(360, 2400);
    await tester.pump();

    await _expectBothRowsFilled(tester, app, widthMayGrow: true);
  });

  testWidgets('B36: on a picture higher than wide the icons keep the same '
      'margin to both side edges, at least 12', (tester) async {
    final long = await _open(tester, name: _long);
    await long.start(tester);
    final picture = tester.getSize(find.byKey(ListKeys.cardPicture('sha')));
    expect(picture.height, greaterThan(picture.width * 1.5));

    final margins = _sideMargins(tester, 'sha');
    expect(margins.left, closeTo(margins.right, 0.5));
    expect(margins.left, greaterThanOrEqualTo(12));
  });

  testWidgets('B36: with short names the picture does not make the card '
      'higher than its least height', (tester) async {
    final app = await _open(tester, name: 'Shakshuka');
    await app.start(tester);

    expect(
      tester.getSize(find.byKey(ListKeys.card('sha'))).height,
      _leastHeight,
    );
    _expectPictureFillsCard(tester, 'sha');
  });
}
