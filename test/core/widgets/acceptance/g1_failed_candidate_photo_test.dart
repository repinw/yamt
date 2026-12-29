import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_rows.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/item_icon_finders.dart';

const _known = 'Milch';
const _unknown = 'Pandanblatt';

const _places = ['recipe food pick', 'receipt candidate'];

Widget _thumbnail(String place, String name, String photo, bool known) =>
    switch (place) {
      'recipe food pick' => RecipeFoodRow(
        title: name,
        imageUrl: photo,
        onTap: () {},
      ),
      _ => ProductCandidateThumbnail(
        product: ProductCandidate(id: 'p1', name: name, imageUrl: photo),
      ),
    };

void main() {
  testWidgets('G1/G13: a product photo that fails to load shows the known '
      'drawn icon, else the letter, in the recipe food pick and the '
      'receipt candidate', (tester) async {
    // The image cache finds its folder; the test client then answers every
    // request with status 400, and the photos fail.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(itemIconsProvider.notifier).report('inventory', const [
      (
        itemId: 'v1',
        name: _known,
        icon: ItemIcon(name: 'milch', generation: 1),
      ),
    ]);
    final keys = <(String, bool), Key>{};
    final rows = <Widget>[];
    var count = 0;
    for (final place in _places) {
      for (final known in [true, false]) {
        final key = ValueKey<String>('$place-$known');
        keys[(place, known)] = key;
        rows.add(
          KeyedSubtree(
            key: key,
            child: _thumbnail(
              place,
              known ? _known : _unknown,
              'https://example.test/photo-${count++}.jpg',
              known,
            ),
          ),
        );
      }
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(body: ListView(children: rows)),
        ),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    // The photos cannot be loaded: that is the failure the widgets must
    // answer with a fallback.
    while (tester.takeException() != null) {}

    final failures = <String>[];
    for (final MapEntry(key: (place, known), value: key) in keys.entries) {
      final scope = find.byKey(key);
      try {
        if (known) {
          expect(iconIn(scope, 'milch'), findsOneWidget, reason: 'the drawing');
        } else {
          expect(anyIconIn(scope), findsNothing, reason: 'no drawing');
          expect(
            find.descendant(of: scope, matching: find.text('P')),
            findsOneWidget,
            reason: 'the letter "P"',
          );
        }
      } on TestFailure catch (failure) {
        failures.add(
          '$place, ${known ? 'known icon' : 'no icon'}: ${failure.message}',
        );
      }
    }
    // Ends the 10 s clean-up timer of the image cache.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 11));
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
