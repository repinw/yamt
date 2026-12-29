import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';

import 'tiles_harness.dart';

/// Every text of the start page and the five pages behind its tiles.
Future<List<String>> _allTexts(WidgetTester tester) async {
  await pumpTiles(tester);
  final texts = <String>[];
  void collect() => texts.addAll([
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
  ]);
  collect();
  for (final path in [
    AppRoutes.homeProgressWeight,
    AppRoutes.homeProgressTdee,
    AppRoutes.homeProgressWeek,
    AppRoutes.homeProgressBeforeAfter,
    AppRoutes.homeProgressTraining,
  ]) {
    await openTile(tester, path);
    collect();
    await goBack(tester);
  }
  return texts;
}

void main() {
  testWidgets('K11: Fortschritt says Verbrauch and Rückblick', (tester) async {
    final texts = await _allTexts(tester);

    expect(texts, contains('Verbrauch'));
    expect(texts, contains(contains('Rückblick')));
    expect(texts, everyElement(isNot(contains('TDEE'))));
    expect(texts, everyElement(isNot(contains('Check-in'))));
  });

  testWidgets('K13: no text uses Ø', (tester) async {
    expect(await _allTexts(tester), everyElement(isNot(contains('Ø'))));
  });
}
