// Shared helpers of the acceptance tests of "Rückfrage vor Datenverlust"
// (diary D3, D4, D5, D7). The expectations live in the test files; this file
// finds the choice sheet, leaves it the four ways out of C1-C5, and opens
// the Schnelleintrag the way the diary does.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_entry_label.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_voice_search_service.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../support/diary_quick_entry_test_support.dart';

/// The ways out of a choice sheet that must change nothing (C1-C5).
enum SheetWayOut {
  /// The X in the header.
  closeX('X'),

  /// A tap on the scrim above the sheet.
  scrim('scrim'),

  /// System back.
  back('back'),

  /// A drag down on the handle.
  dragDown('drag down');

  new(this.label);

  /// The words in a test name.
  final String label;
}

/// Pumps frames until motions are done.
Future<void> settleSheet(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

/// Whether a choice sheet is open.
bool choiceSheetIsOpen() =>
    find.byKey(AppChoiceSheet.choiceKey(0)).evaluate().isNotEmpty;

/// Expects an open choice sheet with [title], one row [row] with [sentence]
/// below it, and no other row and no "Abbrechen".
void expectChoiceSheet({
  required String title,
  required String row,
  required String sentence,
}) {
  expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);
  expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
  expect(find.text(title), findsOneWidget);
  expect(
    find.descendant(
      of: find.byKey(AppChoiceSheet.choiceKey(0)),
      matching: find.text(row),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: find.byKey(AppChoiceSheet.choiceKey(0)),
      matching: find.text(sentence),
    ),
    findsOneWidget,
  );
  expect(find.text('Abbrechen'), findsNothing);
  expect(find.text('OK'), findsNothing);
  expect(find.text('Ja'), findsNothing);
}

/// Taps the one row of the open choice sheet.
Future<void> tapChoiceRow(WidgetTester tester) async {
  await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
  await settleSheet(tester);
}

/// Leaves the open choice sheet the way [way].
Future<void> leaveSheet(WidgetTester tester, SheetWayOut way) async {
  switch (way) {
    case SheetWayOut.closeX:
      await tester.tap(find.byKey(AppSheet.closeKey));
    case SheetWayOut.scrim:
      await tester.tapAt(const Offset(20, 20));
    case SheetWayOut.back:
      await tester.binding.handlePopRoute();
    case SheetWayOut.dragDown:
      await tester.drag(find.byKey(AppSheet.handleKey), const Offset(0, 900));
  }
  await settleSheet(tester);
}

/// System back, as the Android back button sends it.
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleSheet(tester);
}

/// Key of the button that opens the Schnelleintrag in [pumpQuickEntryFlow].
const openQuickEntryKey = Key('rueckfrage_open_quick_entry');

/// What the diary pushed to the product search hub, in order.
final List<ProductSearchHubRouteArgs> hubArgs = <ProductSearchHubRouteArgs>[];

/// Pumps a launcher in German whose button opens the Schnelleintrag the way
/// the diary does, in a router that has the real search hub (its KI page) at
/// [AppRoutes.homeProductSearchHub]. Returns the fake log that the page
/// saves to.
Future<FakeCalorieLogRepository> pumpQuickEntryFlow(WidgetTester tester) async {
  hubArgs.clear();
  final calorieLog = FakeCalorieLogRepository();
  addTearDown(calorieLog.dispose);
  final router = GoRouter(
    initialLocation: AppRoutes.root,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const _Launcher(),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (context, state) {
          final args = state.extra! as ProductSearchHubRouteArgs;
          hubArgs.add(args);
          return ProductSearchHubPage(args: args);
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...quickEntryOverrides(calorieLog),
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.byKey(openQuickEntryKey));
  await tester.pumpAndSettle();
  expect(find.byType(DiaryQuickEntryPage), findsOneWidget);
  return calorieLog;
}

class _Launcher extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: TextButton(
        key: openQuickEntryKey,
        onPressed: () => unawaited(
          DiaryQuickEatFlow.openSource(
            context: context,
            ref: ref,
            source: DiaryQuickEatSource.quickEntry,
            selectedDay: DateTime(2026, 9, 26),
          ),
        ),
        child: const Text('Open'),
      ),
    );
  }
}

/// A meal that the Schnelleintrag does not start with now (it starts with
/// the meal of the current time), to change the meal in a test.
MealType otherMeal() =>
    MealType.defaultForDateTime(DateTime.now()) == MealType.dinner
    ? MealType.breakfast
    : MealType.dinner;

/// Types [name] into the name field.
Future<void> typeName(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(DiaryQuickEntryPage.nameKey), name);
  await tester.pump();
}

/// Types [text] into the field of [value].
Future<void> typeValue(
  WidgetTester tester,
  DiaryQuickEntryValue value,
  String text,
) async {
  await tester.enterText(
    find.byKey(DiaryQuickEntryLabel.valueKey(value)),
    text,
  );
  await tester.pump();
}

/// Changes the meal on the Schnelleintrag to [meal].
Future<void> pickMeal(WidgetTester tester, MealType meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(EatWhenMenu.mealKey(meal)));
  await tester.pumpAndSettle();
}
