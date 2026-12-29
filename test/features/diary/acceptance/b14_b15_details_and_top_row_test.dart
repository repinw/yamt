// B14 and B15 of lib/features/diary/CRITERIA.md (#1061): how the opened list
// of the budget card looks, and that its top row stays one line at large
// text. Whether a training day is understood at first glance is "Phone only".
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_view_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/non_linear_text_scaler.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// Thursday of the run, today in every test here. Tuesday is a pause day;
/// Monday, Thursday and Saturday are training days.
final DateTime _today = runDay(3);

DiaryAcceptanceHarness _account() => DiaryAcceptanceHarness(
  now: morningOf(_today),
  eaten: {_today: 1198},
  pauseDays: {runDay(1)},
  trainingDays: {runDay(0), _today, runDay(5)},
);

Finder _day(int offset) => find.byKey(DiaryBudgetCardKeys.weekDay(offset));

/// The circles of the day [offset], the outer one first.
List<BoxDecoration> _circles(WidgetTester tester, int offset) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _day(offset), matching: find.byType(DecoratedBox)),
  ))
    box.decoration as BoxDecoration,
];

Color _ring(BoxDecoration circle) => (circle.border! as Border).top.color;

final Finder _word = find.byKey(
  DiaryBudgetCardKeys.dayTypeWord(DiaryDayType.training),
);
final Finder _training = find.byKey(
  DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training),
);

Finder _segment({required bool eaten}) =>
    find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: eaten));

