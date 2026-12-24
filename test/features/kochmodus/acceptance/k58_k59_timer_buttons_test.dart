// K58 and K59 (Look): the free "Timer" of a step is filled beside "1 Min
// starten", as high and as round; in "Zutaten" it stands apart from the last
// ingredient.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Material material(WidgetTester tester, Finder button) => tester.widget(
    find.descendant(of: button, matching: find.byType(Material)),
  );

  testWidgets('K58: the free "Timer" is filled beside the time of the step, '
      'as high and as round', (tester) async {
    await openLook(tester, harness, at: 3);

    final own = find.byKey(KochmodusGuideStep.timerKey(0));
    final free = find.byKey(KochmodusGuideStep.freeTimerKey);
    expect(material(tester, free).color!.a, 1);
    expect(material(tester, free).shape, isA<RoundedRectangleBorder>());
    expect(
      (material(tester, free).shape! as RoundedRectangleBorder).borderRadius,
      (material(tester, own).shape! as RoundedRectangleBorder).borderRadius,
    );
    expect(tester.getSize(free).height, tester.getSize(own).height);
    expect(tester.getTopLeft(free).dy, tester.getTopLeft(own).dy);
    expect(tester.getTopLeft(free).dx, greaterThan(tester.getTopRight(own).dx));
  });

  testWidgets('K59: in "Zutaten" the button "Timer" does not stick to the '
      'last ingredient', (tester) async {
    await openLook(tester, harness, at: 3);
    await tapText(tester, harness, 'Zutaten');

    final last = tester.getRect(find.byKey(const ValueKey<String>('line-9')));
    final button = tester.getRect(
      find.descendant(
        of: find.byKey(KochmodusCookList.timerKey),
        matching: find.byType(Material),
      ),
    );
    expect(button.top, greaterThan(last.bottom));
  });
}
