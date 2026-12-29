import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';

/// Leading avatar for a receipt line item: the picture of its product with the
/// kcal in a comparison bar and the status in the corner, or only the status.
class ReceiptItemLeadingAvatar extends StatelessWidget {
  /// Creates a [ReceiptItemLeadingAvatar].
  const new({required this.status, this.product, this.width, super.key});

  /// The product of the line, if it has one.
  final ProductCandidate? product;

  /// The width of the pictures of the receipt.
  final double? width;

  /// The traffic-light status of the receipt line item.
  final ReceiptItemStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (product case final product?) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          ProductCandidateThumbnail(product: product, width: width),
          // On the picture, never on the bar below it.
          Positioned(
            right: -AppSpacing.xxs,
            top: -AppSpacing.xxs,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
              ),
              child: _buildIcon(colors, size: 14),
            ),
          ),
        ],
      );
    }
    return _buildIcon(colors, size: 22);
  }

  Widget _buildIcon(ColorScheme colors, {required double size}) =>
      switch (status) {
        ReceiptItemStatus.confirmed => Icon(
          Icons.check_circle_rounded,
          color: Colors.green,
          size: size,
        ),
        ReceiptItemStatus.suggested => Icon(
          Icons.auto_awesome_rounded,
          color: Colors.amber.shade700,
          size: size,
        ),
        ReceiptItemStatus.unmatched => Icon(
          Icons.help_outline_rounded,
          color: colors.onSurfaceVariant,
          size: size,
        ),
        ReceiptItemStatus.ignored => Icon(
          Icons.visibility_off_outlined,
          color: colors.outline,
          size: size,
        ),
      };
}
