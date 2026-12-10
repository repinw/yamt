import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/domain/household_member.dart';
import 'package:yamt/features/household/presentation/household_membership_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../core/widgets/acceptance/acceptance_harness.dart'
    show closeButtonBySemantics;
import '../../../helpers/fake_household.dart';

/// Lets the real repositories and streams run between frames.
Future<void> _runBetweenFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _removeKey = Key('u2_remove');
const _adminKey = Key('u2_admin');

final _anna = HouseholdMember(
  uid: 'anna',
  role: HouseholdRole.member,
  joinedAt: DateTime(2026),
  displayName: 'Anna',
);

void main() {
  late FakeHousehold backend;
  final scheme = AppTheme.light().colorScheme;

  // The real controller and repositories run against an in-memory Firestore:
  // the admin "Alex" and the member "Anna" share one household.
  Future<void> open(WidgetTester tester, Key button) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    backend = FakeHousehold.create();
    await tester.runAsync(() async {
      await backend.addMember(
        'shared',
        'admin',
        joinedAt: DateTime(2026),
        admin: true,
      );
      await backend.addMember('shared', 'anna', joinedAt: DateTime(2026, 2));
      await backend.addUser(
        'admin',
        householdId: 'shared',
        ownHouseholdId: 'shared',
        displayName: 'Alex',
      );
    });
    final overrides = await tester.runAsync(
      () => backend.overrides('admin', displayName: 'Alex'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides!,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                // Keep the household scope alive, as the household page does.
                ref
                  ..watch(activeHouseholdIdProvider)
                  ..watch(ownHouseholdIdProvider);
                return Column(
                  children: [
                    TextButton(
                      key: _removeKey,
                      onPressed: () => HouseholdMembershipFlow.removeMember(
                        context,
                        ref,
                        _anna,
                      ),
                      child: const Text('Entfernen auf Anna'),
                    ),
                    TextButton(
                      key: _adminKey,
                      onPressed: () => HouseholdMembershipFlow.makeAdmin(
                        context,
                        ref,
                        _anna,
                      ),
                      child: const Text('Admin auf Anna'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await _runBetweenFrames(tester);
    await tester.tap(find.byKey(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> settle(WidgetTester tester) async {
    await _runBetweenFrames(tester);
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<String?> roleOf(WidgetTester tester, String uid) async {
    final doc = await tester.runAsync(
      () => backend.read('households/shared/members/$uid'),
    );
    return doc?['role'] as String?;
  }

  // The row name is the only text widget with this exact label inside the
  // sheet; the page button above has a longer label.
  testWidgets('U2: removing shows a sheet "Mitglied entfernen?", no dialog', (
    tester,
  ) async {
    await open(tester, _removeKey);

    expect(find.text('Mitglied entfernen?'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    final sheetTop = tester.getRect(find.text('Mitglied entfernen?')).top;
    expect(sheetTop, greaterThan(800 * 0.15));
  });

  testWidgets('U2: the row "Entfernen" is red with one muted sentence below', (
    tester,
  ) async {
    await open(tester, _removeKey);

    final name = find.text('Entfernen');
    expect(name, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: name, matching: find.byType(RichText)).first,
    );
    expect(paragraph.text.style?.color, scheme.error);
    final nameRect = tester.getRect(name);
    final sentences = find.byWidgetPredicate((w) {
      if (w is! RichText) return false;
      final s = w.text.style;
      return s?.color == scheme.onSurfaceVariant;
    });
    final below = sentences.evaluate().where((e) {
      final r = tester.getRect(find.byElementPredicate((x) => x == e));
      return r.top >= nameRect.bottom - 1 && r.top < nameRect.bottom + 40;
    });
    expect(below, isNotEmpty);
  });

  testWidgets('U2: tapping the row "Entfernen" runs the action', (
    tester,
  ) async {
    await open(tester, _removeKey);

    await tester.tap(find.text('Entfernen'));
    await settle(tester);

    expect(await roleOf(tester, 'anna'), isNull);
    expect(find.text('Mitglied entfernen?'), findsNothing);
  });

  testWidgets('U2: the X, the scrim and back leave Anna as she is', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final way in ['x', 'scrim', 'back']) {
      await open(tester, _removeKey);
      switch (way) {
        case 'x':
          await tester.tap(closeButtonBySemantics(tester));
        case 'scrim':
          await tester.tapAt(const Offset(200, 20));
        default:
          await tester.binding.handlePopRoute();
      }
      await settle(tester);
      expect(find.text('Mitglied entfernen?'), findsNothing, reason: way);
      expect(await roleOf(tester, 'anna'), 'member', reason: way);
    }
    semantics.dispose();
  });

  testWidgets('U2: no "Abbrechen" button on the removal sheet', (tester) async {
    await open(tester, _removeKey);

    expect(find.text('Abbrechen'), findsNothing);
  });

  testWidgets('U2: making an admin asks "Anna zum Admin machen?"', (
    tester,
  ) async {
    await open(tester, _adminKey);

    expect(find.text('Anna zum Admin machen?'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Abbrechen'), findsNothing);
  });

  testWidgets('U2: the row "Zum Admin machen" is in the text colour', (
    tester,
  ) async {
    await open(tester, _adminKey);

    final name = find.text('Zum Admin machen');
    expect(name, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: name, matching: find.byType(RichText)).first,
    );
    expect(paragraph.text.style?.color, scheme.onSurface);
  });

  testWidgets('U2: tapping "Zum Admin machen" runs the action', (tester) async {
    await open(tester, _adminKey);

    await tester.tap(find.text('Zum Admin machen'));
    await settle(tester);

    expect(await roleOf(tester, 'anna'), 'admin');
  });

  testWidgets('U2: leaving the admin sheet by the scrim does nothing', (
    tester,
  ) async {
    await open(tester, _adminKey);

    await tester.tapAt(const Offset(200, 20));
    await settle(tester);

    expect(find.text('Anna zum Admin machen?'), findsNothing);
    expect(await roleOf(tester, 'anna'), 'member');
  });
}
