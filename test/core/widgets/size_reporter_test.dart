import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/size_reporter.dart';

void main() {
  Widget host(double height, List<Size> reports) => Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizeReporter(
        onChanged: reports.add,
        child: SizedBox(width: 100, height: height),
      ),
    ),
  );

  testWidgets('reports once after the first layout', (tester) async {
    final reports = <Size>[];

    await tester.pumpWidget(host(50, reports));

    expect(reports, [const Size(100, 50)]);
  });

  testWidgets('does not report again for the same size', (tester) async {
    final reports = <Size>[];
    await tester.pumpWidget(host(50, reports));

    await tester.pumpWidget(host(50, reports));
    await tester.pump();

    expect(reports, [const Size(100, 50)]);
  });

  testWidgets('reports again when the size changes', (tester) async {
    final reports = <Size>[];
    await tester.pumpWidget(host(50, reports));

    await tester.pumpWidget(host(80, reports));
    await tester.pump();

    expect(reports, [const Size(100, 50), const Size(100, 80)]);
  });
}
