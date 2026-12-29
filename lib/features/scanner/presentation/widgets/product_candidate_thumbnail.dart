import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Picture of a product candidate with its kcal per 100 g or 100 ml in the
/// comparison bar: its image, else, also when that fails to load, the drawn
/// icon already known for it, else its initial. An own choice for the name
/// goes before the icon it brings, and that before the icon known for the
/// name. A candidate is never asked about.
class ProductCandidateThumbnail extends ConsumerWidget {
  /// Creates the picture of [product].
  const new({required this.product, this.width, super.key});

  /// The one width for the pictures of a list of [products].
  static double widthFor(
    BuildContext context,
    Iterable<ProductCandidate> products,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final bars = [
      for (final product in products)
        if (product.kcal != null) _barOf(l10n, product),
    ];
    return AppKcalPicture.widthFor(
      context,
      bars.map((bar) => bar.kcal).nonNulls,
      barHeight: AppFoodLabel.rowKcalBar,
    );
  }

  /// The product.
  final ProductCandidate product;

  /// The width of the list ([widthFor]); without one that of [product].
  final double? width;

  static AppKcalComparison _barOf(
    AppLocalizations l10n,
    ProductCandidate product,
  ) => (
    kcal: switch (product.kcal) {
      final kcal? => appKcalText(
        l10n,
        kcal,
        estimated: product.source == CandidateSource.aiEstimate,
      ),
      null => null,
    },
    reference: product.per100Ml ? l10n.commonPer100ml : l10n.commonPer100g,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProductCandidate(:name, :iconName, :imageUrl) = product;
    final own = switch (iconName) {
      final iconName? => ItemIcon.given(iconName),
      null => null,
    };
    final (:kcal, :reference) = _barOf(AppLocalizations.of(context)!, product);
    return AppKcalPicture(
      picture: AppItemPicture(
        name: name,
        imageUrl: imageUrl,
        icon: ref.watch(
          itemIconsProvider.select((known) => known.shownIcon(name, own)),
        ),
        fillsFrame: true,
      ),
      kcal: kcal,
      reference: reference,
      width: width ?? widthFor(context, [product]),
      pictureHeight: AppFoodLabel.rowPicture,
      barHeight: AppFoodLabel.rowKcalBar,
      radius: AppFoodLabel.rowPictureRadius,
    );
  }
}
