import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The card of the app: round, one hairline, no shadow.
///
/// Depth comes from the surface colour and the hairline. The holo budget card
/// and the steps card with their own looks are not [AppCard]s.
class AppCard extends StatelessWidget {
  /// Creates a card around [child].
  const new({required this.child, super.key});

  /// The content, inset by [AppInsets.card] on every side.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(padding: AppInsets.card, child: child),
    );
  }
}
