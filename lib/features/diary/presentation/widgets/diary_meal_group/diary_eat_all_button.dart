import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Alle essen" as a text button that eats every plan of a meal time. It has
/// no side padding, so its words end where the content around it ends.
class DiaryEatAllButton extends StatelessWidget {
  /// Creates the button; [onPressed] eats the plans.
  const new({required this.onPressed, super.key});

  /// Eats all plans of the meal time.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, AppSizes.minTapTarget),
      ),
      child: Text(AppLocalizations.of(context)!.diaryMealPageEatAll),
    );
  }
}
