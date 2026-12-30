import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/theme/app_design_controller.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/health/application/health_steps_controller.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_shake_feedback_tile.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';

// Source: E1 to E10 (without E9) in lib/features/settings/CRITERIA.md (#1064, 2026-12-29).

HealthConnectionStatus _health({
  HealthPlatform platform = HealthPlatform.android,
  HealthConnectAvailability availability = HealthConnectAvailability.available,
  HealthPermissionState permission = HealthPermissionState.granted,
  HealthHistoryAccess history = HealthHistoryAccess.granted,
}) => HealthConnectionStatus(
  platform: platform,
  healthConnectAvailability: availability,
  permissionState: permission,
  historyAccess: history,
);

final HealthConnectionStatus _appleHealth = _health(
  platform: HealthPlatform.ios,
  history: HealthHistoryAccess.notApplicable,
);

Future<void> _pump(
  WidgetTester tester, {
  HealthConnectionStatus? health,
  UserProfile? profile,
  bool notificationsAllowed = true,
  Map<String, String>? preferences,
  Map<String, int>? preferenceInts,
  String locale = 'de',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(360, 4000),
  ThemeData? theme,
  bool hasGoal = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = FakeCalorieSettingsRepository(
    initialSettings: hasGoal
        ? CalorieGoalSettings.single(
            dailyKcalGoal: 2200,
            calculatorProfile: null,
            effectiveDate: DateTime(2026, 12),
          )
        : null,
  );
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(
          MemoryAppPreferences(
            initialStrings: preferences,
            initialInts: preferenceInts,
          ),
        ),
        localNotificationsProvider.overrideWithValue(
          FakeLocalNotifications()..allowed = notificationsAllowed,
        ),
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(null),
        ),
        userProfileProvider.overrideWith((ref) => Stream.value(profile)),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
        healthConnectionServiceProvider.overrideWithValue(
          FakeHealthConnectionService(health ?? _health()),
        ),
        appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        theme: theme ?? ThemeData(brightness: brightness),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const SettingsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<String> _texts(WidgetTester tester, Finder root) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: root, matching: find.byType(Text)),
  ))
    text.data ?? '',
];

Finder _row(Key key) => find.byKey(key);
Finder get _healthRow => _row(SettingsPageKeys.healthConnectTile);
Finder get _reminder => _row(SettingsPageKeys.planShortageReminderTile);
Finder get _time => _row(SettingsPageKeys.planShortageReminderTimeTile);
Finder get _connected => _row(SettingsPageKeys.healthConnected);

