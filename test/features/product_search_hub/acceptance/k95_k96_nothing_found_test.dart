// K95, K96: "Selbst eintragen" stands out where nothing was found, and the AI
// page never starts with a barcode.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';

import '../support/scan_under_field.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

/// A search server that takes a long time to answer.
class _SlowSource extends CodeSource {
  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 30));
    return const [];
  }
}

Color _colorOf(WidgetTester tester, Key action) => tester
    .widget<ButtonStyleButton>(
      find.descendant(
        of: find.byKey(action),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        matchRoot: true,
      ),
    )
    .style!
    .backgroundColor!
    .resolve(const {})!;

void _expectOwnStandsOut(WidgetTester tester, {required bool standsOut}) {
  final colors = FoodLabelColors.of(tester.element(find.byKey(ownActionKey)));
  expect(
    _colorOf(tester, ownActionKey),
    standsOut ? colors.accent : colors.tile,
  );
  expect(_colorOf(tester, aiActionKey), colors.tile);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    searchTest('K95: $name: green only where nothing was found, for a code '
        'and for a word, also while collecting', (tester) async {
      await openCollecting(tester, essen, theme: theme, off: CodeSource());
      _expectOwnStandsOut(tester, standsOut: false);
      await scanUnderField(tester, scannedCode);
      expect(find.text('Keine passenden Produkte gefunden.'), findsOneWidget);
      _expectOwnStandsOut(tester, standsOut: true);
      await typeSearch(tester, 'Linsensuppe');
      _expectOwnStandsOut(tester, standsOut: true);
    });
  }

  searchTest('K95: neutral while the search still runs', (tester) async {
    await openCollecting(tester, essen, off: _SlowSource());
    await typeSearch(tester, 'Linsensuppe');
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
    _expectOwnStandsOut(tester, standsOut: false);
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
  });

  searchTest('K95: with hits it stays neutral; nothing found while '
      'collecting: green', (tester) async {
    final off = CodeSource(
      wordHits: [foodHit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
    );
    await openCollecting(tester, essen, off: off);
    await typeSearch(tester, 'Apfel');
    _expectOwnStandsOut(tester, standsOut: false);
    await collect(tester, 'Vergro');
    await scanUnderField(tester, scannedCode);
    _expectOwnStandsOut(tester, standsOut: true);
  });

  for (final (field, prompt) in [
    (scannedCode, ''),
    ('Linsensuppe', 'Linsensuppe'),
  ]) {
    searchTest('K96: Essen, "$field" in the field: the AI page starts with '
        '"$prompt"', (tester) async {
      await openCollecting(tester, essen, off: CodeSource());
      await typeSearch(tester, field);
      await tester.tap(find.byKey(aiActionKey));
      await settle(tester);
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(ManualProductAiSearchPage.descriptionKey),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        prompt,
      );
    });
  }
}
