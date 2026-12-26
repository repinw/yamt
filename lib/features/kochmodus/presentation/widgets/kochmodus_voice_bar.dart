import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/voice_input_state_mixin.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_said_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The voice of the foot of a cooking page: with [row] a small microphone in
/// the row that it builds (a step), else "Sprechen" and "Schreiben" ("Kochen").
/// Above the row stand what was heard ("Gehört: …") or typed ("Geschrieben:
/// …"), the lines it weighed, and examples while it listens. What the cook
/// says becomes new lines, or a weight on the assigned line it names ("30 g
/// Öl"), shown until the cook goes to another place; "nein" takes back what was
/// said last, also after a switch of tab or between guide and list
/// (`KochmodusSaidController`); in the guide "weiter", "zurück" and "Timer 5
/// Minuten" work too.
class KochmodusVoiceBar extends ConsumerStatefulWidget {
  /// Creates the bar of [view] for the cooking of [target].
  const new({required this.target, required this.view, this.row, super.key});

  /// Key of the microphone, or of "Sprechen".
  static const speakKey = ValueKey<String>('kochmodus-voice-speak');

  /// Key of "Schreiben".
  static const typeKey = ValueKey<String>('kochmodus-voice-type');

  /// Key of "Gehört: …", or "Geschrieben: …" for what was typed.
  static const heardKey = ValueKey<String>('kochmodus-voice-heard');

  /// Key of "Öl · 30 g gewogen" under "Gehört: …" for the line [lineId].
  static ValueKey<String> weighedKey(String lineId) =>
      ValueKey<String>('kochmodus-voice-weighed-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// Builds the row of a step around the small microphone; `null` for
  /// "Sprechen" and "Schreiben".
  final Widget Function(Widget microphone)? row;

  @override
  ConsumerState<KochmodusVoiceBar> createState() => _KochmodusVoiceBarState();
}

class _KochmodusVoiceBarState extends ConsumerState<KochmodusVoiceBar>
    with VoiceInputStateMixin<KochmodusVoiceBar> {
  late final VoiceSearchService _voice;

  bool get _listening => isListeningToSpeech || isStartingVoiceSearch;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(voiceSearchServiceProvider);
  }

  @override
  void dispose() {
    isDisposingVoiceInput = true;
    unawaited(_voice.cancelListening());
    super.dispose();
  }

  Future<void> _toggle() async {
    if (isStartingVoiceSearch) return;
    if (isListeningToSpeech) {
      await _voice.stopListening();
      return;
    }
    setState(() => isStartingVoiceSearch = true);
    final failure = await startVoiceInput(_voice, onResult: _onSpeech);
    if (!mounted) {
      if (failure == null) unawaited(_voice.cancelListening());
      return;
    }
    setState(() {
      isStartingVoiceSearch = false;
      isListeningToSpeech = failure == null && _voice.isListening;
    });
    if (failure != null) handleVoiceError(failure);
  }

  void _onSpeech(VoiceSearchRecognition result) {
    if (isDisposingVoiceInput || !mounted) return;
    ref
        .read(KochmodusSaidFlow.heard(widget.target, widget.view).notifier)
        .hear(result.transcript, typed: false);
    if (result.isFinal) {
      unawaited(
        KochmodusSaidFlow.act(
          context,
          widget.target,
          widget.view,
          result.transcript,
        ),
      );
    }
  }

  @override
  void showVoiceInputFailure(VoiceSearchFailure failure) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showAppSnackBar(switch (failure) {
      VoiceSearchFailure.unavailable => l10n.cookingVoiceUnavailable,
      VoiceSearchFailure.permissionDenied => l10n.cookingVoicePermissionDenied,
      VoiceSearchFailure.error => l10n.cookingVoiceFailed,
    }, tone: AppSnackBarTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final heard = ref.watch(
      KochmodusSaidFlow.heard(widget.target, widget.view),
    );
    final row = widget.row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (heard != null)
          Text(
            heard.typed
                ? l10n.kochmodusVoiceTyped(heard.text)
                : l10n.kochmodusVoiceHeard(heard.text),
            key: KochmodusVoiceBar.heardKey,
            style: textTheme.bodySmall?.copyWith(color: colors.ink),
          ),
        for (final line in widget.view.lines)
          if (heard?.weighed.contains(line.id) ?? false)
            if (line.weight case CookWeightWeighed(:final grams))
              Text(
                l10n.kochmodusCookLineSub(
                  line.need?.name ?? line.text,
                  l10n.kochmodusWeightWeighed(grams),
                ),
                key: KochmodusVoiceBar.weighedKey(line.id),
                style: textTheme.bodySmall?.copyWith(color: colors.ink),
              ),
        if (_listening)
          Text(
            widget.view.showGuide
                ? l10n.kochmodusVoiceSpeakExamples
                : l10n.kochmodusVoiceHintList,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        if (row == null)
          Row(spacing: AppSpacing.xs, children: _buttons(l10n))
        else
          row(_microphone(l10n, colors)),
      ],
    );
  }

  // The microphone of a step; in the accent color while it listens.
  Widget _microphone(AppLocalizations l10n, FoodLabelColors colors) =>
      MergeSemantics(
        child: Semantics(
          toggled: _listening,
          child: IconButton.filledTonal(
            key: KochmodusVoiceBar.speakKey,
            onPressed: () => unawaited(_toggle()),
            style: IconButton.styleFrom(
              fixedSize: const Size.square(AppGraphit.buttonHeight),
              backgroundColor: _listening ? colors.accent : null,
              foregroundColor: _listening ? colors.onAccent : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            icon: Icon(
              Icons.mic_rounded,
              semanticLabel: l10n.kochmodusVoiceSpeak,
            ),
          ),
        ),
      );

  List<Widget> _buttons(AppLocalizations l10n) {
    void type() =>
        unawaited(KochmodusSaidFlow.type(context, widget.target, widget.view));
    return [
      Expanded(
        child: FilledButton.tonalIcon(
          key: KochmodusVoiceBar.speakKey,
          onPressed: () => unawaited(_toggle()),
          icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
          label: Text(
            _listening
                ? l10n.kochmodusVoiceListenAction
                : l10n.kochmodusVoiceSpeak,
          ),
        ),
      ),
      // At a large text "Schreiben" is an icon, so "Sprechen" keeps its room.
      if (MediaQuery.textScalerOf(context).scale(1) > kochmodusLargeText)
        IconButton.outlined(
          key: KochmodusVoiceBar.typeKey,
          tooltip: l10n.cookingTypeAction,
          onPressed: type,
          icon: const Icon(Icons.keyboard_rounded),
        )
      else
        OutlinedButton.icon(
          key: KochmodusVoiceBar.typeKey,
          onPressed: type,
          icon: const Icon(Icons.keyboard_rounded),
          label: Text(l10n.cookingTypeAction),
        ),
    ];
  }
}
