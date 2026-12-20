import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_plan_image.dart';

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
}
