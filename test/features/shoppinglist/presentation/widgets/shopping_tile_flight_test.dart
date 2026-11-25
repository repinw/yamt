import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_flight.dart';

final GlobalKey _target = GlobalKey();

Widget _app() => MaterialApp(
  home: Scaffold(
    body: Column(
      children: [
        Builder(
          builder: (context) => TextButton(
            onPressed: () => flyShoppingTile(context, _target),
            child: const Text('fly'),
          ),
        ),
        SizedBox(key: _target, width: 50, height: 20),
      ],
    ),
  ),
);

/// The boxes the overlays of the app draw: the flight is one of them.
int _overlayBoxes(WidgetTester tester) => find
    .descendant(of: find.byType(Overlay), matching: find.byType(IgnorePointer))
    .evaluate()
    .length;

void main() {
  testWidgets('the flight ends with its overlay entry gone', (tester) async {
    await tester.pumpWidget(_app());
    final before = _overlayBoxes(tester);

    await tester.tap(find.text('fly'));
    await tester.pump();
    expect(_overlayBoxes(tester), greaterThan(before));

    await tester.pump(
      AppShopping.tileFlight + const Duration(milliseconds: 50),
    );
    await tester.pump();

    expect(_overlayBoxes(tester), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an overlay that goes first does not break the flight', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('fly'));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(AppShopping.tileFlight);

    expect(tester.takeException(), isNull);
  });
}
