import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_harness.dart';

const _aiKey = Key('product_search_hub_search_ai_action');

void main() {
  testWidgets('K6: the action under the search field reads "Mit KI '
      'schätzen", not "KI"', (tester) async {
    await openSearchHub(tester, const ProductSearchHubRouteArgs.diary());

    expect(
      find.descendant(
        of: find.byKey(_aiKey),
        matching: find.text('Mit KI schätzen'),
      ),
      findsOneWidget,
    );
    expect(find.text('KI'), findsNothing);
  });
}
