import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/household_members_overrides.dart';
import '../acceptance/acceptance_harness.dart';

Future<ShoppingAcceptance> _pump(WidgetTester tester) => pumpShoppingPage(
  tester,
  members: 2,
  items: [entry('Milk'), entry('Bread'), entry('Deo', isPrivate: true)],
);

Finder _scope(String name) => find.byKey(ShoppingListPageKeys.scope(name));

Future<void> _show(WidgetTester tester, String scope) =>
    tapAndSettle(tester, _scope(scope));

void main() {
  testWidgets('finishing takes only the cart of the list shown', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _show(tester, 'both');
    for (final id in ['Milk', 'Deo']) {
      await tapAndSettle(tester, tileOf(id));
    }

    await _show(tester, 'household');
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.finishButton));
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.finishConfirmButton),
    );

    expect(app.repository.savedItems.map((item) => item.name), [
      'Bread',
      'Deo',
    ]);
  });

  testWidgets('the list shown is kept for the next visit', (tester) async {
    final first = await _pump(tester);
    await _show(tester, 'private');

    await tester.pumpWidget(const SizedBox());
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(first.repository),
        shoppingShelfChoiceRepositoryProvider.overrideWithValue(first.shelves),
        appPreferencesProvider.overrideWithValue(first.preferences),
        ...householdMembersOverrides(memberCount: 2),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShoppingListPage(),
        ),
      ),
    );
    await settle(tester);

    expect(tileOf('Deo'), findsOneWidget);
    expect(tileOf('Milk'), findsNothing);
  });

  testWidgets('a private list that failed shows a retry there, not on the '
      'household list', (tester) async {
    final app = await _pump(tester);
    app.repository
      ..privateUnreadable = true
      ..emitWatchItems([entry('Milk'), entry('Bread')]);
    await settle(tester);
    final retry = find.byKey(ShoppingListPageKeys.privateRetryButton);
    expect(retry, findsNothing);

    await _show(tester, 'private');
    expect(retry, findsOneWidget);

    app.repository.privateUnreadable = false;
    await tapAndSettle(tester, retry);
    expect(retry, findsNothing);
  });
}
