import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_prepared_meal_edit_coordinator.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';

/// The fake repository, but a delete can throw like a failed transaction.
class _ThrowingDeleteRepository extends FakePreparedMealTemplateRepository {
  bool throwOnDelete = false;

  @override
  Future<bool> delete(String templateId) {
    if (throwOnDelete) {
      throw StateError('The template was not deleted.');
    }
    return super.delete(templateId);
  }
}

void main() {
  late _ThrowingDeleteRepository repository;
  bool? result;

  Future<void> open(WidgetTester tester, PreparedMeal meal) async {
    repository = _ThrowingDeleteRepository();
    result = null;
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => FilledButton(
                key: const Key('save_template'),
                onPressed: () async {
                  result = await const InventoryPreparedMealEditCoordinator()
                      .saveTemplate(
                        context: context,
                        ref: ref,
                        meal: meal,
                        messenger: ScaffoldMessenger.of(context),
                      );
                },
                child: const Text('save'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('save_template')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> tapUndo(WidgetTester tester) async {
    // The message rises from the edge of the screen first.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Rückgängig'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  // The snack bar closes by its own timer.
  Future<void> letSnackBarGo(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 30));

  testWidgets('an invalid meal returns false without message or write', (
    tester,
  ) async {
    await open(tester, preparedMealTestData(name: '  '));

    await tapSave(tester);

    expect(result, isFalse);
    expect(find.text('Rezept gespeichert.'), findsNothing);
    expect(repository.writeCount, 0);
  });

  testWidgets('a failed save returns false without a message', (tester) async {
    await open(tester, preparedMealTestData());
    repository.failWrites = true;

    await tapSave(tester);

    expect(result, isFalse);
    expect(find.text('Rezept gespeichert.'), findsNothing);
    expect(repository.templates, isEmpty);
  });

  testWidgets('a save stores the template and offers an undo that deletes it', (
    tester,
  ) async {
    await open(tester, preparedMealTestData(name: ' Reisschale '));

    await tapSave(tester);

    expect(result, isTrue);
    expect(find.text('Rezept gespeichert.'), findsOneWidget);
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(repository.templates.single.name, 'Reisschale');

    await tapUndo(tester);

    expect(repository.templates, isEmpty);
    expect(find.text('Rückgängig fehlgeschlagen.'), findsNothing);
    await letSnackBarGo(tester);
  });

  testWidgets('an undo whose delete fails shows the failure', (tester) async {
    await open(tester, preparedMealTestData());
    await tapSave(tester);
    repository.failWrites = true;

    await tapUndo(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Rückgängig fehlgeschlagen.'), findsOneWidget);
    expect(repository.templates, hasLength(1));
    await letSnackBarGo(tester);
  });

  testWidgets('an undo whose delete throws does not throw', (tester) async {
    await open(tester, preparedMealTestData());
    await tapSave(tester);
    repository.throwOnDelete = true;

    await tapUndo(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Rückgängig fehlgeschlagen.'), findsOneWidget);
    expect(repository.templates, hasLength(1));
    await letSnackBarGo(tester);
  });

  testWidgets('an undo after the template was deleted elsewhere fails', (
    tester,
  ) async {
    await open(tester, preparedMealTestData());
    await tapSave(tester);
    repository.templates = const [];
    final writes = repository.writeCount;

    await tapUndo(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Rückgängig fehlgeschlagen.'), findsOneWidget);
    expect(repository.writeCount, writes);
    await letSnackBarGo(tester);
  });
}
