// K17 (U13, S69): a brand hit shows a picture at the left: the photo of the
// hit; without a photo the icon the household knows for the product name;
// else the first letter of the row's title. The names of hits never go to
// the icon server. No overflow at 360 dp and with large text.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../../../helpers/fake_item_icon_server.dart' show pumpForAsking;
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

const _photo = 'https://images.example.org/dole-birne.jpg';

OffProductSearchResult _hit(
  String name, {
  String? brand,
  String? image,
  String? code,
}) => OffProductSearchResult(
  code: code ?? 'u13-$name-$brand',
  name: name,
  brand: brand,
  imageUrl: image,
  score: 1,
  nutrition: fullLabel(52),
);

void main() {
  searchTest('K17 (U13): a brand hit with a photo shows that photo at the '
      'left of its row', (tester) async {
    await openWithIcons(
      tester,
      ways['Essen']!,
      hits: [_hit('Birne', brand: 'Dole', image: _photo)],
    );
    await typeSearch(tester, 'Birne');

    final picture = find.descendant(
      of: rowOf('Dole'),
      matching: find.byType(AppItemPicture),
    );
    expect(picture, findsOneWidget, reason: 'the row has a picture');
    expect(tester.widget<AppItemPicture>(picture).imageUrl, _photo);
    expect(
      tester.getCenter(picture).dx,
      lessThan(tester.getCenter(find.text('Dole')).dx),
      reason: 'the picture stands left of the title',
    );
  });

  searchTest('K17 (S69): without a photo the row shows the icon that the '
      'household knows for the product name, and asks the icon server for '
      'no name of a hit', (tester) async {
    final server = await openWithIcons(
      tester,
      ways['Essen']!,
      vorrat: [
        withStoredIcon(
          vorratFood('Apfelsaft', left: 0, initial: 1000, manual: true),
          'saft',
        ),
      ],
      hits: [_hit('Apfelsaft', brand: 'Rio')],
    );
    await typeSearch(tester, 'Saft');

    expect(
      iconIn(rowOf('Apfelsaft Rio'), 'saft'),
      findsOneWidget,
      reason: 'the icon of the same-named item in the Vorrat',
    );
    expect(server.askedNames, isNot(contains('Apfelsaft Rio')));
    expect(server.askedNames.where((n) => n.contains('Rio')), isEmpty);
  });

  searchTest('K17 (S69): without photo and known icon the row shows the '
      'first letter of its title ("D" for a Birne by Dole), and no hit name '
      'goes to the icon server', (tester) async {
    final server = await openWithIcons(
      tester,
      ways['Essen']!,
      hits: [_hit('Birne', brand: 'Dole')],
    );
    await typeSearch(tester, 'Birne');
    await pumpForAsking(tester);

    expect(letterIn(rowOf('Dole'), 'D'), findsOneWidget);
    expect(anyIconIn(rowOf('Dole')), findsNothing);
    expect(server.askedNames.where((n) => n.contains('Birne')), isEmpty);
    expect(server.askedNames.where((n) => n.contains('Dole')), isEmpty);
  });

  searchTest('K17 (U13): at 360 dp and with large text the rows with photo '
      'and with letter do not overflow', (tester) async {
    await openWithIcons(
      tester,
      ways['Essen']!,
      width: 360,
      textScale: 2,
      hits: [
        _hit('Birne', brand: 'Dole', image: _photo),
        _hit('Birne', brand: 'Rewe Bio'),
      ],
    );
    await typeSearch(tester, 'Birne');

    expect(rowOf('Dole'), findsOneWidget);
    expect(rowOf('Rewe Bio'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  searchTest('K17 (U13): the photo of a brand hit is as big as the one of '
      'an own pack', (tester) async {
    await openWithIcons(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Birne', left: 300)],
      hits: [_hit('Birne', brand: 'Dole', image: _photo)],
    );
    await typeSearch(tester, 'Birne');

    final own = find.descendant(
      of: rowOf('Birne'),
      matching: find.byType(AppItemPicture),
    );
    final brand = find.descendant(
      of: rowOf('Dole'),
      matching: find.byType(AppItemPicture),
    );
    expect(own, findsOneWidget);
    expect(brand, findsOneWidget);
    expect(tester.getSize(brand), tester.getSize(own));
  });
}
