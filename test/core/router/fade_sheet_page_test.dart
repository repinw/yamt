import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/router/fade_sheet_page.dart';

const _sourceKey = Key('source');
const _sheetKey = Key('sheet');

Widget _app() {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/sheet'),
              child: const SizedBox.square(key: _sourceKey, dimension: 40),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/sheet',
        pageBuilder: (context, state) => const FadeSheetPage<void>(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              key: _sheetKey,
              height: 300,
              width: double.infinity,
              child: Material(),
            ),
          ),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  testWidgets('the sheet fades in in its place, with the shared duration', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.byKey(_sourceKey));
    await tester.pump();
    await tester.pump(AppDurations.move ~/ 2);
    final onTheWay = tester.getRect(find.byKey(_sheetKey));
    await tester.pump(AppDurations.move ~/ 2);
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.getRect(find.byKey(_sheetKey)), onTheWay);
  });

  testWidgets('keeps the page below visible', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_sourceKey));
    await tester.pumpAndSettle();

    expect(find.byKey(_sheetKey), findsOneWidget);
    expect(find.byKey(_sourceKey, skipOffstage: false), findsOneWidget);
    expect(find.byType(ModalBarrier), findsWidgets);
  });

  testWidgets('closes on a long downward drag', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_sourceKey));
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(_sheetKey), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byKey(_sheetKey), findsOneWidget);

    await tester.drag(find.byKey(_sheetKey), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.byKey(_sheetKey), findsNothing);
  });

  testWidgets('closes on a tap on the barrier', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_sourceKey));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();

    expect(find.byKey(_sheetKey), findsNothing);
  });
}
