import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';

/// Whether the text is so large that a fixed sheet header of the shopping list
/// has no room for words beside the picture.
bool shoppingTextIsLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >
    AppShopping.sheetHeaderMaxTextScale;
