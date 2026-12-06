import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_section_header.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('B3: shows its text as given, in the heading style', (
    tester,
  ) async {
    await pumpGerman(tester, const AppSectionHeader(title: 'oder'));
    expect(find.text('oder'), findsOneWidget);
    expect(find.text('ODER'), findsNothing);

    final text = tester.widget<Text>(find.text('oder'));
    final context = tester.element(find.text('oder'));
    final heading = context.graphitHeadingStyle;
    expect(text.style?.fontFamily ?? 'Geist', 'Geist');
    expect(text.style?.letterSpacing ?? heading.letterSpacing ?? 0, 0);
    expect(text.style?.fontWeight, isNot(FontWeight.w900));
  });

  testWidgets('B3: takes no count and shows no number', (tester) async {
    await pumpGerman(tester, const AppSectionHeader(title: 'Im Haushalt'));
    expect(find.textContaining(RegExp(r'\d')), findsNothing);
  });
}
