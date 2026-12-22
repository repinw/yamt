import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

import '../../helpers/memory_app_preferences.dart';

/// Whether [svg] decodes and leaves at least one pixel on a 48 x 48 canvas.
Future<bool> _paintsSomething(String svg) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final image = await info.picture.toImage(48, 48);
  final bytes = await image.toByteData();
  image.dispose();
  info.picture.dispose();
  for (var alpha = 3; alpha < bytes!.lengthInBytes; alpha += 4) {
    if (bytes.getUint8(alpha) > 0) return true;
  }
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled drawing decodes and paints something', () async {
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      ],
    );
    addTearDown(container.dispose);
    final set = await ItemIconRepository(
      client: container.read(itemIconHttpClientProvider),
      preferences: MemoryAppPreferences(),
      assets: rootBundle,
    ).loadBundledIconSet();

    final blank = <String>[];
    for (final MapEntry(key: name, value: svg) in set.drawings.entries) {
      if (!await _paintsSomething(svg)) blank.add(name);
    }

    expect(set.drawings, isNotEmpty);
    expect(blank, isEmpty);
  });

  for (final (label, svg) in [
    ('is no drawing', 'this is not a drawing'),
    ('is cut off', '<svg xmlns="http://www.w3.org/2000/svg"><path d="M1'),
  ]) {
    testWidgets('a drawing that $label shows the letter', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            itemIconDrawingsProvider.overrideWith((ref) async => {'x': svg}),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Center(
              child: SizedBox.square(
                dimension: 48,
                child: AppItemPicture(name: 'Feta', icon: 'x'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.byKey(AppItemPicture.iconKey('x')), findsNothing);
    });
  }
}
