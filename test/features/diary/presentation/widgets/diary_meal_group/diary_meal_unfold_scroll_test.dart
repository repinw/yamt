import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_unfold_scroll.dart';

/// A page of tall blocks; the last block sits below the fold.
class _Page extends StatefulWidget {
  const new();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> with SingleTickerProviderStateMixin {
  late final DiaryMealUnfoldScroll scroll = DiaryMealUnfoldScroll(this);
  final GlobalKey targetKey = GlobalKey();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          for (var i = 0; i < 6; i += 1) const SizedBox(height: 300),
          SizedBox(key: targetKey, height: 300),
          const SizedBox(height: 600),
        ],
      ),
    );
  }
}

Future<(_PageState, Object?)> _pump(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: Scaffold(body: _Page())));
  return (tester.state<_PageState>(find.byType(_Page)), null);
}

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

void main() {
  testWidgets('scrolls a block below the fold into view', (tester) async {
    final (state, _) = await _pump(tester);

    state.scroll.reveal(state.targetKey.currentContext!, finalHeight: 300);
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byKey(state.targetKey));
    expect(rect.bottom, lessThanOrEqualTo(600.5));
    expect(_offset(tester), greaterThan(0));
  });

  testWidgets('does nothing for a block that is wholly in view', (
    tester,
  ) async {
    final (state, _) = await _pump(tester);
    tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .jumpTo(1800);
    await tester.pumpAndSettle();
    final before = _offset(tester);

    state.scroll.reveal(state.targetKey.currentContext!, finalHeight: 300);
    await tester.pumpAndSettle();

    expect(_offset(tester), before);
  });

  testWidgets('a finger on the list stops the scroll where it is', (
    tester,
  ) async {
    final (state, _) = await _pump(tester);

    state.scroll.reveal(state.targetKey.currentContext!, finalHeight: 300);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final partway = _offset(tester);
    expect(partway, greaterThan(0), reason: 'the scroll runs');

    final gesture = await tester.startGesture(const Offset(100, 100));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await tester.pumpAndSettle();

    final end = _offset(tester);
    final unstopped = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .maxScrollExtent;
    expect(end, closeTo(partway, 60), reason: 'it did not run on to its end');
    expect(end, lessThan(unstopped));
  });
}
