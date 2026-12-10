import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_plan_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

Widget _app(Widget child, {double textScale = 1}) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('without the arrow callback it is one "Planen" button', (
    tester,
  ) async {
    var planned = 0;
    await tester.pumpWidget(_app(EatPagePlanButton(onPlan: () => planned++)));

    expect(find.byKey(EatPagePlanButton.planKey), findsOneWidget);
    expect(find.byKey(EatPagePlanButton.planDaysKey), findsNothing);
    expect(find.text('Planen'), findsOneWidget);

    await tester.tap(find.byKey(EatPagePlanButton.planKey));
    expect(planned, 1);
  });

  testWidgets('each part calls its own callback', (tester) async {
    var planned = 0;
    var plannedDays = 0;
    await tester.pumpWidget(
      _app(
        EatPagePlanButton(
          onPlan: () => planned++,
          onPlanDays: () => plannedDays++,
        ),
      ),
    );

    await tester.tap(find.byKey(EatPagePlanButton.planKey));
    expect((planned, plannedDays), (1, 0));
    await tester.tap(find.byKey(EatPagePlanButton.planDaysKey));
    expect((planned, plannedDays), (1, 1));
  });

  testWidgets('both parts are at least 48 pixels high and wide', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(EatPagePlanButton(onPlan: () {}, onPlanDays: () {})),
    );

    for (final key in [
      EatPagePlanButton.planKey,
      EatPagePlanButton.planDaysKey,
    ]) {
      final size = tester.getSize(find.byKey(key));
      expect(size.height, greaterThanOrEqualTo(48), reason: '$key height');
      expect(size.width, greaterThanOrEqualTo(48), reason: '$key width');
    }
  });

  testWidgets('the arrow has the tooltip "Mehrere Tage planen"', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(EatPagePlanButton(onPlan: () {}, onPlanDays: () {})),
    );

    expect(find.byTooltip('Mehrere Tage planen'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(EatPagePlanButton.planDaysKey),
        matching: find.byTooltip('Mehrere Tage planen'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the button stays whole at 2x text scale', (tester) async {
    await tester.pumpWidget(
      _app(EatPagePlanButton(onPlan: () {}, onPlanDays: () {}), textScale: 2),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(EatPagePlanButton.planDaysKey)).width,
      greaterThanOrEqualTo(48),
    );
  });
}
