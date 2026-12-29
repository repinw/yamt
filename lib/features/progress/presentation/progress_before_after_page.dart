import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_scaffold.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page "Fotos": the first and the newest photo of a pose side by side.
class ProgressBeforeAfterPage extends StatelessWidget {
  /// Creates the page for the goals named [scopeName].
  const new({required this.scopeName, super.key});

  /// Name of the chosen goal.
  final String? scopeName;

  @override
  Widget build(BuildContext context) {
    return ProgressDetailScaffold(
      title: AppLocalizations.of(context)!.progressTilePhotos,
      child: ProgressPhotoSection(scope: ProgressScope.byName(scopeName)),
    );
  }
}
