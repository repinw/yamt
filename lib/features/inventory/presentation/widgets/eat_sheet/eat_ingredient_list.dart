import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_framed_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_title.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The ingredients of a meal in the frame "Zutaten", always open.
class EatIngredientList extends StatelessWidget {
  /// Creates the list of [ingredients], with [footer] rows below them.
  const new({
    required this.ingredients,
    this.footer = const <Widget>[],
    super.key,
  });

  /// The rows.
  final List<AppIngredient> ingredients;

  /// Further rows below the ingredients, such as the link to add one.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) => EatFramedBox(
    child: Column(
      key: const Key('ingredient_list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EatLabelTitle(
          text: AppLocalizations.of(context)!.preparedMealIngredientsTitle,
        ),
        AppIngredientRows(ingredients: ingredients, footer: footer),
      ],
    ),
  );
}
