// K95 (Look) of lib/features/shoppinglist/CRITERIA.md (user 2026-12-17,
// "A: ganz zeigen"): a tile shows the name of its entry in full, with no
// "..."; the note line is cut by no "..." either, and an amount with its unit
// ("500 g") and a date ("24. Dez.") never split across two lines.
//
// The tiles are the real grid at a phone width, at text scale 1.0, 1.3, 2.0.
// No test asserts that a name fits one line: it may wrap over as many lines as
// it needs.
//
// Red for the right reason today: the name has maxLines 2 and the note line
// maxLines 1 with an ellipsis, so the paragraph reports didExceedMaxLines.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_grid.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

const _name = 'Lasagne Bolognese mit Hackfleisch und Käse';

Future<void> _pump(WidgetTester tester, {required double scale}) async {
  tester.view
    ..physicalSize = const Size(360, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final item = entry(
    _name,
    note: '500 g',
    plannedFor: (day: DateTime(2026, 12, 24), mealType: MealType.dinner),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [clockProvider.overrideWithValue(() => acceptanceNow)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ShoppingListEntryGrid(
                tiles: [
                  (
                    item: item,
                    placement: placeShoppingItem(item.name, const {}),
                  ),
                ],
                actions: ShoppingTileActions(
                  onTap: (_) {},
                  onLongPress: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

final Finder _note = paragraphWhere(
  (words) => words.contains('500 g') && words.contains('24. Dez.'),
  description: 'the note line with the amount and the date',
);

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K95: the whole name shows at text scale $scale', (
      tester,
    ) async {
      await _pump(tester, scale: scale);

      expectShownInFull(tester, paragraphOf(_name));
    });

    testWidgets('K95: the note line is not cut at text scale $scale', (
      tester,
    ) async {
      await _pump(tester, scale: scale);

      expectShownInFull(tester, _note);
    });

    testWidgets('K95: "500 g" and "24. Dez." never split at text scale '
        '$scale', (tester) async {
      await _pump(tester, scale: scale);

      final checked = expectPartsOnOneLine(tester, _note, [
        '500 g',
        '24. Dez.',
      ]);
      expect(checked, greaterThan(0), reason: 'a part fits and was checked');
    });
  }
}
