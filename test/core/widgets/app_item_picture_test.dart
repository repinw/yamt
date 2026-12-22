import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

import '../../helpers/fake_item_icon_server.dart';

// AppItemPicture: a blank image address is no picture, so the icon or the
// letter shows (the case of the deleted shopping_item_picture_test).

Future<void> _pump(
  WidgetTester tester, {
  String? icon,
  String? imageUrl,
}) async {
  final server = FakeItemIconServer();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [itemIconHttpClientProvider.overrideWithValue(server.client)],
      child: MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 48,
            height: 48,
            child: AppItemPicture(
              name: 'Milch',
              icon: icon,
              imageUrl: imageUrl,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  for (final blank in ['', '   ']) {
    testWidgets('a blank image address "$blank" shows the letter', (
      tester,
    ) async {
      await _pump(tester, imageUrl: blank);

      expect(
        find.descendant(
          of: find.byType(AppImagePlaceholder),
          matching: find.text('M'),
        ),
        findsOneWidget,
      );
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a blank image address "$blank" shows the icon when there '
        'is one', (tester) async {
      await _pump(tester, icon: 'milch', imageUrl: blank);

      expect(find.byKey(AppItemPicture.iconKey('milch')), findsOneWidget);
      expect(find.byType(AppImagePlaceholder), findsNothing);
    });
  }
}
