import 'dart:io';

import 'architecture_rules.dart';

/// The look rules of `architecture/widgets-and-ui.md`, section "Look". They
/// keep generic tells out of the UI: uppercase labels, heavy weights, mixed
/// icon styles, sparkles, cut-off names, emoji, glows, gradients, and magic
/// numbers.
final List<ArchitectureRule> lookRules = [
  _uiLineRule(
    id: 'look-uppercase',
    rule:
        'widgets-and-ui.md, Look: no toUpperCase() in UI code. Labels use '
        'sentence case; initials and codes come from a helper in lib/core/.',
    pattern: RegExp(r'\.toUpperCase\(\)'),
  ),
  _uiLineRule(
    id: 'look-font-weight-900',
    rule:
        'widgets-and-ui.md, Look: no FontWeight.w900. Weights come from the '
        'theme.',
    pattern: RegExp(r'\bFontWeight\.w900\b'),
  ),
  _uiLineRule(
    id: 'look-icon-style',
    rule: 'widgets-and-ui.md, Look: icons are Icons.*_rounded only.',
    pattern: RegExp(r'\bIcons\.(?!\w+_rounded\b)\w+|\bCupertinoIcons\.'),
  ),
  _uiLineRule(
    id: 'look-sparkle-icon',
    rule:
        'widgets-and-ui.md, Look: no Icons.auto_awesome. Show what happens '
        '(photo, search, recipe).',
    pattern: RegExp(r'\bIcons\.auto_awesome'),
  ),
  _uiLineRule(
    id: 'look-glow-gradient',
    exempt: glowGradientExceptions.keys.toSet(),
    rule:
        'widgets-and-ui.md, Look: no BoxShadow, gradient, ShaderMask, or '
        'blur glow. Depth comes from the surface and a hairline.',
    pattern: RegExp(
      r'\b(?:BoxShadow|LinearGradient|RadialGradient|SweepGradient'
      r'|ShaderMask|MaskFilter\.blur|Gradient\.(?:linear|radial|sweep))\(',
    ),
  ),
  _uiLineRule(
    id: 'look-name-ellipsis',
    rule:
        'widgets-and-ui.md, Look: no TextOverflow.ellipsis. Show the whole '
        'name (let it wrap), or keep a number whole, instead of cutting it '
        'off (user decision 2026-12-17, "A: ganz zeigen").',
    pattern: RegExp(r'\bTextOverflow\.ellipsis\b'),
  ),
  ArchitectureRule(
    id: 'look-emoji',
    rule:
        'widgets-and-ui.md, Look: no emoji anywhere in lib/, ARB files '
        'included. Use an icon or words.',
    check: (project) => [
      for (final file in [...project.files, ..._arbFiles()])
        ..._lineFindings(file, lookEmojiPattern),
    ],
  ),
  ArchitectureRule(
    id: 'look-own-input-border',
    rule:
        'widgets-and-ui.md, Look: no UnderlineInputBorder or '
        'OutlineInputBorder outside lib/core/theme/. A field gets its shape (corners, fill, '
        'line) from the app theme (core theme CRITERIA F6).',
    check: (project) => [
      for (final file in project.files)
        if (!file.path.startsWith('lib/core/theme/'))
          ..._lineFindings(
            file,
            RegExp(r'\b(?:Underline|Outline)InputBorder\b'),
          ),
    ],
  ),
  ArchitectureRule(
    id: 'look-magic-number',
    rule:
        'widgets-and-ui.md, Look: EdgeInsets and Radius take tokens from '
        'lib/core/constants/, never a number literal other than 0 or a '
        'factor next to * or /.',
    check: (project) => [
      for (final file in project.files.where((f) => _isUi(f.path)))
        ..._magicNumberFindings(file),
    ],
  ),
];

/// Files that keep a gradient, shadow, or glow on purpose, so they are exempt
/// from `look-glow-gradient` only (CRITERIA M1, B2, B2a; user, 2026-12-05).
/// Every other look rule still applies to them.
const glowGradientExceptions = <String, String>{
  'lib/features/cookbook_new/presentation/widgets/recipe_hero.dart':
      'recipe hero: the scrim keeps the title readable on the photo',
  'lib/core/widgets/home_bottom_nav_bar.dart':
      'bottom bar fade: content fades out under the bar instead of being cut',
  'lib/core/widgets/app_bottom_frame.dart':
      'shadow of the menu frame and the snack bar on it (home CRITERIA K24, '
      'core/widgets SB1; user, 2026-12-28: "nur ein rahmen mit schatten für '
      'das menü")',
  'lib/core/widgets/app_color_wheel_painter.dart':
      'colour wheel: the hue sweep and saturation fade are the control',
  'lib/core/widgets/app_color_picker.dart':
      'colour sliders: the gradient track shows the value range',
  'lib/core/widgets/barcode_scanner/barcode_scanner_overlay.dart':
      'scanner beam: functional glow around the scan frame',
  'lib/core/widgets/barcode_scanner/barcode_scanner_overlay_painter.dart':
      'scanner beam: functional gradient of the moving beam',
  'lib/core/widgets/holo_foil_painter.dart':
      'holo gold budget card keeps its look (B2); the days on target in the '
      'diary calendar take the same gold (user 2026-12-29, #491)',
  'lib/features/diary/presentation/widgets/diary_steps_card/'
          'diary_steps_card_fire.dart':
      'steps fire at twice the goal is a reward and stays (B2a)',
  'lib/features/diary/presentation/widgets/diary_dashboard/'
          'diary_dashboard_menu_shadow.dart':
      'shadow of the tile menu card (diary CRITERIA D11; user, 2026-12-16: '
      '"mach ruhig 3d schatten rein")',
};

