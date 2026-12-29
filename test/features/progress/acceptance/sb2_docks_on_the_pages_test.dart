// SB2 of lib/core/widgets/CRITERIA.md (#1055) on Fortschritt and the pages
// behind its tiles: the snack bar grows out of the menu there, and out of the
// edge of the screen on a page without a bar.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_bottom_frame.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';

import 'tiles_harness.dart';

const double _height = 891;
const double _gestureBar = 24;

Future<Rect> _show(WidgetTester tester) async {
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
      .showAppSnackBar('Gewicht gespeichert', onUndo: () async => true);
  await tester.pumpAndSettle();
  return tester.getRect(find.byType(AppSnackBarCard));
}

void main() {
  testWidgets('SB2: on Fortschritt the card docks to the menu', (tester) async {
    await pumpTiles(tester);

    final card = await _show(tester);
    final menu = tester.getRect(find.byType(AppBottomFrame));
    expect(card.bottom, moreOrLessEquals(menu.top + AppSizes.snackBarOverlap));
  });

  for (final path in [
    AppRoutes.homeProgressWeight,
    AppRoutes.homeProgressTdee,
    AppRoutes.homeProgressWeek,
    AppRoutes.homeProgressBeforeAfter,
    AppRoutes.homeProgressTraining,
  ]) {
    testWidgets('SB2: on $path the card docks to the edge of the screen', (
      tester,
    ) async {
      await pumpTiles(tester);
      await openTile(tester, path);

      final card = await _show(tester);
      expect(card.bottom, _height);
      expect(
        tester.getRect(find.byKey(AppSnackBarCard.actionKey)).bottom,
        lessThan(_height - _gestureBar),
      );
    });
  }
}
