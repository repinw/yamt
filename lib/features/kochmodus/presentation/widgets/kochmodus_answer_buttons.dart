import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// One answer on the card of a line.
typedef KochmodusAnswerButton = ({
  Key key,
  String label,
  IconData icon,
  VoidCallback onPressed,
});

/// The buttons of a card: [main] large across it, and under it [others], two
/// beside each other; with larger text one per row, so no word breaks.
class KochmodusAnswerButtons extends StatelessWidget {
  /// Creates the buttons.
  const new({
    required this.main,
    required this.others,
    required this.mainStyle,
    super.key,
  });

  /// The main answer.
  final KochmodusAnswerButton main;

  /// The quieter answers.
  final List<KochmodusAnswerButton> others;

  /// The style of the main button.
  final ButtonStyle mainStyle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      FilledButton.icon(
        key: main.key,
        onPressed: main.onPressed,
        style: mainStyle,
        icon: Icon(main.icon),
        label: Text(main.label, textAlign: TextAlign.center),
      ),
      // Both as tall as the taller one when a label wraps.
      for (final pair in others.slices(isLargeText(context) ? 1 : 2))
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              for (final answer in pair)
                Expanded(
                  child: FilledButton.tonalIcon(
                    key: answer.key,
                    onPressed: answer.onPressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppGraphit.buttonHeight),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                    icon: Icon(answer.icon),
                    label: Text(answer.label, textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}