/// Emoji, flags, and keycaps; ©, ® and ™ are text symbols and pass.
final lookEmojiPattern = RegExp(
  r'(?![\u{A9}\u{AE}\u{2122}])\p{Extended_Pictographic}'
  r'|\p{Regional_Indicator}|\u{20E3}',
  unicode: true,
);

final _sizedCall = RegExp(
  r'\b(?:EdgeInsets(?:Directional)?\.(?:all|symmetric|only|fromLTRB|fromSTEB)'
  r'|BorderRadius(?:Directional)?\.circular|Radius\.(?:circular|elliptical))'
  r'\(',
);

final _number = RegExp(r'(?<![\w.$])(\d+(?:\.\d+)?|\.\d+)(?![\w.])');

ArchitectureRule _uiLineRule({
  required String id,
  required String rule,
  required RegExp pattern,
  Set<String> exempt = const {},
}) {
  return ArchitectureRule(
    id: id,
    rule: rule,
    check: (project) => [
      for (final file in project.files)
        if (_isUi(file.path) && !exempt.contains(file.path))
          ..._lineFindings(file, pattern),
    ],
  );
}

/// Yields one finding per match, so a second hit on a counted line fails.
Iterable<Finding> _lineFindings(SourceFile file, RegExp pattern) sync* {
  for (var index = 0; index < file.lines.length; index++) {
    final code = _code(file.lines[index]);
    for (final _ in pattern.allMatches(code)) {
      yield (path: file.path, line: index + 1, text: file.lines[index].trim());
    }
  }
}

/// Finds an `EdgeInsets` or `Radius` call whose arguments hold a number other
/// than 0. The arguments may span several lines.
Iterable<Finding> _magicNumberFindings(SourceFile file) sync* {
  final text = [for (final line in file.lines) _code(line, blankStrings: true)]
      .join('\n');
  for (final match in _sizedCall.allMatches(text)) {
    final arguments = _arguments(text, match.end);
    final hasNumber = _number
        .allMatches(arguments)
        .any((number) => _isMagic(arguments, number));
    if (!hasNumber) continue;
    final line = '\n'.allMatches(text.substring(0, match.start)).length;
    yield (path: file.path, line: line + 1, text: file.lines[line].trim());
  }
}

/// A number other than 0 that is not a factor of `*` or `/`, such as the
/// 2 in `height / 2`.
bool _isMagic(String arguments, RegExpMatch number) {
  if (double.parse(number.group(1)!) == 0) return false;
  final before = arguments.substring(0, number.start).trimRight();
  final after = arguments.substring(number.end).trimLeft();
  bool isFactor(String text) => text == '*' || text == '/';
  final previous = before.isEmpty ? '' : before[before.length - 1];
  final next = after.isEmpty ? '' : after[0];
  return !isFactor(previous) && !isFactor(next);
}

/// Returns the text from [start] up to the parenthesis that closes the call.
String _arguments(String text, int start) {
  var depth = 1;
  for (var index = start; index < text.length; index++) {
    final char = text[index];
    if (char == '(') depth++;
    if (char == ')' && --depth == 0) return text.substring(start, index);
  }
  return text.substring(start);
}

/// Returns [line] without its `//` comment. With [blankStrings], the content
/// of string literals turns into spaces, so a `(` or a number in a string
/// does not count.
String _code(String line, {bool blankStrings = false}) {
  final out = StringBuffer();
  String? quote;
  for (var index = 0; index < line.length; index++) {
    final char = line[index];
    if (quote == null) {
      if (line.startsWith('//', index)) break;
      if (char == "'" || char == '"') quote = char;
      out.write(char);
    } else if (char == r'\' && index + 1 < line.length) {
      out.write(blankStrings ? '  ' : line.substring(index, index + 2));
      index++;
    } else {
      if (char == quote) quote = null;
      out.write(blankStrings && char != quote && quote != null ? ' ' : char);
    }
  }
  return out.toString();
}

/// UI code: `lib/core/widgets/` and every feature folder except `domain/`,
/// `data/`, `application/`, and `provider/`.
bool _isUi(String path) {
  if (path.startsWith('lib/core/widgets/')) return true;
  final inner = featurePathOf(path);
  if (inner == null) return false;
  return !const [
    'domain/',
    'data/',
    'application/',
    'provider/',
  ].any(inner.startsWith);
}

List<SourceFile> _arbFiles() {
  final directory = Directory('lib/l10n');
  if (!directory.existsSync()) return const [];
  return [
    for (final file in directory.listSync().whereType<File>())
      if (file.path.endsWith('.arb'))
        SourceFile(file.path.replaceAll(r'\', '/'), file.readAsLinesSync()),
  ]..sort((a, b) => a.path.compareTo(b.path));
}
