import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_trailing.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Above and below one line of text this makes the field as high as the
/// buttons beside it, and the line stands level with the icons.
const double _verticalPadding = AppSpacing.md + AppSpacing.xxs;

/// Room of the magnifier. With the gap of the field's border the text starts
/// 8 after it, which also leaves "Suchen" one line in the narrow Vorrat at
/// text size 2.0.
const double _magnifierSlot =
    AppSpacing.xs + AppSizes.iconMedium + AppSpacing.tight;

/// Before the arrow of the back button, so that the text starts as near to it
/// as to the magnifier. The button stays 48 wide for its tap.
const double _backIconStart =
    AppSizes.minTapTarget - AppSizes.iconMedium - AppSpacing.tight;

/// Height of a `TextVoiceSearchBar` with one line of text at the current text
/// size, for the buttons beside it. Intrinsic sizes do not give it: they
/// measure the hint too narrow beside the icons.
double textVoiceSearchHeight(BuildContext context) {
  final style = Theme.of(context).textTheme.bodyLarge!;
  final line =
      MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
  return math.max(AppSizes.minTapTarget, line + 2 * _verticalPadding);
}

/// Decoration of a `TextVoiceSearchBar`: the magnifier, or the back arrow
/// with [onBackPressed], the text, then the microphone while the field is
/// empty or the x while it holds text (criterion F7 in
/// `lib/core/theme/CRITERIA.md`). Shape and fill come from the theme.
///
/// A description ([isDescription], F8) has no magnifier and keeps the x
/// beside the microphone.
InputDecoration textVoiceSearchDecoration({
  required String hintText,
  required int hintMaxLines,
  required VoidCallback? onBackPressed,
  required bool isDescription,
  required bool isSearching,
  required bool isListening,
  required bool hasText,
  required Key? clearButtonKey,
  required String? clearTooltip,
  required VoidCallback? onClearPressed,
  required Widget voiceButton,
}) {
  // While it listens, the microphone stays in the x's place to stop it.
  final showsVoice = isDescription || isListening || !hasText;
  final showsClear = hasText && (isDescription || !isListening);
  return InputDecoration(
    hintText: hintText,
    hintMaxLines: hintMaxLines,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: _verticalPadding,
    ),
    prefixIcon: isDescription
        ? null
        : TextVoiceSearchLeading(onBackPressed: onBackPressed),
    prefixIconConstraints: const BoxConstraints(
      minWidth: _magnifierSlot,
      minHeight: AppSizes.minTapTarget,
    ),
    suffixIcon: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSearching) const TextVoiceSearchSpinner(),
        if (showsClear)
          TextVoiceSearchClearButton(
            key: clearButtonKey,
            tooltip: clearTooltip,
            onPressed: onClearPressed,
          ),
        if (showsVoice) voiceButton,
      ],
    ),
  );
}

/// The magnifier of a `TextVoiceSearchBar`, or, where the field leaves a
/// page, the back arrow in its place.
class TextVoiceSearchLeading extends StatelessWidget {
  /// Creates the icon before the text.
  const new({required this.onBackPressed, super.key});

  /// Leaves the page; null shows the magnifier.
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    final onBackPressed = this.onBackPressed;
    if (onBackPressed == null) {
      return const Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.xs,
          end: AppSpacing.tight,
        ),
        child: Icon(Icons.search_rounded),
      );
    }
    return IconButton(
      onPressed: onBackPressed,
      padding: const EdgeInsetsDirectional.only(
        start: _backIconStart,
        end: AppSpacing.tight,
      ),
      icon: Icon(
        Icons.arrow_back_rounded,
        semanticLabel: AppLocalizations.of(context)!.productSearchLabelBack,
      ),
    );
  }
}
