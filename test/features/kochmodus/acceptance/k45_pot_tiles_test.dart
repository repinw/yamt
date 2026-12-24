import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/kitchen_utensil_tile.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K45: the pots of "Worin kochst du?" stand as the tiles of package 3
// (`KitchenUtensilTile` with `selected`), two in a row at every text size; a
// chosen pot shows a ring and a check mark in the accent colour, and a screen
// reader reads it as chosen.
const _names = [
  'Große Pfanne',
  'Großer Topf',
  'Großer Plastikbehälter',
  'Weiße Schüssel',
];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(WidgetTester tester, {double? textScale}) async {
    await openFreshCooking(tester, harness, width: 411, textScale: textScale);
    await tapPlace(tester, harness, 'Utensilien');
  }

  Finder tile(String name) => find.ancestor(
    of: find.text(name),
    matching: find.byType(KitchenUtensilTile),
  );

  Future<void> choose(WidgetTester tester, String name) async {
    await tester.ensureVisible(find.text(name));
    await harness.idle(tester);
    await tester.tap(find.text(name));
    await harness.idle(tester);
  }

  Color accent(WidgetTester tester) =>
      FoodLabelColors.of(tester.element(find.byType(KochmodusPotsStep))).accent;

  Rect square(WidgetTester tester, String name) => tester.getRect(
    find.descendant(
      of: tile(name),
      matching: find.byKey(KitchenUtensilTile.squareKey),
    ),
  );

  // A ring: a box with a border in the accent colour, as big as the square.
  Finder ring(WidgetTester tester, String name) => find.descendant(
    of: tile(name),
    matching: find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.border?.top.color == accent(tester) &&
          (decoration.border?.top.width ?? 0) > 0;
    }),
  );

  Finder check(String name) => find.descendant(
    of: tile(name),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Icon &&
          [
            Icons.check_circle_rounded,
            Icons.check_circle,
            Icons.check_rounded,
            Icons.check,
          ].contains(widget.icon),
    ),
  );

  void expectChosen(WidgetTester tester, String name) {
    expect(ring(tester, name), findsOneWidget, reason: '$name: a ring');
    expect(check(name), findsOneWidget, reason: '$name: a check mark');
    final box = square(tester, name);
    final ringRect = tester.getRect(ring(tester, name));
    expect(ringRect.width, closeTo(box.width, 1.5), reason: 'ring on square');
    expect(ringRect.height, closeTo(box.height, 1.5));
    final mark = tester.getCenter(check(name));
    expect(box.contains(mark), isTrue, reason: 'the check mark is on it');
    expect(mark.dx, greaterThan(box.center.dx), reason: 'right');
    expect(mark.dy, lessThan(box.center.dy), reason: 'top');
    expect(
      tester.widget<Icon>(check(name)).color,
      accent(tester),
      reason: 'the check mark in the accent colour',
    );
  }

  void expectNotChosen(WidgetTester tester, String name) {
    expect(ring(tester, name), findsNothing, reason: '$name: no ring');
    expect(check(name), findsNothing, reason: '$name: no check mark');
  }

  Tristate semantic(WidgetTester tester, String name) => tester
      .getSemantics(tile(name))
      .getSemanticsData()
      .flagsCollection
      .isSelected;

  testWidgets('K45: "Große Pfanne" chosen: a ring and a check mark, read as '
      'chosen', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await open(tester);
      await choose(tester, 'Große Pfanne');

      expectChosen(tester, 'Große Pfanne');
      expect(semantic(tester, 'Große Pfanne'), Tristate.isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('K45: "Großer Topf" (no photo) chosen: a ring around the '
      'square and a check mark, read as chosen', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await open(tester);
      await choose(tester, 'Großer Topf');

      expectChosen(tester, 'Großer Topf');
      expect(semantic(tester, 'Großer Topf'), Tristate.isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('K45: "Weiße Schüssel" not chosen: no ring, no check mark, '
      'read as not chosen', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await open(tester);
      await choose(tester, 'Große Pfanne');

      expectNotChosen(tester, 'Weiße Schüssel');
      expect(semantic(tester, 'Weiße Schüssel'), Tristate.isFalse);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('K45: before anything is chosen no tile shows a ring or a '
      'check mark', (tester) async {
    await open(tester);

    for (final name in _names) {
      expectNotChosen(tester, name);
    }
  });

  testWidgets('K45: two chosen pots both show ring and check mark at once', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, 'Große Pfanne');
    await choose(tester, 'Großer Topf');

    expectChosen(tester, 'Große Pfanne');
    expectChosen(tester, 'Großer Topf');
    expectNotChosen(tester, 'Weiße Schüssel');
    expectNotChosen(tester, 'Großer Plastikbehälter');
  });

  testWidgets('K45: un-choosing takes ring and check mark away', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, 'Große Pfanne');
    await choose(tester, 'Große Pfanne');

    expectNotChosen(tester, 'Große Pfanne');
  });

  testWidgets('K45: choosing or un-choosing moves no tile and changes no '
      'size', (tester) async {
    await open(tester);
    Map<String, Rect> rects() => {
      for (final name in _names) name: tester.getRect(tile(name)),
    };
    final before = rects();
    final textBefore = {
      for (final name in _names) name: tester.getRect(find.text(name)),
    };

    await choose(tester, 'Großer Topf');
    await choose(tester, 'Weiße Schüssel');
    final chosen = rects();
    await choose(tester, 'Großer Topf');
    final unchosen = rects();

    for (final name in _names) {
      expect(chosen[name], before[name], reason: '$name after choosing');
      expect(unchosen[name], before[name], reason: '$name after un-choosing');
      expect(
        tester.getRect(find.text(name)),
        textBefore[name],
        reason: '$name: the name stays',
      );
    }
  });

  for (final scale in <double?>[null, 1.5, 2.0]) {
    final label = scale == null ? 'normal' : 'text size $scale';

    group('K45 ($label)', () {
      testWidgets('K45: the tiles stand two in a row', (tester) async {
        await open(tester, textScale: scale);

        final rects = [for (final name in _names) tester.getRect(tile(name))];
        final columns = {for (final rect in rects) rect.left.round()};
        expect(columns, hasLength(2), reason: 'two columns');
        final rows = {for (final rect in rects) rect.top.round()};
        expect(rows, hasLength(2), reason: 'four tiles in two rows');
      });

      testWidgets('K45: all names have one text size and each shows whole, '
          'broken only between words, also "Großer Plastikbehälter"', (
        tester,
      ) async {
        await open(tester, textScale: scale);

        double sizeOf(String name) {
          final text = tester.widget<Text>(find.text(name));
          final style = text.style!;
          final scaler =
              text.textScaler ??
              MediaQuery.textScalerOf(tester.element(find.text(name)));
          return scaler.scale(style.fontSize!);
        }

        final sizes = {for (final name in _names) name: sizeOf(name)};
        for (final name in _names) {
          expect(
            sizes[name],
            closeTo(sizes[_names.first]!, 0.01),
            reason: '$name: the size of all names',
          );
        }

        for (final name in _names) {
          final finder = find.text(name);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: finder, matching: find.byType(RichText)).first,
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$name: whole');
          final width = tester.getRect(finder).width;
          for (final word in name.split(' ')) {
            final painter = TextPainter(
              text: TextSpan(text: word, style: paragraph.text.style),
              textDirection: TextDirection.ltr,
              textScaler: paragraph.textScaler,
            )..layout();
            expect(
              painter.width,
              lessThanOrEqualTo(width + 0.5),
              reason: '"$word" of "$name" is not broken inside the word',
            );
          }
        }
      });
    });
  }

  testWidgets('K45: "Ohne Topf" and the add tile stand below the tiles', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(find.byKey(KochmodusPotsStep.addKey));
    await harness.idle(tester);
    final lowestNow = [
      for (final name in _names) tester.getRect(tile(name)).bottom,
    ].reduce((a, b) => a > b ? a : b);
    for (final text in ['Ohne Topf', 'Topf oder Pfanne hinzufügen']) {
      expect(
        tester.getRect(find.text(text)).top,
        greaterThanOrEqualTo(lowestNow - 1),
        reason: '"$text" stands below the tiles',
      );
    }
  });
}
