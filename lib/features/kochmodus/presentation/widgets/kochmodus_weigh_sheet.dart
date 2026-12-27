import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_keypad.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pad_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_whole_words.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the sheet of a line adds to the keypad: the line's picture beside its
/// title, and at its right "Optionen", which `options` answers with what the
/// cook picked in the menu of the line, `null` when the menu was closed.
typedef KochmodusWeighLine = ({
  Widget picture,
  Future<KochmodusLineChoice?> Function(BuildContext sheet) options,
});

/// How the sheet was answered: with the number `typed`, or with the `choice`
/// of the menu of the line, then `typed` is `null`.
typedef KochmodusWeighAnswer = ({int? typed, KochmodusLineChoice? choice});

/// What the number typed on [KochmodusWeighSheet] is.
enum KochmodusPadUse {
  /// Grams on the scale ("Wiegen").
  weigh,

  /// Grams of an estimate ("Schätzung ändern").
  estimate,

  /// Minutes of a free timer ("Andere Zeit").
  minutes,
}

/// "Wiegen": a keypad for the grams on the scale, for a line or a pot; [use]
/// lets it type an estimate or the minutes of a timer instead.
class KochmodusWeighSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.title,
    required this.sub,
    this.line,
    this.use = KochmodusPadUse.weigh,
    super.key,
  });

  /// Key of the confirm button.
  static const confirmKey = ValueKey<String>('kochmodus-weigh-confirm');

  /// Key of "Optionen", on the sheet of a line.
  static const optionsKey = ValueKey<String>('kochmodus-weigh-options');

  /// Key of the key for [digit].
  static ValueKey<String> digitKey(int digit) =>
      ValueKey<String>('kochmodus-weigh-$digit');

  // A scale shows at most 99999 g; a timer takes at most 999 minutes.
  static const _maxDigits = 5;
  static const _maxMinuteDigits = 3;

  /// What is weighed, such as "2 Zwiebeln" or the pot's name.
  final String title;

  /// A line below [title], such as "Zwiebeln rot".
  final String? sub;

  /// What the sheet of a line adds; `null` for a plain keypad.
  final KochmodusWeighLine? line;

  /// What the typed number is.
  final KochmodusPadUse use;

  /// Shows the plain keypad and returns the grams, or `null` when it is
  /// closed.
  static Future<int?> show(
    BuildContext context, {
    required String title,
    String? sub,
    bool estimate = false,
  }) async {
    final answer = await _open(
      context,
      KochmodusWeighSheet(
        title: title,
        sub: sub,
        use: estimate ? KochmodusPadUse.estimate : KochmodusPadUse.weigh,
      ),
    );
    return answer?.typed;
  }

  /// Shows the keypad for the minutes of the timer [title] and returns them,
  /// or `null` when it is closed.
  static Future<int?> showMinutes(
    BuildContext context, {
    required String title,
  }) async {
    final answer = await _open(
      context,
      KochmodusWeighSheet(
        title: title,
        sub: null,
        use: KochmodusPadUse.minutes,
      ),
    );
    return answer?.typed;
  }

  /// Shows "Wiegen" of a line, or `null` when it is closed.
  static Future<KochmodusWeighAnswer?> showLine(
    BuildContext context, {
    required String title,
    required String sub,
    required KochmodusWeighLine line,
  }) => _open(context, KochmodusWeighSheet(title: title, sub: sub, line: line));

  static Future<KochmodusWeighAnswer?> _open(
    BuildContext context,
    KochmodusWeighSheet sheet,
  ) => showModalBottomSheet<KochmodusWeighAnswer>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => sheet,
  );

  @override
  State<KochmodusWeighSheet> createState() => _KochmodusWeighSheetState();
}

class _KochmodusWeighSheetState extends State<KochmodusWeighSheet> {
  String _value = '';

  void _press(int digit) {
    final maxDigits = widget.use == KochmodusPadUse.minutes
        ? KochmodusWeighSheet._maxMinuteDigits
        : KochmodusWeighSheet._maxDigits;
    setState(
      () => _value = kochmodusTypedDigits(_value, digit, maxDigits: maxDigits),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final title = widget.title;
    final sub = widget.sub;
    final line = widget.line;
    final number = int.tryParse(_value) ?? 0;
    final kicker = Text(switch (widget.use) {
      KochmodusPadUse.weigh => l10n.kochmodusWeigh,
      KochmodusPadUse.estimate => l10n.kochmodusEstimateKicker,
      KochmodusPadUse.minutes => l10n.kochmodusTimerAction,
    }, style: textTheme.labelMedium?.copyWith(color: colors.muted));
    // No word of the title or the line below breaks.
    final texts = LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: line == null ? AppSpacing.xs : AppSpacing.xxs,
        children: [
          KochmodusWholeWords(
            title,
            style: textTheme.titleLarge?.copyWith(color: colors.ink),
            width: constraints.maxWidth,
            textAlign: TextAlign.start,
          ),
          if (sub != null)
            KochmodusWholeWords(
              sub,
              style: textTheme.bodySmall?.copyWith(color: colors.muted),
              width: constraints.maxWidth,
              textAlign: TextAlign.start,
            ),
        ],
      ),
    );
    return KochmodusPadSheet(
      head: [
        if (line == null) ...[
          kicker,
          texts,
        ] else ...[
          // "Optionen" stands beside the kicker, so the title has the width.
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(child: kicker),
              FilledButton.tonal(
                key: KochmodusWeighSheet.optionsKey,
                onPressed: () => unawaited(_options(line)),
                child: Text(l10n.kochmodusLineOptions),
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.md,
            children: [
              line.picture,
              Expanded(child: texts),
            ],
          ),
        ],
      ],
      number: Center(
        child: Text(
          widget.use == KochmodusPadUse.minutes
              ? l10n.kochmodusTimerMinutes(number)
              : l10n.cookAmountGrams('$number'),
          style: KochmodusPadSheet.numberStyle(context),
        ),
      ),
      digitKey: KochmodusWeighSheet.digitKey,
      onDigit: _press,
      onDelete: _value.isEmpty
          ? null
          : () =>
                setState(() => _value = _value.substring(0, _value.length - 1)),
      confirmKey: KochmodusWeighSheet.confirmKey,
      confirmLabel: _confirmLabel(l10n, number),
      onConfirm: _value.isEmpty ? null : () => _close(number),
    );
  }

  void _close(int? typed, {KochmodusLineChoice? choice}) =>
      Navigator.of(context).pop((typed: typed, choice: choice));

  // What the menu answers closes this sheet too; closed without an answer, the
  // typed number stays.
  Future<void> _options(KochmodusWeighLine line) async {
    final choice = await line.options(context);
    if (choice != null && mounted) _close(null, choice: choice);
  }

  String _confirmLabel(AppLocalizations l10n, int number) {
    if (widget.line != null) {
      return _value.isEmpty
          ? l10n.cookPickerApply
          : l10n.kochmodusWeighTakeAction('$number');
    }
    return switch (widget.use) {
      KochmodusPadUse.weigh => l10n.kochmodusWeighConfirm(number),
      KochmodusPadUse.estimate => l10n.kochmodusEstimateConfirm(number),
      KochmodusPadUse.minutes => l10n.kochmodusTimerStart(
        l10n.kochmodusTimerMinutes(number),
      ),
    };
  }
}
