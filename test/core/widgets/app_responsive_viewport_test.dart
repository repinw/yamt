import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';

void main() {
  testWidgets('isCompactViewport is true below compact breakpoint', (
    tester,
  ) async {
    late bool isCompact;

    await tester.pumpWidget(
      _buildProbe(
        size: const Size(359, 800),
        builder: (context) {
          isCompact = isCompactViewport(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(isCompact, isTrue);
  });

  testWidgets('responsivePageHorizontalPadding uses compact spacing', (
    tester,
  ) async {
    late double padding;

    await tester.pumpWidget(
      _buildProbe(
        size: const Size(320, 800),
        builder: (context) {
          padding = responsivePageHorizontalPadding(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(padding, AppSpacing.md);
  });

  testWidgets('responsivePageHorizontalPadding uses regular spacing', (
    tester,
  ) async {
    late double padding;

    await tester.pumpWidget(
      _buildProbe(
        size: const Size(360, 800),
        builder: (context) {
          padding = responsivePageHorizontalPadding(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(padding, AppSpacing.xl);
  });

  testWidgets('responsivePagePadding applies responsive horizontal inset', (
    tester,
  ) async {
    late EdgeInsets padding;

    await tester.pumpWidget(
      _buildProbe(
        size: const Size(320, 800),
        builder: (context) {
          padding = responsivePagePadding(
            context,
            top: AppSpacing.md,
            bottom: AppSpacing.xl,
          );
          return const SizedBox.shrink();
        },
      ),
    );

    expect(
      padding,
      const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
    );
  });

  testWidgets('homeShellPageBottomPadding follows the bottom padding the '
      'shell hands down', (tester) async {
    Future<double> paddingFor(double bottom) async {
      late double padding;
      await tester.pumpWidget(
        _buildProbe(
          size: const Size(430, 800),
          padding: EdgeInsets.only(bottom: bottom),
          builder: (context) {
            padding = homeShellPageBottomPadding(context);
            return const SizedBox.shrink();
          },
        ),
      );
      return padding;
    }

    final none = await paddingFor(0);
    final small = await paddingFor(80);
    final large = await paddingFor(140);

    expect(none, greaterThan(0), reason: 'a gap stays above the bar');
    expect(small - none, 80);
    expect(large - small, 60);
  });
}

Widget _buildProbe({
  required Size size,
  required WidgetBuilder builder,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, padding: padding),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(builder: builder),
    ),
  );
}
