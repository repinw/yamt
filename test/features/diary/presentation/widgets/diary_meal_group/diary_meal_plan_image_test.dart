import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_plan_image.dart';

import '../../../../../helpers/fake_item_icon_server.dart';
import '../../../acceptance/meal_views_harness.dart' show MemoryImageStore;

DiaryMealEntry _plan({
  String name = 'skyr',
  String? imageUrl,
  String? imageAssetId,
}) => DiaryMealEntry(
  id: 'p1',
  mealType: MealType.dinner,
  name: name,
  totalKcal: 100,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  imageUrl: imageUrl,
  imageAssetId: imageAssetId,
);

Future<void> _pump(
  WidgetTester tester,
  DiaryMealEntry plan, {
  Iterable<String> assetsWithBytes = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localImageStoreProvider.overrideWithValue(
          MemoryImageStore(assetsWithBytes),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(child: DiaryMealPlanImage(plan: plan)),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('a picture with bytes shows the picture and no letter', (
    tester,
  ) async {
    await _pump(tester, _plan(imageAssetId: 'pic'), assetsWithBytes: ['pic']);
    expect(find.byKey(DiaryMealBarKeys.imagePicture('p1')), findsOneWidget);
    expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsNothing);
  });

  testWidgets('an asset id without bytes shows the letter, no picture box', (
    tester,
  ) async {
    await _pump(tester, _plan(imageAssetId: 'elsewhere'));
    expect(find.byKey(DiaryMealBarKeys.imagePicture('p1')), findsNothing);
    expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
  });

  testWidgets('a picture that fails to load shows the letter, no picture '
      'box', (tester) async {
    // A real download cannot run here: the cache manager of the network
    // image needs the sqflite plugin and a timer. An address that the image
    // cannot load at all takes the same path through the error builder.
    await _pump(tester, _plan(imageUrl: ' '));
    expect(find.byKey(DiaryMealBarKeys.imagePicture('p1')), findsNothing);
    expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsOneWidget);
  });

  testWidgets('the letter is initialOf the name', (tester) async {
    await _pump(tester, _plan(name: '  quark'));
    expect(find.text(initialOf('  quark')), findsOneWidget);
    expect(initialOf('  quark'), 'Q');
  });

  testWidgets('an empty name shows an empty letter without an exception', (
    tester,
  ) async {
    await _pump(tester, _plan(name: ''));
    expect(tester.takeException(), isNull);
    expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsOneWidget);
  });

  testWidgets(
    'when a plan whose picture failed gives its place to a plan with a '
    'network picture, the new plan shows its picture box, not the letter',
    (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => Directory.systemTemp.path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
      );

      // Plan A fails to load; it shows its letter.
      await _pump(tester, _plan(imageUrl: ' '), assetsWithBytes: ['pic']);
      expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsOneWidget);

      // A is gone, B (a picture to load) stands in the same place.
      const b = DiaryMealEntry(
        id: 'p2',
        mealType: MealType.dinner,
        name: 'quark',
        totalKcal: 100,
        totalProtein: 0,
        totalCarbs: 0,
        totalFat: 0,
        imageUrl: 'https://example.test/quark.jpg',
      );
      await _pump(tester, b, assetsWithBytes: ['pic']);

      expect(find.byKey(DiaryMealBarKeys.imagePicture('p2')), findsOneWidget);
      expect(find.byKey(DiaryMealBarKeys.imageLetter('p2')), findsNothing);
      // Take the picture down before the cache manager of the network image
      // leaves a timer behind.
      await tester.pumpWidget(const SizedBox());
    },
  );

  // I1 and M48 (#967): a planned entry without a photo shows its drawn icon
  // inside the dashed frame; until the drawing is there, and for an icon
  // without a drawing, the letter in the plan colour, never a grey place.
  group('the drawn icon of a plan', () {
    const icon = ItemIcon(name: 'banane', generation: 1);

    DiaryMealEntry withIcon({String? imageAssetId}) => DiaryMealEntry(
      id: 'p1',
      mealType: MealType.dinner,
      name: 'Banane',
      totalKcal: 100,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      icon: icon,
      imageAssetId: imageAssetId,
    );

    /// [drawings] is what the app can draw; null: the drawings are not
    /// loaded yet.
    Future<void> pumpPlan(
      WidgetTester tester,
      DiaryMealEntry plan, {
      required Map<String, String>? drawings,
      Iterable<String> assetsWithBytes = const [],
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localImageStoreProvider.overrideWithValue(
              MemoryImageStore(assetsWithBytes),
            ),
            itemIconDrawingsProvider.overrideWith(
              (ref) => drawings == null
                  ? Completer<Map<String, String>>().future
                  : Future.value(drawings),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Center(child: DiaryMealPlanImage(plan: plan)),
            ),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void expectPlanLetter(WidgetTester tester) {
      expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsOneWidget);
      final letter = tester.widget<Text>(find.text('B'));
      expect(
        letter.style?.color,
        FoodLabelColors.of(tester.element(find.byType(DiaryMealPlanImage)))
            .plan,
        reason: 'the letter stands in the plan colour',
      );
      expect(find.byType(AppImagePlaceholder), findsNothing);
      expect(find.byKey(AppItemPicture.iconKey('banane')), findsNothing);
    }

    testWidgets('a loaded drawing shows inside the dashed frame, in place '
        'of the letter', (tester) async {
      await pumpPlan(
        tester,
        withIcon(),
        drawings: {'banane': FakeItemIconServer.drawingOf('banane')},
      );

      expect(
        find.descendant(
          of: find.byKey(DiaryMealBarKeys.imageFrame('p1')),
          matching: find.byKey(AppItemPicture.iconKey('banane')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsNothing);
    });

    testWidgets('while the drawing is not loaded the letter shows in the '
        'plan colour, no grey placeholder', (tester) async {
      await pumpPlan(tester, withIcon(), drawings: null);

      expectPlanLetter(tester);
    });

    testWidgets('an icon without a drawing shows the letter in the plan '
        'colour, no grey placeholder', (tester) async {
      await pumpPlan(
        tester,
        withIcon(),
        drawings: {'milch': FakeItemIconServer.drawingOf('milch')},
      );

      expectPlanLetter(tester);
    });

    testWidgets('a photo goes before the icon', (tester) async {
      await pumpPlan(
        tester,
        withIcon(imageAssetId: 'pic'),
        drawings: {'banane': FakeItemIconServer.drawingOf('banane')},
        assetsWithBytes: ['pic'],
      );

      expect(find.byKey(DiaryMealBarKeys.imagePicture('p1')), findsOneWidget);
      expect(find.byKey(AppItemPicture.iconKey('banane')), findsNothing);
      expect(find.byKey(DiaryMealBarKeys.imageLetter('p1')), findsNothing);
    });
  });
}
