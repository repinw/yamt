import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_section_header.dart';

/// The heading over a list of food rows.
class ProductSearchSectionHeading extends StatelessWidget {
  /// Creates the heading [title].
  const new({required this.title, super.key});

  /// The heading text.
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xxs),
    child: AppSectionHeader(title: title),
  );
}
