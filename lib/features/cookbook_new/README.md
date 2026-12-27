# Cookbook (new)

## Purpose

The Kochbuch tab: cooking runs and meals still in the pot, Vorlagen combined
from the Vorrat, and recipes as a sorted list with the values of one portion.
Each recipe has one page for every state, and the cook's own Fassungen of it.
It replaces the meal templates list.

## Owns

- The Kochbuch page and its sections, from top to bottom: "Läuft"; the button
  "Frei kochen" with a microphone; three switch buttons "Zuletzt gekocht",
  "Favoriten", and "Vorlagen" (`CookbookSwitchBar`), one always chosen and
  kept on this phone (`CookbookRowController`); one row of wide cards for the
  chosen button that scrolls sideways (`CookbookCardRows`, `CookbookCard`);
  and the list of all recipes. The header has no "Neu" tool, and no section
  heading carries a count.
- The row of cards: "Zuletzt gekocht" holds the ten recipes cooked last and
  "Favoriten" all favourites A-Z; "Vorlagen" starts with the dashed tile
  "Neue Vorlage" (`CookbookNewTemplateTile`), then the Vorlagen. A row with
  no card shows one quiet line at the height of a card. A card claims nothing
  about the Vorrat. Its picture fills the full height of the card, with the
  kcal bar at its bottom edge (`AppKcalPicture.fillsFrame`).
- The recipe list (`CookbookRecipeList`): under the heading "Alle Rezepte",
  built lazily as a sliver, one row per recipe under a hairline
  (`CookbookRecipeRow`) with its picture
  (`RecipePicture`) with the kcal of one portion in a bar under it
  (`AppKcalPicture`), the name, the fat, carbs and protein of one portion
  (`CookbookRecipeValueLine`), and a heart at its right end. A row claims
  nothing about the Vorrat: no "Alles da", no "N fehlen". A Kochbuch without
  a recipe says so and names the ways to add one; the lime button of the home
  shell opens the menu.
- The order of the list (`orderedCookbookRecipes`, `CookbookSortOrder`): the
  button at the end of the heading "Alle Rezepte" (`CookbookSortButton`)
  offers "Zuletzt gekocht", "Neueste zuerst", "A–Z", and "Wenigste kcal
  zuerst". The choice is kept on this phone (`CookbookSortController`).
  Favourites stand in their place of the order, like every other recipe. A
  row shows the values of the last cooking, else the estimate with "≈".
