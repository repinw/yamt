import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_config.dart';

const _showAgainDelay = Duration(milliseconds: 100);

/// The focus and keyboard of the search field.
class ProductSearchHubSearchKeyboard {
  /// The focus node of the search field.
  final focusNode = FocusNode();

  final _delay = ProductSearchHubSearchDelay();
  var _isDisposed = false;

  /// Whether the search field holds the focus.
  bool get isOpen => focusNode.hasFocus;

  /// Focuses the field and shows the keyboard.
  void show(BuildContext context) {
    if (_isDisposed || !context.mounted) return;
    FocusScope.of(context).requestFocus(focusNode);
    unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
  }

  /// Shows the keyboard once the page has arrived: a request fails while the
  /// route transition still runs.
  Future<void> showAfterRoute(BuildContext context) async {
    await _delay.wait(productSearchHubSearchKeyboardRetryDelay);
    if (!context.mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => show(context));
    await _delay.wait(_showAgainDelay);
    if (context.mounted) show(context);
  }

  /// Takes the focus away and hides the keyboard.
  void hide() {
    focusNode.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
  }

  /// Releases the focus node.
  void dispose() {
    _isDisposed = true;
    _delay.dispose();
    hide();
    focusNode.dispose();
  }
}
