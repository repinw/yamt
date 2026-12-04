/// A part of a step's sentence; `marked` for an amount with the food it
/// belongs to.
typedef CookSentencePart = ({String text, bool marked});

/// What the AI says a step names: the exact words `mention` of the step that
/// name a food, and the `amount` of that food in this cooking, `null` when it
/// has none.
typedef CookStepMention = ({String mention, String? amount});

/// [step] with the amount of each of [mentions] put in front of the first
/// place where the step names its food ("Zwiebel würfeln" becomes "1 Zwiebel
/// würfeln"), the amount and the food as one marked part. A mention that is
/// empty, is not in the step, has no amount, or lies where an earlier one
/// already stands changes nothing; a step that names none stays as it is.
List<CookSentencePart> cookStepSentence(
  String step,
  List<CookStepMention> mentions,
) {
  final found = <({int start, int end, String amount})>[];
  for (final (:mention, :amount) in mentions) {
    if (mention.isEmpty || amount == null || amount.isEmpty) continue;
    var start = _wordStart(step, mention, 0);
    while (start >= 0 &&
        found.any(
          (other) => start < other.end && other.start < start + mention.length,
        )) {
      start = _wordStart(step, mention, start + 1);
    }
    if (start >= 0) {
      found.add((start: start, end: start + mention.length, amount: amount));
    }
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  final parts = <CookSentencePart>[];
  var at = 0;
  for (final (:start, :end, :amount) in found) {
    if (start > at) parts.add((text: step.substring(at, start), marked: false));
    parts.add((text: '$amount ${step.substring(start, end)}', marked: true));
    at = end;
  }
  if (at < step.length) {
    parts.add((text: step.substring(at), marked: false));
  }
  return parts.isEmpty ? [(text: step, marked: false)] : parts;
}

// The first place of [mention] in [step] from [from] on that no letter stands
// directly before or after ("Salz" is not in "Salzwasser"); -1 without one.
int _wordStart(String step, String mention, int from) {
  var start = step.indexOf(mention, from);
  while (start >= 0 &&
      (_isLetterAt(step, start - 1) ||
          _isLetterAt(step, start + mention.length))) {
    start = step.indexOf(mention, start + 1);
  }
  return start;
}

bool _isLetterAt(String text, int index) =>
    index >= 0 && index < text.length && _letter.hasMatch(text[index]);

final _letter = RegExp(r'\p{L}', unicode: true);
