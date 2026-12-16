import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/presentation/controllers/rest_to_stock_question_controller.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_rest_to_stock_question_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/fake_rest_to_stock_question_repository.dart';

void main() {
  late ProviderContainer container;

  Future<void> pumpTile(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [
        restToStockQuestionRepositoryProvider.overrideWithValue(
          FakeRestToStockQuestionRepository(),
        ),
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
          home: Scaffold(body: SettingsRestToStockQuestionTile()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder rowSwitch() => find.descendant(
    of: find.byKey(SettingsPageKeys.restToStockQuestionTile),
    matching: find.byType(Switch),
  );

  bool askIsOn() => container.read(restToStockQuestionControllerProvider);

  testWidgets('shows on at first', (tester) async {
    await pumpTile(tester);

    expect(tester.widget<Switch>(rowSwitch()).value, isTrue);
  });

  testWidgets('K31: shows the title and the subtitle', (tester) async {
    await pumpTile(tester);

    expect(find.text('Rest-Frage nach dem Essen'), findsOneWidget);
    expect(
      find.text(
        'Nach dem Essen fragen, ob der Rest einer Packung in den Vorrat '
        'kommt',
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping the row flips the setting', (tester) async {
    await pumpTile(tester);

    await tester.tap(find.byKey(SettingsPageKeys.restToStockQuestionTile));
    await tester.pumpAndSettle();
    expect(askIsOn(), isFalse);
    expect(tester.widget<Switch>(rowSwitch()).value, isFalse);

    await tester.tap(find.byKey(SettingsPageKeys.restToStockQuestionTile));
    await tester.pumpAndSettle();
    expect(askIsOn(), isTrue);
  });

  testWidgets('tapping the switch flips the setting', (tester) async {
    await pumpTile(tester);

    await tester.tap(rowSwitch());
    await tester.pumpAndSettle();
    expect(askIsOn(), isFalse);

    await tester.tap(rowSwitch());
    await tester.pumpAndSettle();
    expect(askIsOn(), isTrue);
  });
}
