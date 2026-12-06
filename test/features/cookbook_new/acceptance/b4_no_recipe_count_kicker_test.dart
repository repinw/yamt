import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

void main() {
  testWidgets('B4: Kochbuch with 4 recipes shows no "4 Rezepte" above the '
      'title', (tester) async {
    final shopping = FakeShoppingListRepository();
    addTearDown(shopping.dispose);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(
            templates: [
              for (final (i, name) in [
                'Linsensuppe',
                'Pizza',
                'Curry',
                'Salat',
              ].indexed)
                preparedMealTestData(
                  id: 'recipe-$i',
                  name: name,
                ).copyWith(recipeIngredients: const ['200 g Zutat']),
            ],
          ),
        ),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(const []),
        ),
        shoppingListRepositoryProvider.overrideWithValue(shopping),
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
          home: CookbookPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kochbuch'), findsOneWidget);
    expect(find.text('4 Rezepte'), findsNothing);
    expect(
      find.textContaining(RegExp(r'^\d+ Rezepte?$', caseSensitive: false)),
      findsNothing,
    );
  });
}
