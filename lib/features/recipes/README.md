# Recipes Feature

Recipes owns parsing imported recipe ingredient text into normalized ingredient
requirements that other features can use for matching, cooking, and labels.

## Owns

- Recipe ingredient amount units and display codes in `domain/`.
- Template ingredient requirement parsing. `parseRequirement` reads the
  normalized line itself (`normalizeCookLineText`), so every caller reads a
  line alike: the recipe page, Kochmodus, plan entries, the pending
  ingredients of a prepared meal, and shopping. `parseName` reads the name of
  a Vorrat food as written: a pack size counts, a number word does not.
- The exact reading of a scaled amount (`parseIngredientExactly`,
  `ingredientQuantityText`), which the recipe page and Kochmodus share.
- Whether a recipe line counts in the nutrition (`cookLineNotCounted`).
- The reading form of a line's text (`normalizeCookLineText`: "½ Zitrone",
  "eine halbe Zitrone", "zwei Zwiebeln", "1,250 kg Mehl"), the pinch, the scoop
  (`cookTextScoop`), and the joined amount, and a line's own measure
  (`cookTextMeasure`, `cookTextStartsWithMeasure`). Callers do not normalize
  a line by hand.
- Whether an amount holds a part of a unit (`cookNeedHasPart`).
- Pending ingredient label formatting for parsed recipe requirements.
- The `TemplateIngredientParser` provider.
- Cook runs: one encrypted document per run in `households/{id}/cook_runs`
  plus a plaintext `generation`, with lines, settlements, pots, timers and
  meal drafts, the pure changes to a run, and what running runs reserve from
  the Vorrat. A run also knows the Fassung it started with (`versionId`; the
  id `last-cook` means "Wie letztes Mal"), the lines, steps, and base portions
  it started with, the lines that are not weighed (`notWeighed`), the swapped
  foods (`swaps`), and the Original's line of each line (`originals`); a recipe
  line's own amount at other portions (`CookRunLine.amountAt`).
- The last cooking of a recipe (`RecipeLastCook`, `RecipeLastCookRepository`):
  one encrypted document per recipe and Fassung in
  `households/{id}/recipe_last_cooks`, with the cooked meals, the nutrients of
  the whole cooking, the lines with what became of each (taken, omitted, or
  "zählt nicht mit"), the steps, the base portions, which nutrients are only a
  minimum ("mind."; `atLeast`), and the cooking it comes from (`cookingId`). The cooking's own Fassung, or the Original, holds it; a
  Fassung kept from that cooking gets the same record as its own (`keptAs`), so
  two records can share a time. The providers that read it are
  `recipeLastCooks`, `newestRecipeLastCooks`, `recipeLastCook`, and
  `hasCookedRecipeValues` (whether a version shows its own cooked values); the newest
  one of a recipe (`newestLastCookPerRecipe`) is the Original's, else "Wie
  letztes Mal"'s, else that of the lowest Fassung id. Who writes it is
  `inventory`.
- The ledger of the AI picture of a recipe (`RecipeAiPicture`,
  `RecipeAiPictureRepository`): one encrypted document per recipe id in
  `households/{id}/recipe_ai_pictures`, apart from the recipe, with how
  often a picture was tried, when the last try began, and the address once
  the picture exists. It decides whether another picture may be paid for.
  Who makes the picture is `cookbook_new`.

## Does Not Own

- Inventory item storage, consumption, or inventory amount units.
- Prepared meal persistence or mutation workflows.
- Inventory conflict resolution.
- Recipe scraping and prepared meal recipe import persistence.
- The cooking UI, and starting, pausing, finishing or discarding a run
  (`kochmodus`).
- Making the AI picture of a recipe (`cookbook_new`) and putting a picture
  on the recipe (`inventory`).
- The Fassungen (`inventory` stores them, `cookbook_new` makes them; open
  plans count their lines in `inventory`) and what writes the last cooking
  (`inventory`, `RecipeLastCookService`).

## Public Edge

Other features may consume these public Recipes entry points:

