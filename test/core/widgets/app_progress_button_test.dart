import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';

import 'acceptance/acceptance_harness.dart';

Future<void> _pump(WidgetTester tester, Widget button) async {
  setScreen(tester);
  await pumpGermanApp(tester, Scaffold(body: Center(child: button)));
  await tester.pump(const Duration(milliseconds: 100));
}

Color? _background(WidgetTester tester) {
  final material = find.descendant(
    of: find.byType(AppProgressButton),
    matching: find.byType(Material),
  );
  return tester.widget<Material>(material.first).color;
}

void main() {
  testWidgets('onPressed null and not busy is disabled', (tester) async {
    await _pump(
      tester,
      const AppProgressButton(
        onPressed: null,
        busy: false,
        child: Text('Weiter'),
      ),
    );

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isFalse,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('busy with onPressed null keeps the enabled look', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppProgressButton(
        onPressed: null,
        busy: true,
        child: Text('Weiter'),
      ),
    );

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isTrue,
    );
    expect(_background(tester), scheme.primary);
  });

  testWidgets('a tap calls onPressed when not busy', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AppProgressButton(
        onPressed: () => taps++,
        busy: false,
        child: const Text('Weiter'),
      ),
    );

    await tester.tap(find.byType(FilledButton));

    expect(taps, 1);
  });
}
