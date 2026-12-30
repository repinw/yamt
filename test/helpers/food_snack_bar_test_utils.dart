import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';

/// Expects the snack bar [message] with the picture of the food [name] in
/// its ring, not a check mark (core/widgets SB3), and its name in the message
/// or below it. With [icon] the picture carries that drawn icon.
void expectFoodSnackBar(
  WidgetTester tester,
  String message,
  String name, {
  ItemIcon? icon,
}) {
  final card = find.byType(AppSnackBarCard);
  expect(card, findsOneWidget);
  expect(
    // A date is held together by spaces that do not break.
    tester.widget<AppSnackBarCard>(card).message.replaceAll('\u00A0', ' '),
    message,
  );
  if (!message.contains(name)) {
    expect(tester.widget<AppSnackBarCard>(card).detail, name);
  }
  expect(
    find.descendant(
      of: card,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppFoodPicture &&
            widget.name == name &&
            (icon == null || widget.icon == icon),
      ),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(of: card, matching: find.byIcon(Icons.check_rounded)),
    findsNothing,
  );
}
