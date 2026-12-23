// The chosen state of the tile: a ring and a check mark on the photo when
// chosen; no ring and no check mark when not chosen or not selectable.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, {bool? selected}) async {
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
              selected: selected,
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

Finder _checkMark() => _inTile(find.byIcon(Icons.check_circle_rounded));

Finder _anyMark() => _inTile(
  find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        (widget.icon == Icons.check_circle_rounded ||
            widget.icon == Icons.radio_button_unchecked_rounded),
  ),
);

void main() {
  testWidgets('chosen: a ring and a check mark on the photo square', (
    tester,
  ) async {
    await _pump(tester, selected: true);

    final square = tester.getRect(find.byKey(KitchenUtensilTile.squareKey));
    expect(_ring(), findsOneWidget);
    expect(_checkMark(), findsOneWidget);
    expect(
      square.contains(tester.getCenter(_checkMark())),
      isTrue,
      reason: 'the mark stands on the photo',
    );
    expect(
      tester.getRect(_ring()).size,
      square.size,
      reason: 'the ring runs around the photo',
    );
  });

  testWidgets('not selectable (null): no ring, no mark', (tester) async {
    await _pump(tester);

    expect(_ring(), findsNothing);
    expect(_anyMark(), findsNothing);
  });

  testWidgets('not chosen (false): no ring and no check mark', (tester) async {
    await _pump(tester, selected: false);

    expect(_ring(), findsNothing);
    expect(_checkMark(), findsNothing);
  });
}
