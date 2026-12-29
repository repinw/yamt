import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile.dart';

/// A tile that shows what was eaten, with its loading and error state.
class ProgressIntakeTile extends ConsumerWidget {
  /// Creates the tile for [scope].
  const new({
    required this.title,
    required this.scope,
    required this.onTap,
    required this.builder,
    super.key,
  });

  /// What the tile shows.
  final String title;

  /// The chosen goal.
  final ProgressScope scope;

  /// Opens the page of the tile.
  final VoidCallback onTap;

  /// Builds the content once the intake is there.
  final Widget Function(BuildContext context, ProgressIntake intake) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressTile(
      title: title,
      onTap: onTap,
      child: ref
          .watch(progressIntakeProvider(scope))
          .when(
            skipLoadingOnReload: true,
            data: (intake) => builder(context, intake),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }
}
