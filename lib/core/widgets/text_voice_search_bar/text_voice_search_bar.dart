import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar_state.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_controller.dart';

export 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_controller.dart';

/// Shared search field with an optional built-in voice search button.
class TextVoiceSearchBar extends StatefulWidget {
  /// Creates shared text search bar with optional voice search.
  const new({
    required this.controller,
    required this.hintText,
    required this.fieldKey,
    super.key,
    this.voiceButtonKey,
    this.clearButtonKey,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
    this.enabled = true,
    this.isSearching = false,
    this.startVoiceSearchOnMount = false,
    this.onTap,
    this.onChanged,
    this.voiceSearchService,
    this.voiceSearchController,
    this.onVoiceSearchPressed,
    this.onClearPressed,
    this.trailingActions = const <Widget>[],
    this.listeningHintText,
    this.clearTooltip,
    this.onBackPressed,
    this.isDescription = false,
    this.onVoiceFailure,
  });

  /// Controller that holds current search text.
  final TextEditingController controller;

  /// Widget key for the text field.
  final Key fieldKey;

  /// Optional key for the voice button.
  final Key? voiceButtonKey;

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

  /// Whether voice search should auto-start after first frame.
  final bool startVoiceSearchOnMount;

  /// Optional tap callback for the text field.
  final VoidCallback? onTap;

  /// Optional change callback for the text field.
  final ValueChanged<String>? onChanged;

  /// Optional internal voice search service implementation.
  final VoiceSearchService? voiceSearchService;

  /// Optional controller for external coordination.
  final TextVoiceSearchController? voiceSearchController;

  /// Optional external voice button handler.
  final VoidCallback? onVoiceSearchPressed;

  /// Optional custom clear handler.
  final VoidCallback? onClearPressed;

  /// Extra trailing actions rendered after the voice button.
  final List<Widget> trailingActions;

  /// What the empty field asks for, such as "Essen suchen".
  final String hintText;

  /// Takes the place of [hintText] while the built-in voice search listens.
  final String? listeningHintText;

  /// Optional clear button tooltip.
  final String? clearTooltip;

  /// Leaves the page, where the field does; the back arrow then stands in
  /// place of the magnifier.
  final VoidCallback? onBackPressed;

  /// Whether the field takes a description of several lines instead of a
  /// search: no magnifier, it grows with its text, and the x stands beside
  /// the microphone.
  final bool isDescription;

  /// Takes the message of a failed voice search in place of the snackbar,
  /// which a modal sheet hides. `null` when a new voice search starts, so an
  /// old message goes.
  final ValueChanged<String?>? onVoiceFailure;

  @override
  State<TextVoiceSearchBar> createState() => TextVoiceSearchBarState();
}
