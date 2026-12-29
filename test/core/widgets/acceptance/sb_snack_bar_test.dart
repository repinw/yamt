// SB2, SB3, SB5 and SB6 of lib/core/widgets/CRITERIA.md (#1021): the snack
// bar at the bottom. SB1 is tested in the home feature, SB4 in calories.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

import 'acceptance_harness.dart';

const _pageKey = Key('page');
const _barKey = Key('page_bar');
const _sheetKey = Key('sheet');

final Finder _card = find.byType(AppSnackBarCard);
final Finder _action = find.byKey(AppSnackBarCard.actionKey);
final Finder _handle = find.byKey(AppSnackBarCard.handleKey);

int _barTaps = 0;

/// A page, with the fixed button "Weiter" when [withBar].
Widget _page({bool withBar = false, Key key = _pageKey}) => Scaffold(
  key: key,
  body: const TextField(),
  bottomNavigationBar: withBar
      ? AppSnackBarFloor(
          child: SafeArea(
            child: SizedBox(
              height: 80,
              child: FilledButton(
                key: _barKey,
                onPressed: () => _barTaps += 1,
                child: const Text('Weiter'),
              ),
            ),
          ),
        )
      : null,
);

BuildContext _context(WidgetTester tester, [Key key = _pageKey]) =>
    tester.element(
      find.descendant(of: find.byKey(key), matching: find.byType(TextField)),
    );

Future<void> _show(
  WidgetTester tester,
  String message, {
  String? detail,
  Widget? picture,
  AppSnackBarTone tone = AppSnackBarTone.success,
  Future<bool> Function()? onUndo,
}) async {
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
      .showAppSnackBar(
        message,
        detail: detail,
        picture: picture,
        tone: tone,
        onUndo: onUndo,
      );
  await tester.pumpAndSettle();
}

void _openSheet(WidgetTester tester, double height) =>
    showModalBottomSheet<void>(
      context: _context(tester),
      isScrollControlled: true,
      builder: (_) => SizedBox(
        key: _sheetKey,
        height: height,
        width: double.infinity,
        child: const Text('Blatt'),
      ),
    );

