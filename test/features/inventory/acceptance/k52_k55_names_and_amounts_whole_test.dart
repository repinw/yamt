import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_activity_timeline/inventory_activity_timeline.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';

const _scales = [1.0, 1.3, 2.0];
const _longName = 'Paniermehl aus ofenfrischem Weizenbrot mit Röstaromen';
const _longBrand = 'Alnatura Bio Superlangermarkenname Manufaktur GmbH';

InventoryItem _food({String name = 'Haferflocken', String? brand}) {
  return InventoryItem.create(
    id: 'food',
    name: name,
    brand: brand,
    entryDate: DateTime(2026, 9),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 363,
      per100Fat: 7,
      per100Carbs: 60,
      per100Sugar: 1,
      per100Protein: 13,
      per100Salt: 0.1,
    ),
  );
}

Widget _app({
  required double scale,
  required Widget home,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(extensions: const [FoodLabelColors.dark]),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(body: home),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required double scale,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(scale: scale, home: home, overrides: overrides));
  await tester.pump();
}

/// The paragraph of [text]: `find.text` already finds the paragraph itself
/// (a `RichText`) in this Flutter version, so look below it only when it
/// finds a `Text` widget.
RenderParagraph _paragraphOf(WidgetTester tester, Finder text) {
  final inside = find.descendant(of: text, matching: find.byType(RichText));
  return tester.renderObject<RenderParagraph>(
    inside.evaluate().isEmpty ? text : inside.first,
  );
}

void main() {
  for (final scale in _scales) {
    testWidgets('K52: a long name in the Vorrat row shows in full, no "…" '
        '(text scale $scale)', (tester) async {
      await _pump(
        tester,
        InventoryEntryRow(
          entry: InventoryFoodEntry(_food(name: _longName)),
          tiltLeft: true,
        ),
        scale: scale,
      );

      final name = find.text(_longName);
      expect(name, findsOneWidget);
      expect(_paragraphOf(tester, name).didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('K53: the kcal "363 kcal/100 g" is never cut, a long brand '
        'gives way (text scale $scale)', (tester) async {
      await _pump(
        tester,
        InventoryEntryRow(
          entry: InventoryFoodEntry(_food(brand: _longBrand)),
          tiltLeft: true,
        ),
        scale: scale,
      );

      final kcal = paragraphWhere(
        (words) => words.contains('363 kcal/100 g'),
        description: 'a paragraph with "363 kcal/100 g"',
      );
      expect(kcal, findsWidgets);
      for (var i = 0; i < kcal.evaluate().length; i++) {
        final one = kcal.at(i);
        expect(
          tester.renderObject<RenderParagraph>(one).didExceedMaxLines,
          isFalse,
        );
        expectNotClipped(tester, one, 'the kcal');
        // At text scale 2.0 the kcal are wider than the whole line even on a
        // line of their own (in the test font), so they cannot stay whole.
        final checked = expectPartsOnOneLine(tester, one, ['363 kcal/100 g']);
        if (scale < 2) {
          expect(checked, 1, reason: 'the kcal fit the line, so stay whole');
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('K54: a long name on the Vorrat tile shows in full, no "…" '
        '(text scale $scale)', (tester) async {
      await _pump(
        tester,
        // As in the real list: a row of tiles, as high as its tallest tile,
        // in a scrolling list.
        SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 110,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: InventoryEntryTile(
                        entry: InventoryFoodEntry(_food(name: _longName)),
                        tiltLeft: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        scale: scale,
      );

      final name = find.text(_longName);
      expect(name, findsOneWidget);
      expect(_paragraphOf(tester, name).didExceedMaxLines, isFalse);
    });

    testWidgets('K55: "500 g" in the Verlauf stays together, no break '
        'between number and unit (text scale $scale)', (tester) async {
      await _pump(
        tester,
        const InventoryActivityTimeline(
          includeHomeShellChrome: false,
          topChromeActions: <Widget>[],
        ),
        scale: scale,
        overrides: [
          inventoryActivityEventRepositoryProvider.overrideWithValue(
            _FakeRepository([
              InventoryActivityEvent(
                id: 'e1',
                type: InventoryActivityEventType.itemConsumed,
                actorUserId: 'u',
                actorDisplayName: 'Alex',
                happenedAt: DateTime(2026, 12, 17, 12),
                itemId: 'i',
                itemName: 'Haferflocken',
                amount: 500,
                amountScale: 1,
                itemAmountUnit: InventoryAmountUnit.gram,
                beforeQuantity: 1,
                afterQuantity: 1,
                beforeCurrentAmount: 500,
                afterCurrentAmount: 0,
              ),
            ]),
          ),
        ],
      );

      final title = find.byWidgetPredicate(
        (w) => w is Text && (w.data ?? '').contains('Haferflocken'),
      );
      expect(title, findsOneWidget);
      final text = (tester.widget(title) as Text).data!;
      // A no-break space (U+00A0 or U+202F) joins number and unit.
      expect(text, matches(RegExp('500[  ]g')));
    });
  }
}

class _FakeRepository implements InventoryActivityEventRepository {
  const new(this.events);

  final List<InventoryActivityEvent> events;

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;

  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 100}) =>
      Stream.value(events);
}
