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
import 'package:yamt/l10n/app_localizations.dart';

import '../../acceptance/entry_macro_line_harness.dart';

Future<void> _pump(
  WidgetTester tester,
  List<Widget> groups, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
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
    testWidgets('1234 g draws every digit and does not throw', (tester) async {
      await _pump(tester, [
        _group([
          eaten('big', 'Mehl', protein: 1234, carbs: 56, fat: 7),
          eaten('small', 'Ei', protein: 6, carbs: 1, fat: 5),
        ]),
      ]);

      expect(tester.takeException(), isNull);
      final big = germanLinesIn(tester, entryRow('big')).single;
      expect(big.values, [1234, 56, 7]);
      // Every digit is inside the row, not cut off at the row's edge.
      final row = tester.getRect(entryRow('big'));
      expect(big.firstNumber.rect.right, lessThanOrEqualTo(row.right));
      expect(big.thirdNumber.rect.right, lessThanOrEqualTo(row.right));
    });

    testWidgets('1234 g keeps the columns of the other rows', (tester) async {
      await _pump(tester, [
        _group([
          eaten('big', 'Mehl', protein: 1234, carbs: 56, fat: 7),
          eaten('small', 'Ei', protein: 6, carbs: 1, fat: 5),
        ]),
      ]);

      final big = germanLinesIn(tester, entryRow('big')).single;
      final small = germanLinesIn(tester, entryRow('small')).single;
      expect(
        big.secondLetter.rect.left,
        closeTo(small.secondLetter.rect.left, 0.5),
        reason: 'the K column of a 4-digit protein row stands in line',
      );
      expect(
        big.thirdLetter.rect.left,
        closeTo(small.thirdLetter.rect.left, 0.5),
        reason: 'the F column of a 4-digit protein row stands in line',
      );
    });
  });

  group('a large text scale', () {
    for (final scale in [1.5, 2.0]) {
      testWidgets('x$scale: no overflow, columns line up, text stays in row', (
        tester,
      ) async {
        final overflows = <String>[];
        final previous = FlutterError.onError;
        FlutterError.onError = (details) => overflows.add(details.toString());
        await _pump(tester, [
          _group([
            eaten('a', 'Eiweiss Sandwich', protein: 8.4, carbs: 24.1, fat: 1.6),
            eaten('b', 'Skyr', protein: 16.5, carbs: 5.6, fat: 0.2),
          ]),
        ], textScale: scale);
        FlutterError.onError = previous;

        // Only the meal heading may overflow (diary_meal_group.dart:79, not
        // part of #1015); the entry rows must not.
        expect(
          overflows.where((o) => !o.contains('diary_meal_group.dart:79')),
          isEmpty,
        );
        final a = germanLinesIn(tester, entryRow('a')).single;
        final b = germanLinesIn(tester, entryRow('b')).single;
        expect(a.values, [8, 24, 2]);
        expect(
          a.secondLetter.rect.left,
          closeTo(b.secondLetter.rect.left, 0.5),
        );
        expect(a.thirdLetter.rect.left, closeTo(b.thirdLetter.rect.left, 0.5));
        final row = tester.getRect(entryRow('a'));
        expect(a.thirdNumber.rect.right, lessThanOrEqualTo(row.right));
        expect(a.firstLetter.rect.left, greaterThanOrEqualTo(row.left));
      });
    }
  });

  // Finding: at x3 on a 400 px wide screen the main row of the entry tile
  // (diary_meal_entry_tile.dart:71) overflows by 38 px. Not yet known whether
  // the row did so before #1015; the test stays skipped until it is decided.
  testWidgets('x3.0: the entry row does not overflow', skip: true, (
    tester,
  ) async {
    await _pump(tester, [
      _group([
        eaten('a', 'Eiweiss Sandwich', protein: 8.4, carbs: 24.1, fat: 1.6),
      ]),
    ], textScale: 3);

    final row = find.descendant(of: entryRow('a'), matching: find.byType(Row));
    expect(row, findsWidgets);
    expect(tester.takeException(), isNull);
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

    testWidgets('single rows have no count label', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, [
        _group([eaten('solo', 'Ei', protein: 6, carbs: 1, fat: 5)]),
      ]);

      expect(find.bySemanticsLabel(RegExp('Eintr')), findsNothing);
      semantics.dispose();
    });
  });
}
