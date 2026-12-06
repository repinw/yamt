import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/auth/presentation/widgets/auth_divider/auth_divider.dart';

Widget _wrapWithApp(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('AuthDivider', () {
    testWidgets('renders the label as given', (tester) async {
      await tester.pumpWidget(_wrapWithApp(const AuthDivider(label: 'or')));

      expect(find.text('or'), findsOneWidget);
      expect(find.text('OR'), findsNothing);
    });
  });
}
