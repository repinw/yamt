import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/inventory/presentation/controllers/rest_to_stock_question_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_rest_to_stock_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/memory_app_preferences.dart';

void main() {
  late ProviderContainer container;
  bool? answer;

  Future<void> pumpAndOpen(WidgetTester tester) async {
    answer = null;
    container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => unawaited(
                showInventoryRestToStockDialog(
                  context,
                  container: container,
                  rest: '300 g',
                ).then((value) => answer = value),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder dialogSwitch() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(Switch),
  );

  bool askIsOn() => container.read(restToStockQuestionControllerProvider);

  testWidgets('the switch is off when the dialog opens', (tester) async {
    await pumpAndOpen(tester);

    expect(tester.widget<Switch>(dialogSwitch()).value, isFalse);
  });

  testWidgets('switch on and "Nein" turns the question off, answer false', (
    tester,
  ) async {
    await pumpAndOpen(tester);

    await tester.tap(dialogSwitch());
    await tester.pump();
    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    expect(askIsOn(), isFalse);
    expect(answer, isFalse);
  });

  testWidgets('switch on and "In den Vorrat" turns the question off, answer '
      'true', (tester) async {
    await pumpAndOpen(tester);

    await tester.tap(dialogSwitch());
    await tester.pump();
    await tester.tap(find.byKey(inventoryRestToStockYesKey));
    await tester.pumpAndSettle();

    expect(askIsOn(), isFalse);
    expect(answer, isTrue);
  });

  testWidgets('a button with the switch off leaves the question on', (
    tester,
  ) async {
    await pumpAndOpen(tester);

    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    expect(askIsOn(), isTrue);
  });

  testWidgets('K30: dismissed without a button, switch on: the question is '
      'turned off, answer false', (tester) async {
    await pumpAndOpen(tester);

    await tester.tap(dialogSwitch());
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(askIsOn(), isFalse);
    expect(answer, isFalse);
  });

  testWidgets('the switch is off again each time the dialog opens', (
    tester,
  ) async {
    await pumpAndOpen(tester);
    await tester.tap(dialogSwitch());
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(dialogSwitch()).value, isFalse);
  });
}
