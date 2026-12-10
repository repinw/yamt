import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_rename_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../core/widgets/acceptance/acceptance_harness.dart'
    show closeButtonBySemantics;

const _openKey = Key('u3_open');
const _keyboard = 300.0;

class _Outcome {
  bool done = false;
  String? value;
}

void main() {
  late _Outcome outcome;

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800)
      ..viewInsets = const FakeViewPadding(bottom: _keyboard);
    addTearDown(tester.view.reset);
    outcome = _Outcome();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  key: _openKey,
                  onPressed: () async {
                    final name = await showShoppingImportRenameSheet(
                      context,
                      'Haferflocken',
                    );
                    outcome
                      ..done = true
                      ..value = name;
                  },
                  child: const Text('Öffnen'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('U3: a sheet "Name ändern" opens, no dialog', (tester) async {
    await open(tester);

    expect(find.text('Name ändern'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('U3: the field holds "Haferflocken", has focus, keyboard open', (
    tester,
  ) async {
    await open(tester);

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.controller.text, 'Haferflocken');
    expect(editable.focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('U3: "Speichern" stands beside the field above the keyboard', (
    tester,
  ) async {
    await open(tester);

    final field = tester.getRect(find.byType(TextField));
    final button = tester.getRect(find.text('Speichern'));
    expect(button.left, greaterThanOrEqualTo(field.right - 1));
    expect(button.center.dy, inInclusiveRange(field.top, field.bottom));
    expect(button.bottom, lessThanOrEqualTo(800 - _keyboard));
  });

  testWidgets('U3: typing and "Speichern" names the product', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Haferflocken zart');

    await tester.tap(find.text('Speichern'));
    await settle(tester);

    expect(outcome.value, 'Haferflocken zart');
  });

  testWidgets('U3: spaces are trimmed, the done key saves', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '  Dinkel  ');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(outcome.value, 'Dinkel');
  });

  testWidgets('U3: an empty field keeps the name', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '');

    await tester.tap(find.text('Speichern'));
    await settle(tester);

    expect(outcome.done, isTrue);
    expect(outcome.value, isNull);
  });

  testWidgets('U3: the X, the scrim and back keep the name', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final way in ['x', 'scrim', 'back']) {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'Anders');
      switch (way) {
        case 'x':
          await tester.tap(closeButtonBySemantics(tester));
        case 'scrim':
          await tester.tapAt(const Offset(200, 20));
        default:
          await tester.binding.handlePopRoute();
      }
      await settle(tester);
      expect(outcome.done, isTrue, reason: way);
      expect(outcome.value, isNull, reason: way);
    }
    semantics.dispose();
  });

  testWidgets('U3: no "Abbrechen" button', (tester) async {
    await open(tester);

    expect(find.text('Abbrechen'), findsNothing);
  });
}
