import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/progress/presentation/progress_weights_page.dart';
import 'package:yamt/features/progress/presentation/widgets/'
    'progress_weighing_edit_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/progress_weighing_harness.dart';
import '../../../helpers/time_picker_test_utils.dart';

/// My own weighing of D1 and D2: 72,4 kg at 7:30. The criteria name 15
/// December; the shared fakes' clock stands on 24 September 2026 and the
/// list shows no weighing before 7 September, so the weighing is of 15
/// September (the month is not asserted anywhere).
final ownWeighing = ManualHealthWeightEntry(
  day: DateTime(2026, 9, 15),
  weightKg: 72.4,
  recordedAt: DateTime(2026, 9, 15, 7, 30),
  id: 'own-dec-15',
);

/// The fakes behind the weight list.
class WeighingApp {
  /// Creates the record.
  new(this.fakes);

  /// The fakes, whose [ProgressWeighingFakes.manual] holds what is stored.
  final ProgressWeighingFakes fakes;

  /// The weighing of 15 December as stored now, or null when it is gone.
  ManualHealthWeightEntry? get stored {
    final found = fakes.manual.entries.where((e) => e.id == ownWeighing.id);
    return found.isEmpty ? null : found.single;
  }
}

/// Opens the weight list in German with [ownWeighing],
/// and the weighing's sheet "Gewicht bearbeiten".
Future<WeighingApp> openEditSheet(WidgetTester tester) async {
  final fakes = ProgressWeighingFakes();
  fakes.manual.entries.add(ownWeighing);
  addTearDown(fakes.dispose);
  tester.view.physicalSize = const Size(1080, 4000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakes.overrides,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
        home: const ProgressWeightsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final row = find.byKey(progressWeighingRowKey(entry: ownWeighing));
  expect(row, findsOneWidget, reason: 'the own weighing is listed');
  await tester.tap(row);
  await tester.pumpAndSettle();
  expect(find.byKey(ProgressWeighingEditSheet.weightKey), findsOneWidget);
  return WeighingApp(fakes);
}

/// Types [text] into the weight field of the open sheet.
Future<void> typeWeight(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(ProgressWeighingEditSheet.weightKey), text);
  await tester.pumpAndSettle();
}

/// What the weight field of the open sheet shows.
String weightText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(ProgressWeighingEditSheet.weightKey))
    .controller!
    .text;

/// Picks the 16th of the month in the day picker of the open sheet.
Future<void> pickDay16(WidgetTester tester) async {
  await tester.tap(find.byKey(ProgressWeighingEditSheet.dayKey));
  await tester.pumpAndSettle();
  await tester.tap(find.text('16'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Picks 8:00 in the time picker of the open sheet.
Future<void> pickTime8(WidgetTester tester) async {
  await tester.tap(find.byKey(ProgressWeighingEditSheet.timeKey));
  await tester.pumpAndSettle();
  await pickTimeInOpenPicker(tester, const TimeOfDay(hour: 8, minute: 0));
  await tester.pumpAndSettle();
}
