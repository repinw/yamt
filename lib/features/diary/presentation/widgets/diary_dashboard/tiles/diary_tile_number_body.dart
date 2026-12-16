import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';

/// A tile's number with caption lines below it.
///
/// Captions drop out from the last one on when the tile is too low for
/// them, for example with large text, so the number never gets squeezed.
/// A wide tile then keeps the first caption beside the number.
class DiaryTileNumberBody extends StatelessWidget {
  /// Creates the body of [number] with [captions].
  const new({
    required this.number,
    this.captions = const [],
    this.captionBeside = false,
    this.numberMinHeight = AppDashboard.numberMinHeight,
    super.key,
  });

  /// The number, usually a `DiaryTileNumber`.
  final Widget number;

  /// Caption lines below the number, most important first.
  final List<Widget> captions;

  /// Whether the first caption stands beside the number, however much room
  /// there is below it: the tile is one row high.
  final bool captionBeside;

  /// Least height the number keeps before a caption shows below it; a row
  /// too low for the usual one lets the number shrink to keep its caption.
  final double numberMinHeight;

  @override
  Widget build(BuildContext context) {
    final lineHeight = MediaQuery.textScalerOf(context)
        .scale(AppDashboard.captionLineHeight);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxHeight - numberMinHeight;
        final fitting = room <= 0
            ? 0
            : (room / lineHeight).floor().clamp(0, captions.length);
        // Too low for a line below the number: a wide tile shows its first
        // caption beside it.
        if (captions.isNotEmpty &&
            (captionBeside ||
                (fitting == 0 &&
                    constraints.maxWidth >=
                        AppDashboard.captionBesideMinWidth))) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppDashboard.gap,
            children: [
              // The number keeps its width; the caption takes the rest.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      constraints.maxWidth * AppDashboard.numberBesideShare,
                ),
                child: number,
              ),
              Expanded(child: captions.first),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: number),
            ...captions.take(fitting),
          ],
        );
      },
    );
  }
}
