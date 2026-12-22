import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_receipt_product_selection_widgets.dart';

/// The picture at the left of a food row. The one place that chooses how a
/// food looks there.
class ProductSearchRowPicture extends StatelessWidget {
  /// Creates the picture of the product image at [imageUrl].
  const new({required this.imageUrl, super.key});

  /// The product image, if the food has one.
  final String? imageUrl;

  // The box is fixed, so whatever draws the food fills it and never asks for
  // an intrinsic size.
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppProductSearch.pictureSize,
    child: InventoryReceiptSelectionThumbnail(
      imageUrl: imageUrl,
      dimension: AppProductSearch.pictureSize,
    ),
  );
}
