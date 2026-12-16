import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_rest_to_stock_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/fake_rest_to_stock_question_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeRestToStockQuestionRepository stored;
  bool? answer;

  Future<void> pumpAndOpen(
    WidgetTester tester, {
    String food = 'Magerquark',
  }) async {
    answer = null;
    stored = FakeRestToStockQuestionRepository();
    container = ProviderContainer(
      overrides: [
        restToStockQuestionRepositoryProvider.overrideWithValue(stored),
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
                  food: food,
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

  bool askIsOn() => stored.enabled;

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

  testWidgets('K49: dismissed without a button, switch on: the question is '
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

  testWidgets('a phone with text scale 2.0 and a long food name shows the '
      'dialog without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpAndOpen(
      tester,
      food:
          'Bio Haferdrink ungesüßt mit Calcium und Vitamin D im '
          'Mehrwegglas aus regionaler Herstellung',
    );

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Nein'), findsOneWidget);
    expect(find.byKey(inventoryRestToStockYesKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
