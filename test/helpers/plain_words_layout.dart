import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The text scales that the longer plain German words are checked at.
const plainWordsTextScales = <double>[1, 1.3];

/// Sets a 360 dp wide phone and the system text scale [scale] for this test.
void usePhone360(WidgetTester tester, double scale, {double height = 800}) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = Size(360 * 3, height * 3);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Expects that every text found by [finder] is drawn whole: no cut-off
/// ellipsis, no line dropped, and no layout overflow reported so far.
void expectTextWhole(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets, reason: 'the text shows');
  for (final element in finder.evaluate()) {
    final paragraph = element.renderObject;
    expect(paragraph, isA<RenderParagraph>());
    expect(
      (paragraph! as RenderParagraph).didExceedMaxLines,
      isFalse,
      reason: 'the text is cut off',
    );
  }
  expect(tester.takeException(), isNull, reason: 'no overflow');
}
