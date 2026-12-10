import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_actions/product_search_hub_search_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  testWidgets('each quick action has its own icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProductSearchHubSearchActions(
            onBarcodePressed: () {},
            onAiPressed: () {},
            onCreateOwnPressed: () {},
          ),
        ),
      ),
    );

    IconData? iconOf(String key) => tester
        .widget<Icon>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Icon),
          ),
        )
        .icon;

    // "KI" and "Erstellen" once both showed the note icon (#1021 atlas run).
    expect(
      iconOf('product_search_hub_search_ai_action'),
      isNot(iconOf('product_search_hub_search_create_own_action')),
    );
    // Barcode shows bars, not a QR code (phone test 2026-12-10).
    expect(
      find.descendant(
        of: find.byKey(const Key('product_search_hub_search_barcode_action')),
        matching: find.byType(BarcodeIcon),
      ),
      findsOneWidget,
    );
  });
}
