import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_list_view_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_sort_mode.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_sort_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../core/widgets/acceptance/acceptance_harness.dart'
    show closeButtonBySemantics;
import '../../../helpers/memory_app_preferences.dart';

const _openKey = Key('u1_open');

void main() {
  late ProviderContainer container;

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  key: _openKey,
                  onPressed: () => showInventorySortSheet(context),
                  child: const Text('Öffnen'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('U1: the sheet has the title "Sortieren" and an X beside it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);

    final title = tester.getRect(find.text('Sortieren'));
    final close = tester.getRect(closeButtonBySemantics(tester));
    expect(close.center.dx, greaterThan(300));
    expect(close.center.dy, closeTo(title.center.dy, 12));
    expect(close.width, greaterThanOrEqualTo(48));
    expect(close.height, greaterThanOrEqualTo(48));
    semantics.dispose();
  });

  testWidgets('U1: the X closes the sheet', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);

    await tester.tap(closeButtonBySemantics(tester));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Sortieren'), findsNothing);
    semantics.dispose();
  });

  testWidgets('U1: no "Fertig" button, the sheet is only as tall as its rows', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Fertig'), findsNothing);
    final keys = [
      for (final c in InventorySortCriterion.values)
        InventorySortSheet.criterionKey(c),
      InventorySortSheet.hideConsumedKey,
      InventorySortSheet.groupByReceiptKey,
    ];
    final lastBottom = keys
        .map((k) => tester.getRect(find.byKey(k)).bottom)
        .reduce((a, b) => a > b ? a : b);
    expect(800 - lastBottom, lessThanOrEqualTo(24));
  });

  testWidgets('U1: the rows and switches still apply their change at once', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byKey(InventorySortSheet.groupByReceiptKey));
    await tester.tap(find.byKey(InventorySortSheet.hideConsumedKey));
    await tester.tap(
      find.byKey(
        InventorySortSheet.criterionKey(InventorySortCriterion.alphabetical),
      ),
    );
    await tester.pump();

    final preferences = container
        .read(inventoryListViewControllerProvider)
        .preferences;
    expect(preferences.groupByReceipt, isTrue);
    expect(preferences.hideConsumed, isFalse);
    expect(preferences.sortMode, InventoryItemSortMode.alphabeticalAscending);
  });
}
