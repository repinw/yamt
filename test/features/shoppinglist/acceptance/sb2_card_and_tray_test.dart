// SB2 of lib/core/widgets/CRITERIA.md (#1021): the snack bar on the shopping
// list, whose tray is a list and not a button.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_shop_foot.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../home/acceptance/bar_geometry.dart' show expectOneSurface;
import 'acceptance_harness.dart';
import 'tray_harness.dart';

final Finder _card = find.byType(AppSnackBarCard);

Future<void> _show(WidgetTester tester) async {
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
      .showAppSnackBar('Milch entfernt', onUndo: () async => true);
  await tester.pump();
  for (var i = 0; i < 6; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('SB2: over the tray the card leaves the input free', (
    tester,
  ) async {
    await pumpTrayPage(tester);
    await _show(tester);

    final card = tester.getRect(_card);
    expect(card.bottom, greaterThan(844 - 60), reason: 'at the bottom');
    expect(
      card.overlaps(tester.getRect(keyed('shopping_list_tray_input'))),
      isFalse,
    );
  });

  testWidgets('SB2: with the keyboard open the card docks to the tray', (
    tester,
  ) async {
    await pumpTrayPage(tester);
    await openTrayKeyboard(tester);
    await _show(tester);

    final card = tester.getRect(_card);
    expect(
      card.bottom,
      moreOrLessEquals(trayTop(tester) + AppSizes.snackBarOverlap),
    );
    expect(
      card.overlaps(tester.getRect(keyed('shopping_list_tray_input'))),
      isFalse,
    );
    await expectOneSurface(tester, keyed('shopping_list_tray'));
  });

  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('SB2: $label, the card and the foot "Im Laden" are one '
        'surface', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            bottomNavigationBar: ShoppingShopFoot(
              last: null,
              onTakeBack: () {},
              onAdd: () {},
            ),
          ),
        ),
      );
      await _show(tester);

      await expectOneSurface(tester, keyed('shopping_list_shop_foot'));
    });
  }
}
