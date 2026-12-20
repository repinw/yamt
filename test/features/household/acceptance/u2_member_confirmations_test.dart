import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/domain/household_member.dart';
import 'package:yamt/features/household/presentation/household_membership_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_household.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';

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

  // U2 (Decision Dialog 2026-12-19): both household questions are the
  // confirm dialog of #1040 (C6-C10): the deed left, the safe button right.
  testWidgets('U2: removing asks "Mitglied entfernen?" in the confirm dialog', (
    tester,
  ) async {
    await open(tester, _removeKey);

    expect(find.text('Mitglied entfernen?'), findsOneWidget);
    expect(
      questionIsOpen(),
      isTrue,
      reason: 'a dialog with the safe button "Behalten" is open',
    );
    expect(find.byKey(AppSheet.handleKey), findsNothing, reason: 'no sheet');
    final box = tester.getRect(questionDialog.first);
    expect(box.center.dx, closeTo(200, 2), reason: 'in the middle');
    expect(box.center.dy, closeTo(400, 60), reason: 'in the middle');
  });

  testWidgets('U2: "Entfernen" left in red, "Behalten" right', (tester) async {
    await open(tester, _removeKey);

    expect(safeLabel, findsOneWidget, reason: 'the safe button "Behalten"');
    final buttons = questionButtons();
    expect(buttons, hasLength(2));
    expect(
      find.descendant(of: buttons.first, matching: find.text('Entfernen')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: buttons.last, matching: find.text(safeKeep)),
      findsOneWidget,
    );
    final deed = find.descendant(
      of: buttons.first,
      matching: find.text('Entfernen'),
    );
    expect(paintedColor(tester, deed), scheme.error);
    expect(find.text('Abbrechen'), findsNothing);
    // One sentence of what happens (it names Anna) stands below the title.
    final title = find.descendant(
      of: questionDialog,
      matching: find.text('Mitglied entfernen?'),
    );
    final sentence = find.descendant(
      of: questionDialog,
      matching: find.textContaining('Anna'),
    );
    expect(sentence, findsOneWidget, reason: 'one sentence about Anna');
    expect(
      tester.getRect(sentence).top,
      greaterThanOrEqualTo(tester.getRect(title).bottom - 1),
      reason: 'the sentence stands below the title',
    );
    expectDeedButtonGrey(tester);
  });

  testWidgets('U2: the deed button "Entfernen" runs the action', (
    tester,
  ) async {
    await open(tester, _removeKey);

    await tapDeed(tester);
    await settle(tester);

    expect(await roleOf(tester, 'anna'), isNull);
    expect(find.text('Mitglied entfernen?'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('U2: ${way.name} leaves Anna as she is', (tester) async {
      await open(tester, _removeKey);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);
      await settle(tester);

      expect(find.text('Mitglied entfernen?'), findsNothing);
      expect(await roleOf(tester, 'anna'), 'member');
    });
  }

  testWidgets('U2: no X and no "Abbrechen" on the removal dialog', (
    tester,
  ) async {
    await open(tester, _removeKey);

    expect(safeLabel, findsOneWidget, reason: 'the confirm dialog is open');
    expect(
      find.descendant(of: questionDialog, matching: find.byType(IconButton)),
      findsNothing,
    );
    expect(find.byKey(AppSheet.closeKey), findsNothing);
    expect(find.text('Abbrechen'), findsNothing);
  });

  testWidgets('U2: making an admin asks "Anna zum Admin machen?"', (
    tester,
  ) async {
    await open(tester, _adminKey);

    expect(find.text('Anna zum Admin machen?'), findsOneWidget);
    expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');
    expect(find.byKey(AppSheet.handleKey), findsNothing, reason: 'no sheet');
    expect(find.text('Abbrechen'), findsNothing);
  });

  testWidgets('U2/E12: "Zum Admin machen" is in the text colour, safe is '
      '"Nicht jetzt"', (tester) async {
    await open(tester, _adminKey);

    expect(safeLabel, findsOneWidget, reason: 'the safe button "Nicht jetzt"');
    final buttons = questionButtons();
    expect(buttons, hasLength(2));
    final deed = find.descendant(
      of: buttons.first,
      matching: find.text('Zum Admin machen'),
    );
    expect(deed, findsOneWidget, reason: 'the left button');
    expect(
      find.descendant(of: buttons.last, matching: find.text(safeNotNow)),
      findsOneWidget,
      reason: 'the right button reads "Nicht jetzt"',
    );
    expect(paintedColor(tester, deed), scheme.onSurface);
    expectDeedButtonGrey(tester);
  });

  testWidgets('U2: the deed button "Zum Admin machen" runs the action', (
    tester,
  ) async {
    await open(tester, _adminKey);

    await tapDeed(tester);
    await settle(tester);

    expect(await roleOf(tester, 'anna'), 'admin');
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('U2: ${way.name} on the admin question changes nothing', (
      tester,
    ) async {
      await open(tester, _adminKey);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);
      await settle(tester);

      expect(find.text('Anna zum Admin machen?'), findsNothing);
      expect(await roleOf(tester, 'anna'), 'member');
    });
  }
}
