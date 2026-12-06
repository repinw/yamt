import 'package:material_ui/material_ui.dart';

/// The color as `#RRGGBB` in upper case, without its alpha.
String hexOf(Color color) =>
    '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
