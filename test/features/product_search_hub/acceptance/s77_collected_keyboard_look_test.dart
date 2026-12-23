// K38 (S72, S74): with something collected, at large text on a small screen,
// while the keyboard opens: nothing overflows, the save button is fully above
// the keyboard, and at the highest keyboard and text 2.0 a food row still
// shows at least in part.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _screen = 640.0;

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.3, 2.0]) {
    for (final page in ['start', 'hits']) {
      searchTest('K38 (S72, S74): text $scale, 360 x 640 dp, $page, '
          'something collected, the keyboard opens: no exception, the save '
          'button above the keyboard', (tester) async {
        await openCollecting(
          tester,
          essen,
          theme: AppTheme.light(),
          width: 360,
          textScale: scale,
          vorrat: [
            for (var i = 0; i < 8; i++)
              vorratFood('Lebensmittel $i', manual: true),
          ],
          hits: [
            for (var i = 0; i < 8; i++)
              hit(
                'Apfel',
                brand: 'Marke $i',
                serving: 90,
                nutrition: fullLabel(50.0 + i),
              ),
          ],
        );
        tester.view.physicalSize = const Size(360 * 3, _screen * 3);
        addTearDown(tester.view.resetViewInsets);
        await tester.pump();
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Marke 0');
        if (page == 'hits') await typeSearch(tester, 'Apfel');

        for (final height in [0.0, 100.0, 200.0, 300.0]) {
          tester.view.viewInsets = FakeViewPadding(bottom: height * 3);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          final where = 'keyboard $height dp';

          expect(tester.takeException(), isNull, reason: '$where: no overflow');
          final save = find.byKey(ProductSearchCollectionBar.saveKey);
          expect(save, findsOneWidget, reason: '$where: the save button');
          final rect = tester.getRect(save);
          expect(rect.top, greaterThanOrEqualTo(0), reason: where);
          expect(
            rect.bottom,
            lessThanOrEqualTo(_screen - height + 0.5),
            reason: '$where: the save button fully above the keyboard',
          );
          if (height == 300 && scale == 2.0) {
            final barTop = tester.getRect(barOf(1).first).top;
            final visible = [
              for (var i = 0; i < searchRows.evaluate().length; i++)
                tester.getRect(searchRows.at(i)),
            ].where((r) => r.top < barTop - 1 && r.bottom > 1);
            expect(
              visible,
              isNotEmpty,
              reason: '$where, text 2.0: a food row shows at least in part',
            );
          }
        }
      });
    }
  }
}
