import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/measure_only.dart';

void main() {
  const childKey = Key('measured');

  Future<void> pump(WidgetTester tester, {VoidCallback? onTap}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: MeasureOnly(
              key: const Key('measure'),
              child: GestureDetector(
                key: childKey,
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox(
                  width: 70,
                  height: 30,
                  child: Text('Planen'),
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('is laid out with the size of its child', (tester) async {
    await pump(tester);

    expect(
      tester.getSize(find.byKey(const Key('measure'))),
      const Size(70, 30),
    );
  });

  testWidgets('is not found by widget tests', (tester) async {
    await pump(tester);

    expect(find.byKey(childKey), findsNothing);
    expect(find.text('Planen'), findsNothing);
  });

  testWidgets('is not hit, so a tap on it does nothing', (tester) async {
    var taps = 0;
    await pump(tester, onTap: () => taps++);

    await tester.tapAt(const Offset(10, 10));

    expect(taps, 0);
  });

  testWidgets('is not painted', (tester) async {
    final painter = _CountingPainter();
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: MeasureOnly(
            child: CustomPaint(painter: painter, size: const Size(70, 30)),
          ),
        ),
      ),
    );

    expect(painter.paints, 0);
  });

  testWidgets('is not read by accessibility', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(find.bySemanticsLabel('Planen'), findsNothing);
    handle.dispose();
  });
}

class _CountingPainter extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
