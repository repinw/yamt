import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_item_picker_sheet.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// The lines of V1, and the symbol the AI gave each.
const _lines = [
  '200 g Nudeln',
  '1 Dose Thunfisch',
  '1 Dose Mais',
  '1 Zwiebel',
  '2 EL Mayonnaise',
];
const List<ShoppingItemIcon> _symbols = [
  ShoppingItemIcon.pasta,
  ShoppingItemIcon.fish,
  ShoppingItemIcon.can,
  ShoppingItemIcon.vegetable,
  ShoppingItemIcon.spice,
];
const _letters = ['N', 'T', 'M', 'Z', 'M'];

const _noodlePhoto = 'https://example.test/nudeln.jpg';
const _mayoPhoto = 'https://example.test/mayo.jpg';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  final recipe = assignedRecipe(
    ingredients: _lines,
    steps: const ['Alles mischen.'],
    symbols: _symbols,
    stepLines: const [[]],
  );

  Future<void> open(WidgetTester tester) => openPrepare(
    tester,
    harness,
    recipe,
    stock: [
      stockItem(
        'noodles',
        800,
      ).copyWith(name: 'Nudeln', imageUrl: _noodlePhoto),
      stockItem('mayo', 400).copyWith(name: 'Mayonnaise', imageUrl: _mayoPhoto),
    ],
    page: const KochmodusAssignPage(recipeId: 't1'),
  );

  Finder row(int i) => find.byKey(KochmodusIngredientRow.rowKey('line-$i'));

  Finder photoIn(Finder scope) =>
      find.descendant(of: scope, matching: find.byType(AppCachedNetworkImage));

  testWidgets('V1: the card of "1 Dose Mais" shows the Mais symbol large '
      'with "1 Dose", "Mais" and the three answers', (tester) async {
    await open(tester);
    await tester.tap(row(2));
    await harness.idle(tester);

    final card = find.byKey(KochmodusAssignStep.cardKey);
    expect(iconsIn(tester, card), [ShoppingItemIcon.can]);
    final texts = textsIn(tester, card);
    expect(texts, contains('1 Dose'));
    expect(texts, contains('Mais'));
    for (final key in [
      KochmodusCardAnswers.haveKey,
      KochmodusCardAnswers.shopKey,
      KochmodusCardAnswers.ignoreKey,
    ]) {
      expect(find.byKey(key), findsOneWidget);
    }
    expect(joined(tester, find.byKey(KochmodusCardAnswers.haveKey)), 'Hab ich');
    expect(joined(tester, find.byKey(KochmodusCardAnswers.shopKey)), 'Kaufen');
    expect(
      joined(tester, find.byKey(KochmodusCardAnswers.ignoreKey)),
      'Weglassen',
    );
    // Large: bigger than the symbol in a row.
    final cardDisc = tester.widget<ShoppingItemDisc>(
      find.descendant(of: card, matching: find.byType(ShoppingItemDisc)),
    );
    final rowDisc = tester.widget<ShoppingItemDisc>(
      find.descendant(of: row(2), matching: find.byType(ShoppingItemDisc)),
    );
    expect(cardDisc.size, greaterThan(rowDisc.size));
  });

  testWidgets('V1: every row under "Alle Zutaten" shows its symbol and no '
      'letter tile', (tester) async {
    await open(tester);

    for (var i = 0; i < _lines.length; i++) {
      expect(iconsIn(tester, row(i)), [_symbols[i]], reason: _lines[i]);
      expect(
        find.descendant(of: row(i), matching: textExactly(_letters[i])),
        findsNothing,
        reason: 'no letter tile on ${_lines[i]}',
      );
    }
  });

  testWidgets('V2: only the chosen Vorrat item puts a photo on a row', (
    tester,
  ) async {
    allowPhotos(tester);
    await open(tester);

    // Nudeln: "Hab ich", then the Vorrat item "Nudeln".
    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusItemPickerSheet.rowKey('noodles')));
    await harness.idle(tester);
    // Mais: "Kaufen".
    await tester.tap(row(2));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusCardAnswers.shopKey));
    await harness.idle(tester);
    // Zwiebel: "Weglassen".
    await tester.tap(row(3));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusCardAnswers.ignoreKey));
    await harness.idle(tester);

    // Nudeln: the product photo, no symbol.
    final photo = tester.widget<AppCachedNetworkImage>(photoIn(row(0)));
    expect(photo.imageUrl, _noodlePhoto);
    expect(iconsIn(tester, row(0)), isEmpty);
    // Mais, Zwiebel and the unanswered Mayonnaise (although the Vorrat has
    // it, with a photo) keep the symbol and show no photo.
    for (final i in [2, 3, 4]) {
      expect(iconsIn(tester, row(i)), [_symbols[i]], reason: _lines[i]);
      expect(photoIn(row(i)), findsNothing, reason: _lines[i]);
    }
    await drainImageCache(tester);
  });
}
