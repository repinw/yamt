// F16, P35: a line the cooking started without (the recipe ignores it) that
// is still open gives no "+"; once taken it does; one left out stays no
// change.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../acceptance/recipe_page_fixtures.dart';
import '../acceptance/shown_fixtures.dart';
import '../acceptance/version_fixtures.dart';

void main() {
  final recipe = pageOriginal();
  const ignored = [lineKuemmel];

  List<String> added(LineSettlement? kuemmel) {
    final run = runOf(originalLines, ignored: ignored, settle: {4: ?kuemmel});
    return [
      for (final part in cookingDifference(recipe, run).parts)
        if (part is RecipeFoodAdded) part.food,
    ];
  }

  test('F16: Kümmel left out from the start: no change', () {
    expect(
      cookingDifference(recipe, runOf(originalLines, ignored: ignored)).isEmpty,
      isTrue,
    );
  });

  test('F16: Kümmel still open: no "+ Kümmel"', () {
    expect(added(const LineOpen()), isEmpty);
  });

  test('P35: Kümmel taken: "+ Kümmel"', () {
    expect(added(takes('i-1', 3)), ['Kümmel']);
  });
}
