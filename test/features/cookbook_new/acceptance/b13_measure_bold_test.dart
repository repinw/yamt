// B13: a measure in words is bold like an amount; the text stays word for
// word.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient_tile.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../support/prepared_meal_test_data.dart';

RecipeIngredientLine _line(String text) => buildRecipeView(
  recipeId: 'r1',
  templates: AsyncData([
    preparedMealTestData(
      id: 'r1',
      name: 'Test',
      totalPortions: 2,
    ).copyWith(components: const [], recipeIngredients: [text]),
  ]),
  items: const AsyncData([]),
  parser: const TemplateIngredientParser(),
  localeCode: 'de',
  portions: null,
).requireValue!.lines.single;

/// The parts of the line's text on the tile with their weight.
Future<List<(String, FontWeight)>> _parts(
  WidgetTester tester,
  String line, {
  RecipeLineState? state,
  bool isOmittedLastTime = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecipeIngredientTile(
            line: _line(line),
            state: state,
            isOmittedLastTime: isOmittedLastTime,
            showPicture: false,
          ),
        ),
      ),
    ),
  );
  final text = tester.widget<RichText>(find.byType(RichText).first).text;
  final parts = <(String, FontWeight)>[];
  void read(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span case TextSpan(:final text, :final children)) {
      if (text != null) {
        parts.add((text, style.fontWeight ?? FontWeight.normal));
      }
      for (final child in children ?? const <InlineSpan>[]) {
        read(child, style);
      }
    }
  }

  read(text, const TextStyle());
  return parts;
}

String _whole(List<(String, FontWeight)> parts) =>
    parts.map((part) => part.$1).join();

/// What of the line is bolder than the food of a plain line.
String _bold(List<(String, FontWeight)> parts, FontWeight plain) => [
  for (final (text, weight) in parts)
    if (weight.value > plain.value) text,
].join().trim();

void main() {
  Future<(FontWeight, FontWeight)> weights(WidgetTester tester) async {
    final parts = await _parts(tester, '500 g Mehl');
    return (parts.first.$2, parts.last.$2);
  }

  const measures = {
    '1 Prise Salz': '1 Prise',
    'etwas Öl': 'etwas',
    'Schuss Milch': 'Schuss',
    // Changed 2026-12-25: the endings the source writes belong to the measure.
    '1 Prise(n) Zucker': '1 Prise(n)',
    '1,5 Stange/n Lauch': '1,5 Stange/n',
    '1 Prise/n Salz': '1 Prise/n',
    '2 Stange(n) Lauch': '2 Stange(n)',
  };
  for (final MapEntry(key: line, value: measure) in measures.entries) {
    testWidgets('B13: "$measure" of "$line" is bold like "500 g"', (
      tester,
    ) async {
      final (amount, food) = await weights(tester);

      final parts = await _parts(tester, line);

      expect(_whole(parts), line);
      expect(_bold(parts, food), measure);
      expect({for (final (_, weight) in parts) weight}, {amount, food});
    });
  }

  testWidgets('B13: a line without a measure has nothing bold', (tester) async {
    final (_, food) = await weights(tester);

    final parts = await _parts(tester, 'Salz');

    expect(_whole(parts), 'Salz');
    expect(_bold(parts, food), isEmpty);
  });

  testWidgets('B13: a swapped line stays as before', (tester) async {
    final (_, food) = await weights(tester);

    final parts = await _parts(
      tester,
      '1 Prise Salz',
      state: const RecipeLineOpen('1 Prise Salz', swappedTo: 'etwas Kräuter'),
    );

    expect(_whole(parts), 'etwas Kräuter');
    expect(_bold(parts, food), isEmpty);
  });

  testWidgets('B13: a struck "Wie letztes Mal" line stays as before', (
    tester,
  ) async {
    final (_, food) = await weights(tester);

    final parts = await _parts(tester, '1 Prise Salz', isOmittedLastTime: true);

    expect(_whole(parts), contains('1 Prise Salz'));
    expect(_bold(parts, food), isEmpty);
  });
}
