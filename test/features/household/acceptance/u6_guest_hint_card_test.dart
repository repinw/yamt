import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_hint_card.dart';
import 'package:yamt/features/household/presentation/widgets/'
    'household_invite_section.dart';
import 'package:yamt/features/household/presentation/widgets/'
    'household_sharing_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_household.dart';

// U6 of lib/core/widgets/CRITERIA.md: the guest hint on the household card is
// the hint card in the info tone.

class _MockUser extends Mock implements User;

const _hint =
    'Um andere Personen in deinen Haushalt einzuladen, verknüpfe dein '
    'Gastkonto mit Google oder E-Mail & Passwort.';
const _invite = 'Mitglieder einladen';

void main() {
  late FakeHousehold backend;

  setUp(() => backend = FakeHousehold.create());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The household page card of [uid]. [admin] decides the role in the own
  /// household or in a shared one.
  Future<void> pump(
    WidgetTester tester, {
    required bool admin,
    required bool guest,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      if (admin) {
        await backend.addMember(
          'own',
          'me',
          joinedAt: DateTime(2026),
          admin: true,
        );
        await backend.addUser('me', householdId: 'own', ownHouseholdId: 'own');
      } else {
        await backend.addMember(
          'shared',
          'boss',
          joinedAt: DateTime(2026),
          admin: true,
        );
        await backend.addMember('shared', 'me', joinedAt: DateTime(2026, 2));
        await backend.addUser(
          'me',
          householdId: 'shared',
          ownHouseholdId: 'own-me',
          displayName: 'Me',
        );
      }
    });
    final user = _MockUser();
    when(() => user.uid).thenReturn('me');
    when(() => user.isAnonymous).thenReturn(guest);
    final overrides = await tester.runAsync(
      () => backend.overrides('me', isAnonymous: guest, displayName: 'Me'),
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
            body: SingleChildScrollView(
              child: HouseholdSharingCard(user: user),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  final scheme = AppTheme.light().colorScheme;
  Finder card() => find.byType(AppHintCard);

  testWidgets('U6: an admin with a guest account sees the hint card with the '
      'full text, and no invite button', (tester) async {
    await pump(tester, admin: true, guest: true);

    expect(find.byType(AppHintCard), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(find.text(_invite), findsNothing);
    expect(find.byKey(HouseholdInviteSection.createKey), findsNothing);
  });

  testWidgets('U6: the hint card is in the info tone with an info icon', (
    tester,
  ) async {
    await pump(tester, admin: true, guest: true);

    final card = tester.widget<AppHintCard>(find.byType(AppHintCard));
    expect(card.tone, AppHintTone.info);
    final icon = tester.widget<Icon>(find.byKey(AppHintCard.iconKey));
    expect(
      icon.icon,
      isIn([
        Icons.info_rounded,
        Icons.info_outline_rounded,
        Icons.info,
        Icons.info_outline,
      ]),
    );
    expect(icon.color, scheme.onSurface);
    expect(
      find.descendant(
        of: find.byType(AppHintCard),
        matching: find.byType(AppCard),
      ),
      findsOneWidget,
    );
  });

  testWidgets('U6: the hint card has no button', (tester) async {
    await pump(tester, admin: true, guest: true);

    expect(card(), findsOneWidget);
    expect(
      find.descendant(of: card(), matching: find.byType(FilledButton)),
      findsNothing,
    );
    expect(find.byKey(AppHintCard.actionKey(0)), findsNothing);
  });

  testWidgets('U6: the text wraps and is never cut', (tester) async {
    await pump(tester, admin: true, guest: true);

    final text = tester.widget<Text>(find.byKey(AppHintCard.textKey));
    expect(text.overflow, isNot(TextOverflow.ellipsis));
    expect(text.maxLines, isNull);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(AppHintCard.textKey),
        matching: find.byType(RichText),
      ),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(
      tester.getSize(find.byKey(AppHintCard.textKey)).height,
      greaterThan(30),
    );
  });

  testWidgets('U6: an admin with a linked account sees "Mitglieder '
      'einladen" and no hint card', (tester) async {
    await pump(tester, admin: true, guest: false);

    expect(find.text(_invite), findsOneWidget);
    expect(find.byType(AppHintCard), findsNothing);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('U6: a member who is not admin sees neither', (tester) async {
    await pump(tester, admin: false, guest: true);

    expect(find.byType(AppHintCard), findsNothing);
    expect(find.text(_hint), findsNothing);
    expect(find.text(_invite), findsNothing);
  });
}
