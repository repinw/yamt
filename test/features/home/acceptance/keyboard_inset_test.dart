import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('with the keyboard open the bar sits right above the keyboard', (
    tester,
  ) async {
    await pumpHomeShell(tester);
    final height = tester.view.physicalSize.height;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await settle(tester);

    final button = tester.getRect(find.byKey(HomeBottomNavBar.actionKey));
    expect(button.bottom, lessThanOrEqualTo(height - 300));
    expect(
      button.bottom,
      greaterThan(height - 300 - 60),
      reason: 'the bar follows the keyboard, it does not float far above it',
    );
  });
}
