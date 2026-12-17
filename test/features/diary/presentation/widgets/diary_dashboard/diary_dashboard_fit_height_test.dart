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
}) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: _tileWidth,
        height: tileHeight,
        child: DiaryDashboardFitHeight(
          inset: inset,
          child: GestureDetector(
            key: _childKey,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(height: childHeight),
          ),
        ),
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
}
