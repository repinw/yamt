import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_decoration.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_voice_button.dart';

const _textVoiceSearchMaxLines = 3;
final _textVoiceSearchInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.deny(RegExp(r'[\r\n]+'), replacementString: ' '),
];

/// Text field half of `TextVoiceSearchBar`, with clear and voice actions.
class TextVoiceSearchField extends StatelessWidget {
  /// Creates the search text field with its trailing actions.
  const new({
    required this.controller,
    required this.hintText,
    required this.fieldKey,
    required this.clearButtonKey,
    required this.focusNode,
    required this.readOnly,
    required this.autofocus,
    required this.enabled,
    required this.isSearching,
    required this.onBackPressed,
    required this.isDescription,
    required this.clearTooltip,
    required this.voiceButtonKey,
    required this.isVoiceListening,
    required this.voiceTooltip,
    required this.onVoiceButtonPressed,
    required this.onTap,
    required this.onChanged,
    required this.onClearPressed,
    super.key,
  });

  /// Controller that holds current search text.
  final TextEditingController controller;

  /// What the empty field asks for, or that it listens.
  final String hintText;

  /// Widget key for the text field.
  final Key fieldKey;

  /// Optional key for the clear button.
  final Key? clearButtonKey;

  /// Optional focus node for the text field.
  final FocusNode? focusNode;

  /// Whether text field should be read-only.
  final bool readOnly;

  /// Whether text field should autofocus.
  final bool autofocus;

  /// Whether all controls are enabled.
  final bool enabled;

  /// Whether a search request is currently in progress.
  final bool isSearching;

  /// Leaves the page; the back arrow then stands in place of the magnifier.
  final VoidCallback? onBackPressed;

  /// Whether the field takes a description instead of a search.
  final bool isDescription;

  /// Optional clear button tooltip.
  final String? clearTooltip;

  /// Optional key for the voice button.
  final Key? voiceButtonKey;

  /// Whether the voice button should render its listening state.
  final bool isVoiceListening;

  /// Tooltip shown on the voice button.
  final String voiceTooltip;

  /// Handler invoked when the voice button is pressed.
  final VoidCallback onVoiceButtonPressed;

  /// Optional tap callback for the text field.
  final VoidCallback? onTap;

  /// Optional change callback for the text field.
  final ValueChanged<String>? onChanged;

  /// Handler invoked when the clear button is pressed.
  final VoidCallback onClearPressed;

  @override
  Widget build(BuildContext context) {
    final voiceButton = TextVoiceSearchVoiceButton(
      key: voiceButtonKey,
      enabled: enabled,
      isListening: isVoiceListening,
      onPressed: onVoiceButtonPressed,
      tooltip: voiceTooltip,
    );

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.text,
        readOnly: readOnly,
        autofocus: autofocus,
        enabled: enabled,
        minLines: 1,
        // A search keeps typed text on one line, which scrolls; only its
        // hint wraps.
        maxLines: !isDescription && value.text.isNotEmpty
            ? 1
            : _textVoiceSearchMaxLines,
        inputFormatters: _textVoiceSearchInputFormatters,
        onTap: onTap,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        // The buttons beside the text are taller than one line.
        textAlignVertical: TextAlignVertical.center,
        decoration: textVoiceSearchDecoration(
          hintText: hintText,
          // The hidden hint sizes the field too: one line under typed text,
          // so that the text stands in its middle.
          hintMaxLines: value.text.isEmpty ? _textVoiceSearchMaxLines : 1,
          onBackPressed: onBackPressed,
          isDescription: isDescription,
          isSearching: isSearching,
          isListening: isVoiceListening,
          hasText: value.text.trim().isNotEmpty,
          clearButtonKey: clearButtonKey,
          clearTooltip: clearTooltip,
          onClearPressed: enabled ? onClearPressed : null,
          voiceButton: voiceButton,
        ),
      ),
    );
  }
}
