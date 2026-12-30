// SB9 of lib/core/widgets/CRITERIA.md (#1055): the snack bar never travels
// over the screen while pages, sheets and the keyboard come and go.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/app_snack_bar_pages.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'acceptance_harness.dart';

const _homeKey = Key('home');
const _barKey = Key('bar');
const _keyboard = 300.0;
const _frame = Duration(milliseconds: 16);

/// The lower edge of a card on the menu: 80 high, 4 behind its frame.
const double _onMenu = 800.0 - 80 + 4;

final Finder _card = find.byType(AppSnackBarCard, skipOffstage: false);

/// The home page with its menu, or a page with a number field and a button
/// that stands on the keyboard, like the amount page.
Widget _page({Key? key, bool isMenu = false, VoidCallback? onTap}) => Scaffold(
  key: key,
  resizeToAvoidBottomInset: false,
  body: TextField(autofocus: !isMenu),
  bottomNavigationBar: Builder(
    builder: (context) => AppSnackBarFloor(
      surface: isMenu ? Colors.black : null,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: isMenu ? 0 : MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: GestureDetector(
          key: isMenu ? null : _barKey,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(height: isMenu ? 80 : 150, width: double.infinity),
        ),
      ),
    ),
  ),
);

/// What a frame shows of the card: the lower edge of its place, from behind
/// which it may still rise, and how much of it is
/// there, 0 for none.
typedef _Look = ({double edge, double opacity});

class _Screen {
  new(this.tester);

  final WidgetTester tester;
  double _inset = 0;
  int undone = 0;
  int taps = 0;

  BuildContext get home =>
      tester.element(find.byKey(_homeKey, skipOffstage: false));
  NavigatorState get navigator => Navigator.of(home);

  _Look get look {
    if (_card.evaluate().isEmpty) return (edge: 0, opacity: 0);
    final hidden = tester
        .widgetList<Visibility>(
          find.ancestor(of: _card, matching: find.byType(Visibility)),
        )
        .any((visibility) => !visibility.visible);
    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: _card, matching: find.byType(FadeTransition)).first,
    );
    // A docked card rises behind its edge, a floating one must not move.
    final isDocked = tester.widget<AppSnackBarCard>(_card).dock != null;
    final still = isDocked
        ? find.ancestor(of: _card, matching: find.byType(ClipPath))
        : _card;
    return (
      edge: tester.getRect(still).bottom,
      opacity: hidden ? 0 : fade.opacity.value,
    );
  }

  Future<void> open() async {
    _inset = 0;
    setScreen(tester, bottom: 24);
    await pumpGermanApp(tester, _page(key: _homeKey, isMenu: true));
  }

  void show(String message, {bool staysUntilClosed = false}) =>
      ScaffoldMessenger.of(home).showAppSnackBar(
        message,
        staysUntilClosed: staysUntilClosed,
        onUndo: () async {
          undone += 1;
          return true;
        },
      );

  void push() => navigator.push(
    MaterialPageRoute<void>(builder: (_) => _page(onTap: () => taps += 1)),
  );

  /// Opens the amount page with its keyboard.
  Future<void> openAmountPage() async {
    push();
    await frames(30, keyboard: _keyboard);
  }

  void openSheet() => showModalBottomSheet<void>(
    context: home,
    builder: (_) => const SizedBox(height: 300, width: double.infinity),
  );

  void openDialog() => showDialog<void>(
    context: home,
    builder: (_) => const AlertDialog(title: Text('Auf die Liste?')),
  );

  /// Draws [count] frames while the keyboard moves to [keyboard] after
  /// [delay] frames, and returns what each shows of the card.
  Future<List<_Look>> frames(
    int count, {
    double? keyboard,
    int delay = 0,
  }) async {
    final goal = keyboard ?? _inset;
    final looks = <_Look>[];
    for (var i = 0; i < count; i++) {
      if (i >= delay) {
        _inset = goal > _inset
            ? (_inset + 20).clamp(0, goal)
            : (_inset - 20).clamp(goal, _keyboard);
        tester.view.viewInsets = FakeViewPadding(bottom: _inset);
      }
      await tester.pump(_frame);
      looks.add(look);
    }
    return looks;
  }
}

