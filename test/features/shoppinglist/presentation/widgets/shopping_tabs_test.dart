import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tabs.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<List<ShoppingTab>> _pump(WidgetTester tester) async {
  final picked = <ShoppingTab>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: ShoppingTabs(
            selected: ShoppingTab.list,
            counts: const {
              ShoppingTab.list: 2,
              ShoppingTab.suggestions: 1,
              ShoppingTab.favorites: 0,
            },
            onSelected: picked.add,
            listTabKey: GlobalKey(),
          ),
        ),
      ),
    ),
  );
  return picked;
}

void main() {
  final tabs = {
    ShoppingTab.list: ShoppingListPageKeys.listTab,
    ShoppingTab.suggestions: ShoppingListPageKeys.suggestionsTab,
    ShoppingTab.favorites: ShoppingListPageKeys.favoritesTab,
  };

  for (final MapEntry(key: tab, value: key) in tabs.entries) {
    testWidgets('the slot of ${tab.name} is at least 48 px high', (
      tester,
    ) async {
      await _pump(tester);
      expect(tester.getSize(find.byKey(key)).height, greaterThanOrEqualTo(48));
    });

    testWidgets('a tap in the middle of ${tab.name} picks it once', (
      tester,
    ) async {
      final picked = await _pump(tester);
      await tester.tap(find.byKey(key));
      await tester.pump(const Duration(milliseconds: 500));
      expect(picked, [tab]);
    });

    testWidgets('a tap in the 3 px margin of ${tab.name} picks it once', (
      tester,
    ) async {
      final picked = await _pump(tester);
      final rect = tester.getRect(find.byKey(key));
      for (final y in [rect.top + 1.5, rect.bottom - 1.5]) {
        picked.clear();
        await tester.tapAt(Offset(rect.center.dx, y));
        await tester.pump(const Duration(milliseconds: 500));
        expect(picked, [tab], reason: 'tap at y=$y');
      }
    });
  }
}
