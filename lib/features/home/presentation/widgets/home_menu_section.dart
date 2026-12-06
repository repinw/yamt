import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// A titled group of entries in the home side menu.
class HomeMenuSection extends StatelessWidget {
  /// Creates a menu section.
  const new({required this.title, required this.entries, super.key});

  /// Small caption above the entries.
  final String title;

  /// The entries of the group.
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text(title, style: context.graphitHeadingStyle),
          ),
          ...entries,
        ],
      ),
    );
  }
}
