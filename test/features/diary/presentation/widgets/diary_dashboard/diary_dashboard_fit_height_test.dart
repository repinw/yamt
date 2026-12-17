import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_fit_height.dart';

const _childKey = Key('child');
const _tileWidth = 300.0;

/// Pumps a [DiaryDashboardFitHeight] in a [_tileWidth] wide, [tileHeight] high
/// space around a child that is [childHeight] high at any width.
Future<void> _pump(
  WidgetTester tester, {
  required double tileHeight,
  required double childHeight,
  double inset = 0,
  VoidCallback? onTap,
}) => _pumpChild(
  tester,
  tileHeight: tileHeight,
  inset: inset,
  child: GestureDetector(
    key: _childKey,
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(height: childHeight),
  ),
);

/// Pumps a [DiaryDashboardFitHeight] around any [child] (or none).
Future<void> _pumpChild(
  WidgetTester tester, {
  required double tileHeight,
  Widget? child,
  double inset = 0,
  double tileWidth = _tileWidth,
}) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: tileWidth,
        height: tileHeight,
        child: DiaryDashboardFitHeight(inset: inset, child: child),
      ),
    ),
  ),
);

/// The child's rect on screen, scale included.
Rect _onScreen(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(find.byKey(_childKey));
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

void main() {
  testWidgets('a child taller than the space is scaled to its height and '
      'fills the full width', (tester) async {
    await _pump(tester, tileHeight: 100, childHeight: 200);

    final rect = _onScreen(tester);
    expect(rect.height, closeTo(100, 0.01));
    expect(rect.left, closeTo(0, 0.01));
    expect(rect.right, closeTo(_tileWidth, 0.01));
    // Laid out wider than the space: 300 / 0.5.
    expect(
      tester.getSize(find.byKey(_childKey)),
      const Size(_tileWidth * 2, 200),
    );
  });

  testWidgets('the inset stays unscaled on both sides', (tester) async {
    await _pump(tester, tileHeight: 100, childHeight: 200, inset: 20);

    final rect = _onScreen(tester);
    expect(rect.left, closeTo(20, 0.01));
    expect(rect.right, closeTo(_tileWidth - 20, 0.01));
    expect(rect.height, closeTo(100, 0.01));
  });

  testWidgets('a child that fits is not scaled', (tester) async {
    await _pump(tester, tileHeight: 100, childHeight: 60, inset: 20);

    final rect = _onScreen(tester);
    expect(rect.height, closeTo(60, 0.01));
    expect(rect.left, closeTo(20, 0.01));
    expect(rect.width, closeTo(_tileWidth - 40, 0.01));
    expect(
      tester.getSize(find.byKey(_childKey)),
      const Size(_tileWidth - 40, 60),
    );
  });

  testWidgets('a tap on the scaled child lands on it, also past the '
      'unscaled width', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      tileHeight: 100,
      childHeight: 200,
      inset: 20,
      onTap: () => taps += 1,
    );

    // Near the right edge on screen: far beyond the child's own layout
    // width in unscaled terms only if the transform were ignored.
    await tester.tapAt(const Offset(_tileWidth - 25, 90));
    expect(taps, 1);
    // In the inset: not on the child.
    await tester.tapAt(const Offset(10, 50));
    expect(taps, 1);
  });

  testWidgets('a child that gets taller when wider (AspectRatio) still '
      'paints inside the space', (tester) async {
    await _pumpChild(
      tester,
      tileHeight: 100,
      child: const AspectRatio(
        key: _childKey,
        aspectRatio: 1,
        child: SizedBox.expand(),
      ),
    );

    expect(tester.takeException(), isNull);
    final rect = _onScreen(tester);
    expect(rect.top, greaterThanOrEqualTo(-0.01));
    expect(rect.bottom, lessThanOrEqualTo(100.01));
    expect(
      tester.getSize(find.byType(DiaryDashboardFitHeight)).height,
      lessThanOrEqualTo(100.01),
    );
  });

  testWidgets('a scaled-down caption (FittedBox) that gets taller when '
      'wider still paints inside the space', (tester) async {
    await _pumpChild(
      tester,
      tileHeight: 20,
      inset: 10,
      child: const FittedBox(
        key: _childKey,
        child: SizedBox(width: 400, height: 40),
      ),
    );

    expect(tester.takeException(), isNull);
    final rect = _onScreen(tester);
    expect(rect.bottom, lessThanOrEqualTo(20.01));
  });

  testWidgets('a tap in the right half of the scaled child lands on the '
      'right target, not on the left one', (tester) async {
    var left = 0;
    var right = 0;
    await _pumpChild(
      tester,
      tileHeight: 100,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => left += 1,
              child: const SizedBox(height: 200),
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => right += 1,
              child: const SizedBox(height: 200),
            ),
          ),
        ],
      ),
    );

    // Screen x 250 of 300 is in the right half; unscaled it would be x 250
    // of a 600 wide layout, the left half.
    await tester.tapAt(const Offset(250, 50));
    expect((left, right), (0, 1));
    await tester.tapAt(const Offset(50, 50));
    expect((left, right), (1, 1));
  });

  testWidgets('no space at all (maxHeight 0) does not throw', (tester) async {
    await _pump(tester, tileHeight: 0, childHeight: 200);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DiaryDashboardFitHeight)).height, 0);
  });

  testWidgets('a width smaller than twice the inset does not throw', (
    tester,
  ) async {
    await _pumpChild(
      tester,
      tileHeight: 100,
      tileWidth: 30,
      inset: 20,
      child: const SizedBox(height: 200),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('without a child nothing throws and nothing is hit', (
    tester,
  ) async {
    await _pumpChild(tester, tileHeight: 100, inset: 20);

    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(50, 50));
    expect(tester.takeException(), isNull);
  });
}
