import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_suggestion_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  const suggestion = ProductCandidate(id: 'p1', name: 'Bananen lose');

  Future<void> pumpTile(WidgetTester tester, {VoidCallback? onAccept}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReceiptItemSuggestionTile(
            suggestion: suggestion,
            onAccept: onAccept,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the name of the suggested product', (tester) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.text('Bananen lose'), findsOneWidget);
  });

  testWidgets('tapping the tile calls onAccept once', (tester) async {
    var accepted = 0;
    await pumpTile(tester, onAccept: () => accepted++);

    await tester.tap(find.text('Bananen lose'));

    expect(accepted, 1);
  });

  testWidgets('describes the action for screen readers', (tester) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.byTooltip('Vorschlag übernehmen'), findsOneWidget);
  });
}
