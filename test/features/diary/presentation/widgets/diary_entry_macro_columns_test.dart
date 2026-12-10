// Edge cases of the entry macro line in columns and the count badge (#1015,
// lib/features/diary/CRITERIA.md L1 ff.) that the acceptance tests leave out:
// half-up rounding, numbers of four digits, a large text scale, the frame of a
// plan and what a screen reader hears from the badge. The acceptance harness
// reads what the rows paint.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../acceptance/entry_macro_line_harness.dart';

Future<void> _pump(
  WidgetTester tester,
  List<Widget> groups, {
  double textScale = 1,
  Locale locale = const Locale('de'),
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          // The page's side padding, where the frame of a plan reaches into.
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: groups),
        ),
      ),
    ),
  );
  await tester.pump();
}

DiaryMealGroup _group(
  List<DiaryMealEntry> rows, {
  MealType type = MealType.lunch,
  List<DiaryMealEntry> planned = const [],
}) {
  return DiaryMealGroup(
    section: meal(type, entries: rows, planned: planned),
    targetKcal: 900,
    onTapEntry: (_) {},
    onTapPlan: (_) {},
  );
}

/// Checks that every digit of the number [text] under [scope] lies inside the
/// number's own paragraph box. getBoxesForSelection ignores a paint clip, so
/// the paragraph's own size is the honest limit: a number that is laid out
/// wider than its box is cut off when painted.
void _expectDigitsInOwnBox(WidgetTester tester, Finder scope, String text) {
  final matches = find
      .descendant(of: scope, matching: find.byType(RichText))
      .evaluate()
      .map((e) => e.renderObject)
      .whereType<RenderParagraph>()
      .where((p) => p.text.toPlainText() == text)
      .toList();
  expect(matches, hasLength(1), reason: 'one text "$text" in the row');
  final paragraph = matches.single;
  expect(paragraph.didExceedMaxLines, isFalse);
  final own = Offset.zero & paragraph.size;
  for (var i = 0; i < text.length; i += 1) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    );
    expect(boxes, isNotEmpty, reason: 'digit ${text[i]} is laid out');
    for (final box in boxes) {
      expect(
        box.left,
        greaterThanOrEqualTo(own.left - 0.5),
        reason: 'digit ${text[i]} starts inside its box',
      );
      expect(
        box.right,
        lessThanOrEqualTo(own.right + 0.5),
        reason: 'digit ${text[i]} ends inside its box (${paragraph.size})',
      );
    }
  }
}

/// The macro line of [row] with every rectangle mapped through the render
/// tree to screen space, so that a FittedBox scale is included.
MacroLine _globalLine(WidgetTester tester, Finder row) {
  final tokens = <Tok>[];
  for (final element
      in find.descendant(of: row, matching: find.byType(RichText)).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph) continue;
    final plain = paragraph.text.toPlainText();
    final toGlobal = paragraph.getTransformTo(null);
    for (final match in RegExp(
      r'\d+|\p{L}+',
      unicode: true,
    ).allMatches(plain)) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: match.start, extentOffset: match.end),
      );
      if (boxes.isEmpty) continue;
      Rect? rect;
      for (final box in boxes) {
        final one = MatrixUtils.transformRect(toGlobal, box.toRect());
        rect = rect == null ? one : rect.expandToInclude(one);
      }
      tokens.add(Tok(match.group(0)!, rect!, null, plain));
    }
  }
  return macroLinesIn(tokens, const ['E', 'K', 'F']).single;
}

