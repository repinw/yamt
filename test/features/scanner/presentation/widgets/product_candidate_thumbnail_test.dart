import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_candidates_list.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_suggestion_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/item_icon_finders.dart';

/// The own choices of the household, in memory.
class _Choices extends ItemIconChoiceRepository {
  new(this.choices) : super(firestore: null);

  final Map<String, String> choices;

  @override
  Stream<Map<String, String>> watchChoices({required bool isPrivate}) =>
      Stream.value(isPrivate ? const {} : choices);
}

/// Shows [child] in German. The household holds an item "Apfel" with the icon
/// [sameNamed] and, with [choice], an own choice for that name.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  String? sameNamed,
  String? choice,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  final icons = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(itemIconsProvider.notifier);
  if (sameNamed != null) {
    icons.report('vorrat', [
      (
        itemId: 'vorrat-apfel',
        name: 'Apfel',
        icon: ItemIcon(name: sameNamed, generation: 1),
      ),
    ]);
  }
  if (choice != null) {
    icons.useChoices(_Choices({KnownItemIcons.keyOf('Apfel'): choice}));
  }
  // The drawings load asynchronously.
  await tester.pumpAndSettle();
}

void main() {
  const thumbnail = ProductCandidateThumbnail(
    product: ProductCandidate(id: 'p1', name: 'Apfel', iconName: 'apfel'),
  );
  const noIcon = ProductCandidateThumbnail(
    product: ProductCandidate(id: 'p1', name: 'Apfel'),
  );

  testWidgets('an own choice goes before the icon the product brings and the '
      'icon of a same-named item', (tester) async {
    await _pump(tester, thumbnail, sameNamed: 'banane', choice: 'kaese');

    expect(iconOnScreen('kaese'), findsOneWidget);
    expect(iconOnScreen('apfel'), findsNothing);
    expect(iconOnScreen('banane'), findsNothing);
  });

  testWidgets('the icon the product brings goes before the icon of a '
      'same-named item', (tester) async {
    await _pump(tester, thumbnail, sameNamed: 'banane');

    expect(iconOnScreen('apfel'), findsOneWidget);
    expect(iconOnScreen('banane'), findsNothing);
  });

  testWidgets('without an own icon the icon of a same-named item shows', (
    tester,
  ) async {
    await _pump(tester, noIcon, sameNamed: 'banane');

    expect(iconOnScreen('banane'), findsOneWidget);
  });

  testWidgets('without any icon the letter shows', (tester) async {
    await _pump(tester, noIcon);

    expect(letterIn(find.byType(ProductCandidateThumbnail), 'A'), findsOne);
    expect(anyIconIn(find.byType(ProductCandidateThumbnail)), findsNothing);
  });

  testWidgets('the candidates list passes the icon of a candidate on', (
    tester,
  ) async {
    await _pump(
      tester,
      ReceiptItemCandidatesList(
        candidates: const [
          ProductCandidate(
            id: 'p1',
            name: 'Apfel',
            source: CandidateSource.plainFood,
            iconName: 'apfel',
          ),
        ],
        onSelectCandidate: (_) {},
      ),
    );

    expect(iconOnScreen('apfel'), findsOneWidget);
  });

  testWidgets('the suggestion tile passes the icon of the suggestion on', (
    tester,
  ) async {
    await _pump(
      tester,
      ReceiptItemSuggestionTile(
        suggestion: const ProductCandidate(
          id: 'p1',
          name: 'Apfel',
          source: CandidateSource.plainFood,
          iconName: 'apfel',
        ),
        onAccept: () {},
      ),
    );

    expect(iconOnScreen('apfel'), findsOneWidget);
  });
}
