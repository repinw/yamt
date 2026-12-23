// K53 (inventory K59, K46): the day and meal control beside the close button,
// at 384 dp and text size 2.0, and the plan button that cannot be tapped.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_top_row_layout.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _closeKey = Key('close');
const _whenKey = Key('when');
const _rowKey = Key('row');

Widget _box(Key key, double width, double height) =>
    SizedBox(key: key, width: width, height: height);

Widget _app(Widget child, {double textScale = 1, double width = 384}) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

Widget _row({
  required double whenWidth,
  required bool whenAtStart,
  bool planEnabled = true,
}) => EatTopRowLayout(
  key: _rowKey,
  whenAtStart: whenAtStart,
  close: _box(_closeKey, 48, 48),
  when: _box(_whenKey, whenWidth, 40),
  plan: EatPagePlanButton(
    enabled: planEnabled,
    onPlan: () {},
    onPlanDays: () {},
  ),
);

void main() {
  group('EatTopRowLayout(whenAtStart: true) at 384 dp', () {
    testWidgets('the control stands right beside the close button, the plan '
        'button at the right edge, in one row', (tester) async {
      await tester.pumpWidget(_app(_row(whenWidth: 120, whenAtStart: true)));

      final close = tester.getRect(find.byKey(_closeKey));
      final when = tester.getRect(find.byKey(_whenKey));
      final plan = tester.getRect(find.byKey(EatPagePlanButton.planKey));
      final arrow = tester.getRect(find.byKey(EatPagePlanButton.planDaysKey));
      expect(when.left, closeTo(close.right, 0.5), reason: 'beside close');
      expect(arrow.right, closeTo(384, 0.5), reason: 'plan at the right edge');
      expect(when.right, lessThanOrEqualTo(plan.left));
      expect(plan.center.dy, closeTo(when.center.dy, 4), reason: 'one row');
    });

    testWidgets('a wide control keeps its place at the start, the plan '
        'button goes right-aligned below, nothing is cut', (tester) async {
      await tester.pumpWidget(_app(_row(whenWidth: 250, whenAtStart: true)));

      final close = tester.getRect(find.byKey(_closeKey));
      final when = tester.getRect(find.byKey(_whenKey));
      final arrow = tester.getRect(find.byKey(EatPagePlanButton.planDaysKey));
      final plan = tester.getRect(find.byKey(EatPagePlanButton.planKey));
      expect(when.left, closeTo(close.right, 0.5), reason: 'still at start');
      expect(
        plan.top,
        greaterThanOrEqualTo(when.bottom - 0.5),
        reason: 'below',
      );
      expect(arrow.right, closeTo(384, 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('text size 2.0: the control at the start, the plan button '
        'whole inside the row, no exception', (tester) async {
      await tester.pumpWidget(
        _app(_row(whenWidth: 200, whenAtStart: true), textScale: 2),
      );

      final close = tester.getRect(find.byKey(_closeKey));
      final when = tester.getRect(find.byKey(_whenKey));
      final plan = tester.getRect(find.byKey(EatPagePlanButton.planKey));
      final arrow = tester.getRect(find.byKey(EatPagePlanButton.planDaysKey));
      final row = tester.getRect(find.byKey(_rowKey));
      expect(when.left, closeTo(close.right, 0.5));
      expect(plan.left, greaterThanOrEqualTo(row.left));
      expect(arrow.right, lessThanOrEqualTo(row.right + 0.5));
      expect(find.text('Planen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without whenAtStart the control stands before the plan '
        'button, not at the close button', (tester) async {
      await tester.pumpWidget(_app(_row(whenWidth: 120, whenAtStart: false)));

      final close = tester.getRect(find.byKey(_closeKey));
      final when = tester.getRect(find.byKey(_whenKey));
      final plan = tester.getRect(find.byKey(EatPagePlanButton.planKey));
      expect(when.left, greaterThan(close.right + 1));
      expect(when.right, lessThanOrEqualTo(plan.left));
    });
  });

  group('EatPagePlanButton(enabled: false)', () {
    testWidgets('both parts cannot be tapped and still show', (tester) async {
      var planned = 0;
      var plannedDays = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: EatPagePlanButton(
              enabled: false,
              onPlan: () => planned++,
              onPlanDays: () => plannedDays++,
            ),
          ),
        ),
      );

      expect(find.text('Planen'), findsOneWidget);
      await tester.tap(find.byKey(EatPagePlanButton.planKey));
      await tester.tap(find.byKey(EatPagePlanButton.planDaysKey));
      await tester.pump();

      expect((planned, plannedDays), (0, 0));
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(EatPagePlanButton.planKey))
            .enabled,
        isFalse,
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(EatPagePlanButton.planDaysKey))
            .onPressed,
        isNull,
      );
    });

    testWidgets('enabled (the default) still taps', (tester) async {
      var planned = 0;
      await tester.pumpWidget(
        _app(Center(child: EatPagePlanButton(onPlan: () => planned++))),
      );
      await tester.tap(find.byKey(EatPagePlanButton.planKey));
      expect(planned, 1);
    });
  });
}
