import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// Whether a weight on a line written in [written], `null` without an amount,
/// is the amount that went in: on a line in pieces or spoons it is only a
/// record.
bool cookWeightIsAmount(TemplateIngredientUnit? written) =>
    written != TemplateIngredientUnit.piece;
