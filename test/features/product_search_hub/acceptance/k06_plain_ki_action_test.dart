import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_harness.dart';

const _aiKey = Key('product_search_hub_search_ai_action');

void main() {
  testWidgets('K6: the action at the bottom, beside "Selbst eintragen", reads '
      '"Mit KI schätzen", not "KI"', (tester) async {
    await openSearchHub(tester, const ProductSearchHubRouteArgs.diary());

    expect(
      find.descendant(
        of: find.byKey(_aiKey),
        matching: find.text('Mit KI schätzen'),
      ),
      findsOneWidget,
    );
    expect(find.text('KI'), findsNothing);
    // Changed by #940 (K13): at the bottom of the page, beside the other
    // action, not under the search field.
    final ai = tester.getCenter(find.text('Mit KI schätzen'));
    final own = tester.getCenter(find.text('Selbst eintragen'));
    expect(own.dy, closeTo(ai.dy, 2), reason: 'side by side');
    expect(ai.dy, greaterThan(900 * 0.7), reason: 'at the bottom');
  });
}
