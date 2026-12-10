import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_selection_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/app_font_test_utils.dart';

void main() {
  // Real glyph widths: the test font is one em wide for every character.
  setUpAll(loadAppFonts);

  testWidgets('the German selection title fits on a phone', (tester) async {
    // A common phone: 411 dp wide, with a status bar.
    tester.view.devicePixelRatio = 2.625;
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.padding = const FakeViewPadding(top: 63);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: CustomScrollView(
              slivers: [
                InventoryHomeShellTopChrome(),
                SliverFillRemaining(hasScrollBody: false, child: SizedBox()),
              ],
            ),
          ),
        ),
      ),
    );
    ProviderScope.containerOf(
        tester.element(find.byType(InventoryHomeShellTopChrome)),
      ).read(preparedMealSelectionControllerProvider.notifier)
      ..enterSelection('item-1')
      ..toggleSelection('item-2');
    await tester.pumpAndSettle();

    // The title once showed as "2 au…" next to labelled buttons (#1021).
    final title = tester.renderObject<RenderParagraph>(
      find.text('2 ausgewählt'),
    );
    expect(title.didExceedMaxLines, isFalse);
    expect(
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
      findsOneWidget,
    );
    expect(find.byTooltip('Lebensmittel kombinieren'), findsOneWidget);
  });
}
