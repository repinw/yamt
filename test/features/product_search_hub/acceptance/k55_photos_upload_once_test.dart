// K55: the photos of a form that is opened again are uploaded once. Saved
// again without a change they are not uploaded a second time; with a changed
// name or barcode they are, because they belong to another product then.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/data/product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';

import 'collect_scenario.dart';
import 'k55_support.dart';
import 'search_hub_scenario.dart';

const _cases = <(String, String?, String?)>[
  ('without a change', null, null),
  ('with a changed name', 'receipt_review_manual_name_field', 'Bullo Zero'),
  (
    'with a changed barcode',
    'receipt_review_manual_barcode_field',
    '4012345678918',
  ),
];

void main() {
  for (final (label, field, value) in _cases) {
    final uploadedAgain = field != null;
    searchTest('K55: front photo, "Erstellen", page closed, the form saved '
        '$label: the photos are ${uploadedAgain ? '' : 'not '}uploaded a '
        'second time', (tester) async {
      mockPathProvider();
      final photos = CountingPhotos();
      await openCollecting(
        tester,
        essen,
        hits: energyHits(),
        moreOverrides: [
          productPhotoRepositoryProvider.overrideWithValue(photos),
        ],
      );
      await openEnergyForm(tester);
      await fillEnergyValues(tester);
      await tester.ensureVisible(
        find.byKey(ManualProductPhotoSection.frontKey),
      );
      await tester.tap(find.byKey(ManualProductPhotoSection.frontKey));
      await settle(tester);
      await tester.tap(find.byKey(formSaveKey));
      await settle(tester);
      expect(
        find.byKey(const Key('eat_page_amount_field')),
        findsOneWidget,
        reason: 'the page of the food opens',
      );
      expect(photos.saved, hasLength(1), reason: 'uploaded once');

      await phoneBack(tester);
      expect(find.byKey(formNameKey), findsOneWidget, reason: 'the form again');
      if (field != null) await fillField(tester, field, value!);
      await tester.tap(find.byKey(formSaveKey));
      await settle(tester);
      expect(
        find.byKey(const Key('eat_page_amount_field')),
        findsOneWidget,
        reason: 'the page of the food opens again',
      );

      expect(
        photos.saved,
        hasLength(uploadedAgain ? 2 : 1),
        reason: uploadedAgain
            ? 'another name or barcode: uploaded again'
            : 'nothing changed: not uploaded again',
      );
      await tester.pump(const Duration(seconds: 11));
    });
  }
}
