// KA10 to KA12 of lib/features/diary/CRITERIA.md: loading, failing, screen
// reader, narrow phone and large text.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_calendar_month_provider.dart';
import 'package:yamt/features/diary/domain/diary_calendar_bounds.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_headline.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_cell.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_overview_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_overview_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'calendar_harness.dart';

/// Makes only the read of the calendar's month answer with [answer]: the
/// section of 27 November is read by no other part of the diary.
void _answerMonthWith(
  DiaryAcceptanceHarness account,
  Future<List<CalorieEntry>> Function(List<CalorieEntry> entries) answer,
) {
  account.log.onReadEntriesInRange = (start, end) {
    final entries = [
      for (final entry in account.log.entries)
        if (!entry.loggedAt.isBefore(start) && entry.loggedAt.isBefore(end))
          entry,
    ];
    return start == DateTime(2026, 11, 27) && end == december(14)
        ? answer(entries)
        : Future.value(entries);
  };
}

/// The calendar alone on a phone 360 wide, so every overflow is its own.
Future<void> _pumpSheet(
  WidgetTester tester, {
  required ThemeData theme,
  required double scale,
}) async {
  tester.view
    ..devicePixelRatio = 2.5
    ..physicalSize = const Size(360 * 2.5, 700 * 2.5);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: calendarAccount().overrides());
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: theme,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDiaryCalendarOverviewSheet(
                context: context,
                selectedDay: december(14),
                today: december(14),
                bounds: DiaryCalendarBounds.resolve(
                  today: december(14),
                  planStartDay: DateTime(2026, 11, 27),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await settle(tester);
}

void main() {
  group('KA10', () {
    testWidgets('KA10: while the month loads, no line shows and a day can be '
        'tapped', (tester) async {
      final account = calendarAccount();
      final gate = Completer<void>();
      _answerMonthWith(account, (entries) async {
        await gate.future;
        return entries;
      });
      await account.pumpDiary(tester);
      await openCalendar(tester);

      final semantics = tester.ensureSemantics();
      final lead = find.byKey(DiaryCalendarHeadlineKeys.lead);
      final hidden = tester.widget<Visibility>(
        find.ancestor(of: lead, matching: find.byType(Visibility)).first,
      );
      expect(hidden.visible, isFalse);
      expect(find.semantics.byLabel(RegExp('gezählt|im Ziel')), findsNothing);
      semantics.dispose();
      final top = tester.getTopLeft(
        find.byKey(DiaryCalendarOverviewKeys.pageView),
      );

      gate.complete();
      await settle(tester);
      expect(leadText(tester), '6 von 10 Tagen');
      expect(
        tester.getTopLeft(find.byKey(DiaryCalendarOverviewKeys.pageView)),
        top,
      );
    });

    testWidgets('KA10: a day opens while the month loads', (tester) async {
      final account = calendarAccount();
      final gate = Completer<void>();
      _answerMonthWith(account, (entries) async {
        await gate.future;
        return entries;
      });
      await account.pumpDiary(tester);
      await openCalendar(tester);
      await tester.tap(find.byKey(DiaryCalendarMonthCellKeys.day(december(9))));
      await settle(tester);

      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsNothing);
      expect(
        textUnder(tester, find.byKey(DiaryDayNavigatorKeys.label)),
        contains('9. Dez'),
      );
      gate.complete();
      await settle(tester);
    });

    testWidgets('KA10: while the next month loads, the line of the month '
        'before is gone', (tester) async {
      final account = calendarAccount();
      await account.pumpDiary(tester);
      await openCalendar(tester);
      expect(leadText(tester), '6 von 10 Tagen');

      final gate = Completer<void>();
      account.log.onReadEntriesInRange = (_, _) async {
        await gate.future;
        return const [];
      };
      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
      await settle(tester);
      final lead = find.byKey(DiaryCalendarHeadlineKeys.lead);
      expect(
        tester
            .widget<Visibility>(
              find.ancestor(of: lead, matching: find.byType(Visibility)).first,
            )
            .visible,
        isFalse,
      );
      expect(find.textContaining('von 10'), findsNothing);
      gate.complete();
      await settle(tester);
      expect(leadText(tester), 'Noch kein Tag gezählt');
    });

    testWidgets('KA10: a failed month says so, loads again on a tap, and its '
        'days open', (tester) async {
      final account = calendarAccount();
      var fails = true;
      _answerMonthWith(
        account,
        (entries) =>
            fails ? Future.error(StateError('offline')) : Future.value(entries),
      );
      await account.pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), 'Wir konnten die Tage nicht laden.');
      expect(find.textContaining('von'), findsNothing);
      expect(find.text('Erneut versuchen'), findsOneWidget);

      fails = false;
      await tester.tap(find.byKey(DiaryCalendarHeadlineKeys.retry));
      await settle(tester);
      expect(leadText(tester), '6 von 10 Tagen');

      fails = true;
      account.container.invalidate(diaryCalendarMonthProvider(december(1)));
      await settle(tester);
      expect(leadText(tester), 'Wir konnten die Tage nicht laden.');
      expect(decembersWith(DiaryCalendarMonthCellKeys.gold), isEmpty);
      expect(decembersWith(DiaryCalendarMonthCellKeys.sign), isEmpty);
      await tester.tap(find.byKey(DiaryCalendarMonthCellKeys.day(december(9))));
      await settle(tester);
      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsNothing);
    });
  });

  testWidgets('KA11: the screen reader hears the date and the signs', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await calendarAccount().pumpDiary(tester);
    await openCalendar(tester);

    String label(int day) => tester
        .getSemantics(find.byKey(DiaryCalendarMonthCellKeys.day(december(day))))
        .label;
    expect(label(11), 'Freitag, 11. Dezember, im Ziel, Trainingstag');
    expect(label(10), 'Donnerstag, 10. Dezember, Plan offen');
    expect(label(12), 'Samstag, 12. Dezember, Pausentag');
    expect(label(14), 'Montag, 14. Dezember, Heute, Trainingstag');
    expect(label(15), 'Dienstag, 15. Dezember, geplant');
    expect(label(3), 'Donnerstag, 3. Dezember');
    for (final key in [
      DiaryCalendarOverviewKeys.previousMonth,
      DiaryCalendarOverviewKeys.nextMonth,
      DiaryCalendarOverviewKeys.close,
    ]) {
      expect(
        tester.widget<IconButton>(find.byKey(key)).tooltip,
        isNotEmpty,
        reason: '$key',
      );
    }
    semantics.dispose();
  });

  group('KA12', () {
    setUpAll(loadRealFonts);

    for (final (mode, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('KA12: 360 wide, $mode, ${scale * 100} %: nothing '
            'overflows', (tester) async {
          await _pumpSheet(tester, theme: theme, scale: scale);
          expect(tester.takeException(), isNull);

          await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
          await settle(tester);
          expect(tester.takeException(), isNull);
          final month = tester.getRect(
            find.byKey(DiaryCalendarOverviewKeys.month),
          );
          final close = tester.getRect(
            find.byKey(DiaryCalendarOverviewKeys.close),
          );
          expect(month.overlaps(close), isFalse);
          expect(close.right, lessThanOrEqualTo(360));
          await tester.ensureVisible(find.text('Plan offen'));
          await settle(tester);
          expect(tester.getRect(find.text('Plan offen')).bottom, lessThan(700));
        });
      }
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets('KA4, KA5, KA12: at ${scale * 100} % a sign touches neither '
          'the number nor the ring', (tester) async {
        await _pumpSheet(tester, theme: AppTheme.light(), scale: scale);

        for (final day in decembers([11, 12, 14])) {
          final number = tester.renderObject<RenderBox>(
            find.descendant(
              of: find.byKey(DiaryCalendarMonthCellKeys.number(day)),
              matching: find.byType(RichText),
            ),
          );
          // Digits end on the baseline.
          final digitsEnd =
              number.localToGlobal(Offset.zero).dy +
              number.getDryBaseline(
                number.constraints,
                TextBaseline.alphabetic,
              )!;
          final sign = tester.getRect(
            find.byKey(DiaryCalendarMonthCellKeys.sign(day)),
          );
          expect(sign.top, greaterThanOrEqualTo(digitsEnd), reason: '$day');
        }
        final ring = tester.getRect(
          find.byKey(DiaryCalendarMonthCellKeys.today(december(14))),
        );
        final sign = tester.getRect(
          find.byKey(DiaryCalendarMonthCellKeys.sign(december(14))),
        );
        expect(
          sign.bottom,
          lessThanOrEqualTo(ring.bottom - AppFoodLabel.outline),
        );
      });
    }

    testWidgets('KA12: at 200 % the day numbers grow to 115 %', (tester) async {
      await _pumpSheet(tester, theme: AppTheme.light(), scale: 2);

      final number = tester.element(
        find.byKey(DiaryCalendarMonthCellKeys.number(december(7))),
      );
      expect(MediaQuery.textScalerOf(number).scale(10), moreOrLessEquals(11.5));
    });
  });
}
