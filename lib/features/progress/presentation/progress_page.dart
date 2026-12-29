import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/home_shell_tab_top_chrome.dart';
import 'package:yamt/features/progress/presentation/controllers/progress_scope_controller.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_board.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Home tab Fortschritt: the chosen goal as tiles, each of which opens its
/// page.
class ProgressPage extends ConsumerWidget {
  /// Creates the progress page.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scope = ref.watch(progressScopeControllerProvider);
    return CustomScrollView(
      slivers: [
        HomeShellTabTopChrome(title: l10n.homeProgress),
        SliverPadding(
          padding: responsivePagePadding(
            context,
            top: 0,
            bottom: homeShellPageBottomPadding(context),
          ),
          sliver: SliverList.list(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.narrowContentMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ProgressScopeSwitch(),
                      const SizedBox(height: AppSpacing.tight),
                      ProgressTileBoard(scope: scope),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
