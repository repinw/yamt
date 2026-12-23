import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/home_header_tool.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

void main() {
  testWidgets('K53: the cart icon in the Vorrat shows the open count', (
    tester,
  ) async {
    final repository = FakeShoppingListRepository(
      initialItems: [
        for (var i = 1; i <= 6; i++) entry('Offen $i'),
        // Ticked entries stand under "Zuletzt verwendet" and do not count.
        for (var i = 1; i <= 3; i++) entry('Zuletzt $i', isDone: true),
      ],
    );
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shoppingListRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CustomScrollView(slivers: [InventoryHomeShellTopChrome()]),
          ),
        ),
      ),
    );
    await settle(tester);

    final cart = find.byIcon(Icons.shopping_cart_rounded);
    expect(cart, findsOneWidget);
    final tool = find.ancestor(of: cart, matching: find.byType(HomeHeaderTool));
    expect(textIn(tool, '6'), findsOneWidget);
  });
}
