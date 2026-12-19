import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_entries_view_picker.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<List<String>> _pump(
  WidgetTester tester, {
  String selected = 'bars',
}) async {
  final picked = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DiaryEntriesViewPicker(selected: selected, onPick: picked.add),
      ),
    ),
  );
  return picked;
}

void main() {
  testWidgets('shows the four views by name, in order', (tester) async {
    await _pump(tester);

    final labels = ['Balken', 'Liste', 'Mit Bildern', 'Tabelle'];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    final lefts = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dx,
    ];
    expect(lefts, [...lefts]..sort());
  });

  testWidgets('a tap on a view that is built picks its mode id', (
    tester,
  ) async {
    final picked = await _pump(tester);

    await tester.tap(find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.list)));
    await tester.tap(find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.bars)));

    expect(picked, [DiaryTileModes.list, DiaryTileModes.bars]);
  });

  testWidgets('the views that are not built cannot be picked', (tester) async {
    final picked = await _pump(tester);

    await tester.tap(
      find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.pictures)),
    );
    await tester.tap(find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.table)));

    expect(picked, isEmpty);
  });

  testWidgets('only the picked view carries the selection mark', (
    tester,
  ) async {
    await _pump(tester, selected: DiaryTileModes.list);

    final mark = find.byKey(DiaryTileEditKeys.viewSelected);
    expect(mark, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.list)),
        matching: mark,
      ),
      findsOneWidget,
    );
  });
}
