// The tile alone: no ring and no mark on the photo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 170,
            child: KitchenUtensilTile(
              utensil: KitchenUtensil(
                id: 'a',
                name: 'Sieb',
                weightGrams: 300,
                createdAt: DateTime.utc(2026, 4),
                updatedAt: DateTime.utc(2026, 4),
              ),
              onTap: () {},
            ),
          ),
        ),
      ),
    ),
  );
}

Finder _inTile(Finder matching) =>
    find.descendant(of: find.byType(KitchenUtensilTile), matching: matching);

Finder _ring() => _inTile(
  find.byWidgetPredicate((widget) {
    if (widget is! DecoratedBox) return false;
    final decoration = widget.decoration;
    return decoration is BoxDecoration &&
        decoration.border?.top.width == AppSizes.selectedBorder;
  }),
);

Finder _anyMark() => _inTile(
  find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        (widget.icon == Icons.check_circle_rounded ||
            widget.icon == Icons.radio_button_unchecked_rounded),
  ),
);

void main() {
  testWidgets('a tile that is not selectable shows no ring and no mark', (
    tester,
  ) async {
    await _pump(tester);

    expect(_ring(), findsNothing);
    expect(_anyMark(), findsNothing);
  });
}
