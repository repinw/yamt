import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_import_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_import_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_shopping_shelf_choice_repository.dart';
import '../../test/helpers/household_members_overrides.dart';
import '../../test/helpers/memory_app_preferences.dart';

const _answer = '''
{"items": [
  {"name": "Haferflocken", "quantity": 1, "shelf": "pantry"}
 ],
 "skipped": []}
''';

/// Pumps until [finder] matches, at most five seconds.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}

/// Pumps until [finder] no longer matches, at most five seconds.
Future<void> _waitGone(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isNotEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsNothing);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renaming a product in the import review goes through the '
      'input sheet', (tester) async {
    final repository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        shoppingShelfChoiceRepositoryProvider.overrideWithValue(
          FakeShoppingShelfChoiceRepository(),
        ),
        shoppingListImportRepositoryProvider.overrideWithValue(
          ShoppingListImportRepository(templateClient: (_) async => _answer),
        ),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        ...householdMembersOverrides(memberCount: 1),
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
          home: ShoppingImportPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ShoppingImportKeys.textField),
      'Haferflocken',
    );
    await tester.pump();
    await tester.tap(find.byKey(ShoppingImportKeys.readButton));
    await _waitFor(tester, find.byKey(ShoppingImportKeys.foundCount));

    final name = find.byKey(ShoppingImportKeys.rowName(0));
    Finder named(String text) =>
        find.descendant(of: name, matching: find.text(text));
    expect(named('Haferflocken'), findsOneWidget);

    // The X closes the sheet and the name stays.
    await tester.tap(name);
    await _waitFor(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    expect(find.text('Name ändern'), findsOneWidget);
    await tester.tap(find.byKey(AppSheet.closeKey));
    await _waitGone(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    expect(named('Haferflocken'), findsOneWidget);

    // The button saves the typed name.
    await tester.tap(name);
    await _waitFor(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppInputSheet.fieldKey),
      'Haferflocken zart',
    );
    await tester.pump();
    await tester.tap(find.byKey(AppInputSheet.submitKey));
    await _waitGone(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    expect(named('Haferflocken zart'), findsOneWidget);

    // The done key of the keyboard saves the trimmed name.
    await tester.tap(name);
    await _waitFor(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppInputSheet.fieldKey), '  Dinkel  ');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _waitGone(tester, find.byKey(AppInputSheet.fieldKey));
    await tester.pumpAndSettle();
    expect(named('Dinkel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
