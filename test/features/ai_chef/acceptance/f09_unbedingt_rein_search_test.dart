// Acceptance tests of core theme CRITERIA F9 ("Unbedingt rein" gets a
// microphone and an x). Expectations come from the criterion only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_must_use_sheet.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_voice_search_service.dart';

final _today = DateTime(2026, 12, 28);

InventoryItem _item(String id, String name) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime(2026, 12, 20),
  storeName: 'Test',
  quantity: 1,
);

/// The icons of the shared search field: the microphone (also while it
/// listens), the x and the magnifier.
final Finder _microphone = find.descendant(
  of: find.byType(AiChefMustUseSheet),
  matching: find.byWidgetPredicate(
    (w) =>
        w is Icon &&
        (w.icon == Icons.mic_none_rounded || w.icon == Icons.mic_rounded),
  ),
);
final Finder _clear = find.descendant(
  of: find.byType(AiChefMustUseSheet),
  matching: find.byIcon(Icons.close_rounded),
);
final Finder _magnifier = find.descendant(
  of: find.byType(AiChefMustUseSheet),
  matching: find.byIcon(Icons.search_rounded),
);

Finder _row(String id) => find.byKey(AiChefMustUseSheet.rowKey(id));

bool _ticked(WidgetTester tester, String id) => tester
    .widget<Checkbox>(
      find.descendant(of: _row(id), matching: find.byType(Checkbox)),
    )
    .value!;

Future<FakeVoiceSearchService> _pumpSheet(WidgetTester tester) async {
  final voice = FakeVoiceSearchService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [voiceSearchServiceProvider.overrideWithValue(voice)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AiChefMustUseSheet(
            items: [
              _item('reis', 'Reis'),
              _item('linsen', 'Linsen'),
              _item('tofu', 'Tofu'),
            ],
            selectedIds: const {'linsen'},
            today: _today,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return voice;
}

void main() {
  testWidgets('F9: nothing typed shows magnifier, hint and microphone, no x', (
    tester,
  ) async {
    await _pumpSheet(tester);

    expect(_magnifier, findsOneWidget);
    expect(find.text('Im Vorrat suchen'), findsOneWidget);
    expect(_microphone, findsOneWidget);
    expect(_clear, findsNothing);
  });

  testWidgets('F9: typing "Re" lists only Reis, the x takes the microphone '
      'place', (tester) async {
    await _pumpSheet(tester);
    final micCenter = tester.getCenter(_microphone);

    await tester.enterText(find.byKey(AiChefMustUseSheet.searchKey), 'Re');
    await tester.pump();

    expect(_row('reis'), findsOneWidget);
    expect(_row('linsen'), findsNothing);
    expect(_row('tofu'), findsNothing);
    expect(_clear, findsOneWidget);
    expect(_microphone, findsNothing, reason: 'x and microphone not together');
    expect(tester.getCenter(_clear), micCenter);
  });

  testWidgets('F9: the x empties the field, all show again, Linsen stays '
      'ticked, microphone is back', (tester) async {
    await _pumpSheet(tester);
    await tester.enterText(find.byKey(AiChefMustUseSheet.searchKey), 'Re');
    await tester.pump();

    await tester.tap(_clear);
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(AiChefMustUseSheet.searchKey),
    );
    expect(field.controller!.text, isEmpty);
    expect(_row('reis'), findsOneWidget);
    expect(_row('linsen'), findsOneWidget);
    expect(_row('tofu'), findsOneWidget);
    expect(_ticked(tester, 'linsen'), isTrue);
    expect(_ticked(tester, 'reis'), isFalse);
    expect(_ticked(tester, 'tofu'), isFalse);
    expect(_microphone, findsOneWidget);
    expect(_clear, findsNothing);
  });

  testWidgets('F9: "Übernehmen (1)" still counts Linsen after the x', (
    tester,
  ) async {
    await _pumpSheet(tester);
    expect(find.text('Übernehmen (1)'), findsOneWidget);

    await tester.enterText(find.byKey(AiChefMustUseSheet.searchKey), 'Re');
    await tester.pump();
    await tester.tap(_clear);
    await tester.pump();

    expect(find.text('Übernehmen (1)'), findsOneWidget);
  });

  testWidgets('F9: saying "Tofu" fills the field and lists Tofu only', (
    tester,
  ) async {
    final voice = await _pumpSheet(tester);

    await tester.tap(_microphone);
    await tester.pump();
    expect(voice.starts, 1);
    voice.say('Tofu');
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(AiChefMustUseSheet.searchKey),
    );
    expect(field.controller!.text, 'Tofu');
    expect(_row('tofu'), findsOneWidget);
    expect(_row('reis'), findsNothing);
    expect(_row('linsen'), findsNothing);
  });

  testWidgets('F9: the microphone is not allowed: the message stands under '
      'the field inside the sheet', (tester) async {
    final voice = await _pumpSheet(tester);
    voice.failure = VoiceSearchFailure.permissionDenied;

    await tester.tap(_microphone);
    await tester.pump();
    await tester.pump();

    final message = find.descendant(
      of: find.byType(AiChefMustUseSheet),
      matching: find.textContaining('Mikrofonzugriff'),
    );
    expect(message, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      tester.getRect(message).top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(AiChefMustUseSheet.searchKey)).bottom - 1,
      ),
    );
  });

  testWidgets('F9: the message goes as soon as the microphone listens '
      'again', (tester) async {
    final voice = await _pumpSheet(tester);
    voice.failure = VoiceSearchFailure.permissionDenied;
    await tester.tap(_microphone);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mikrofonzugriff'), findsOneWidget);

    voice.failure = null;
    await tester.tap(_microphone);
    await tester.pump();

    expect(voice.isListening, isTrue);
    expect(find.textContaining('Mikrofonzugriff'), findsNothing);
  });

  testWidgets('F9 must not: x and microphone never stand side by side', (
    tester,
  ) async {
    await _pumpSheet(tester);

    for (final text in ['', 'Re', 'Linsen', '']) {
      await tester.enterText(find.byKey(AiChefMustUseSheet.searchKey), text);
      await tester.pump();
      final both =
          _clear.evaluate().isNotEmpty && _microphone.evaluate().isNotEmpty;
      expect(both, isFalse, reason: 'text "$text"');
    }
  });
}