/// As long as anything of the card shows, it stands in one place. Coming from
/// and going behind the edge it docks to counts as standing on it.
void _expectStill(List<_Look> looks) {
  double? place;
  for (final (i, look) in looks.indexed) {
    if (look.opacity == 0) {
      place = null;
      continue;
    }
    expect(look.edge, place ?? look.edge, reason: 'frame $i of $looks');
    place = look.edge;
  }
}

void main() {
  testWidgets('SB9: a food is logged and its page with the keyboard closes: '
      'the card shows first at the menu', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    await screen.openAmountPage();

    screen.navigator.pop();
    screen.show('Banane eingetragen');
    // The keyboard of a phone starts to close some frames after the page.
    final looks = await screen.frames(80, keyboard: 0, delay: 12);
    _expectStill(looks);
    for (final look in looks) {
      if (look.opacity > 0) expect(look.edge, greaterThanOrEqualTo(_onMenu));
    }
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
  });

  testWidgets('SB9: a new page with a keyboard opens: the card fades out in '
      'its place, takes no tap and does not come back', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    screen.push();
    final looks = await screen.frames(3);
    expect(looks.last.opacity, greaterThan(0));
    await tester.tapAt(const Offset(200, _onMenu - 20));
    expect(screen.taps, 1);
    looks.addAll(await screen.frames(60, keyboard: _keyboard));
    _expectStill(looks);
    expect(_card, findsNothing);

    screen.navigator.pop();
    await screen.frames(40, keyboard: 0);
    expect(_card, findsNothing);
  });

  testWidgets('SB9: a sheet opens: the card fades out for good', (
    tester,
  ) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    screen.openSheet();
    _expectStill(await screen.frames(40));
    expect(_card, findsNothing);
  });

  testWidgets('SB9: the keyboard opens: the card fades out for good', (
    tester,
  ) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    _expectStill(await screen.frames(40, keyboard: _keyboard));
    expect(_card, findsNothing);
  });

  testWidgets('SB9: the keyboard of a page that closed comes up late: the card '
      'comes back when it is gone', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.push();
    await tester.pumpAndSettle();
    screen.navigator.pop();
    screen.show('Banane eingeplant');
    await tester.pumpAndSettle();

    final looks = [
      ...await screen.frames(15, keyboard: _keyboard),
      ...await screen.frames(80, keyboard: 0),
    ];
    _expectStill(looks);
    expect(looks.map((look) => look.opacity), contains(0));
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
    await tester.tap(find.byKey(AppSnackBarCard.actionKey));
    expect(screen.undone, 1);
  });

  testWidgets('SB9: the keyboard of a field that had the focus before comes up '
      'late: the card comes back above it', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.push();
    await tester.pumpAndSettle();
    screen.show('Das hat nicht geklappt');
    await tester.pumpAndSettle();

    final looks = await screen.frames(80, keyboard: _keyboard);
    _expectStill(looks);
    expect(looks.map((look) => look.opacity), contains(0));
    expect(looks.last.opacity, 1);
    expect(looks.last.edge, 800 - _keyboard - 150, reason: 'above the bar');
  });

  testWidgets('SB9: a field has the focus and I tap another one: the card '
      'fades out for good', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: Column(children: [TextField(autofocus: true), TextField()]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    screen.show('Das hat nicht geklappt');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField).last);
    _expectStill(await screen.frames(80, keyboard: _keyboard));
    expect(_card, findsNothing);
  });

  testWidgets('SB9, SB2: a question comes right after the message: the card '
      'never covers it and shows its whole time after it', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    final looks = await screen.frames(4);
    screen.openDialog();
    looks.addAll(await screen.frames(30));
    expect(looks.last.opacity, 0);
    await tester.pump(const Duration(seconds: 10));
    expect(screen.look.opacity, 0);

    screen.navigator.pop();
    looks.addAll(await screen.frames(50));
    _expectStill(looks);
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
    await tester.pump(AppDurations.snackBar - const Duration(seconds: 1));
    expect(_card, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_card, findsNothing);
  });

  testWidgets('SB9: a calendar that opens is free of the card, and its "OK" '
      'works', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Eintrag verschoben');
    await screen.frames(30);
    expect(screen.look.opacity, 1);

    final day = DateTime(2026, 12, 29);
    final picked = showDatePicker(
      context: screen.home,
      initialDate: day,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    );
    await screen.frames(30);
    expect(screen.look.opacity, 0);
    await tester.tap(find.text('OK'));
    expect(await picked, day);
    await tester.pumpAndSettle();
    expect(screen.look.opacity, 1);
  });

  testWidgets('SB9: a message from an open dialog shows', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.openDialog();
    await tester.pumpAndSettle();
    screen.show('Geht nicht');
    await tester.pumpAndSettle();
    expect(screen.look.opacity, 1);
  });

  testWidgets('SB9: the page below the card closes: it fades out and comes '
      'back at the menu', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    await screen.openAmountPage();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();
    expect(screen.look.edge, 800 - _keyboard - 150);

    screen.navigator.pop();
    final looks = await screen.frames(80, keyboard: 0, delay: 6);
    _expectStill(looks);
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
  });

  testWidgets('SB9: a message without an end comes back on a new page', (
    tester,
  ) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Update', staysUntilClosed: true);
    await tester.pumpAndSettle();

    screen.push();
    final looks = await screen.frames(90, keyboard: _keyboard);
    _expectStill(looks);
    expect(looks.last.opacity, 1);
    expect(looks.last.edge, 800 - _keyboard - 150);
  });

  testWidgets('SB9: with a screen reader a card with a button comes back on '
      'a new page', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    screen.push();
    final looks = await screen.frames(90, keyboard: _keyboard);
    _expectStill(looks);
    expect(looks.last.opacity, 1);
  });

  testWidgets('SB9: a keyboard without a text field holds the card back for '
      'one second at most', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    await screen.frames(20, keyboard: _keyboard);
    screen.show('Banane eingetragen');
    expect((await screen.frames(50)).map((l) => l.opacity).toSet(), {0});
    expect((await screen.frames(40)).last.opacity, 1);
  });

  testWidgets('SB9: "Rückgängig" works while the card comes and after it came '
      'back', (tester) async {
    for (final comesBack in [false, true]) {
      final screen = _Screen(tester);
      await screen.open();
      screen.show('Banane eingetragen');
      await screen.frames(12);
      if (comesBack) {
        screen.openDialog();
        await tester.pumpAndSettle();
        screen.navigator.pop();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(AppSnackBarCard.actionKey));
      expect(screen.undone, 1);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    }
  });

  testWidgets('SB9: the card fades with the shared duration and curve', (
    tester,
  ) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    screen.openSheet();
    await tester.pump();
    await tester.pump();
    await tester.pump(AppDurations.move ~/ 2);
    expect(screen.look.opacity, closeTo(AppCurves.move.transform(0.5), 0.01));
    await tester.pump(AppDurations.move ~/ 2);
    await tester.pump(_frame);
    await tester.pump(_frame);
    expect(_card, findsNothing);
  });

  testWidgets('SB9: a page without a keyboard opens: the card fades out for '
      'good', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    screen.push();
    _expectStill(await screen.frames(40));
    expect(_card, findsNothing);
  });

  testWidgets('SB9: a page takes the place of the page of the card: the card '
      'fades out for good', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.push();
    await tester.pumpAndSettle();
    screen.show('Speichern ging nicht');
    await tester.pumpAndSettle();
    expect(screen.look.opacity, 1);

    screen.navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => _page(onTap: () {})),
    );
    _expectStill(await screen.frames(60));
    expect(_card, findsNothing);
  });

  testWidgets('SB9: a message from a dialog that closed fades out for good '
      'when a page opens', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.openDialog();
    await tester.pumpAndSettle();
    screen.show('Gespeichert');
    await tester.pumpAndSettle();
    screen.navigator.pop();
    await tester.pumpAndSettle();
    expect(screen.look.opacity, 1);

    screen.push();
    _expectStill(await screen.frames(60));
    expect(_card, findsNothing);
  });

  testWidgets('SB9, SB2: a question that opens in the frame of the message is '
      'not covered', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen
      ..show('Banane eingetragen')
      ..openDialog();
    expect((await screen.frames(40)).map((look) => look.opacity).toSet(), {0});

    screen.navigator.pop();
    expect((await screen.frames(50)).last, (edge: _onMenu, opacity: 1.0));
  });

  testWidgets('SB9: a page opens before the message showed: it shows on the '
      'page', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen
      ..show('Rezept gespeichert')
      ..push();
    final looks = await screen.frames(60);
    _expectStill(looks);
    expect(looks.last.opacity, 1);
    expect(looks.last.edge, 800 - 150);
  });

  testWidgets('SB9: a menu opens: the card fades out and comes back when it '
      'closes', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    showMenu<void>(
      context: screen.home,
      position: RelativeRect.fill,
      items: const [PopupMenuItem<void>(child: Text('Sortieren'))],
    );
    final looks = await screen.frames(30);
    expect(looks.last.opacity, 0);
    screen.navigator.pop();
    looks.addAll(await screen.frames(50));
    _expectStill(looks);
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
  });

  testWidgets('SB9: the sheet below the card closes: it comes back at the '
      'menu', (tester) async {
    final screen = _Screen(tester);
    await screen.open();
    screen.openSheet();
    await tester.pumpAndSettle();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();
    expect(screen.look.edge, lessThan(500));

    screen.navigator.pop();
    final looks = await screen.frames(60);
    _expectStill(looks);
    expect(looks.last, (edge: _onMenu, opacity: 1.0));
  });

  testWidgets('SB9: the keyboard below the card closes: it comes back lower', (
    tester,
  ) async {
    final screen = _Screen(tester);
    await screen.open();
    await screen.openAmountPage();
    screen.show('Banane eingetragen');
    await tester.pumpAndSettle();

    final looks = await screen.frames(60, keyboard: 0);
    _expectStill(looks);
    expect(looks.last.opacity, 1);
    expect(looks.last.edge, greaterThan(800 - _keyboard));
  });

  group('SB9, in the tabs of the app:', () {
    late GoRouter router;

    Future<_Screen> openTabs(WidgetTester tester) async {
      final screen = _Screen(tester);
      setScreen(tester, bottom: 24);
      router = GoRouter(
        observers: [AppSnackBarPages()],
        initialLocation: '/diary',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => Scaffold(
              body: shell,
              bottomNavigationBar: const AppSnackBarFloor(
                surface: Colors.black,
                child: SizedBox(height: 80, width: double.infinity),
              ),
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/diary',
                    builder: (_, _) => const SizedBox(key: _homeKey),
                    routes: [
                      GoRoute(
                        path: 'meal',
                        builder: (_, _) => const Text('Mittagessen'),
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/vorrat',
                    builder: (_, _) => const Text('Vorrat'),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      screen.show('Banane eingetragen');
      await tester.pumpAndSettle();
      expect(screen.look, (edge: _onMenu, opacity: 1.0));
      return screen;
    }

    testWidgets('SB9: I change the tab: the card stays', (tester) async {
      final screen = await openTabs(tester);
      router.go('/vorrat');
      final looks = await screen.frames(40);
      expect(find.text('Vorrat'), findsOneWidget);
      expect(looks.toSet(), {(edge: _onMenu, opacity: 1.0)});
    });

    testWidgets('SB9: the page of a meal opens in its tab: the card fades out '
        'for good', (tester) async {
      final screen = await openTabs(tester);
      unawaited(router.push('/diary/meal'));
      _expectStill(await screen.frames(60));
      expect(find.text('Mittagessen'), findsOneWidget);
      expect(_card, findsNothing);
    });
  });
}
