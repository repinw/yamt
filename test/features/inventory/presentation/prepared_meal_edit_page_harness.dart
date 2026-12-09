import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';

/// The save button of the meal editor.
FilledButton editorSaveButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(PreparedMealEditPage.saveKey));

/// Scrolls [finder] into view, taps it and lets the page settle.
Future<void> tapEditor(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens the editor of [meal] over a Vorrat of [items]; the list gets what
/// the editor saves.
Future<List<PreparedMealEditResult?>> openMealEditor(
  WidgetTester tester,
  PreparedMeal meal,
  List<InventoryItem> items,
) async {
  final results = <PreparedMealEditResult?>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Signed out: the Vorrat controller reads only the fake.
        authStateChangesProvider.overrideWithValue(
          const AsyncData<User?>(null),
        ),
        userProfileProvider.overrideWithValue(const AsyncData(null)),
        firebaseFirestoreProvider.overrideWith((ref) => null),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(items),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          // The page only reads the Vorrat, as the pages that open it keep it
          // loaded.
          body: Consumer(
            builder: (context, ref, _) {
              ref.watch(inventoryItemsControllerProvider);
              return TextButton(
                onPressed: () async => results.add(
                  await showPreparedMealEditPage(context, meal: meal),
                ),
                child: const Text('edit'),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('edit'));
  await tester.pumpAndSettle();
  return results;
}
