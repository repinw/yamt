import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

void main() {
  testWidgets('graphitNameOn gives w600 whatever weight the base has and '
      'keeps size and color', (tester) async {
    late TextStyle? fromLight;
    late TextStyle? fromHeavy;
    late TextStyle? fromNull;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            fromLight = context.graphitNameOn(
              const TextStyle(
                fontSize: 17,
                color: Color(0xFF123456),
                fontWeight: FontWeight.w400,
              ),
            );
            fromHeavy = context.graphitNameOn(
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
            );
            fromNull = context.graphitNameOn(null);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(fromLight?.fontWeight, FontWeight.w600);
    expect(fromLight?.fontSize, 17);
    expect(fromLight?.color, const Color(0xFF123456));
    expect(fromHeavy?.fontWeight, FontWeight.w600);
    expect(fromHeavy?.fontSize, 11);
    expect(fromNull, isNull);
  });
}
