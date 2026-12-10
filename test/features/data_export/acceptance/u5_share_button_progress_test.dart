import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/data_export/data/data_export_file_sharer.dart';
import 'package:yamt/features/data_export/domain/data_export_purpose.dart';
import 'package:yamt/features/data_export/presentation/data_export_page.dart';
import 'package:yamt/features/data_export/presentation/widgets/'
    'data_export_purpose_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_data_export_file_sharer.dart';
import '../../../helpers/progress_source_overrides.dart';
import '../../calories/support/fake_calories_repositories.dart';

// U5 of lib/core/widgets/CRITERIA.md: "Teilen" and "Speichern" in the data
// export show their progress in the button.

/// A sharer that ends its work only when the test says so.
class _GatedSharer extends FakeDataExportFileSharer {
  new();

  final gate = Completer<void>();
  int calls = 0;

  @override
  Future<void> shareFiles(List<DataExportFile> files, {Rect? origin}) async {
    calls++;
    await gate.future;
    await super.shareFiles(files, origin: origin);
  }

  @override
  Future<bool> saveFile(DataExportFile file) async {
    calls++;
    await gate.future;
    return await super.saveFile(file);
  }
}

bool _isScrim(Widget w) =>
    w is ModalBarrier && w.color != null && w.color!.a > 0;

void main() {
  late FakeCalorieSettingsRepository settings;
  late FakeCalorieLogRepository calorieLog;
  late _GatedSharer sharer;

  setUp(() {
    settings = FakeCalorieSettingsRepository(
      initialSettings: progressTwoGoalSettings(),
    );
    addTearDown(settings.dispose);
    calorieLog = FakeCalorieLogRepository(initialEntries: progressEntries());
    addTearDown(calorieLog.dispose);
    sharer = _GatedSharer();
  });

  Future<void> pumpPage(WidgetTester tester, DataExportPurpose purpose) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...progressSourceOverrides(
            settingsRepository: settings,
            calorieLog: calorieLog,
          ),
          dataExportFileSharerProvider.overrideWithValue(sharer),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: const DataExportPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (purpose != DataExportPurpose.ai) {
      await tester.tap(find.byKey(DataExportPurposeTile.keyOf(purpose)));
      await tester.pumpAndSettle();
    }
  }

  Finder button() => find.byKey(DataExportPage.shareKey);

  Color? fill(WidgetTester tester) => tester
      .widget<Material>(
        find.descendant(of: button(), matching: find.byType(Material)).first,
      )
      .color;

  /// Lets the real writers (PDF) run while the frames wait.
  Future<void> work(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  final purposes = {
    DataExportPurpose.ai: 'Teilen',
    DataExportPurpose.self: 'Speichern',
  };

  for (final entry in purposes.entries) {
    final label = entry.value;

    group('U5 "$label"', () {
      testWidgets('U5: the button reads "$label" and shows no spinner at '
          'rest', (tester) async {
        await pumpPage(tester, entry.key);

        expect(
          find.descendant(of: button(), matching: find.text(label)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: button(),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsNothing,
        );
      });

      testWidgets('U5: while the files are made a spinner stands before the '
          'label, and the label stays', (tester) async {
        await pumpPage(tester, entry.key);
        await tester.tap(button());
        await work(tester);

        final spinner = find.descendant(
          of: button(),
          matching: find.byType(CircularProgressIndicator),
        );
        final text = find.descendant(of: button(), matching: find.text(label));
        expect(spinner, findsOneWidget);
        expect(text, findsOneWidget);
        expect(
          tester.getRect(spinner).right,
          lessThanOrEqualTo(tester.getRect(text).left + 1),
        );
      });

      testWidgets('U5: the button keeps its filled colour and does not grey '
          'out', (tester) async {
        await pumpPage(tester, entry.key);
        final idle = fill(tester);

        await tester.tap(button());
        await work(tester);

        expect(sharer.calls, 1);
        expect(fill(tester), idle);
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton).last).enabled,
          isTrue,
        );
      });

      testWidgets('U5: a second tap does nothing', (tester) async {
        await pumpPage(tester, entry.key);
        await tester.tap(button());
        await work(tester);

        await tester.tap(button(), warnIfMissed: false);
        await work(tester);
        sharer.gate.complete();
        await work(tester);

        expect(sharer.calls, 1);
      });

      testWidgets('U5: no dialog and no scrim show', (tester) async {
        await pumpPage(tester, entry.key);
        await tester.tap(button());
        await work(tester);

        expect(find.byType(Dialog), findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byWidgetPredicate(_isScrim), findsNothing);
      });

      testWidgets('U5: when the work ends the spinner goes and the label '
          'stays', (tester) async {
        await pumpPage(tester, entry.key);
        await tester.tap(button());
        await work(tester);

        sharer.gate.complete();
        await work(tester);

        expect(
          find.descendant(
            of: button(),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsNothing,
        );
        expect(
          find.descendant(of: button(), matching: find.text(label)),
          findsOneWidget,
        );
      });
    });
  }

  testWidgets('U5: "Speichern" says "Gespeichert." after the work', (
    tester,
  ) async {
    await pumpPage(tester, DataExportPurpose.self);
    await tester.tap(button());
    await work(tester);
    sharer.gate.complete();
    await work(tester);

    expect(find.text('Gespeichert.'), findsOneWidget);
  });

  testWidgets('U5: a failing export shows "Export konnte nicht erstellt '
      'werden." and the spinner goes', (tester) async {
    sharer.shareError = Exception('no share sheet');
    await pumpPage(tester, DataExportPurpose.ai);
    await tester.tap(button());
    await work(tester);
    sharer.gate.complete();
    await work(tester);

    expect(find.text('Export konnte nicht erstellt werden.'), findsOneWidget);
    expect(
      find.descendant(
        of: button(),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
  });
}
