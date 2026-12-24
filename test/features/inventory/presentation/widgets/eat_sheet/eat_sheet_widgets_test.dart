import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_remember_portion.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_sheet_hero_image.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

EatRulerMark _mark(String label, double value, List<String> taps) {
  return EatRulerMark(
    label: label,
    value: value,
    isSelected: false,
    onPressed: () => taps.add(label),
  );
}

void main() {
  test('portion amounts use quarter glyphs', () {
    String plain(num value) => '$value';

    expect(formatQuickChipAmount(0.5, plain), '½');
    expect(formatQuickChipAmount(1.25, plain), '1¼');
    expect(formatQuickChipAmount(0.75, plain), '¾');
    expect(formatQuickChipAmount(2, plain), '2');
    expect(formatQuickChipAmount(0.3, plain), '0.3');
  });

  testWidgets('header shows the image, the brand in capitals and the name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: EatPageHeader(
          title: 'Rice bowl',
          brand: 'Acme',
          caption: '2 port. in stock',
          imageBytes: _pngBytes(),
          imageKey: const Key('hero_image'),
        ),
      ),
    );

    final image = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('hero_image')),
        matching: find.byType(Image),
      ),
    );
    expect(image.image, isA<MemoryImage>());
    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Rice bowl'), findsOneWidget);
    expect(find.text('2 port. in stock'), findsOneWidget);
  });

  testWidgets('header shows the foods as a collage without an own image', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        child: EatPageHeader(
          title: 'Milk + Oats',
          collageImageUrls: [
            'https://example.com/milk.png',
            null,
            'https://example.com/oats.png',
          ],
          fallbackKey: Key('fallback_icon'),
        ),
      ),
    );

    expect(find.byKey(const Key('eat_image_tile_collage')), findsOneWidget);
    expect(find.byKey(const Key('fallback_icon')), findsNothing);
  });

  testWidgets('hero image falls back when image url is invalid', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        child: EatSheetHeroImage(
          imageUrl: 'not a url',
          fallback: Text('fallback'),
        ),
      ),
    );

    expect(find.text('fallback'), findsOneWidget);
  });

  testWidgets('ruler lists every mark in the given order', (tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      _TestApp(
        child: EatRuler(
          value: 0,
          max: 1000,
          step: 25,
          marks: [
            _mark('All', 1000, taps),
            _mark('Large slice 40', 40, taps),
            _mark('Slice 30', 30, taps),
          ],
          onChanged: (_) {},
        ),
      ),
    );

    final lefts = [
      for (final label in ['All', 'Large slice 40', 'Slice 30'])
        tester.getTopLeft(find.text(label)),
    ];
    for (final (index, left) in lefts.indexed.skip(1)) {
      final previous = lefts[index - 1];
      expect(
        left.dy > previous.dy || left.dx > previous.dx,
        isTrue,
        reason: 'marks keep their order without overlapping',
      );
    }

    await tester.tap(find.text('All'));
    expect(taps, ['All']);
  });

  testWidgets('ruler snaps to its step and to the maximum', (tester) async {
    final values = <double>[];
    await tester.pumpWidget(
      _TestApp(
        child: EatRuler(
          value: 0,
          max: 183,
          step: 5,
          marks: const [],
          onChanged: values.add,
        ),
      ),
    );

    final slider = find.byKey(EatRuler.sliderKey);
    final rect = tester.getRect(slider);
    await tester.tapAt(rect.centerLeft + Offset(rect.width * 0.5, 0));
    await tester.tapAt(rect.centerRight - const Offset(1, 0));

    expect(values.first % 5, 0);
    expect(values.last, 183);
  });

  testWidgets('remember portion asks only for a name', (tester) async {
    final saved = <String>[];
    await tester.pumpWidget(
      _TestApp(
        child: EatRememberPortion(amountLabel: '60 g', onSave: saved.add),
      ),
    );

    await tester.tap(find.byKey(EatRememberPortion.linkKey));
    await tester.pumpAndSettle();
    expect(find.text('Name for 60 g'), findsOneWidget);

    await tester.enterText(
      find.byKey(EatRememberPortion.nameFieldKey),
      'Slice',
    );
    await tester.tap(find.byKey(EatRememberPortion.saveKey));
    await tester.pumpAndSettle();

    expect(saved, ['Slice']);
    expect(find.byKey(EatRememberPortion.nameFieldKey), findsNothing);
    expect(find.byKey(EatRememberPortion.linkKey), findsOneWidget);
  });

  testWidgets('page scaffold logs to the diary, or plans a later day', (
    tester,
  ) async {
    Widget page({required bool isPlan}) => _TestApp(
      child: EatPageScaffold(
        whenControl: const SizedBox(),
        kcal: null,
        confirmButtonKey: const Key('confirm'),
        onConfirm: () {},
        cancelButtonKey: const Key('close'),
        isPlan: isPlan,
        children: const [Text('Body')],
      ),
    );

    await tester.pumpWidget(page(isPlan: false));
    expect(find.text('To diary'), findsOneWidget);

    await tester.pumpWidget(page(isPlan: true));
    expect(find.text('Plan'), findsOneWidget);
  });

  testWidgets('page scaffold offers the Vorrat only with onStore', (
    tester,
  ) async {
    var stored = 0;
    Widget page({VoidCallback? onStore}) => _TestApp(
      child: EatPageScaffold(
        whenControl: const SizedBox(),
        kcal: null,
        confirmButtonKey: const Key('confirm'),
        onConfirm: () {},
        cancelButtonKey: const Key('close'),
        onStore: onStore,
        children: const [Text('Body')],
      ),
    );

    await tester.pumpWidget(page());
    expect(find.byKey(EatPageScaffold.storeButtonKey), findsNothing);

    await tester.pumpWidget(page(onStore: () => stored += 1));
    await tester.tap(find.byKey(EatPageScaffold.storeButtonKey));
    expect(stored, 1);
    expect(find.byTooltip('To stock'), findsOneWidget);
  });

  testWidgets('page scaffold names its trash button after the page', (
    tester,
  ) async {
    var deleted = 0;
    Widget page({String? deleteTooltip}) => _TestApp(
      child: EatPageScaffold(
        whenControl: const SizedBox(),
        kcal: null,
        confirmButtonKey: const Key('confirm'),
        onConfirm: () {},
        cancelButtonKey: const Key('close'),
        onDelete: () => deleted += 1,
        deleteTooltip: deleteTooltip,
        children: const [Text('Body')],
      ),
    );

    await tester.pumpWidget(page());
    expect(find.byTooltip('Remove entry'), findsOneWidget);

    await tester.pumpWidget(page(deleteTooltip: 'Remove'));
    expect(find.byTooltip('Remove entry'), findsNothing);
    expect(find.byTooltip('Remove'), findsOneWidget);
    await tester.tap(find.byKey(EatPageScaffold.deleteButtonKey));
    expect(deleted, 1);
  });

  testWidgets('page scaffold: planEnabled false disables the plan button', (
    tester,
  ) async {
    var planned = 0;
    Widget page({bool? planEnabled}) => _TestApp(
      child: EatPageScaffold(
        whenControl: const SizedBox(),
        kcal: null,
        confirmButtonKey: const Key('confirm'),
        onConfirm: () {},
        cancelButtonKey: const Key('close'),
        onPlan: () => planned += 1,
        planEnabled: planEnabled ?? true,
        children: const [Text('Body')],
      ),
    );
    VoidCallback? onPressed(WidgetTester tester) => tester
        .widget<ButtonStyleButton>(find.byKey(EatPageScaffold.planButtonKey))
        .onPressed;

    await tester.pumpWidget(page());
    expect(onPressed(tester), isNotNull);

    await tester.pumpWidget(page(planEnabled: false));
    expect(onPressed(tester), isNull);
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    expect(planned, 0);
  });

  testWidgets('page scaffold shows Plan next to the day and meal', (
    tester,
  ) async {
    var planned = 0;
    Widget page({VoidCallback? onPlan}) => _TestApp(
      width: 600,
      child: EatPageScaffold(
        whenControl: const Text('TODAY · SNACK'),
        kcal: null,
        confirmButtonKey: const Key('confirm'),
        onConfirm: () {},
        cancelButtonKey: const Key('close'),
        onPlan: onPlan,
        children: const [Text('Body')],
      ),
    );

    await tester.pumpWidget(page());
    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);

    await tester.pumpWidget(page(onPlan: () => planned += 1));
    final plan = find.byKey(EatPageScaffold.planButtonKey);
    expect(
      find.descendant(of: plan, matching: find.text('Plan')),
      findsOneWidget,
    );
    expect(
      tester.getCenter(plan).dy,
      moreOrLessEquals(tester.getCenter(find.text('TODAY · SNACK')).dy),
    );
    expect(
      tester.getCenter(plan).dx,
      greaterThan(tester.getCenter(find.text('TODAY · SNACK')).dx),
    );
    expect(
      tester.getCenter(plan).dy,
      lessThan(tester.getTopLeft(find.text('Body')).dy),
    );

    await tester.tap(plan);
    expect(planned, 1);
  });

  testWidgets('page scaffold puts Plan under the pill when it does not fit', (
    tester,
  ) async {
    var planned = 0;
    const longPill = 'TODAY · SNACK · A MEAL WITH A LONG NAME';
    await tester.pumpWidget(
      _TestApp(
        child: EatPageScaffold(
          whenControl: const Text(longPill),
          kcal: null,
          confirmButtonKey: const Key('confirm'),
          onConfirm: () {},
          cancelButtonKey: const Key('close'),
          onPlan: () => planned += 1,
          children: const [Text('Body')],
        ),
      ),
    );
    final plan = find.byKey(EatPageScaffold.planButtonKey);
    expect(
      tester.getTopLeft(plan).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text(longPill)).dy),
    );
    expect(
      tester.getCenter(plan).dy,
      lessThan(tester.getTopLeft(find.text('Body')).dy),
    );
    expect(
      tester.getTopRight(plan).dx,
      closeTo(tester.getTopRight(find.text(longPill)).dx, 0.5),
      reason: 'Plan is right-aligned with the pill row',
    );
    await tester.tap(plan);
    expect(planned, 1);
  });

  testWidgets('page scaffold buttons fit at the largest text', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: EatPageScaffold(
              whenControl: const Text('MON, NOV 3 · DINNER'),
              kcal: 1412,
              confirmButtonKey: const Key('confirm'),
              confirmLabel: 'To stock',
              onConfirm: () {},
              cancelButtonKey: const Key('close'),
              onPlan: () {},
              onDiary: () {},
              secondaryLabel: 'Analyze again',
              secondaryButtonKey: const Key('more'),
              onSecondary: () {},
              children: const [Text('Body')],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    // Three buttons: the calories give their room to the label (K52).
    expect(find.text('1412 kcal'), findsNothing);
    expect(find.text('Analyze again'), findsOneWidget);
  });

  testWidgets('page scaffold shows the calories and closes', (tester) async {
    var confirmTapCount = 0;
    var secondaryTapCount = 0;
    await tester.pumpWidget(
      _TestApp(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EatPageScaffold(
                  whenControl: const Text('TODAY · SNACK'),
                  kcal: 216.6,
                  confirmButtonKey: const Key('confirm'),
                  onConfirm: () => confirmTapCount += 1,
                  cancelButtonKey: const Key('close'),
                  secondaryLabel: '+ More',
                  secondaryButtonKey: const Key('more'),
                  onSecondary: () => secondaryTapCount += 1,
                  children: const [Text('Body')],
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('TODAY · SNACK'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('217 kcal'), findsOneWidget);

    // A short second label leaves no gap: the confirm button reaches the
    // end of the bar.
    expect(
      tester.getRect(find.byKey(const Key('confirm'))).right,
      moreOrLessEquals(
        tester.getRect(find.byType(EatPageScaffold)).right - AppSpacing.xl,
      ),
    );

    await tester.tap(find.byKey(const Key('confirm')));
    await tester.tap(find.byKey(const Key('more')));
    expect(confirmTapCount, 1);
    expect(secondaryTapCount, 1);

    await tester.tap(find.byKey(const Key('close')));
    await tester.pumpAndSettle();
    expect(find.text('Body'), findsNothing);
  });

  testWidgets('page scaffold close respects a PopScope of the page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PopScope<void>(
                  canPop: false,
                  child: EatPageScaffold(
                    whenControl: SizedBox(),
                    kcal: null,
                    confirmButtonKey: Key('confirm'),
                    onConfirm: null,
                    cancelButtonKey: Key('close'),
                    children: [Text('Body')],
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('close')));
    await tester.pumpAndSettle();
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('food label colors follow the brightness', (tester) async {
    late FoodLabelColors colors;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            colors = FoodLabelColors.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(colors, same(FoodLabelColors.dark));
  });
}

Uint8List _pngBytes() {
  return base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
    'z8BQDwAFgwJ/lR3pWQAAAABJRU5ErkJggg==',
  );
}

class _TestApp extends StatelessWidget {
  const new({required this.child, this.width = 360});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }
}
