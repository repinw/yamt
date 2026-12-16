import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_number_body.dart';

const _number = Key('number');
const _first = Key('first');
const _second = Key('second');

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required bool captionBeside,
  double numberMinHeight = AppDashboard.numberMinHeight,
}) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox.fromSize(
        size: size,
        child: DiaryTileNumberBody(
          captionBeside: captionBeside,
          numberMinHeight: numberMinHeight,
          number: const SizedBox(key: _number, width: 60, height: 40),
          captions: const [
            SizedBox(key: _first, height: 16),
            SizedBox(key: _second, height: 16),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a tall tile puts the captions below the number', (tester) async {
    await _pump(tester, size: const Size(300, 200), captionBeside: false);

    final number = tester.getRect(find.byKey(_number));
    expect(
      tester.getRect(find.byKey(_first)).top,
      greaterThanOrEqualTo(number.bottom),
    );
    expect(
      tester.getRect(find.byKey(_second)).top,
      greaterThanOrEqualTo(tester.getRect(find.byKey(_first)).bottom),
    );
  });

  testWidgets('captionBeside puts only the first caption beside the number, '
      'although the tile has room below', (tester) async {
    await _pump(tester, size: const Size(300, 200), captionBeside: true);

    final number = tester.getRect(find.byKey(_number));
    final first = tester.getRect(find.byKey(_first));
    expect(first.left, greaterThanOrEqualTo(number.right));
    expect(
      first.bottom,
      closeTo(number.bottom, 1),
      reason: 'same baseline row',
    );
    expect(find.byKey(_second), findsNothing);
  });

  testWidgets('a low and wide tile shows the first caption beside the '
      'number on its own', (tester) async {
    await _pump(tester, size: const Size(300, 40), captionBeside: false);

    expect(
      tester.getRect(find.byKey(_first)).left,
      greaterThanOrEqualTo(tester.getRect(find.byKey(_number)).right),
    );
    expect(find.byKey(_second), findsNothing);
  });

  testWidgets('a low and narrow tile keeps the number and drops the '
      'captions', (tester) async {
    await _pump(tester, size: const Size(80, 40), captionBeside: false);

    expect(find.byKey(_number), findsOneWidget);
    expect(find.byKey(_first), findsNothing);
    expect(find.byKey(_second), findsNothing);
  });

  testWidgets('without captions the number stands alone, also beside', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 300,
          height: 40,
          child: DiaryTileNumberBody(
            captionBeside: true,
            number: SizedBox(key: _number, width: 60, height: 40),
          ),
        ),
      ),
    );

    expect(find.byKey(_number), findsOneWidget);
  });

  group('numberMinHeight', () {
    // 200 dp wide: too narrow for a caption beside the number.
    const size = Size(200, 38);

    testWidgets('the usual minimum leaves no room for a caption line below '
        'a low tile', (tester) async {
      await _pump(tester, size: size, captionBeside: false);

      expect(find.byKey(_number), findsOneWidget);
      expect(find.byKey(_first), findsNothing);
    });

    testWidgets('a lower minimum lets the number shrink so one caption line '
        'shows below it', (tester) async {
      await _pump(
        tester,
        size: size,
        captionBeside: false,
        numberMinHeight: AppDashboard.lowNumberMinHeight,
      );

      final number = tester.getRect(find.byKey(_number));
      final first = tester.getRect(find.byKey(_first));
      expect(first.top, greaterThanOrEqualTo(number.bottom));
      expect(find.byKey(_second), findsNothing, reason: 'only one fits');
      expect(
        first.bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(DiaryTileNumberBody)).bottom + 0.01,
        ),
      );
    });

    testWidgets('the low minimum is lower than the usual one', (tester) async {
      expect(
        AppDashboard.lowNumberMinHeight,
        lessThan(AppDashboard.numberMinHeight),
      );
    });
  });
}