- `TemplateIngredientParser`
- `templateIngredientParserProvider`
- `TemplateIngredientRequirement`
- `TemplateIngredientUnit`
- `parseTemplateIngredientQuantity`, `normalizeIngredientToken` and
  `templateIngredientUnitConversions`: the number and the unit of an amount.
  The product search reads a typed amount with them.

## Rules

- Create writes the whole run once. After that only update, with a change
  applied to the freshest local copy; the later device wins.
- The repository remembers its own create until the create's commit completes
  or a read shows the run: a read of no document before that builds a write on
  the run it created. Only after that does no document mean the run is gone
  (`CookRunGoneException`). A change that changes nothing writes nothing.
- A run can hold swaps of a line for another food (`CookRun.withSwap`); the
  "Austauschen" of `kochmodus` sets them.
- `CookRun.notWeighed` holds the lines answered "Nicht wiegen" (`cookNotWeighed`):
  an ignored line, or an assigned line (the pick the cook chose, kept, or
  its estimate). Taking the same items again keeps it (`keepsEstimate`); a
  weight, a pick by hand, or "Auswahl zurücknehmen" ends it. A cooking never starts
  with such a line. `cookLineNotCounted` is only the rule for cookings of
  older apps that stored no ids.
- A run has one id per recipe, so every create stores a random plaintext
  `generation` and every change keeps the one it read; the rules refuse an
  update with another one, so a change of an ended cooking never lands on the
  next. A change to the document shape must keep the field.
- `versionId`, `notWeighed`, `swaps`, and `originals` stay out of the payload
  of a run: app 3.11.1 refuses a payload with a key it does not know, so they
  are stored beside it (`cook_run_dto.dart`): `version_id` and `not_weighed`
  in plaintext, `swaps` and `originals`, which name foods, encrypted in
  `details`. Keep them there until `min_version` is past 3.11.1.
- A last cooking record is rewritten whole, in place of the one of its recipe
  and Fassung. A record that does not open or parse is left out, so its
  Fassung counts as never cooked.
- Finished or discarded runs are deleted.
- Line ids stay fixed, and a line takes from each item at most once. The line
  that holds what a line lacks on the shopping list has the id
  `cookRestLineId(lineId)`.
- A line whose amount rounds to 0 for matching ("0,1 g Safran", "1/4
  Zitrone") keeps its text whole on the recipe page.
- A line's rough weight (`CookRoughWeight`) is in g or ml, never in pieces.
- A line does not count (`cookLineNotCounted`) with a pinch measure or when it
  names only salt, pepper or water. A kind word before them ("Schwarzer
  Pfeffer", "Grobes Meersalz", "Warmes Wasser") does not make it count;
  "Schwarzer Tee" counts.
- Watching skips broken runs; loading one run is strict.
- A last cooking that does not open or parse is logged and left out, so its
  version counts as never cooked. Writes never wait for the server.
- The repository's write order holds per instance, so callers keep the
  provider alive while writing.
- A picture costs money, so the server counts a try before anyone pays
  (`RecipeAiPictureRepository.claim`, a transaction that fails offline and
  queues nothing). Only the phone that gets the claim pays; another phone of
  the household gets the made picture or a refusal. A recipe has three tries
  at most. A new try needs a later local day than the last one and ten
  minutes after it, so a try that never ended, as after a crash, counts as
  failed. A recipe with a picture gets no more tries.
- A ledger document that does not open or parse is never taken for a missing
  one: the claim is refused, so the tries are not forgotten and paid again.

## Providers

- Application providers live in `application/` beside their implementation.
- Domain-free parsing helpers stay provider-free unless they need app
  composition or test overrides.
- Recipes does not use a feature-level `provider/` folder.

## Accepted Dependencies

Recipes depends on `core` for flexible decimal parsing and on Riverpod for the
parser provider. Pure recipe ingredient value objects stay in `domain/`.

Current accepted cross-feature use:

- `inventory` may parse recipe ingredients and map recipe units to inventory
  amount units at the inventory boundary.
- `meal_templates` may parse and display ingredient requirements.

Recipes must not depend on `inventory`; this keeps the shared parser usable
without a feature dependency cycle.

## Tests

Recipes tests live under `test/features/recipes/`.