void main() {
  testWidgets('E1: the groups and their rows, in this order', (tester) async {
    await _pump(tester);

    final sections = [
      for (final section in tester.widgetList<SettingsSection>(
        find.byType(SettingsSection),
      ))
        section.title,
    ];
    expect(sections, [
      null,
      'Gesundheit und Ziele',
      'Darstellung',
      'Fragen und Erinnerungen',
      'App',
    ]);
    const rows = [
      [SettingsPageKeys.profileCard, SettingsPageKeys.householdTile],
      [
        SettingsPageKeys.healthConnectTile,
        SettingsPageKeys.stepsTile,
        SettingsPageKeys.weekBalanceTile,
        SettingsPageKeys.calorieGoalStartTile,
        SettingsPageKeys.calorieGoalCalculatorTile,
        SettingsPageKeys.macroGoalsTile,
      ],
      [
        SettingsPageKeys.languageTile,
        SettingsPageKeys.designTile,
        SettingsPageKeys.accentTile,
        SettingsPageKeys.homeWidgetVerboseModeTile,
        SettingsPageKeys.itemIconRequestsTile,
      ],
      [
        SettingsPageKeys.restToStockQuestionTile,
        SettingsPageKeys.planShortageReminderTile,
        SettingsPageKeys.planShortageReminderTimeTile,
      ],
      [
        SettingsPageKeys.privacyTile,
        SettingsPageKeys.dataExportTile,
        SettingsShakeFeedbackTile.tileKey,
        SettingsPageKeys.sourcesTile,
        SettingsPageKeys.aboutTile,
      ],
    ];
    var lastTop = -1.0;
    for (final (index, keys) in rows.indexed) {
      for (final key in keys) {
        final row = find.descendant(
          of: find.byType(SettingsSection).at(index),
          matching: find.byKey(key),
        );
        expect(row, findsOneWidget, reason: '$key in group $index');
        final top = tester.getTopLeft(row).dy;
        expect(top, greaterThan(lastTop), reason: '$key');
        lastTop = top;
      }
    }
    for (final title in [
      'Haushalt',
      'Wochenbudget',
      'Ziel gilt ab',
      'Mehr auf dem Startbildschirm',
      'Nach Resten fragen',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(find.text('Personalisierung'), findsNothing);
  });

  testWidgets('E1, E3: the English heading and "Connected"', (tester) async {
    await _pump(tester, locale: 'en');
    expect(find.text('Questions and reminders'), findsOneWidget);
    expect(_texts(tester, _healthRow), contains('Connected'));
  });

  group('E2: my account', () {
    for (final (name, profile, lines) in [
      (
        'name and mail',
        const UserProfile(
          uid: 'u',
          displayName: 'Alex Muster',
          email: 'alex@example.com',
        ),
        ['Alex Muster', 'alex@example.com'],
      ),
      (
        'mail only',
        const UserProfile(uid: 'u', email: 'alex@example.com'),
        ['alex@example.com'],
      ),
      ('guest', null, ['Gastkonto', 'Gastmodus']),
    ]) {
      testWidgets('E2: $name', (tester) async {
        await _pump(tester, profile: profile);
        // The first text is the letter in the avatar.
        expect(
          _texts(tester, _row(SettingsPageKeys.profileCard)).skip(1),
          lines,
        );
      });
    }
  });

  group('E3: Health Connect says that it is connected', () {
    for (final (name, title, status) in [
      ('Health Connect', 'Health Connect', _health()),
      ('Apple Health', 'Apple Health', _appleHealth),
    ]) {
      testWidgets('E3: $name connected; a tap asks before it disconnects', (
        tester,
      ) async {
        await _pump(tester, health: status);

        expect(
          _texts(tester, _healthRow),
          unorderedEquals([
            title,
            'Verbunden',
            'Wir lesen und speichern dort dein Gewicht.',
          ]),
        );
        expect(
          find.descendant(
            of: _connected,
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.monitor_heart_rounded), findsOneWidget);
        expect(find.byIcon(Icons.link_off_rounded), findsNothing);

        await tester.tap(_healthRow);
        await tester.pumpAndSettle();
        expect(find.text('Health-Zugriff trennen?'), findsOneWidget);
      });
    }

    String question(AppLocalizations l10n, String name) =>
        name == 'Apple Health'
        ? l10n.settingsAppleHealthDisconnectDialogBody
        : l10n.settingsHealthDisconnectDialogBody;

    for (final (name, status) in [
      ('Health Connect', _health()),
      ('Apple Health', _appleHealth),
    ]) {
      for (final (locale, line, note) in [
        (
          'de',
          'Wir lesen dort Gewicht und Schritte und speichern dein Gewicht.',
          'Dabei schaltet sich auch „Schritte im Tagebuch“ aus.',
        ),
        (
          'en',
          'We read your weight and steps there and save your weight.',
          'This also turns off “Steps in the diary”.',
        ),
      ]) {
        testWidgets('E3: $name with steps, $locale: the row and the question '
            'name them', (tester) async {
          await _pump(
            tester,
            health: status,
            locale: locale,
            preferenceInts: {healthStepsPreference.name: 1},
          );
          expect(_texts(tester, _healthRow), contains(line));

          await tester.tap(_healthRow);
          await tester.pumpAndSettle();
          final body = question(lookupAppLocalizations(Locale(locale)), name);
          expect(_texts(tester, find.byType(AlertDialog)).sublist(1, 3), [
            body,
            note,
          ]);
        });
      }

      testWidgets('E3: $name without steps: the question leaves them out', (
        tester,
      ) async {
        await _pump(tester, health: status);
        await tester.tap(_healthRow);
        await tester.pumpAndSettle();
        final body = question(lookupAppLocalizations(const Locale('de')), name);
        expect(_texts(tester, find.byType(AlertDialog)), [
          'Health-Zugriff trennen?',
          body,
          'Abbrechen',
          'Trennen',
        ]);
      });
    }

    for (final (name, status) in [
      (
        'not connected',
        _health(
          permission: HealthPermissionState.notGranted,
          history: HealthHistoryAccess.notGranted,
        ),
      ),
      ('older entries', _health(history: HealthHistoryAccess.notGranted)),
      (
        'install first',
        _health(availability: HealthConnectAvailability.updateRequired),
      ),
      ('not available', const HealthConnectionStatus.unsupported()),
    ]) {
      testWidgets('E3: $name: no "Verbunden"', (tester) async {
        await _pump(tester, health: status);
        expect(_healthRow, findsOneWidget);
        expect(find.text('Verbunden'), findsNothing);
      });
    }
  });

  group('E4: the Health texts say "wir"', () {
    final de = lookupAppLocalizations(const Locale('de'));

    test('E4: the German texts', () {
      expect(
        de.settingsHealthConnectSubtitle,
        'Erlaube uns, dein Gewicht in Health Connect zu lesen und zu '
        'speichern.',
      );
      expect(
        de.settingsAppleHealthConnectSubtitle,
        'Erlaube uns, dein Gewicht in Apple Health zu lesen und zu speichern.',
      );
      expect(
        de.settingsHealthDisconnectDialogBody,
        'Wir lesen und speichern dein Gewicht dort nicht mehr, bis du Health '
        'Connect erneut verbindest.',
      );
      expect(
        de.settingsAppleHealthDisconnectDialogBody,
        'Wir nutzen deine Daten aus Apple Health nicht mehr, bis du es erneut '
        'verbindest. Die Berechtigungen auf deinem iPhone bleiben '
        'unverändert.',
      );
      expect(
        de.settingsHealthDisconnectSuccess,
        'Health-Zugriff getrennt. Starte die App neu, bevor du Health Connect '
        'erneut verbindest.',
      );
      expect(
        de.settingsAppleHealthDisconnectSuccess,
        'Apple Health getrennt. Du kannst es jederzeit in den Einstellungen '
        'wieder verbinden.',
      );
    });

    test('E4: no Health text names the app, in both languages', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        for (final text in [
          l10n.settingsHealthConnectSubtitle,
          l10n.settingsAppleHealthConnectSubtitle,
          l10n.settingsHealthConnectedSubtitle,
          l10n.settingsHealthConnectedStepsSubtitle,
          l10n.settingsHealthDisconnectStepsNote(l10n.settingsStepsTitle),
          l10n.settingsHealthConnectedLabel,
          l10n.settingsHealthConnectFailed,
          l10n.settingsHealthDisconnectDialogTitle,
          l10n.settingsHealthDisconnectOpenedSettings,
          l10n.settingsHealthDisconnectFailed,
          l10n.healthUnsupportedHint,
          l10n.settingsHealthHistorySubtitle,
          l10n.settingsHealthInstallSubtitle,
          l10n.settingsHealthDisconnectDialogBody,
          l10n.settingsAppleHealthDisconnectDialogBody,
          l10n.settingsHealthDisconnectSuccess,
          l10n.settingsAppleHealthDisconnectSuccess,
        ]) {
          expect(text.toLowerCase(), isNot(contains('yamt')));
        }
      }
    });
  });

  group('E5: the time belongs to the reminder', () {
    testWidgets('E5: on: "Uhrzeit 17:00" sits directly below, in one block', (
      tester,
    ) async {
      await _pump(tester);
      expect(
        _texts(tester, _reminder),
        contains('An fehlende Zutaten erinnern'),
      );
      expect(_texts(tester, _time), ['Uhrzeit', '17:00']);
      expect(
        tester.getTopLeft(_time).dy,
        tester.getBottomLeft(_reminder).dy,
        reason: 'no line between them',
      );
      final box = find
          .ancestor(of: find.text('17:00'), matching: find.byType(DecoratedBox))
          .first;
      final toggle = find.descendant(
        of: _reminder,
        matching: find.byType(Switch),
      );
      expect(tester.getSize(box).width, lessThan(120));
      // The drawn switch is 52 wide, centered in its tap area.
      expect(tester.getRect(box).right, tester.getCenter(toggle).dx + 52 / 2);
    });

    testWidgets('E5: a picked time shows, also after off and on', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(_time);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.first, '18');
      await tester.enterText(fields.last, '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(_texts(tester, _time), ['Uhrzeit', '18:30']);

      await tester.tap(_reminder);
      await tester.pumpAndSettle();
      expect(_time, findsNothing);
      expect(find.text('Uhrzeit'), findsNothing);

      await tester.tap(_reminder);
      await tester.pumpAndSettle();
      expect(_texts(tester, _time), ['Uhrzeit', '18:30']);
    });

    testWidgets('E5: the block closes and opens smoothly', (tester) async {
      await _pump(tester);
      double nextTop() =>
          tester.getTopLeft(_row(SettingsPageKeys.privacyTile)).dy;
      Future<void> tapAndHalfway() async {
        await tester.tap(_reminder);
        await tester.pump();
        await tester.pump(AppDurations.move ~/ 2);
      }

      final open = nextTop();
      await tapAndHalfway();
      final closing = nextTop();
      await tester.pumpAndSettle();
      final closed = nextTop();
      expect(closed, lessThan(open));
      expect(closing, allOf(lessThan(open), greaterThan(closed)));

      await tapAndHalfway();
      expect(nextTop(), allOf(lessThan(open), greaterThan(closed)));
      await tester.pumpAndSettle();
      expect(nextTop(), open);
    });

    testWidgets('E5: blocked: the time stays, the row says why', (
      tester,
    ) async {
      await _pump(
        tester,
        notificationsAllowed: false,
        preferences: {'plan_shortage_reminder_permission_asked_v1': 'set'},
      );
      expect(
        _texts(tester, _reminder),
        contains('Benachrichtigungen sind aus. Tippen zum Erlauben.'),
      );
      expect(_time, findsOneWidget);
    });
  });

  for (final (locale, lines) in [
    (
      'de',
      [
        'Mitglieder einladen und gemeinsam nutzen',
        'Unter dem Tagesbudget',
        'Aus ein paar Angaben von dir',
        'Auch Mahlzeiten und Nährwerte zeigen',
        'Ob der Rest einer Packung in den Vorrat kommt',
      ],
    ),
    (
      'en',
      [
        'Invite members and share',
        'Below the daily budget',
        'From a few details about you',
        'Show meals and macros too',
        'Whether the rest of a package goes into stock',
      ],
    ),
  ]) {
    testWidgets('E6: shorter second lines, $locale', (tester) async {
      await _pump(tester, locale: locale);
      for (final (index, key) in const [
        SettingsPageKeys.householdTile,
        SettingsPageKeys.stepsTile,
        SettingsPageKeys.calorieGoalCalculatorTile,
        SettingsPageKeys.homeWidgetVerboseModeTile,
        SettingsPageKeys.restToStockQuestionTile,
      ].indexed) {
        expect(_texts(tester, _row(key)), contains(lines[index]));
      }
      expect(_texts(tester, _row(SettingsPageKeys.aboutTile)), [
        if (locale == 'de') 'Über die App' else 'About',
        '3.12.0+1',
      ]);
    });
  }

  for (final (name, status) in [
    ('Health Connect', _health()),
    ('Apple Health', _appleHealth),
  ]) {
    testWidgets('E7: $name, small phone, text size 2.0: the question scrolls '
        'to its last sentence', (tester) async {
      await _pump(
        tester,
        health: status,
        preferenceInts: {healthStepsPreference.name: 1},
        textScale: 2,
        size: const Size(375, 667),
      );
      await tester.ensureVisible(_healthRow);
      await tester.pumpAndSettle();
      await tester.tap(_healthRow);
      await tester.pumpAndSettle();

      final note = find.text(
        'Dabei schaltet sich auch „Schritte im Tagebuch“ aus.',
      );
      await tester.ensureVisible(note);
      await tester.pumpAndSettle();
      final shown = tester.getRect(note);
      final buttons = tester.getRect(find.byType(OverflowBar));
      expect(tester.takeException(), isNull);
      expect(shown.bottom, lessThanOrEqualTo(buttons.top));
      expect(note.hitTestable(), findsOneWidget);
    });
  }

  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('E7: text size $scale, ${brightness.name}: nothing '
          'overflows', (tester) async {
        await _pump(tester, brightness: brightness, textScale: scale);

        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text('Health Connect'));
        final connected = tester.getRect(_connected);
        if (scale == 2.0) {
          expect(connected.top, greaterThanOrEqualTo(title.bottom));
          expect(connected.left, title.left);
        } else {
          expect(connected.left, greaterThanOrEqualTo(title.right));
        }
        final time = tester.getSize(_time);
        expect(time.height, greaterThanOrEqualTo(48));
        expect(time.width, greaterThanOrEqualTo(48));
      });
    }
  }

  group('E8: „Eigenes“ and no word shrinks', () {
    setUpAll(loadAppFonts);
    const names = ['System', 'Hell', 'Dunkel', 'Eigenes'];
    Finder word(String name) => find.descendant(
      of: _row(SettingsPageKeys.designTile),
      matching: find.text(name),
    );

    for (final (scale, rows) in [
      (1.0, [names]),
      (
        2.0,
        [
          ['System', 'Hell'],
          ['Dunkel', 'Eigenes'],
        ],
      ),
    ]) {
      testWidgets('E8: at text size $scale the words stand in ${rows.length} '
          'row(s), all of one size', (tester) async {
        await _pump(tester, textScale: scale, theme: AppTheme.light());

        final tops = {
          for (final row in rows)
            for (final name in row) name: tester.getCenter(word(name)).dy,
        };
        for (final row in rows) {
          expect({for (final name in row) tops[name]}, hasLength(1));
        }
        expect(tops.values.toSet(), hasLength(rows.length));
        // The drawn height: a shrunk or broken word would differ.
        expect({
          for (final name in names) tester.getRect(word(name)).height,
        }, hasLength(1));
        expect(
          find.ancestor(of: word('Eigenes'), matching: find.byType(FittedBox)),
          findsNothing,
        );
      });
    }

    testWidgets('E8: a tap on the chosen design keeps it', (tester) async {
      await _pump(tester);
      Set<Object?> chosen() => {
        for (final button in tester.widgetList<SegmentedButton<AppDesign>>(
          find.byType(SegmentedButton<AppDesign>),
        ))
          ...button.selected,
      };
      expect(chosen(), {AppDesign.system});

      await tester.tap(word('System'));
      await tester.pumpAndSettle();

      expect(chosen(), {AppDesign.system});
    });
  });

  testWidgets('E10: the row and the dialog of the goal date read "Ziel gilt '
      'ab"', (tester) async {
    await _pump(tester, hasGoal: true);
    final row = _row(SettingsPageKeys.calorieGoalStartTile);
    expect(_texts(tester, row), contains('Ziel gilt ab'));

    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.text('Ziel gilt ab'), findsNWidgets(2));
  });
}
