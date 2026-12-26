/// [text], a line or its food, without the bracket at its end, and what that
/// bracket says: "Lauch (in Ringen)" gives "Lauch" and "in Ringen". Only a
/// bracket with a space before it and words in it is a note:
/// "Paprikaschote(n)", "Zwiebel ()" and "Tomaten (geschält) aus der Dose" stay
/// whole.
({String name, String? note}) splitLineNote(String text) {
  final match = _noteAtEnd.firstMatch(text);
  return match == null
      ? (name: text, note: null)
      : (name: match[1]!.trimRight(), note: match[2]!.trim());
}

// \s, not a plain space, so that a no-break space counts.
final _noteAtEnd = RegExp(r'^(.*\S)\s\(([^()]*[^()\s][^()]*)\)$');
