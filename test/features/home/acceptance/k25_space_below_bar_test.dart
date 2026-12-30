// K25 of lib/features/home/CRITERIA.md (#1021): how much space stays free
// below the bar on every system navigation.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/home/home_page.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

void main() {
  for (final (phone, inset, above) in [
    ('gesture bar, Android', 24.0, 28.0),
    ('gesture bar, iPhone', 34.0, 38.0),
    ('three buttons', 48.0, 60.0),
    ('no system navigation', 0.0, 12.0),
  ]) {
    for (final tab in AcceptanceTab.values) {
      testWidgets('K25: $phone, ${tab.name}: the bar stands $above above the '
          'screen edge', (tester) async {
        await pumpHomeShell(tester, tab: tab, bottomInset: inset);

        final frame = frameRect(tester);
        expect(frame.bottom, 900);
        expect(frame.bottom - capsuleRect(tester).bottom, above);
        expect(frame.bottom - buttonRect(tester).bottom, above);
        expect(capsuleRect(tester).top - frame.top, 12);
      });
    }

    testWidgets('K25: $phone: the bar keeps its space when the keyboard '
        'comes up', (tester) async {
      await pumpHomeShell(tester, bottomInset: inset);
      // The system navigation shrinks as the keyboard covers it.
      for (final keyboard in [10.0, 30.0, 300.0]) {
        final left = inset > keyboard ? inset - keyboard : 0.0;
        tester.view
          ..viewInsets = FakeViewPadding(bottom: keyboard)
          ..padding = FakeViewPadding(bottom: left);
        await settle(tester);

        expect(
          900 - keyboard - left - capsuleRect(tester).bottom,
          above - inset,
          reason: 'keyboard $keyboard high',
        );
      }
    });

    testWidgets('K25: $phone: the snack bar grows out of the bar without a '
        'gap', (tester) async {
      await pumpHomeShell(tester, bottomInset: inset);
      ScaffoldMessenger.of(tester.element(find.byType(HomePage)))
          .showAppSnackBar('Banane eingetragen');
      await settle(tester);

      final card = tester.getRect(find.byType(AppSnackBarCard));
      expect(card.bottom, greaterThanOrEqualTo(frameRect(tester).top));
      expect(card.bottom, lessThan(capsuleRect(tester).top));
    });

    testWidgets('K25: $phone: the edit bar of the diary tiles stands $above '
        'above the screen edge', (tester) async {
      await pumpHomeShell(tester, bottomInset: inset);
      ProviderScope.containerOf(tester.element(find.byType(HomePage)))
          .read(diaryDashboardEditControllerProvider.notifier)
          .start();
      await settle(tester);

      final bar = tester.getRect(find.byKey(DiaryTileEditKeys.editBar));
      expect(900 - bar.bottom, above);
    });
  }
}