/// Shows the diary on a phone [width] wide.
Future<void> _onPhone(WidgetTester tester, double width) async {
  await _account().pumpDiary(tester);
  tester.view.physicalSize = Size(width * 2.5, 4000);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('B14', () {
    testWidgets('B14: the ledger and the days stand on the card without a '
        'box, "Alle Tage" at the right under the numbers', (tester) async {
      await _account().pumpDiary(tester);
      await toggleDetails(tester);

      for (final key in [
        DiaryBudgetCardKeys.ledger,
        DiaryBudgetCardKeys.weekStrip,
      ]) {
        final part = find.byKey(key);
        final size = tester.getSize(part);
        final boxes = find.descendant(
          of: part,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color != null,
          ),
          matchRoot: true,
        );
        for (final box in boxes.evaluate()) {
          expect(
            box.size!.width,
            lessThan(size.width / 2),
            reason: 'no filled box around $key',
          );
        }
      }
      final ledger = globalRect(tester, find.byKey(DiaryBudgetCardKeys.ledger));
      final link = globalRect(tester, find.text('Alle Tage'));
      final left = globalRect(
        tester,
        find
            .descendant(
              of: find.byKey(DiaryBudgetCardKeys.ledger),
              matching: find.byType(Text),
            )
            .at(1),
      );
      expect(link.right, closeTo(left.right, 1));
      expect(link.top, greaterThan(left.bottom));
      expect(link.center.dx, greaterThan(ledger.center.dx));
    });

    testWidgets('B14: each day is one circle with its name inside; a pause '
        'day shows the pause sign instead', (tester) async {
      await _account().pumpDiary(tester);
      await toggleDetails(tester);

      const names = ['Mo', null, 'Mi', 'Do', 'Fr', 'Sa', 'So'];
      for (final (offset, name) in names.indexed) {
        final sign = find.descendant(
          of: _day(offset),
          matching: find.byIcon(Icons.pause_rounded),
        );
        expect(_circles(tester, offset).single.shape, BoxShape.circle);
        if (name == null) {
          expect(sign, findsOneWidget);
          expect(
            find.descendant(of: _day(offset), matching: find.byType(Text)),
            findsNothing,
          );
        } else {
          expect(sign, findsNothing);
          expect(textUnder(tester, _day(offset)), name);
        }
      }
    });

    testWidgets('B14: a training day until today is filled, a coming one has '
        'a dark outline, the shown day the accent ring', (tester) async {
      await _account().pumpDiary(tester);
      await toggleDetails(tester);

      final past = _circles(tester, 0).single;
      final today = _circles(tester, 3).single;
      final normal = _circles(tester, 4).single;
      final coming = _circles(tester, 5).single;
      final dark = past.color;
      expect(dark, isNotNull);
      expect(today.color, dark);
      expect(normal.color, isNull);
      expect(coming.color, isNull);
      expect(_ring(coming), dark);
      expect(_ring(normal), isNot(dark));
      final accent = _ring(today);
      expect(accent, isNot(dark));
      expect(accent, isNot(_ring(normal)));

      // Saturday shown: the accent ring, and inside it the dark outline.
      await nextDay(tester, times: 2);

      final shown = _circles(tester, 5);
      expect(shown.map(_ring), [accent, dark]);
      expect(_ring(_circles(tester, 3).single), dark);
    });

    testWidgets('B14: at text size 2 the circles are larger than at 1 and '
        'do not touch', (tester) async {
      await _onPhone(tester, 411);
      await toggleDetails(tester);
      Rect circle(int offset) => globalRect(
        tester,
        find.descendant(of: _day(offset), matching: find.byType(DecoratedBox)),
      );
      final normal = circle(4).width;

      setTextScale(tester, 2);
      await settle(tester);

      expect(circle(4).width, greaterThan(normal));
      expect(circle(4).height, closeTo(circle(4).width, 0.5));
      expect(circle(4).right, lessThanOrEqualTo(circle(5).left));
    });
  });

  group('B15', () {
    testWidgets('B15: at normal text size "Training" shows on a 411 wide '
        'phone, on a 360 wide one only its icon', (tester) async {
      await _onPhone(tester, 411);
      expect(_word, findsOneWidget);

      tester.view.physicalSize = const Size(360 * 2.5, 4000);
      await settle(tester);
      expect(_word, findsNothing);
      expect(
        find.descendant(of: _training, matching: find.byType(Icon)),
        findsOneWidget,
      );
    });

    testWidgets('B15: one row at every text size: the word goes first, then '
        'the names of the switch shrink and stay whole', (tester) async {
      await _onPhone(tester, 411);
      var wordGone = false;
      var shrunk = false;
      for (final scale in [1.0, 1.1, 1.2, 1.3, 1.5, 1.8, 2.0, 2.5]) {
        setTextScale(tester, scale);
        await settle(tester);

        wordGone |= _word.evaluate().isEmpty;
        final names = [
          for (final eaten in [false, true])
            tester.renderObject<RenderParagraph>(
              find.descendant(
                of: _segment(eaten: eaten),
                matching: find.byType(RichText),
              ),
            ),
        ];
        if (names.last.textScaler.scale(1) < scale - 0.001) {
          shrunk = true;
          expect(wordGone, isTrue, reason: 'the word goes first');
        }
        for (final name in names) {
          expect(name.didExceedMaxLines, isFalse, reason: 'size $scale');
          expect(
            name.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(name.size.width + 0.5),
            reason: 'the name is whole at size $scale',
          );
        }
        final left = globalRect(tester, _segment(eaten: false));
        final eaten = globalRect(tester, _segment(eaten: true));
        final button = globalRect(tester, _training);
        expect(button.center.dy, closeTo(left.center.dy, 1));
        expect(eaten.right, lessThanOrEqualTo(button.left + 0.5));
        final pause = find.byKey(
          DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.pause),
        );
        expect(
          button.right,
          lessThanOrEqualTo(globalRect(tester, pause).left + 0.5),
        );
        expect(
          globalRect(
            tester,
            find.descendant(of: pause, matching: find.byType(DecoratedBox)),
          ).right,
          closeTo(
            globalRect(tester, find.byKey(DiaryBudgetCardKeys.card)).right -
                AppBudgetCard.padding,
            1,
          ),
          reason: 'the pause button ends the row at size $scale',
        );
      }
      expect(wordGone, isTrue);
      expect(shrunk, isTrue);
    });

    testWidgets('B15: the names stay whole where the phone scales small text '
        'more than large text (Android 14 and later)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const NonLinearTextScaler()),
            child: app!,
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: DiaryBudgetViewSwitch(
                  showEaten: false,
                  onSelect: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      for (final eaten in [false, true]) {
        final name = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: _segment(eaten: eaten),
            matching: find.byType(RichText),
          ),
        );
        expect(
          name.textScaler,
          isNot(const NonLinearTextScaler()),
          reason: 'the setup: the names have to shrink',
        );
        expect(
          name.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(name.size.width + 0.5),
          reason: 'the name is whole',
        );
      }
    });
  });
}
