import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../calories/support/fake_planned_entry_repository.dart';

final _today = DateTime(2026, 12, 9, 12);

Widget _app({
  double textScale = 1,
  double? kcal = 217,
  ValueChanged<List<DateTime>?>? onResult,
}) {
  return UncontrolledProviderScope(
    container: ProviderContainer.test(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
      ],
    ),
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  final days = await showEatPlanDaysSheet(
                    context,
                    name: 'Haferflocken',
                    today: _today,
                    kcal: kcal,
                  );
                  onResult?.call(days);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the kicker, the title and a disabled confirm', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await _open(tester);

    expect(find.text('Für welche Tage?'), findsOneWidget);
    expect(find.textContaining('Haferflocken'), findsOneWidget);
    final confirm = find.byKey(EatPlanDaysSheet.confirmKey);
    expect(
      find.descendant(of: confirm, matching: find.text('Planen')),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
  });

  testWidgets(
    'counts the picked days and their kcal, and returns them sorted',
    (tester) async {
      List<DateTime>? result;
      await tester.pumpWidget(_app(onResult: (days) => result = days));
      await _open(tester);

      await tester.tap(
        find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 12, 12))),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 12, 10))),
      );
      await tester.pump();

      final confirm = find.byKey(EatPlanDaysSheet.confirmKey);
      expect(
        find.descendant(of: confirm, matching: find.text('2 Tage planen')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: confirm, matching: find.text('434 kcal')),
        findsOneWidget,
      );

      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(result, [DateTime(2026, 12, 10), DateTime(2026, 12, 12)]);
    },
  );

  testWidgets('a second tap drops the day again', (tester) async {
    await tester.pumpWidget(_app());
    await _open(tester);
    final cell = find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 12, 10)));

    await tester.tap(cell);
    await tester.pump();
    await tester.tap(cell);
    await tester.pump();

    expect(
      tester
          .widget<FilledButton>(find.byKey(EatPlanDaysSheet.confirmKey))
          .onPressed,
      isNull,
    );
  });

  testWidgets('an unknown amount shows no kcal', (tester) async {
    await tester.pumpWidget(_app(kcal: null));
    await _open(tester);

    await tester.tap(
      find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 12, 10))),
    );
    await tester.pump();

    expect(find.textContaining('kcal'), findsNothing);
  });

  testWidgets('closing the sheet returns null', (tester) async {
    var calls = 0;
    List<DateTime>? result = [DateTime(2000)];
    await tester.pumpWidget(
      _app(
        onResult: (days) {
          calls++;
          result = days;
        },
      ),
    );
    await _open(tester);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(result, isNull);
  });

  testWidgets('fits at 2x text scale without overflow', (tester) async {
    await tester.pumpWidget(_app(textScale: 2));
    await _open(tester);
    final cell = find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 12, 10)));
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(EatPlanDaysSheet.confirmKey), findsOneWidget);
  });

  testWidgets('fits at 320 pixels width and 2x text scale', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(textScale: 2));
    await _open(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Für welche Tage?'), findsOneWidget);
  });

  testWidgets('fits at 320 pixels width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await _open(tester);

    expect(tester.takeException(), isNull);
    expect(find.byKey(EatPlanDaysSheet.confirmKey), findsOneWidget);
  });
}
