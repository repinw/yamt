import 'package:flutter/foundation.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_view/product_search_hub_search_keyboard.dart';

/// Whether the camera under the search field is open, and whether it opens
/// again after a food was collected (#350, K93, K94). Camera and [_keyboard]
/// are never open together.
class ProductSearchHubSearchCamera extends ChangeNotifier {
  /// Creates the closed camera, or an open one for a search that starts with
  /// it.
  new(this._keyboard, {required this._isOpen}) {
    _keyboard.focusNode.addListener(_closeForKeyboard);
  }

  final ProductSearchHubSearchKeyboard _keyboard;
  bool _isOpen;
  var _scannedLast = false;

  /// Whether the camera shows.
  bool get isOpen => _isOpen;

  /// Opens the closed camera, or closes the open one.
  void toggle() => _isOpen ? close() : _open();

  /// Closes the camera, also for the next collected food: the cook types,
  /// speaks, or closed it.
  void close() {
    _scannedLast = false;
    _show(isOpen: false);
  }

  /// Closes the camera because it read a code.
  void closeAfterScan() {
    _scannedLast = true;
    _show(isOpen: false);
  }

  /// Opens the camera for the next food when the collected one was scanned.
  void reopenAfterCollecting() {
    if (_scannedLast) _open();
  }

  @override
  void dispose() {
    _keyboard.focusNode.removeListener(_closeForKeyboard);
    super.dispose();
  }

  void _open() {
    _keyboard.hide();
    _show(isOpen: true);
  }

  void _closeForKeyboard() {
    if (_keyboard.isOpen) close();
  }

  void _show({required bool isOpen}) {
    if (_isOpen == isOpen) return;
    _isOpen = isOpen;
    notifyListeners();
  }
}
