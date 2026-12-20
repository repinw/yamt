import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/household/presentation/household_page.dart';
import 'package:yamt/features/household/presentation/widgets/'
    'household_members_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/helpers/fake_household.dart';
import '../../test/helpers/rueckfrage_confirm_dialog_utils.dart';

Future<void> _pumpVisibleStep(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('removing a member asks in a confirm dialog: "Behalten" leaves '
      'Eli in, the deed button removes him', (tester) async {
    final backend = FakeHousehold.create();
    await backend.addMember(
      'shared',
      'admin',
      joinedAt: DateTime(2026),
      admin: true,
    );
    await backend.addMember('shared', 'member', joinedAt: DateTime(2026, 2));
    await backend.addUser(
      'admin',
      householdId: 'shared',
      ownHouseholdId: 'shared',
      displayName: 'Alex',
    );
    await backend.addUser(
      'member',
      householdId: 'shared',
      ownHouseholdId: 'own-member',
      displayName: 'Eli',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: await backend.overrides('admin', displayName: 'Alex'),
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HouseholdPage(),
        ),
      ),
    );
    await _pumpVisibleStep(tester);
    final menu = find.byKey(HouseholdMembersSection.menuKey('member'));
    expect(menu, findsOneWidget);

    // "Behalten" closes the dialog and removes nobody.
    await tester.tap(menu);
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(HouseholdMembersSection.removeKey));
    await _pumpVisibleStep(tester);
    expect(find.text('Mitglied entfernen?'), findsOneWidget);
    expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');
    expect(find.byKey(AppSheet.closeKey), findsNothing, reason: 'no X');
    await leaveQuestionBy(tester, QuestionWayOut.safeButton);
    await _pumpVisibleStep(tester);
    expect(find.text('Mitglied entfernen?'), findsNothing);
    expect(menu, findsOneWidget);
    expect(
      (await backend.read('households/shared/members/member'))!['role'],
      'member',
    );

    // The deed button removes him.
    await tester.tap(menu);
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(HouseholdMembersSection.removeKey));
    await _pumpVisibleStep(tester);
    await tapDeed(tester);
    await _pumpVisibleStep(tester);
    await _pumpVisibleStep(tester);
    expect(find.text('Mitglied entfernen?'), findsNothing);
    expect(menu, findsNothing);
    expect(await backend.read('households/shared/members/member'), isNull);
    expect(tester.takeException(), isNull);
  });
}
