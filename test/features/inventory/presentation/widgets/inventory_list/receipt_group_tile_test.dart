import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_expand_indicator.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_entry_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_receipt_group.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'receipt_group_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

InventoryItem _item(
  String id, {
  required String name,
  required String storeName,
  required String receiptId,
  required DateTime receiptDate,
  int quantity = 1,
  double unitPrice = 1.0,
  String? currencyCode,
}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: storeName,
    quantity: quantity,
    initialQuantity: quantity,
    unitPrice: unitPrice,
    currencyCode: currencyCode,
    receiptId: receiptId,
    receiptDate: receiptDate,
  );
}

InventoryReceiptGroup _group() {
  return InventoryReceiptGroup.fromItems('receipt:abc123', <InventoryItem>[
    _item(
      'a',
      name: 'Milk',
      storeName: 'Aldi',
      receiptId: 'abc123',
      receiptDate: DateTime.parse('2026-02-20T10:00:00Z'),
      unitPrice: 1.5,
      currencyCode: 'EUR',
    ),
    _item(
      'b',
      name: 'Bread',
      storeName: 'Aldi',
      receiptId: 'abc123',
      receiptDate: DateTime.parse('2026-02-20T10:00:00Z'),
      quantity: 2,
      unitPrice: 2,
      currencyCode: 'EUR',
    ),
  ]);
}

Widget _buildHarness({
  required ThemeData theme,
  required InventoryReceiptGroup group,
  PageStorageBucket? bucket,
  bool showTile = true,
  bool isSelectionMode = false,
  ValueChanged<InventoryItem>? onOpenItem,
}) {
  final tile = ReceiptGroupTile(
    group: group,
    dateFormat: DateFormat.yMMMd(const Locale('en').toLanguageTag()),
    selection: ReceiptGroupSelectionOptions(isSelectionMode: isSelectionMode),
    onOpenItem: onOpenItem ?? (_) {},
  );
  final body = SingleChildScrollView(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Center(
      child: SizedBox(
        width: 360,
        child: showTile ? tile : const SizedBox.shrink(),
      ),
    ),
  );
  final scaffoldBody = bucket == null
      ? body
      : PageStorage(bucket: bucket, child: body);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(body: scaffoldBody),
      ),
    ],
  );

  final container = ProviderContainer();
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      theme: theme,
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

Future<void> _pump(WidgetTester tester, {required ThemeData theme}) async {
  await tester.pumpWidget(_buildHarness(theme: theme, group: _group()));
  await tester.pumpAndSettle();
}

Future<void> _toggleExpansion(WidgetTester tester) async {
  await tester.tap(find.text('Receipt Feb 20, 2026'));
  await tester.pumpAndSettle();
}

void main() {
  final lightTheme = AppTheme.light();
  final darkTheme = AppTheme.dark();

  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  testWidgets('renders without errors in light and dark themes', (
    tester,
  ) async {
    await _pump(tester, theme: lightTheme);
    expect(find.text('Receipt Feb 20, 2026'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pump(tester, theme: darkTheme);
    expect(find.text('Receipt Feb 20, 2026'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light theme shows the item count as plain text', (tester) async {
    await _pump(tester, theme: lightTheme);
    expect(find.text('2 items'), findsOneWidget);
  });

  testWidgets('dark theme shows the item count as plain text', (tester) async {
    await _pump(tester, theme: darkTheme);
    expect(find.text('2 items'), findsOneWidget);
  });

  testWidgets('shows expand indicator and rotates it on tap', (tester) async {
    const indicatorKey = Key('receipt_group_expand_indicator_receipt:abc123');

    await _pump(tester, theme: lightTheme);

    final initialRotation = tester.widget<AnimatedRotation>(
      find.byKey(indicatorKey),
    );
    expect(initialRotation.turns, 0.5);

    await _toggleExpansion(tester);

    final collapsedRotation = tester.widget<AnimatedRotation>(
      find.byKey(indicatorKey),
    );
    expect(collapsedRotation.turns, 0);
  });

  testWidgets('does not toggle expansion in selection mode', (tester) async {
    const indicatorKey = Key('receipt_group_expand_indicator_receipt:abc123');

    await tester.pumpWidget(
      _buildHarness(theme: lightTheme, group: _group(), isSelectionMode: true),
    );
    await tester.pumpAndSettle();

    final initialRotation = tester.widget<AnimatedRotation>(
      find.byKey(indicatorKey),
    );
    expect(initialRotation.turns, 0.5);
    expect(find.byType(InventoryEntryRow), findsNWidgets(2));

    await tester.tap(find.text('Receipt Feb 20, 2026'));
    await tester.pumpAndSettle();

    final rotationAfterTap = tester.widget<AnimatedRotation>(
      find.byKey(indicatorKey),
    );
    expect(rotationAfterTap.turns, 0.5);
    expect(find.byType(InventoryEntryRow), findsNWidgets(2));

    final container = tester.widget<AnimatedContainer>(
      find
          .descendant(
            of: find.byType(InventoryExpandIndicator),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(
      decoration.color,
      lightTheme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
    );
  });

  testWidgets('golden: light collapsed', (tester) async {
    await _pump(tester, theme: lightTheme);
    await _toggleExpansion(tester);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/receipt_group_tile_light_collapsed.png'),
    );
  });

  testWidgets('golden: light expanded', (tester) async {
    await _pump(tester, theme: lightTheme);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/receipt_group_tile_light_expanded.png'),
    );
  });

  testWidgets('golden: dark collapsed', (tester) async {
    await _pump(tester, theme: darkTheme);
    await _toggleExpansion(tester);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/receipt_group_tile_dark_collapsed.png'),
    );
  });

  testWidgets('golden: dark expanded', (tester) async {
    await _pump(tester, theme: darkTheme);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/receipt_group_tile_dark_expanded.png'),
    );
  });

  testWidgets('expanded tile shows receipt item rows', (tester) async {
    await _pump(tester, theme: lightTheme);

    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('collapsed tile does not build receipt row entries', (
    tester,
  ) async {
    await _pump(tester, theme: lightTheme);
    await _toggleExpansion(tester);

    expect(find.byType(InventoryEntryRow), findsNothing);
  });

  testWidgets('expanding tile lazily builds receipt row entries', (
    tester,
  ) async {
    await _pump(tester, theme: lightTheme);
    await _toggleExpansion(tester);

    await _toggleExpansion(tester);

    expect(find.byType(InventoryEntryRow), findsNWidgets(2));
  });

  testWidgets('a tapped row hands its item to the list (#313)', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _buildHarness(
        theme: AppTheme.light(),
        group: _group(),
        onOpenItem: (item) => opened.add(item.id),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('receipt_item_row_b')));

    expect(opened, ['b']);
  });

  testWidgets('restores expansion state from PageStorage', (tester) async {
    final bucket = PageStorageBucket();

    await tester.pumpWidget(
      _buildHarness(theme: lightTheme, group: _group(), bucket: bucket),
    );
    await tester.pumpAndSettle();

    await _toggleExpansion(tester);
    expect(find.byType(InventoryEntryRow), findsNothing);

    await tester.pumpWidget(
      _buildHarness(
        theme: lightTheme,
        group: _group(),
        bucket: bucket,
        showTile: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _buildHarness(theme: lightTheme, group: _group(), bucket: bucket),
    );
    await tester.pumpAndSettle();

    expect(find.byType(InventoryEntryRow), findsNothing);
  });
}
