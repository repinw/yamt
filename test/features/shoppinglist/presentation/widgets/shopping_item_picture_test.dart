import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_picture.dart';

Widget _app({String? imageUrl, bool ticked = false}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: ShoppingItemPicture(
        icon: ShoppingItemIcon.values.first,
        size: 40,
        imageUrl: imageUrl,
        ticked: ticked,
      ),
    ),
  ),
);

void main() {
  testWidgets('no url shows the disc', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(ShoppingItemDisc), findsOneWidget);
    expect(find.byType(AppCachedNetworkImage), findsNothing);
  });

  testWidgets('a blank url shows the disc', (tester) async {
    await tester.pumpWidget(_app(imageUrl: '  '));
    expect(find.byType(ShoppingItemDisc), findsOneWidget);
    expect(find.byType(AppCachedNetworkImage), findsNothing);
  });

  testWidgets('a url shows the image, not the disc', (tester) async {
    await tester.pumpWidget(_app(imageUrl: 'https://x.test/m.jpg'));
    expect(find.byType(AppCachedNetworkImage), findsOneWidget);
    expect(find.byType(ShoppingItemDisc), findsNothing);
  });

  testWidgets('ticked shows the disc with the check mark, no image', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(imageUrl: 'https://x.test/m.jpg', ticked: true),
    );
    final disc = tester.widget<ShoppingItemDisc>(find.byType(ShoppingItemDisc));
    expect(disc.ticked, isTrue);
    expect(find.byType(AppCachedNetworkImage), findsNothing);
  });

  testWidgets('a load error shows the disc', (tester) async {
    await tester.pumpWidget(_app(imageUrl: 'https://x.test/m.jpg'));
    final image = tester.widget<AppCachedNetworkImage>(
      find.byType(AppCachedNetworkImage),
    );
    final context = tester.element(find.byType(AppCachedNetworkImage));
    final fallback = image.errorBuilder!(context, Exception('x'), null);
    expect(fallback, isA<ShoppingItemDisc>());
    expect((fallback as ShoppingItemDisc).ticked, isFalse);
  });
}
