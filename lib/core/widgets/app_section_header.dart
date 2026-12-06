import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// The heading over a list or a group: sentence case, shown as given, with no
/// count.
class AppSectionHeader extends StatelessWidget {
  /// Creates a heading that shows [title].
  const new({required this.title, super.key});

  /// The heading text, as the localization gives it.
  final String title;

  @override
  Widget build(BuildContext context) =>
      Text(title, style: context.graphitHeadingStyle);
}
