import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_top_row_layout.dart';

const _closeKey = Key('close');
const _whenKey = Key('when');
const _planKey = Key('plan');

Widget _box(
  Key key,
  double width,
  double height, {
  VoidCallback? onTap,
  String? label,
}) => GestureDetector(
  key: key,
  onTap: onTap,
  behavior: HitTestBehavior.opaque,
  child: Semantics(
    label: label,
    child: SizedBox(width: width, height: height),
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required double whenWidth,
  double whenHeight = 40,
  double planHeight = 48,
  bool withPlan = true,
  bool planHidden = false,
  VoidCallback? onPlanTap,
  double width = 300,
}) => tester.pumpWidget(
  MaterialApp(
    home: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: EatTopRowLayout(
          key: const Key('row'),
          close: _box(_closeKey, 48, 48),
          when: _box(_whenKey, whenWidth, whenHeight),
          plan: withPlan
              ? _box(
                  _planKey,
                  80,
                  planHeight,
                  onTap: onPlanTap,
                  label: 'plan label',
                )
              : null,
          planHidden: planHidden,
        ),
      ),
    ),
  ),
);

Size _rowSize(WidgetTester tester) => tester.getSize(find.byKey(_rowKey));

const _rowKey = Key('row');

void main() {
  group('EatTopRowLayout', () {
    testWidgets('puts the plan button right beside the control when both '
        'fit', (tester) async {
      // 300 wide, close 48: 252 free for the control and plan.
      await _pump(tester, whenWidth: 100);

      final when = tester.getRect(find.byKey(_whenKey));
      final plan = tester.getRect(find.byKey(_planKey));
      expect(plan.right, closeTo(300, 0.5), reason: 'plan at the right edge');
      expect(when.right, lessThanOrEqualTo(plan.left));
      expect(plan.center.dy, closeTo(when.center.dy, 0.5), reason: 'one row');
      expect(_rowSize(tester).height, 48);
    });

    testWidgets('puts the plan button right-aligned under the control when '
        'it does not fit', (tester) async {
      // 200 + 80 does not fit into 252.
      await _pump(tester, whenWidth: 200);

      final when = tester.getRect(find.byKey(_whenKey));
      final plan = tester.getRect(find.byKey(_planKey));
      expect(plan.top, greaterThanOrEqualTo(when.bottom - 0.5));
      expect(plan.right, closeTo(300, 0.5));
      expect(when.right, closeTo(300, 0.5));
      expect(_rowSize(tester).height, 96, reason: 'first row plus plan');
    });

    testWidgets('centers the close button on the first row, not on both '
        'rows', (tester) async {
      await _pump(tester, whenWidth: 200, whenHeight: 40);

      final close = tester.getRect(find.byKey(_closeKey));
      final when = tester.getRect(find.byKey(_whenKey));
      // The first row is as high as the close button (48).
      expect(close.top, closeTo(0, 0.5));
      expect(close.center.dy, closeTo(24, 0.5));
      expect(when.center.dy, closeTo(24, 0.5));
    });

    testWidgets('a hidden plan keeps the height of the row it takes', (
      tester,
    ) async {
      await _pump(tester, whenWidth: 200);
      final shown = _rowSize(tester).height;
      final whenShown = tester.getRect(find.byKey(_whenKey));

      await _pump(tester, whenWidth: 200, planHidden: true);

      expect(_rowSize(tester).height, shown);
      expect(tester.getRect(find.byKey(_whenKey)), whenShown);
    });

    testWidgets('a hidden plan beside the control keeps the row height', (
      tester,
    ) async {
      // The plan (70 high) is taller than the close button (48) and the
      // 30 high control, so only the hidden plan can set the row height.
      await _pump(
        tester,
        whenWidth: 100,
        whenHeight: 30,
        planHeight: 70,
        withPlan: false,
      );
      expect(_rowSize(tester).height, 48);
      await _pump(
        tester,
        whenWidth: 100,
        whenHeight: 30,
        planHeight: 70,
        planHidden: true,
      );

      expect(_rowSize(tester).height, 70);
    });

    testWidgets('without a plan the row is as high as the first row', (
      tester,
    ) async {
      await _pump(tester, whenWidth: 200, withPlan: false);

      expect(_rowSize(tester).height, 48);
      expect(find.byKey(_planKey), findsNothing);
    });

    testWidgets('a hidden plan is not shown, not tapped, and not read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await _pump(
        tester,
        whenWidth: 200,
        planHidden: true,
        onPlanTap: () => taps++,
      );

      expect(find.byKey(_planKey), findsNothing);
      await tester.tapAt(const Offset(250, 70));
      expect(taps, 0);
      expect(find.bySemanticsLabel('plan label'), findsNothing);
      handle.dispose();
    });

    testWidgets('a shown plan can be tapped', (tester) async {
      var taps = 0;
      await _pump(tester, whenWidth: 200, onPlanTap: () => taps++);

      await tester.tap(find.byKey(_planKey));

      expect(taps, 1);
    });
  });
}
