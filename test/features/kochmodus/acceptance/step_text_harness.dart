import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

/// The recipe's own portions (the recipe of the tests cooks for 4).
const int ownPortions = 4;

/// Opens the guide at step [at] of a recipe with [lines] and [steps]; the AI
/// assigned [stepLines] to the steps. The recipe is for [basePortions] and
/// this cooking for [portions]. Every line is assigned a Vorrat item except
/// those at [ignored], which are left out or do not count (`LineIgnored`).
Future<void> openTextStep(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  required List<String> lines,
  required List<String> steps,
  required List<StepLines> stepLines,
  int at = 0,
  int portions = ownPortions,
  int basePortions = ownPortions,
  Set<int> ignored = const {},
  double width = 800,
  double? textScale,
  ThemeData? theme,
  Locale locale = const Locale('de'),
}) async {
  final recipe = assignedRecipe(
    ingredients: lines,
    steps: steps,
    symbols: [for (final _ in lines) noodleSymbols.first],
    stepLines: stepLines,
    lineWeights: const {},
  );
  addRecipe(harness, recipe);
  await harness.stock(tester, noodleStock());
  final base = guideRun(recipe, at);
  final lined = base.copyWith(
    portions: portions,
    lines: [
      for (var i = 0; i < base.lines.length; i++)
        if (ignored.contains(i))
          base.lines[i].copyWith(settlement: const LineIgnored())
        else
          base.lines[i],
    ],
  );
  // The recipe's own portions are fixed in `copyWith`, so the run is built
  // again with [basePortions].
  final run = CookRun(
    id: lined.id,
    kind: lined.kind,
    step: lined.step,
    recipeId: lined.recipeId,
    name: lined.name,
    imageAssetId: lined.imageAssetId,
    imageUrl: lined.imageUrl,
    basePortions: basePortions,
    portions: lined.portions,
    steps: lined.steps,
    startedBy: lined.startedBy,
    startedByName: lined.startedByName,
    startedAt: lined.startedAt,
    lines: lined.lines,
    pots: lined.pots,
    withGuide: lined.withGuide,
    guideStep: lined.guideStep,
    timers: lined.timers,
    meals: lined.meals,
    toCookbook: lined.toCookbook,
    droppedItemIds: lined.droppedItemIds,
  );
  await harness.store(tester, run);
  await harness.pumpRun(
    tester,
    run.id,
    locale: locale,
    width: width,
    textScale: textScale,
    theme: theme,
  );
}

/// Says [said] by voice in the open guide.
Future<void> sayAmount(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String said,
) async {
  await tester.tap(find.byKey(KochmodusVoiceBar.speakKey));
  await harness.idle(tester);
  harness.voice.say(said);
  await harness.idle(tester);
}

/// The step sentence on screen that contains [part], as plain text.
String shownSentence(WidgetTester tester, String part) {
  final texts = [
    for (final rich in tester.widgetList<RichText>(find.byType(RichText)))
      plain(rich.text.toPlainText()),
  ].where((text) => text.contains(part)).toList();
  return texts.isEmpty ? '<no sentence containing "$part">' : texts.first;
}

Future<void> closePage(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// Added to the text of an error that was raised inside the voice bar.
const voiceBarMarker = '[inside KochmodusVoiceBar]';

/// The Flutter errors of a test, kept apart so that an overflow can be told by
/// its widget: the voice bar's button overflows by 2 px at text scale 1.3 and
/// width 320 and is no concern of the tiles.
class FlutterErrorLog {
  /// Starts collecting; call it before the page opens and [stop] before the
  /// test ends.
  new() : _before = FlutterError.onError {
    FlutterError.onError = (details) {
      final text = details.toDiagnosticsNode().toStringDeep();
      errors.add(_inVoiceBar(details) ? '$text\n$voiceBarMarker' : text);
    };
  }

  /// Whether the render object that [details] name sits inside the voice bar:
  /// the trace of an overflow names only the material widget that built it.
  static bool _inVoiceBar(FlutterErrorDetails details) {
    final error = details.exception;
    if (error is! FlutterError) return false;
    final nodes = [
      ...error.diagnostics,
      ...?details.informationCollector?.call(),
    ];
    for (final node in nodes) {
      final value = node is DiagnosticsProperty<Object?> ? node.value : null;
      final creator = value is RenderObject ? value.debugCreator : value;
      if (creator is! DebugCreator) continue;
      var inside = false;
      creator.element.visitAncestorElements((element) {
        inside = element.widget is KochmodusVoiceBar;
        return !inside;
      });
      return inside;
    }
    return false;
  }

  final FlutterExceptionHandler? _before;

  /// The errors seen so far, as text with the widget that caused them.
  final List<String> errors = [];

  /// Gives the error handler back to the test framework.
  void stop() => FlutterError.onError = _before;
}

/// Fails if [log] holds any error but the voice bar's known overflow: the
/// "Sprechen" button (a material filled button with an icon) overflows by 2 px
/// at text scale 1.3 and width 320 and is no concern of these tests. An error
/// of the tiles, or any other error, fails the test.
void expectOnlyKnownErrors(FlutterErrorLog log) {
  log.stop();
  bool known(String error) =>
      error.contains('overflowed') &&
      error.contains('filled_button.dart') &&
      error.contains(voiceBarMarker) &&
      !error.contains('kochmodus_step_tile') &&
      !error.contains('KochmodusStepTiles');
  final unknown = [
    for (final error in log.errors)
      if (!known(error)) error.split('\n').first,
  ];
  expect(unknown, isEmpty, reason: 'unexpected Flutter errors');
}
