import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The entry details page while the entry loads, or with [message] when it
/// cannot show the entry.
class DiaryEntryStatusScaffold extends StatelessWidget {
  /// Creates the page.
  const new({this.message, super.key});

  /// Why the entry cannot show, or null while it loads.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Scaffold(
      backgroundColor: FoodLabelColors.of(context).paper,
      appBar: message == null
          ? null
          : AppBar(
              title: Text(
                AppLocalizations.of(context)!.caloriesEntryDetailsTitle,
              ),
            ),
      body: Center(
        child: message == null
            ? const SizedBox.square(
                dimension: AppSizes.inlineProgressIndicator,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStrokeWidth,
                ),
              )
            : Text(message),
      ),
    );
  }
}