void main() {
  group('half-up rounding of the grams', () {
    for (final (grams, shown) in [
      (0.0, 0),
      (0.4, 0),
      (0.49, 0),
      (0.5, 1),
      (1.5, 2),
      (2.5, 3),
      (8.4, 8),
      (9.5, 10),
      (99.5, 100),
      (12.51, 13),
    ]) {
      testWidgets('$grams g shows $shown', (tester) async {
        await _pump(tester, [
          _group([
            eaten('a', 'Hafer', protein: grams, carbs: grams, fat: grams),
          ]),
        ]);

        final line = germanLinesIn(tester, entryRow('a')).single;
        expect(line.values, [shown, shown, shown]);
      });
    }
  });

  group('numbers of four digits', () {
    testWidgets('1234 g draws every digit inside its own box', (tester) async {
      await _pump(tester, [
        _group([
          eaten('big', 'Mehl', protein: 1234, carbs: 56, fat: 7),
          eaten('small', 'Ei', protein: 6, carbs: 1, fat: 5),
        ]),
      ]);

      expect(tester.takeException(), isNull);
      final big = germanLinesIn(tester, entryRow('big')).single;
      expect(big.values, [1234, 56, 7]);
      _expectDigitsInOwnBox(tester, entryRow('big'), '1234');
      final row = tester.getRect(entryRow('big'));
      expect(big.thirdNumber.rect.right, lessThanOrEqualTo(row.right));
    });

    testWidgets('1234 g in the fat column draws every digit too', (
      tester,
    ) async {
      await _pump(tester, [
        _group([eaten('big', 'Öl', protein: 1, carbs: 2, fat: 1234)]),
      ]);

      expect(tester.takeException(), isNull);
      _expectDigitsInOwnBox(tester, entryRow('big'), '1234');
    });

    testWidgets('a 4-digit row shifts its later columns by the extra digit, '
        'rows up to 3 digits still line up', (tester) async {
      await _pump(tester, [
        _group([
          eaten('big', 'Mehl', protein: 1234, carbs: 56, fat: 7),
          eaten('small', 'Ei', protein: 6, carbs: 1, fat: 5),
          eaten('three', 'Brot', protein: 100, carbs: 99, fat: 10),
        ]),
      ]);

      final big = germanLinesIn(tester, entryRow('big')).single;
      final small = germanLinesIn(tester, entryRow('small')).single;
      final three = germanLinesIn(tester, entryRow('three')).single;
      expect(
        small.secondLetter.rect.left,
        closeTo(three.secondLetter.rect.left, 0.5),
      );
      expect(
        small.thirdLetter.rect.left,
        closeTo(three.thirdLetter.rect.left, 0.5),
      );
      expect(
        small.firstLetter.rect.left,
        closeTo(big.firstLetter.rect.left, 0.5),
      );
      expect(
        big.secondLetter.rect.left,
        greaterThan(small.secondLetter.rect.left),
        reason: 'the extra digit pushes the K column to the right',
      );
      expect(
        big.thirdLetter.rect.left,
        greaterThan(small.thirdLetter.rect.left),
      );
    });
  });

  group('a large text scale', () {
    final rows = [
      // kcal and amount columns differ in width between the rows.
      eaten(
        'a',
        'Eiweiss Sandwich',
        protein: 8.4,
        carbs: 24.1,
        fat: 1.6,
        kcal: 85,
      ),
      eaten('b', 'Skyr', protein: 16.5, carbs: 5.6, fat: 0.2, kcal: 500),
    ];

    Future<(MacroLine, MacroLine)> lines(
      WidgetTester tester,
      double scale,
      double width,
    ) async {
      await _pump(tester, [_group(rows)], textScale: scale, width: width);
      return (
        _globalLine(tester, entryRow('a')),
        _globalLine(tester, entryRow('b')),
      );
    }

    for (final scale in [1.5, 2.0]) {
      testWidgets('x$scale on a wide row: line fits, is clamped, columns '
          'line up', (tester) async {
        final (a13, _) = await lines(tester, 1.3, 1200);
        final (a1, _) = await lines(tester, 1, 1200);
        final (a, b) = await lines(tester, scale, 1200);

        expect(a.values, [8, 24, 2]);
        expect(b.values, [17, 6, 0]);
        // Not shrunk at 1.3: the letter is 1.3 times as wide as at 1.0.
        expect(
          a13.firstLetter.rect.width,
          closeTo(a1.firstLetter.rect.width * 1.3, 0.5),
          reason: 'the line at x1.3 is not scaled down',
        );
        // The clamp: x1.5 / x2.0 draw the same size as x1.3.
        expect(a.firstLetter.rect.size, a13.firstLetter.rect.size);
        expect(
          a.thirdNumber.rect.right - a.firstLetter.rect.left,
          closeTo(a13.thirdNumber.rect.right - a13.firstLetter.rect.left, 0.5),
        );
        expect(
          a.secondLetter.rect.left,
          closeTo(b.secondLetter.rect.left, 0.5),
          reason:
              'K column a=${a.secondLetter.rect.left} '
              'b=${b.secondLetter.rect.left}',
        );
        expect(
          a.thirdLetter.rect.left,
          closeTo(b.thirdLetter.rect.left, 0.5),
          reason:
              'F column a=${a.thirdLetter.rect.left} '
              'b=${b.thirdLetter.rect.left}',
        );
      });
    }

    testWidgets('x2.0 on 400 px: the guard shrinks without overflow or '
        'overlap', (tester) async {
      final overflows = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => overflows.add(details.toString());
      final (a, b) = await lines(tester, 2, 400);
      FlutterError.onError = previous;

      // Only the meal heading may overflow (diary_meal_group.dart:79, not
      // part of #1015); the entry rows must not.
      expect(
        overflows.where((o) => !o.contains('diary_meal_group.dart:79')),
        isEmpty,
      );
      for (final (line, id) in [(a, 'a'), (b, 'b')]) {
        final row = tester.getRect(entryRow(id));
        expect(line.firstLetter.rect.left, greaterThanOrEqualTo(row.left));
        expect(line.thirdNumber.rect.right, lessThanOrEqualTo(row.right));
        expect(
          line.firstNumber.rect.right,
          lessThanOrEqualTo(line.secondLetter.rect.left + 0.5),
          reason:
              'row $id: E number ${line.firstNumber.rect} reaches into '
              'K ${line.secondLetter.rect}',
        );
        expect(
          line.secondNumber.rect.right,
          lessThanOrEqualTo(line.thirdLetter.rect.left + 0.5),
          reason:
              'row $id: K number ${line.secondNumber.rect} reaches into '
              'F ${line.thirdLetter.rect}',
        );
      }
    });
  });

  group('the frame of a plan', () {
    testWidgets('reaches past the row and no ancestor clips it', (
      tester,
    ) async {
      await _pump(tester, [
        _group(
          [eaten('a', 'Skyr', protein: 16.5, carbs: 5.6, fat: 0.2)],
          planned: [eaten('pl', 'Nudeln', protein: 20, carbs: 60, fat: 5)],
        ),
      ]);

      final plan = plannedRow('pl');
      final row = tester.getRect(plan);
      final frame = Rect.fromLTRB(
        row.left - 8,
        row.top,
        row.right + 8,
        row.bottom,
      );
      var node = tester.renderObject(plan).parent;
      while (node != null) {
        final clips =
            node is RenderClipRect ||
            node is RenderClipRRect ||
            node is RenderClipPath ||
            node is RenderPhysicalShape ||
            node is RenderPhysicalModel ||
            node is RenderViewportBase;
        if (clips && node is RenderBox) {
          final bounds = node.localToGlobal(Offset.zero) & node.size;
          expect(
            bounds.left,
            lessThanOrEqualTo(frame.left),
            reason: '${node.runtimeType} cuts the left of the dashed frame',
          );
          expect(
            bounds.right,
            greaterThanOrEqualTo(frame.right),
            reason: '${node.runtimeType} cuts the right of the dashed frame',
          );
        }
        node = node.parent;
      }
    });

    testWidgets('the plan keeps the content place of an eaten row', (
      tester,
    ) async {
      await _pump(tester, [
        _group(
          [eaten('a', 'Skyr', protein: 16.5, carbs: 5.6, fat: 0.2)],
          planned: [eaten('pl', 'Nudeln', protein: 20, carbs: 60, fat: 5)],
        ),
      ]);

      expect(
        tester.getRect(plannedRow('pl')).left,
        closeTo(tester.getRect(entryRow('a')).left, 0.5),
      );
      expect(
        tester.getRect(plannedRow('pl')).right,
        closeTo(tester.getRect(entryRow('a')).right, 0.5),
      );
    });
  });

  group('the count badge for a screen reader', () {
    testWidgets('a merged row says its count once, as words', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, [
        _group([
          for (final id in ['x1', 'x2', 'x3'])
            eaten(id, 'Hafer', protein: 2, carbs: 12, fat: 1, amount: 20),
          eaten('solo', 'Ei', protein: 6, carbs: 1, fat: 5),
        ]),
      ]);

      expect(find.bySemanticsLabel(RegExp('3 Einträge')), findsOneWidget);
      // The digit on the badge is not read a second time.
      expect(find.bySemanticsLabel(RegExp(r'^3$')), findsNothing);
      semantics.dispose();
    });

    testWidgets('the badge is found by its key, once per merged row', (
      tester,
    ) async {
      await _pump(tester, [
        _group([
          for (final id in ['x1', 'x2'])
            eaten(id, 'Hafer', protein: 2, carbs: 12, fat: 1, amount: 20),
          eaten('solo', 'Ei', protein: 6, carbs: 1, fat: 5),
        ]),
      ]);

      expect(
        find.descendant(
          of: entryRow('x1'),
          matching: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: entryRow('solo'),
          matching: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
        ),
        findsNothing,
      );
    });

    testWidgets('single rows have no count label', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, [
        _group([eaten('solo', 'Ei', protein: 6, carbs: 1, fat: 5)]),
      ]);

      expect(find.bySemanticsLabel(RegExp('Eintr')), findsNothing);
      semantics.dispose();
    });
  });

  group('the macro line for a screen reader', () {
    for (final (locale, sentence, digits) in [
      (
        const Locale('de'),
        'Eiweiß 8 Gramm, Kohlenhydrate 24 Gramm, Fett 2 Gramm',
        ['8', '24', '2'],
      ),
      (
        const Locale('en'),
        'Protein 8 grams, carbohydrates 24 grams, fat 2 grams',
        ['8', '24', '2'],
      ),
    ]) {
      testWidgets('${locale.languageCode}: one sentence, read once', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, [
          _group([eaten('a', 'Hafer', protein: 8.4, carbs: 24.1, fat: 1.6)]),
        ], locale: locale);

        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(sentence))),
          findsOneWidget,
        );
        // The letters and numbers of the line are not read a second time.
        for (final digit in digits) {
          expect(find.bySemanticsLabel(RegExp('^$digit\$')), findsNothing);
        }
        semantics.dispose();
      });
    }
  });
}
