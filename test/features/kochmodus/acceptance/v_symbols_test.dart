// V1-V2: the rows and the card show the drawn icon of the line's food (else
// its letter); only my own choice of a Vorrat item puts a product photo on a
// row. Changed 2026-12-22 (#967): the AI gives no symbol; a chosen Vorrat
// item without a photo shows its drawn icon.
//
// Red for the right reason: no row or card shows a drawn icon today. This
// file does not compile until the builder adds `AppItemPicture.iconKey` and
// `itemIconHttpClientProvider`.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'p13_pick_fixtures.dart' show PickSeams;
import 'p13_pick_harness.dart' show pickSearchOverrides;
import 'recipe_step_acceptance_harness.dart';

// The lines of V1.
const _lines = [
  '200 g Nudeln',
  '1 Dose Thunfisch',
  '1 Dose Mais',
  '1 Zwiebel',
  '2 EL Mayonnaise',
];
const _letters = ['N', 'T', 'M', 'Z', 'M'];

// What the fake server answers: `mais` for "Mais", `zwiebel` for "Zwiebel",
// `reis` for "Nudeln"; nothing fits "Thunfisch" and "Mayonnaise".
const _answers = {'Nudeln': 'reis', 'Mais': 'mais', 'Zwiebel': 'zwiebel'};
const List<String?> _icons = ['reis', null, 'mais', 'zwiebel', null];

const _noodlePhoto = 'https://example.test/nudeln.jpg';
const _mayoPhoto = 'https://example.test/mayo.jpg';

void main() {
  late KochmodusCookingHarness harness;
  late FakeItemIconServer server;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    server = FakeItemIconServer(answers: _answers);
    // The pick window asks the connectivity: the seams of the search fake it.
    harness.extraOverrides = [
      iconServerOverride(server),
      ...pickSearchOverrides(const PickSeams()),
    ];
  });

  final recipe = assignedRecipe(
    ingredients: _lines,
    steps: const ['Alles mischen.'],
    stepLines: const [[]],
  );

  Future<void> open(
    WidgetTester tester, {
    List<InventoryItem>? stock,
    bool waitForServer = true,
  }) async {
    await openPrepare(
      tester,
      harness,
      recipe,
      stock:
          stock ??
          [
            stockItem(
              'noodles',
              800,
            ).copyWith(name: 'Nudeln', imageUrl: _noodlePhoto),
            stockItem(
              'mayo',
              400,
            ).copyWith(name: 'Mayonnaise', imageUrl: _mayoPhoto),
          ],
      page: const KochmodusAssignPage(recipeId: 't1'),
    );
    if (waitForServer) {
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await harness.idle(tester);
    }
  }

  Finder row(int i) => find.byKey(KochmodusIngredientRow.rowKey('line-$i'));

  Finder photoIn(Finder scope) =>
      find.descendant(of: scope, matching: find.byType(AppCachedNetworkImage));

  testWidgets('V1: the card of "1 Dose Mais" shows the drawing `mais` large '
      'with "1 Dose", "Mais" and the three answers', (tester) async {
    await open(tester);
    await tester.tap(row(2));
    await harness.idle(tester);

    final card = find.byKey(KochmodusAssignStep.cardKey);
    expect(iconIn(card, 'mais'), findsOneWidget);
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
    // Large: bigger than the drawing in a row.
    expect(
      tester.getSize(iconIn(card, 'mais')).width,
      greaterThan(tester.getSize(iconIn(row(2), 'mais')).width),
    );
  });

  testWidgets('V1: every row under "Alle Zutaten" shows the drawing of its '
      'food, else its letter', (tester) async {
    await open(tester);

    for (var i = 0; i < _lines.length; i++) {
      final icon = _icons[i];
      if (icon != null) {
        expect(iconIn(row(i), icon), findsOneWidget, reason: _lines[i]);
      } else {
        expect(
          letterIn(row(i), _letters[i]),
          findsOneWidget,
          reason: 'the letter of ${_lines[i]}',
        );
        expect(anyIconIn(row(i)), findsNothing, reason: _lines[i]);
      }
    }
  });

  testWidgets('V1: while the server has not answered every row shows its '
      'letter', (tester) async {
    server.hold();
    await open(tester, waitForServer: false);
    await harness.idle(tester);

    for (var i = 0; i < _lines.length; i++) {
      expect(letterIn(row(i), _letters[i]), findsOneWidget, reason: _lines[i]);
    }
    server.release();
    await pumpUntil(tester, () => iconOnScreen('mais').evaluate().isNotEmpty);
    expect(iconIn(row(2), 'mais'), findsOneWidget);
  });

  testWidgets('V2: only the chosen Vorrat item puts a photo on a row', (
    tester,
  ) async {
    allowPhotos(tester);
    await open(tester);

    // Nudeln: "Hab ich", then the Vorrat item "Nudeln".
    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(pickRowKey('noodles')));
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

    // Nudeln: the product photo (it cannot load in a widget test and then
    // falls back to the icon, so only the photo widget and its address count).
    final photo = tester.widget<AppCachedNetworkImage>(photoIn(row(0)));
    expect(photo.imageUrl, _noodlePhoto);
    // Mais and Zwiebel keep their drawing, and the unanswered Mayonnaise
    // (although the Vorrat has it, with a photo) keeps its letter; none of
    // them shows a photo.
    expect(iconIn(row(2), 'mais'), findsOneWidget);
    expect(iconIn(row(3), 'zwiebel'), findsOneWidget);
    expect(letterIn(row(4), 'M'), findsOneWidget);
    for (final i in [2, 3, 4]) {
      expect(photoIn(row(i)), findsNothing, reason: _lines[i]);
    }
    await drainImageCache(tester);
  });

  testWidgets('V2: a Vorrat item without a photo that I chose for "1 Zwiebel" '
      'gives its icon to the row', (tester) async {
    // The server would answer `butter` for "Zwiebel"; only the chosen item,
    // which carries `zwiebel`, can give `zwiebel`.
    server.answers['Zwiebel'] = 'butter';
    final redOnions = withStoredIcon(
      stockItem(
        'red-onions',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
        servingQuantity: 80,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Rote Zwiebeln'),
      'zwiebel',
    );
    await open(tester, stock: [redOnions]);

    await tester.tap(row(3));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(pickRowKey('red-onions')));
    await harness.idle(tester);

    expect(iconIn(row(3), 'zwiebel'), findsOneWidget);
    expect(iconIn(row(3), 'butter'), findsNothing);
    expect(photoIn(row(3)), findsNothing, reason: 'The item has no photo.');
  });
}