void main() {
  setUp(() => _barTaps = 0);

  group('SB2', () {
    testWidgets('SB2: with nothing at the bottom the card grows out of the '
        'edge, its text above the system navigation', (tester) async {
      setScreen(tester, bottom: 48);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Gespeichert', onUndo: () async => true);

      expect(tester.getRect(_card).bottom, 800);
      expect(tester.getRect(_action).bottom, lessThan(800 - 48));
      expect(tester.getRect(find.text('Gespeichert')).bottom, lessThan(752));
    });

    testWidgets('SB2, SB8: the card grows out of a fixed bar without a gap, '
        'and its button works', (tester) async {
      setScreen(tester, bottom: 24);
      await pumpGermanApp(tester, _page(withBar: true));
      await _show(tester, 'Gespeichert');

      final card = tester.getRect(_card);
      expect(card.bottom, tester.getRect(find.byType(AppSnackBarFloor)).top);
      await tester.tap(find.byKey(_barKey));
      expect(_barTaps, 1);
    });

    testWidgets('SB2: the card rises from behind the edge it docks to, and '
        'goes back behind it', (tester) async {
      for (final withBar in [true, false]) {
        setScreen(tester);
        await pumpGermanApp(tester, _page(withBar: withBar));
        final edge = withBar
            ? tester.getRect(find.byType(AppSnackBarFloor)).top
            : 800.0;
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
            .showAppSnackBar('Gespeichert');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final stand = find.ancestor(of: _card, matching: find.byType(ClipPath));
        void isBehindTheEdge() {
          expect(tester.getRect(_card).bottom, greaterThan(edge));
          expect(tester.getRect(stand).bottom, edge);
          final path = tester
              .widget<ClipPath>(stand)
              .clipper!
              .getClip(tester.getSize(stand));
          expect(path.getBounds().bottom, tester.getSize(stand).height);
        }

        isBehindTheEdge();
        await tester.pumpAndSettle();
        expect(tester.getRect(_card).bottom, edge);
        await tester.pump(AppDurations.snackBar);
        await tester.pump(const Duration(milliseconds: 60));
        isBehindTheEdge();
        await tester.pumpAndSettle();
        expect(_card, findsNothing);
      }
    });

    testWidgets('SB2, SB8: the card stands above the open keyboard, and at the '
        'bottom when it closes', (tester) async {
      setScreen(tester, keyboard: 300);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Gespeichert');
      expect(tester.getRect(_card).bottom, lessThan(500));
      expect(tester.getRect(_card).bottom, greaterThan(480));

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(tester.getRect(_card).bottom, greaterThan(780));
    });

    testWidgets('SB2: the card floats above an open sheet, not on it', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page(withBar: true));
      _openSheet(tester, 300);
      await tester.pumpAndSettle();
      await _show(tester, 'Gespeichert');

      final card = tester.getRect(_card);
      expect(card.overlaps(tester.getRect(find.byKey(_sheetKey))), isFalse);
      expect(card.bottom, greaterThan(400));
    });

    testWidgets('SB2: above a sheet that fills the screen the card stays '
        'below the status bar', (tester) async {
      setScreen(tester, top: 40);
      await pumpGermanApp(tester, _page());
      _openSheet(tester, 800);
      await tester.pumpAndSettle();
      await _show(tester, 'Gespeichert');

      expect(tester.getRect(_card).top, greaterThanOrEqualTo(40));
    });

    testWidgets('SB2: in landscape the card stays between the notch and the '
        'system navigation at the side', (tester) async {
      setScreen(tester, size: const Size(800, 400), left: 44, right: 48);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Gespeichert', onUndo: () async => true);

      final card = tester.getRect(_card);
      expect(card.left, 44 + AppSpacing.md);
      expect(card.right, 800 - 48 - AppSpacing.md);
      expect(tester.getRect(_action).right, lessThan(800 - 48));

      setScreen(tester, size: const Size(800, 400), left: 48, right: 44);
      await tester.pumpAndSettle();
      expect(tester.getRect(_card).left, 48 + AppSpacing.md);
      expect(tester.getRect(_card).right, 800 - 44 - AppSpacing.md);
    });

    testWidgets('SB2: an open dialog is free of the card, which comes back', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page(withBar: true));
      await _show(tester, 'Gespeichert', onUndo: () async => true);
      final before = tester.getRect(_card);

      showDialog<void>(
        context: _context(tester),
        builder: (_) => const AlertDialog(title: Text('Löschen?')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Löschen?'), findsOneWidget);
      expect(_action.hitTestable(), findsNothing);

      Navigator.of(tester.element(find.text('Löschen?'))).pop();
      await tester.pumpAndSettle();
      expect(_action.hitTestable(), findsOneWidget);
      expect(tester.getRect(_card), before);
    });

    testWidgets('SB2: when a page with a button closes, the card comes '
        'to its place on the page below', (tester) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      const above = Key('above');
      Navigator.of(_context(tester)).push(
        MaterialPageRoute<void>(
          builder: (_) => _page(withBar: true, key: above),
        ),
      );
      await tester.pumpAndSettle();
      await _show(tester, 'Gespeichert');
      expect(tester.getRect(_card).bottom, 720);

      Navigator.of(_context(tester, above)).pop();
      await tester.pumpAndSettle();
      expect(tester.getRect(_card).bottom, 800);
    });

    testWidgets('SB2: a button of the page below does not lift the card', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page(withBar: true));
      Navigator.of(_context(tester)).push(
        MaterialPageRoute<void>(builder: (_) => _page(key: const Key('up'))),
      );
      await tester.pumpAndSettle();
      await _show(tester, 'Gespeichert');

      expect(tester.getRect(_card).bottom, greaterThan(780));
    });
  });

  testWidgets('SB8: the page above the card takes taps while it shows', (
    tester,
  ) async {
    setScreen(tester);
    var taps = 0;
    await pumpGermanApp(
      tester,
      Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps += 1,
          child: const SizedBox.expand(),
        ),
      ),
    );
    await _show(tester, 'Gelöscht', onUndo: () async => true);

    await tester.tapAt(const Offset(200, 300));
    await tester.tapAt(tester.getRect(_card).topCenter - const Offset(0, 20));
    expect(taps, 2);
  });

  group('SB3', () {
    testWidgets('SB3: a food shows its picture, the text and the amount '
        'line', (tester) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      await _show(
        tester,
        'Banane eingetragen',
        detail: '120 g · gerade eben',
        picture: const AppItemPicture(name: 'Banane', fillsFrame: true),
        onUndo: () async => true,
      );

      final picture = tester.getRect(
        find.descendant(of: _card, matching: find.byType(AppItemPicture)),
      );
      final text = tester.getRect(find.text('Banane eingetragen'));
      final amount = tester.getRect(find.text('120 g · gerade eben'));
      expect(picture.right, lessThan(text.left));
      expect(amount.top, greaterThanOrEqualTo(text.bottom));
      expect(tester.getRect(_action).left, greaterThan(text.left));
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });

    for (final (tone, icon) in [
      (AppSnackBarTone.success, Icons.check_rounded),
      (AppSnackBarTone.info, Icons.info_outline_rounded),
      (AppSnackBarTone.error, Icons.priority_high_rounded),
    ]) {
      testWidgets('SB3: a ${tone.name} message shows its sign', (tester) async {
        setScreen(tester);
        await pumpGermanApp(tester, _page());
        await _show(tester, 'Meldung', tone: tone);

        expect(find.byIcon(icon), findsOneWidget);
        expect(_action, findsNothing);
      });
    }

    testWidgets('SB3: a long name shows in full', (tester) async {
      setScreen(tester, size: const Size(320, 700));
      await pumpGermanApp(tester, _page());
      const text =
          'Vollkorn-Dinkel-Toastbrot mit Sonnenblumenkernen und Leinsamen '
          'aus der Region eingetragen';
      await _show(tester, text, onUndo: () async => true);

      final shown = tester.widget<Text>(find.text(text));
      expect(shown.maxLines, isNull);
      expect(shown.overflow, isNull);
      expect(
        tester.getRect(_card).expandToInclude(tester.getRect(find.text(text))),
        tester.getRect(_card),
      );
    });
  });

  group('SB5', () {
    testWidgets('SB5: a handle stands centred at the top edge', (tester) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Gespeichert');

      final card = tester.getRect(_card);
      final handle = tester.getRect(_handle);
      expect(handle.center.dx, closeTo(card.center.dx, 3));
      expect(handle.bottom, lessThan(card.top + 16));
    });

    testWidgets('SB5: a swipe down closes the card and undoes nothing', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      var undone = false;
      await _show(tester, 'Weg', onUndo: () async => undone = true);

      await tester.fling(_handle, const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(undone, isFalse);
    });

    testWidgets('SB5: with a button too, the card leaves after 4 seconds', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Weg', onUndo: () async => true);

      await tester.pump(const Duration(seconds: 3));
      expect(_card, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    });

    testWidgets('SB5: a second message takes the place of the first', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Eins');
      await _show(tester, 'Zwei');

      expect(find.text('Eins'), findsNothing);
      expect(find.text('Zwei'), findsOneWidget);
    });

    testWidgets('SB5: with a screen reader a card with a button stays', (
      tester,
    ) async {
      setScreen(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpGermanApp(tester, _page());
      await _show(tester, 'Weg', onUndo: () async => true);

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
    });
  });

  group('SB6', () {
    for (final (scale, below) in [
      (1.0, false),
      (1.3, false),
      (1.6, true),
      (2.0, true),
    ]) {
      testWidgets('SB6: at system font $scale the button stands '
          '${below ? 'below' : 'beside'} the text', (tester) async {
        setScreen(tester);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpGermanApp(tester, _page());
        await _show(
          tester,
          'Banane eingetragen',
          detail: '120 g · gerade eben',
          onUndo: () async => true,
        );

        expect(tester.takeException(), isNull);
        final card = tester.getRect(_card);
        final button = tester.getRect(_action);
        final amount = tester.getRect(find.text('120 g · gerade eben'));
        expect(button.top >= amount.bottom, below);
        expect(card.expandToInclude(button), card);
        expect(card.expandToInclude(amount), card);
        if (below) {
          expect(button.width, greaterThan(card.width * 0.9));
        }
      });
    }
  });
}
