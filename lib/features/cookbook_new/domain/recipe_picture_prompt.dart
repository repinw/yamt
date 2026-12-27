/// The request for the AI picture of a recipe with [lines] and [steps].
///
/// Only what the dish is goes to the AI. The recipe's name stays out, because
/// it can hold a person's name.
String recipePicturePrompt({
  required List<String> lines,
  required List<String> steps,
}) {
  const request =
      'Photorealistic square photo of the finished dish made from this recipe, '
      'served on a plate or in a bowl, natural light. No text, letters, '
      'numbers, labels, logos or people.';
  return [
    request,
    'Ingredients:',
    ...lines,
    if (steps.isNotEmpty) ...['Steps:', ...steps],
  ].join('\n');
}