- The favourite of a recipe (`CookbookController.setPinned`, saved through
  `inventory`'s template writer under the stored field `pinned`): a tap on
  the heart of a row marks or unmarks it at once, for the whole household.
  The recipe page has the same heart at its top right. A Vorlage has no
  favourite.
- The menu "Neues Rezept" (`cookbookRecipeActions`), which the lime button
  "Rezept" of the home shell opens: Scannen, Liste einfügen, Selbst tippen,
  Aus Link, and the recipe idea ("Rezeptidee"). "Frei kochen" is not in it.
- The "Läuft" section: the household's cook runs, each with "Weiter", and
  below them the old open meals, under no heading of their own.
- The entries into the cooking (`kochmodus`): the recipe page's "Vorbereiten",
  "Weiter vorbereiten", "Kochen", or "Weiter kochen", a tap on an ingredient
  row, "Weiter" in "Läuft", and the button "Frei kochen".
- The "Gekocht" page: portions or pieces, pot, and food weight of a meal in
  the pot, and discarding any meal in the pot there, which gives its foods back
  to the Vorrat and deletes the ones added only for it, and the "Ins
  Kochbuch" switch that also saves the cooked meal as a template. For a new
  recipe with lines and without an own photo, the page stays open after
  "Ins Kochbuch" (`CookedMealSaved`): it says the meal is saved and asks the
  photo question (`RecipePhotoCard` from `inventory`); once that is answered
  (`onDone`) the page closes. The save flow makes the recipe's id
  (`CookedMealSaveFlow.save`) and passes it to the template.
- "Selbst tippen" (`RecipeGuidedPage`): a new recipe in three pages with one
  question each: name, portions, and photo; ingredients; and the optional
  steps. The header counts the pages ("1 von 3") and a display-only bar of three
  segments under it (`RecipeGuidedProgress`) lights one more on each page. A
  main button stays
  locked until its page has what it asks for (a name; one added line). The
  last page saves with "Ohne Anleitung speichern", or with "Rezept speichern"
  once a step is typed. The step field's hint is "Nächster Schritt" once a
  step exists, here and in the editor.
- The editor of a new recipe (`RecipeEditorPage` without a recipe): one page
  with visible fields for the name, portions, ingredient lines, and steps,
  and "Scannen", "Einfügen", and "Rezept speichern" at the bottom. It opens for
  a scan, a pasted list, an unreadable link, and shared text. How a scanned or
  pasted ingredient list fills it, and saving. While the name or an ingredient
  is missing, a hint above the buttons says what is still needed ("Noch nötig:
  …"). Pasted and shared text goes to the AI template `recipe-text-template`;
  without an answer `readPastedRecipe` reads it by rules. Each editor and the
  guided page keep their own draft, and closing with changes asks first. The
  lines stay free text without checks. The editor only writes new recipes
  (`RecipeDraftService.save`).
- "Bearbeiten" of a saved recipe (`RecipeEditorPage(recipeId:)`, which shows
  `RecipeEditView`; `RecipeEditController`, `RecipeEditDraft`): it starts from
  the Fassung the recipe page shows, from the Original, or from "Wie letztes
  Mal" without the lines the last cooking left out. Name and photo hold for
  every Fassung and are saved at once onto the recipe
  (`RecipeDraftService.saveNameAndPhoto`). Changed lines, steps, and portions
  never change the Original: "Weiter" asks "Als Fassung speichern"
  (`RecipeSaveSheet`, `RecipeEditSaveFlow`) with what differs, the name, and
  "Als neue Fassung" or, from an own Fassung, changing that one. Each row can
  change its amount, be swapped, or be removed, and a typed line splits as
  elsewhere. A Fassung is saved with the lines, steps, portions, and weights it
  has; the AI is asked in the background for the estimate and the step
  assignment it lacks (`RecipeVersionService`). While a cooking runs,
  "Bearbeiten" opens `kochmodus`'s "Für dieses Kochen ändern" instead.
- The Fassungen (`RecipeVersionService`; the document `RecipeVersion`, its
  repository, and `recipeVersionsProvider` belong to `inventory`, which owns
  the templates): the cook's own
  version of a recipe, one encrypted document each in
  `households/{id}/recipe_versions`. It holds the lines, steps, portions, and
  ignored lines, for each line the text of the Original's line it comes from,
  and its own weights, estimate, and step assignment; the name and photo of
  the recipe hold for all of them. The service saves and deletes Fassungen and
  never writes the Original. Removing a recipe takes its Fassungen with it, and
  the undo brings them back (`RemovedRecipeVersions`). The menu "Fassung"
  (`RecipeVersionSheet`, `RecipeVersionFlow`) lists the Original, "Wie letztes
  Mal" once the recipe was cooked, and the own Fassungen, the oldest first, each
  with what it changes and its values; it chooses one for the page and deletes
  one with a confirmation and an undo.
- What a Fassung changes against the Original (`RecipeDifference`,
  `recipeDifferenceText`), the line under the version button: the portions,
  swapped, removed, added, and changed foods, and "Schritte geändert", or
  "Wie das Original". `kochmodus` shows the same line on its card. The line
  "Für dieses Kochen geändert: …" says what a running cooking changed
  (`cookingDifference`).
- "Wie letztes Mal" (`lastTimeRecipe`, `LastTimeRecipe`): the lines, steps, and
  portions the last cooking of the recipe put into the pot, read from its
  record (`RecipeLastCook`, `recipes`) for the portions asked for. It is no
  Fassung until the cook keeps it ("Als Fassung merken", `RecipeKeepFlow`,
  `RecipeVersionController.keepLastTime`). A line that took what the Original
  takes is computed from the Original; a line whose amount is less than 10 %
  off the Original's reads the Original's; another keeps its amount and asks
  "Letztes Mal … bei N Portionen. So lassen?" at other portions than cooked
  (`RecipeLastTimeQuestion`). The answers last while the page is open and
  belong to that cooking (`LastTimeAnswersState`); nothing of them is stored,
  and a cooking started from the page takes them. A line the last cooking left
  out shows "letztes Mal weggelassen". While a cooking started from it runs,
  the page reads it from the cooking's own lines (`runningLastTime`), so no
  answer of the page is needed. A weight on a line in pieces or spoons is only
  a record and changes no amount (`cookWeightIsAmount`, `recipes`).
- A kept Fassung gets the cooking's real values (its record,
  `RecipeLastCookService.keepAs`) only when a portion of the cooking was
  cooked: at other portions than cooked, every line with an amount must have
  grown with them. Else the Fassung is estimated like any new one and its
  values read "≈".
- The Fassung the page opens with (`openingVersionId`): the one the newest
  record started with, else the Original for a recipe never cooked. A Fassung
  kept from that cooking has a record of the same time; the one cooked is the
  one that was there before the cooking ended. Choosing from the menu "Fassung"
  overrides it while the page is open.
- Adding lines: a typed line is added with the plus or Enter and split at a
  comma or semicolon (`ingredient_input_split.dart`). Nothing splits inside brackets, a
  comma between digits ("0,5 l Milch"), or a period. A comma that adds how a
  food is does not split either: the part before it starts with an amount and
  names its food with a capital, and the part after it starts with a small
  letter ("300 g Paprika, rote (klein geschnitten)" stays one line). No list
  of words decides. A
  split line shows the note "Aus deiner Zeile haben wir N Zutaten gemacht." with
  "Als eine Zeile", which takes it back. The guided page and the editor share
  this, and the editor's lines are fields that are typed into at once, each with
  a button that removes it; a removed line comes back from the snack bar's undo
  (`restoreLine`). A line whose text changed drops its saved weight; the next
  estimate fills it (`RecipeEditorLine.keptWeight`).
- The AI assignment of a recipe or Vorlage (`RecipeAiAssignment`, stored on the
  template by `inventory`): the ingredient lines each step uses. `RecipeAssignmentRepository` calls the Firebase AI
  template `recipe-assignment-template` and reads the answer strictly: a line named more than once in one step
  counts once, at its first mention; another shape, a missing step, or a line
  the recipe does not have makes the answer unusable.
  `RecipeAssignmentService` asks for one saved recipe and saves the answer onto
  it, unless the recipe changed meanwhile. The marker is a key over the lines
  and the steps (`recipeAssignmentKey`): the AI is asked once per key, and again
  only when a line or a step changes, not for the name, portions, or photo.
  `RecipeAssignmentsController` sweeps every saved recipe and Vorlage without a
  fitting assignment, one ask at a time and each key once per app run, and
  asks at once for a recipe that was just saved. `RecipeAssignmentListener`
  shows a notice when the AI did not answer for a recipe that was just saved.
  A recipe is saved without an answer; its steps show no ingredient tiles
  until a later try gets one. A recipe without steps is never sent to the AI.
- The drawn icons of the ingredient lines (`recipeLineIconsProvider`): while the
  recipe page watches it, the food of each line, without its numbers, gets its
  icon and `inventory` stores it in `PreparedMeal.recipeLineIcons`. The AI plays
  no part in it.
- The recipe page (`RecipePage`, `shownRecipeProvider`): one view that has the
  same parts in the same order in every state of the recipe: the recipe
  picture (`RecipePicture`) across the width, with the recipe's name and source
  over its lower edge (`RecipeHero`); on it the buttons (`RecipeHeadBar`):
  the back button at the left, and
  at the right the heart, "Planen", and the menu "⋯" with "Bearbeiten" and
  "Entfernen"; under the picture the strip of the values of one portion
  (`RecipeValuesStrip`), dark in both designs, which joins the picture, and the
  note where they come from; one row with the version button
  and the portions (`RecipeVersionRow`); while "Wie letztes Mal" shows, the
  button has a row of its own, with "Als Fassung merken" and the portions
  below it; the line of what the shown Fassung
  changes; under it, while a cooking runs, what that cooking changed;
  the ingredients; "Zubereitung"; the table "Nährwerte"; "Nährwerte je Zutat";
  and the main button. What shows is the cooking
  while one runs (`cookedRecipe`: the lines, steps, and base portions it
  started with, also after its Fassung is gone), else the chosen Fassung, else
  the one the page opens with, else the Original. Between the picture and the
  main button nothing shows before the cooking and the Fassung are known, so
  nothing moves when they arrive. A Vorlage has neither Fassung nor values.
  While a cooking runs, the version button and the portions are fixed to it,
  and "Entfernen" is off. A Vorlage has the portions only. The values are those of the shown Fassung's own last cooking, else its AI
  estimate; the note says which ("geschätzt, noch nie gekocht", "zuletzt
  gekocht am …", "dieses Kochen").
- The picture (`RecipePicture`, also the one of the list rows) is the recipe's
  own photo, else its four heaviest ingredient lines as a square of two by
  two, heaviest top left (`heaviestRecipeLines`: the amount in g or ml, else
  the estimated weight of the line), else the first letter of the name. A
  Vorlage shows what its card shows.
- The buttons on the picture: "Bearbeiten" in the menu "⋯" is always there for
  a recipe: it opens `RecipeEditView`, or, while a cooking runs, `kochmodus`'s
  "Für dieses Kochen ändern". It is hidden for a Vorlage, while a Vorlage is
  cooked, and until the cooking is known. The heart is the favourite
  (`CookbookController.setPinned`); a Vorlage has none. "Planen" starts
  `RecipePlanFlow`.
- The ingredient rows (`RecipeIngredientRows`, `RecipeIngredientTile`): each
  shows its picture (`RecipeLinePicture`): the drawn icon of the line's food,
  or, after the cook chose a Vorrat item for the line in "Vorbereiten", the
  photo of that item with "Aus deinem Vorrat gewählt". A row without such a
  choice claims nothing about the Vorrat. While a cooking runs, each row ends
  with where its line stands in it ("bereit", "im Einkauf", "weggelassen",
  "nicht gewogen", "offen"; under the food at a text size above normal), says "statt …" for a swapped food and "Im
  Rezept …" for another amount than the recipe's, and the lines the cooking
  added follow the recipe's. A tap on such a row opens "Vorbereiten" at that
  line (`RecipeCookFlow.openLine`, the `line` parameter of
  `AppRoutes.homeCook`) and chooses nothing; without a cooking a row opens
  nothing. Amounts from 1000 g or ml read as kg or l ("1,5 l", up to two
  decimals). A scaled amount reads exactly ("2,5 TL", `ingredientQuantityText`
  in `recipes`).
- The steps stay word for word. When the cook chose other portions than the
  steps are written for (`stepTextPortions`), a hint above them says so
  (`RecipePortionsHint`). They are written for those of a cooking of the
  Original that it started with, else the Original's while the steps are its
  own, else those "Wie letztes Mal" took over, else the Fassung's.
  "Zubereitung" shows only when the shown recipe has steps.
- The nutrition of the page: the values strip under the picture, and the
  open table "Nährwerte" of one portion below the steps
  (`RecipePortionNutrition`), which both read the same numbers. The table is
  the app's shared nutrition table (`EatLabelTable` of `inventory`, the same as
  on the food pages), with "–" for a value nobody knows and the note where the
  values come from beside its title. While the
  estimate is made, the strip says "Wir schätzen die Nährwerte …" in
  place of the values and keeps their height. The page estimates the shown
  recipe or Fassung when its estimate does not fit the lines or portions, once
  for each version of the lines and portions while it is open
  (`ShownRecipe.needsEstimate`); never for "Wie letztes Mal" or a Fassung that
  shows the values of its own cooking. It waits for the estimate from the
  first frame (`RecipeDraft.waitsForEstimate`). An estimate that ends without
  a fitting one goes into `RecipeDraft.failedEstimates`, so the page stops
  waiting (`RecipeEstimateService.estimate` returns whether the saved recipe or
  Fassung holds a fitting estimate).
- The main button (`RecipeCookBar`): see Rules. The page keeps the top safe
  area: nothing scrolls under the status bar, and the picture starts below it.
- The recipe link flow (`RecipeLinkFlow`): a read link opens the saved recipe
  page; an unreadable page opens the editor with the link as its source and
  the name and portions the cook typed.
- The share intake (`SharedRecipeListener`): text that another app shares
  becomes a recipe. It waits with the text until the router is under `/home`.
  A link is read like "Aus Link"; other text opens the editor with the text
  pasted. A share we could not read gets a message. Android shares
  `text/plain`; iOS does not yet.
- The recipe idea window (`RecipeIdeaFlow`, `RecipeIdeaSheet`,
  `RecipeIdeaController`, `recipeIdeaViewProvider`): `ai_chef` makes the idea,
  and the window shows it as a normal recipe in a tall sheet with "Im
  Kochbuch speichern" and, after saving, a snack bar with undo. The picture
  is generated in the background and fades in. It is uploaded only after
  saving and set on the saved recipe; closing the window without saving
  uploads nothing. The controller waits until the saved recipe shows in
  `watchAll()` (a save commits in the background), or until the stream ends, for 30 seconds at most
  in total, then cancels its listener, before it uploads the cover, so a picture that came before the save also reaches the recipe. The
  ingredient rows start with the text, and no row shows a check, "da", or
  "fehlt" for the Vorrat; the Vorrat is not looked at.
- The nutrition detail of the idea window (`RecipeNutritionSection`): the
  closed row "Nährwerte im Detail" opens the food label of one estimated
  portion ("1 Portion · geschätzt", `RecipeView.portionFacts`, whole kcal and
  grams), and under it "Nährwerte je Zutat". Nothing without an estimate and
  none on the way.
- "Nährwerte je Zutat" (`RecipeLineNutritionSection`): a folded row under the
  food label in the idea window, and on the recipe page under "Nährwerte" while
  no cooking runs. It shows when the recipe's estimate has values per line. Its head row says "Für N Portionen":
  N follows the portion stepper on the recipe page and is the recipe's own
  portions in the idea window. Each row names the food alone
  (`cookLineFoodName`, `inventory`: "Knoblauch" for "2 Zehen Knoblauch",
  "Zitrone" for "½ Zitrone", "Tomaten" for "1 Dose (400 g) Tomaten";
  `RecipeView.lineNutrition`).
- The recipe page reads a line like the Kochmodus (`parseIngredientExactly`,
  `recipes`, which normalizes the line itself; the page does not): "½
  Zitrone", "eine halbe Zitrone", and "zwei Zwiebeln" get their amount. A
  Vorlage's component names are read as written (`parseName`). A line whose amount rounds to 0 for matching ("0,1 g Safran", "1/4
  Zitrone") keeps its text whole.
- The AI estimate of a recipe: `RecipeEstimateRepository` calls the Firebase
  AI template `recipe-estimate-template`; `RecipeEstimateService` runs it in
  the background and saves it on the latest recipe or, for a Fassung, onto that
  Fassung. The Kochbuch page starts
  it for the recipes without a fitting estimate, at most three at once. Failures
  are silent.
- The overview that sorts saved templates into Vorlagen and recipes. It marks
  nothing for the Vorrat.
- Removing a Vorlage or recipe from the Kochbuch, from a long press on its
  row or card or from the recipe page, and its undo. Removing a recipe also
  deletes its stored last cookings in the background; the undo writes them
  back.
- Planning a Vorlage or recipe (`RecipePlanFlow`), from a long press on its
  row or card and from "Planen" on the recipe page. A recipe opens the eat
  page's sheet "Für welche Tage?" with the choice of the meal
  (`showEatPlanDaysMealSheet`), picked at first by the time of day. Each
  picked day gets one plan of one portion with the recipe's values; the sheet
  saves nothing, the flow saves the plans with one message and one undo.
  "Planen" on the recipe page plans the Fassung it shows; the long press on a
  row or card plans the one the row shows. A recipe without values cannot be
  planned. On the recipe page a Vorlage opens the same sheet; the long press
  on a Vorlage keeps the day picker for one day (`showEatPlanDayPicker`).
  After saving, the flow asks nothing about the shopping list.
- The AI picture of a recipe without a picture
  (`RecipeAiPicturesController`, `RecipeAiPictureService`,
  `recipePicturePrompt`). The controller looks at the recipes of the
  Kochbuch in the order it shows them, one at a time, and the service pays
  for one picture after the server counted the try (ledger in `recipes`).
  The prompt holds the ingredient lines and the steps, never the name. A
  saved recipe idea counts its picture as tried. Removing a recipe deletes
  its ledger document, and the undo writes it back.

## Does Not Own

- Template, meal, and Vorrat storage and their mutations (`inventory`),
  Fassungen included (`RecipeVersion`, its repository, and
  `recipeVersionsProvider`);
  the Kochbuch removes and restores through inventory's template writer,
  its controllers read `preparedMealTemplatesProvider`, and the recipe
  editor saves through the writer and reads ingredient lines with its
  parser.
- The document scanner (`core/device`).
- The recipe link import and its review (`meal_templates`); the flow after
  it is `RecipeLinkFlow`.
- The shared text holder `PendingSharedText` and the signal of an unreadable
  share (`core/device`), which the scanner's share service fills. That service
  keeps a link into the app, such as a household invite, out of the text.
- The shopping list (`shoppinglist`) and the food pick (`product_search_hub`,
  opened through inventory's `PreparedMealPendingFoodFlow`).
- The stored last cooking of a recipe (`recipes`) and its writer
  (`RecipeLastCookService`, `inventory`); the Kochbuch reads the last
  cookings for its list and deletes them with a removed recipe.
- Asking for and generating the recipe idea (`ai_chef`) and the kitchen
  utensils (`kitchen_utensils`).
- The ledger of the AI picture tries (`recipes`), putting a picture on a
  recipe and the photo question (`inventory`), and linking recipe plans to
  cooked meals (`inventory`) and ticking them off (`diary`).

## Public UI

- `CookbookPage`: the Kochbuch tab.
- `presentation/widgets/cookbook_recipe_actions.dart`
  (`cookbookRecipeActions`): the menu "Neues Rezept" that the home shell shows
  in its action panel on the Kochbuch tab.
- `RecipePicture`: the picture of a saved recipe, the same in the list and
  on the recipe page.
- `RecipeLinePicture`: the picture of an ingredient line, a drawn icon or the
  photo of the Vorrat item the cook chose. `kochmodus` uses it too.
- What `kochmodus` takes from the recipe page and "Bearbeiten": `PortionStepper`,
  `RecipeFlowTopBar`, `RecipeLineAddField`, `RecipeSplitNote` (for "Für dieses
  Kochen ändern"); the save sheet `RecipeSaveSheet` and `recipeDifferenceText`
  (for the card "Als Fassung merken?"); the Fassungen (`RecipeVersionService`, the version names; `RecipeVersion`
  and `recipeVersionsProvider` come from `inventory`), the
  difference (`RecipeDifference`), and "Wie letztes Mal" (`lastTimeRecipe`,
  `LastTimeAnswersState`, `stepTextPortions`).

## Rules

- The editor of a new recipe saves only with a name, a portion count above 0,
  and one ingredient line.
- A scan takes up to three pages. The server prompt template
  `ingredient-list-template` (Firebase AI) returns title, servings,
  ingredient lines, and steps; the answer is parsed strictly. A scan fills
  the name only while it is empty, sets the portions when the list names
  them, and appends its lines and steps to the typed ones.

- A saved recipe idea carries its `RecipeEstimate`, with the values of each
  line, and the weight of each line (source `ai`). The row and the recipe page
  show kcal and macros at once, without a second estimate.
- A template with recipe ingredients is a recipe; one without is a Vorlage.
- A recipe is prepared in "Vorbereiten" and cooked on the cooking page
  (`kochmodus`); the row or card only opens the recipe page. The main button of the
  recipe page has these states:
  - No run: "Vorbereiten" opens "Vorbereiten" for the chosen portions and the
    shown Fassung (`AppRoutes.homeCook`, parameter `version`).
  - A run that is paused or has an open or shopping line: "Weiter
    vorbereiten" opens "Vorbereiten" while a line needs assigning.
  - A run in its pots step ("Alles bereit" answered, cooking not started):
    "Kochen" opens the cooking page.
  - Any other run: "Weiter kochen · Schritt N" opens the cooking page, with
    the step number (`cookStepNumber`, shared with the card of "Läuft") once
    the cooking is in its numbered steps, else "Weiter kochen". An open line
    that was added or swapped before cooking (`needsAssigning`) gives "Weiter
    vorbereiten" instead, in any step.
  The button is off for a recipe without a line to cook and while a Vorlage is
  being cooked. The portions and the version button are fixed while a run
  exists.
- A Vorlage's "Kochen" cooks it directly from its recipe page into the pot and
  the "Gekocht" page (`RecipeCookFlow.cook`).
- A line answered "Nicht wiegen" reads "nicht gewogen" (`CookRun.notWeighed`,
  `recipes`).
- The recipe rows and cards show the macro line with coloured numbers
  (`AppMacroLine`, `core`, without kcal). A nutrient that is unknown shows no
  number, never 0; unknown kcal read "kcal offen" and the picture has no bar.
- The running card of "Läuft" has the title "Noch N offen" while a line is
  open, else "N im Einkauf" while a line waits for shopping, else "Alles
  bereit". The recipe page has no status card.
- A line is "bereit" (with what its Vorrat food holds; "300 ml da · 200 ml im
  Einkauf" while the rest of it waits on the shopping list,
  `RecipeLineAssigned.rest`, which counts as "im Einkauf"), "im Einkauf",
  "weggelassen" (muted), "nicht gewogen", or "offen". A line shows the
  amount the cook set for the run, scaled to the run's portions, instead of
  the recipe's (`own`) when it is "bereit" or "im Einkauf".
- A line state shows only beside the line it was taken from: a cook run keeps
  the text it started with, and another line at that place shows none.
- A recipe plan is one portion of the recipe with the recipe's values: the
  last cooking of the selected version, else the estimate ("≈"). No Vorrat
  item matched by name counts. Planning takes no stock; inventory links the
  plan to a cooked meal later (`RecipePlanLinker`), and only a linked plan
  takes a portion when it is ticked off. Planning waits at most one second
  for the linking; a later link run goes on by itself.
- Money rules of the AI picture. Every picture costs money. The server
  counts a try before the call is paid, so two phones pay once. A recipe has
  three tries at most and one a day. Two failed pictures in a row stop all
  tries until the next day; the phone keeps the count, so an app start does
  not end the stop. Nothing is tried while the app is
  hidden or offline, while the update status is unknown or says the app needs
  an update (the minimum version), or on the Firebase emulators. A picture
  that was paid for and never linked is found by its file (`loadCoverUrl`)
  and linked without a new call. An own photo is never replaced.
- Removing a template deletes its document, its Fassungen, and its last
  cookings. Its photo stays, because Vorrat meals cooked from it keep the same
  photo reference, and the undo saves the same template back with its
  Fassungen and last cookings.
- A Fassung never changes the Original, and the Original never changes
  because of a Fassung. The name and photo of the recipe hold for every
  Fassung. A cooking started from the page keeps the lines, steps, and base
  portions it started with, also when the Fassung changes or is deleted.
- A recipe ingredient counts as in stock when its saved Vorrat item, or else
  a name match, is kept in a unit that fits its amount
  (`inventory/application/ingredient_stock_match.dart`, the rule plans and open
  rows share; the recipe page shows no check from it). An item that is not used up counts,
  however much it still holds; once a cook run has an assigned line, the recipe
  page shows what is left of its item for this cooking. An ingredient that names no amount ("Salz")
  fits any item of its name and takes nothing when cooked. A Vorlage food
  counts when an item of its name is not used up. Ignored recipe ingredients
  are left out.
- "Läuft" shows the household's cook runs first, then, under "Aus der
  alten Version", meals that are still in the pot or have open rows and
  have portions left.
- The food weight is the pot on the scale minus the empty utensil. A cooked
  meal without weighing stores no weight and no empty pot weight; a combined
  meal (one without rows) stores the sum of its ingredients when all are in
  grams, unless the cook weighs it instead. The rule for that sum lives in
  the inventory's `prepared_meal_rules.dart`.
- A Vorlage takes each food's own amount for the portions chosen from the
  Vorrat items it was combined from; what they lack stays an open row on the
  saved meal.
- A plan and a Vorlage's cooking take for an ingredient the Vorrat items the
  recipe saved for it that still fit, else the best fitting match. The recipe
  page offers no pick.
- A saved recipe's ignored ingredients and saved Vorrat items
  (`ignoredRecipeIngredients`, `recipeIngredientAssignments`) are only read
  now: nothing edits them on a saved recipe. The cooking page decides each
  line per run instead.
