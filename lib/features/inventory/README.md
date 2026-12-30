# Inventory Feature

Inventory owns food stock, prepared meals, global food matching, receipt aliases,
and inventory-backed calorie handoff context.

## Owns

- Inventory item domain models, amount parsing, consumption. The app writes no
  discard (waste) records any more (#1041); stored ones stay untouched.
- The AI food estimate (`domain/food_estimate.dart`). An item made from an
  estimate keeps it in its product snapshot (`SavedFoodEstimate`: the
  estimate, the chosen level, the description, the photo addresses). A swap
  keeps the estimate of a new AI food and drops it for any other food. A new
  level and a new estimate ("Neu analysieren",
  `InventoryItemReanalyzeFlow`) go through `changeAiFood`, which keeps the
  stock, also of a partly eaten food (#763).
- The plain food, a food without a brand from the search server's list
  (`domain/generic_food.dart`, `domain/generic_food_item.dart`: `GenericFood`,
  `SavedGenericFood`, `genericFoodResult`, `genericFoodCountedPiece`,
  `genericFoodReceiptSize`; #967). An item made from one keeps it in the
  snapshot field `generic_food`, so `asGenericFood` gives it back without a
  request. It stays private like an AI estimate (`InventoryItem.staysPrivate`)
  but is not called an estimate: its values come from the list. The recently
  used foods hold one row per id and name. A swap sets it for a plain food and
  drops it for any other product (`SwappedPlainFood`); when an item becomes
  another food, `InventoryItem.asOtherFood` decides what goes (AI estimate,
  plain food, icon). The product search
  repository asks for plain foods with `searchWithGenericFoods`.
  `GenericFoodRepository.loadFood(names)` (`POST /generic-foods`) finds the plain
  food of a recipe line; the names go only in the body and are never logged.
  `cookLineFoodReadings` gives the names to ask for.
- Household inventory activity events and timeline UI for shared stock changes.
- Prepared meal domain models and mutation workflows. A meal that the
  cooking mode put into the Vorrat has `PreparedMeal.fromCookingMode` (absent
  on every other meal), so its row reads "Gekocht · 3 von 4 Portionen" (or Stück).
- The choice to ask "<rest> <food> übrig – in den Vorrat?" after eating less than a
  package. It belongs to the account, not to the device or the household:
  `data/rest_to_stock_question_repository.dart` keeps it encrypted in
  `users/{uid}/inventory_settings/rest_question`. Closing the question in any
  way with its switch "Nicht mehr fragen" on turns it off. The switch is off at
  every open.
- Inventory repositories and stores for Firestore-backed inventory data. The
  stores encrypt every document with the household key
  (`householdCipherProvider`); only the fields that queries need stay
  readable.
- Inventory pages, widgets, controllers, and presentation-only helpers.
- Global food item matching and serving suggestion persistence used by
  inventory flows. It also keeps, per user, the amount eaten last (see Rules).
  The portions the user named have their own repository,
  `OwnServingPortionRepository`; `InventoryServingSuggestionService` joins
  them with the learned amounts, and the diary's `DiaryEntryFoodService` uses
  the repository directly.
- The receipt candidate order: own exact alias, others' exact alias, server
  hits in server order, then own and catalog hits with enough name overlap.
  A fit score only ranks inside the last group. The receipt search sends the
  AI's readable name as `name` next to `raw`.
- Recording the last cooking of a recipe (`RecipeLastCookService`,
  `recipeLastCookLines`): from a cook run and the meals it made, or from a meal
  saved to the Kochbuch with "Ins Kochbuch". Free cooking without "Ins
  Kochbuch" records nothing. A failure is logged and costs only these
  values, never the meal or the stock. The stored document itself is `recipes`.
  The record keeps which nutrients of the cooking are only a minimum (shown
  "mind."), because some foods of it give them and others do not.
- The Fassungen of a recipe (`RecipeVersion`, `RecipeVersionRepository`,
  `recipeVersionsProvider`, `allRecipeVersions`): the cook's own versions, one
  encrypted document each in `households/{id}/recipe_versions`. They belong to
  the templates, so they live here; `cookbook_new` makes and edits them
  (`RecipeVersionService`). Open plans count the lines of their Fassung, the
  Original's lines without one.
- The pin of a Kochbuch recipe (`PreparedMeal.pinned`, set through
  `PreparedMealTemplateWriter.setPinned`), which changes nothing else of the
  template.
- The food a recipe line names (`domain/cook_line_food.dart`: `cookLineFood`,
  short, and `cookLineFoodName`, whole: "Öl" for "Öl, 30 g", "Zwiebel" for
  "Zwiebel, fein gewürfelt", "Butter" for "Butter 100 g", "Tomaten" for "eine
  400 g Dose Tomaten"; a type number stays: "Weizenmehl Type 405").
  `cookLineFoodPhrase` is the words as they stand, without amount, measure,
  brackets and what follows a comma, and keeps lowercase adjectives ("rote
  Linsen"). `cookRunLineName` and `cookRunLineText` give the name and the text
  of a line in a cooking, with its swap (`CookRun.swaps`) in place of its own
  food; `cookLineWithFood` puts a food into a text ("800 g Chinakohl" for "800 g
  Spitzkohl"), or gives the food alone when the text does not hold the name as
  it stands. They live beside the matching lexicon they need; `kochmodus` and
  `cookbook_new` read them.
- The match lexicon (`IngredientMatchLexicon`), with its kind words
  (`kindWords`: colours and kinds such as "schwarz", "rot", "grün",
  "getrocknet", "gemahlen", in every ending; English too).
  `isIngredientKindWord` says whether a word is one.

## Does Not Own

- Authentication identity or household membership. Inventory consumes auth and
  household public providers for data ownership.
- Calorie log storage and calorie entry editing UI. Inventory builds handoff
  context and delegates persistence to calories flows.
- Scanner capture/review. Inventory may launch scanner public surfaces.
- Product search internals. Inventory may compose product-search public pages
  for manual product lookup.
- Shopping list persistence. Inventory may call shopping-list public operations.

## Public Edge

Other features may consume these public Inventory entry points:

- `InventoryPage`
- `InventoryShoppingListPage` (finished shopping surface with stock suggestions)
- `application/inventory_items.dart`: `inventoryItemsProvider`, the one live
  list of the Vorrat items. Every reader of the list, here and in other
  features, reads it; a retry is one `ref.invalidate` of it. It owns the
  old rows migration and the stock of a finalized eat that shows before the
  stream catches up.
  `InventoryItemsController` writes the items through
  `InventoryItemChanges` (`application/inventory_item_changes.dart`,
  internal to this feature): each change runs on its queue from a fresh
  read, and it lays what it wrote over the list, so a reader never sees a
  stale list. The controller keeps it alive and keeps the undo state of a
  delete. Meals, the cooking mode and receipts still write items beside
  this queue; a meal change that moves stock writes them through
  `MealStockRepository`.
- `application/prepared_meals.dart`: `preparedMealsProvider`, the one live
  list of the Vorrat meals, the same way: every reader reads it, a retry is
  one `ref.invalidate` of it, and `PreparedMealsController` only writes. It
  stays loading while the household key loads, never an empty list meanwhile.
- `application/inventory_quick_eat_data_providers.dart` for quick-eat
  inventory data (items and meals together) used by integrating features, and
  `livePreparedMealProvider`, the one live source of a Vorrat meal by id: the
  stored meal, which every meal page reads. While the list of the same
  household is read again, a meal it had stays readable; across a household
  change it is never kept.
- `application/inventory_eat_service.dart`: eats a Vorrat item into the
  diary. `InventoryEatService.eat({item, request, stock})` reserves the stock
  itself (capped at `stock ?? item`) and saves the entry with it, or returns
  `InventoryEatNeedsEditor` when the calorie editor must finish the eat. The
  outcome carries `confirm(edited)` and `cancel()`; the caller runs exactly
  one of them. The eat writes a diary entry together with the item stock it
  takes, for single, combined, and calorie editor eats. A failed or thrown
  eat, a plan, and `cancel()` release the reservation. After a save the
  service learns the eaten serving for the food.
- `application/inventory_combined_eat_service.dart`: `save` reserves the stock
  of all foods of a combined eat or of none.
- `application/inventory_entry_delete_service.dart`: deletes any diary entry.
  For an entry that took stock it can give the stock or the portions back,
  and the delete and the stock change are one write through the commit
  stores. Its undo saves the entry and takes the stock again in one write. For an
  entry of several meals the undo takes portions again only from the meals
  that still exist and always saves the entry
  (`PreparedMealCalorieEntryCommitStore.saveEntryAndRetakePreparedMeals`).
  The new stock goes to the Vorrat list at once. The eat flows call no
  service or store themselves; they go through `InventoryItemEatController`
  and `InventoryItemsController`.
- `application/inventory_plan_service.dart`: saves a plan, a diary entry
  for a later day (or an explicit plan today) that takes no stock yet but
  keeps the stock amount it will take. It reports the plan's day to
  `LastPlannedDay`, so the diary opens that day.
- `application/inventory_plan_accept_service.dart`: eats a plan on its own
  day and meal. A Vorrat food takes its stock from a pack of the same food
  (`domain/inventory_plan_pack.dart`: the planned pack, or one with the same
  name and brand in the plan's unit; opened packs first, then the oldest);
  a cooked meal takes its portions. Without stock left the food is logged
  without stock. The plan is deleted first and comes back when the eat
  fails; `undo` deletes the entry with its stock and saves the plan again.
  A reminder (`CalorieEntry.nutritionPending`, a plan of a meal with open
  rows, built with no kcal by `buildConsumedPreparedMealCalorieEntry`)
  throws `PlanNutritionPendingException` while its meal still has open
  rows and `PlanSourceGoneException` without its meal, instead of logging
  an entry without kcal. Every failure is one of the sealed
  `InventoryException`s
  (`domain/inventory_exceptions.dart`). Once the meal is
  filled, a reminder eats it, or, without portions left, logs the meal's
  values without stock.
  A plan of a Kochbuch recipe (`CalorieEntry.bundleSourceTemplateId`) that is
  linked to a cooking (`CalorieEntryRecipeLinksX.isRecipePlanLinked` in
  `calories/domain/calorie_entry_recipe_links.dart`) takes its portion
  from the cooked meal in the Vorrat when it is accepted; a plan that is not
  linked is logged with its own values and takes no stock. A plan of a
  Vorlage is logged without stock; its reminder takes the Vorlage's Vorrat
  items (the saved ones in a fitting unit, used up or not, else the best
  match that fits) and its planned portions when accepted and throws the
  same exceptions while one is missing or the Vorlage is gone.
- `application/recipe_plan_linker.dart` (`RecipePlanLinker`) and
  `domain/recipe_plan_links.dart` (`relinkRecipePlans`): link the signed-in
  user's recipe plans to what was cooked. An unlinked plan from today on
  takes a free portion of the newest fitting cooking, the earliest plan
  first: a cooking after the plan was made of any version, an earlier one
  only of the plan's version. A linked plan counts the values of its
  cooking; a plan that is not linked counts what `recipePlanValues` gives.
  Past plans that are not linked stay as they are. It runs while the app
  watches it (`RecipeReminderPlanListener`), and callers can run it at once
  with `link()`. A cooking that gave several meals or a meal in pieces
  counts as many portions as it was cooked for and is kept on the plan
  (`CalorieEntry.recipeCooking`, `PlannedRecipeCooking`).
- `domain/recipe_plan_values.dart` (`recipePlanValues`, `newRecipePlan`):
  what one portion of a recipe plan counts: the last cooking of the plan's
  version, else the recipe's estimate (marked "≈"), else nothing, and then
  the recipe cannot be planned. No Vorrat food counts before the recipe was
  cooked. The plan keeps the version it was made for
  (`CalorieEntry.bundleSourceVersionId`).
- `application/recipe_plan_take_service.dart` (`RecipePlanTakeService`): ticks
  off a plan that is linked to a cooking of several meals or pieces with
  what the cook took from each meal (`TakenMeal`), in one write with the
  stock. The diary asks the amounts in the sheet "Wie viel hast du
  genommen?".
- `application/ingredient_stock_match.dart`: the one rule for which Vorrat
  items can supply a recipe ingredient, best first: a name match whose unit
  fits the amount, with the recipe's saved unit conversion. Only the items
  that match the name best supply a line by default; a weaker match does
  not stand in when the best one is kept in another unit. A weak match
  (`isWeakIngredientMatch` in `domain/ingredient_compound_head.dart`: the
  food only starts a compound, as "Reiswaffeln" for "Reis", also in names of
  several words ("Fettarme H-Milch" for "Milchreis", "Tomaten stückig" for
  "Tomatenmark") unless the two share a whole word, where the last part of a
  hyphenated word is a word of its own ("Milch" of "H-Milch"; so "Milch" and
  "Fettarme Milch" are no weak match), or the item spells the compound as two
  words ("Mandel Mus" for "Mandelmus"; the next word must be the rest of the
  compound, so "Rind Hackfleisch" for "Rinderhack" stays weak), or every word it
  shares with the line's food (`cookLineFoodPhrase`) is a kind word and they
  share at least one, as "Schwarzer Tee" for "Schwarzer Pfeffer") never
  supplies a line or counts as stock; it is only among the others to pick. One
  shared noun makes it a normal match ("Zwiebeln rot" for "2 Zwiebeln, fein
  gewürfelt", "Eier Freiland" for "4 Eier (Größe M)"), and a spelling one
  letter apart counts as the same word ("Rote Beete", "Rote Bete"). A
  recipe line that names no amount ("Salz") takes any item of its name and
  gives nothing when cooked. `ingredientStockPick` takes a recipe's saved items
  among them, else the best match. The recipe page, plans and open rows use it.
- `application/template_plan_entry.dart`: `buildVorlagePlanEntry` builds
  the plan of one portion of a Vorlage with its own values. A recipe plan
  does not use it: it counts the recipe's values (`newRecipePlan`).
  `templatePlanAssignments` and `templatePlanIngredientNeeds` give the Vorrat
  items a plan takes when it is accepted.
- `PreparedMeal.recipeEstimate` and `recipeLineWeights`
  (`domain/prepared_meal.dart`, `domain/recipe_estimate.dart`): the AI
  estimate of a template per portion, and the estimated weight of each
  recipe line. The Kochbuch writes them, and a saved recipe idea brings
  them. An estimate can carry the kcal and macros of each whole line
  (`RecipeEstimate.lines`, a `RecipeLineNutrition` per line, in the order of
  the lines); an estimate made by app version 3.11.1 or older has none. They
  are stored inside the encrypted template.
- `PreparedMeal.recipeAiAssignment` (`RecipeAiAssignment`,
  `domain/recipe_ai_assignment.dart`): what the AI made of a template's
  ingredient lines and steps: the ingredient lines each step uses. It carries
  the key over the lines and steps it was made from (`recipeAssignmentKey`)
  and is read only while that key fits. `cookbook_new` writes it; `kochmodus`
  reads it.
- `PreparedMeal.recipeLineIcons` (`domain/recipe_line_icon.dart`): the drawn
  icon of each ingredient line's food, stored inside the template.
  `cookbook_new` writes it.
- Drawn icons (#967) for items without a picture: `inventoryItemIcon`
  (domain) names the icon an item shows: the user's own choice for its name,
  else the stored one, else that of a same-named item. `mayAskInventoryItemIcon` (domain) decides
  whose name goes to the server: never that of an AI-estimated food, and an
  item called like its printed receipt line only as a known product.
  `InventoryItemIconsController` gives the items without a
  picture their icon while the Vorrat page or the item writer watches it and
  stores it through `InventoryItemChanges.storeIcons`, which changes only the
  icon of those items in a transaction, with no history event, no undo step,
  and no message. `EatenEntryIcons` follows the diary entries eaten from the
  Vorrat that have no icon yet and stores it on them with `updateEntryIcon`
  of the calorie log. The picture of an item without a photo opens "Icon
  ändern" (`AppItemIconButton` from `lib/core/widgets`) on the item's page,
  also when it is used up. Only `updateStoredEach` and its interface,
  `InventoryItemStoredUpdateStore`, stay when the temporary migration goes in
  3.15.0: the icons are stored with them. `updateStored` and
  `updateStoredItem` go with the migration.
- `application/prepared_meal_reminder_plan_service.dart`: keeps a meal's
  plans in step with its rows (reminders while a row is open, the meal's values once
  none is). The meals controller runs it after every change of the rows
  (fill, ignore, unignore, take a food out, edit, undo of an edit); a
  failure there is logged and leaves the saved rows alone. Plans of Kochbuch
  recipes are not its job (`RecipePlanLinker`).
- `application/inventory_quick_eat_application.dart` for eating prepared
  meals from integrating features. Callers pass the `PreparedMeal` they
  show, so no server read delays the save. The calorie entry commit stores
  read the stock local-first and queue a batch, so eating also works
  offline. Item upserts and activity events also queue their
  batches without waiting for the server. The Diary "eat food" flow sizes a
  new item to the eaten amount before its only write and saves the shared
  catalog product and barcode selection in the background.
- `application/prepared_meal_cooking_service.dart`: creates a Vorrat meal from
  a Vorlage's foods with their own amounts (`cookVorlage`); rows with an assigned item use it up, the
  others stay open on the meal. The meal stays in the pot
  (`PreparedMeal.inPot`) until `finishCooking` stores its portions (or pieces,
  `PreparedMeal.servedInPieces`), empty pot weight, food weight, and a new
  name when the cook changed it.
  `PreparedMealMutationService.weighPot` stores a weighing on the eat page
  (`PreparedMeal.potWeighing`), which `InventoryQuickEatApplication` writes
  before the eat; `PreparedMealEatCalculator` counts grams from it.
  `PreparedMealMutationService.changeWeight` stores the "Gewicht ändern" of
  the meal's detail page: the same weighing, plus the weight of the whole
  meal (`PreparedMeal.finalNetWeight`).
  `PreparedMealMutationService.splitPreparedMeal` stores "Anders teilen": the
  cooked meal divided into another number of portions
  (`PreparedMeal.withPortionsSplit`). After the save it also updates the
  portions of the recipe's last cooking (`RecipeLastCookService.changePortions`)
  in every record that holds the meal (the cooking's own and those of the
  Fassungen kept from it); the split does not wait for that and does not fail
  with it.
- `RecipeLastCookService` (`application/`) writes the last cooking of a recipe
  into the documents that `recipes` owns: `record` stores what a finished run
  made (the meals, the values, and the lines with what became of each,
  `recipeLastCookLines`; a line's amount is the cook's own at the run's
  portions) under the Fassung the run started with, and `keepAs` gives the
  Fassung kept from that cooking the same record as its own, unless that
  Fassung's record is of another cooking by now. Free cooking without "Ins
  Kochbuch" records nothing. A failure never reaches the caller.
- `data/cooked_meal_repository.dart`: `addCookedMeals` ends a cook run in one
  batch: each item's stock once with the event `<cookingId>-<itemId>`, the
  meals under the given ids, the deletion of unused added items, and the
  deletion of the run through `CookRunRepository.stageDelete`. More than 500
  writes throw before anything is written. Events are create-only, so the server refuses a second finish
  of the same cooking.
- `data/meal_stock_repository.dart`: `saveStockChange` writes the changed and
  deleted items and meals and the history events in one batch, so all of it
  lands or nothing. It goes around the item and meal write queues, throws
  while signed out or above 500 writes, and only logs a server rejection.
  `PreparedMealWriter.saveMealsWithStock` works out what changed for create,
  cooking a Vorlage, edit and its undo, filling a row, unassign, unbundle and
  discard in the pot. Meal-only writes stay on `PreparedMealRepository`. A
  share given back grows only the stock; the food keeps its own values
  (K153).
- `application/prepared_meal_template_writer.dart`: the one write door for
  cookbook templates. `addFromMeal` adds a cooked meal
  (`PreparedMealTemplateCopy.asTemplate`) for the "Ins Kochbuch" switch and
  the "save as Vorlage" action; `addImportedRecipe` adds an imported recipe
  without nutrition (the writer applies the name and portion rules). Both
  throw when the save fails. `delete` and `restore` serve the Kochbuch remove
  and its undo and throw when the repository refuses.
  `PreparedMealTemplateSaveController` (`presentation/controllers/`) calls
  `addFromMeal` for the "save as Vorlage" action of the meal page and undoes
  that save; views never call the writer.
  Callers check `PreparedMeal.canBeTemplate`
  (`domain/prepared_meal_template_copy.dart`) first where the cook picks the
  meal.
- `application/prepared_meal_templates.dart`:
  `preparedMealTemplatesProvider` is the one live list of the cookbook
  templates. Services that patch one existing template in a transaction
  (`update`) or inside a cook-run workflow still write through the
  repository: the recipe draft, estimate, and assignment services
  (`cookbook_new`), `cook_run_finish_service` (`kochmodus`), and the recipe
  idea picture and the AI picture service (`cookbook_new`).
- `InventoryItemsController`
- `PreparedMealsController`
- `PreparedMealSelectionController`
- `InventoryActivityEvent` and `InventoryActivityEventRepository`
- Inventory domain types such as `InventoryItem`, `PreparedMeal`, and
  `InventoryItemEatRequest`
- Repository providers from `data/` when tests or app composition need explicit
  overrides
- `PreparedMealCover` for features that display prepared-meal thumbnails.

Callers should not assemble Inventory internal row/card widgets unless they are
already documented as a reusable presentation surface.

## Public UI

- `presentation/widgets/eat_sheet/eat_recipe_picture.dart`
  (`eatRecipePicture`, `EatRecipePicture`): the picture of a saved recipe for
  the head of an eat page, its own photo else its four heaviest ingredients.
  The diary's entry and plan pages use it.
- `presentation/widgets/eat_sheet/eat_meal_table.dart` (`EatMealTable`)
  shows the nutrition label of a Vorrat meal per portion; the item hub and
  the meal editor use it. The product search uses it for the list of the
  collected foods.
- `presentation/widgets/eat_sheet/eat_label_table.dart` (`EatLabelTable`)
  draws a nutrition table like a food label. The food pages, the diary, and
  the recipe page ("Nährwerte" of `cookbook_new`) use it, so the app has one
  table.
- `presentation/widgets/prepared_meals/prepared_meal_pending_fill_sheet.dart`
  (`PreparedMealPendingFillSheet.show`) offers the ways to fill an open row
  and returns a `PreparedMealPendingFillChoice`. The detail page of a meal uses
  it for its open rows. With `canShop` false it leaves out the shopping choice;
  with `canIgnore` it offers "Ignorieren" (`PreparedMealPendingFillIgnore`).
- `presentation/widgets/prepared_meals/prepared_meal_pending_ingredient_sheet.dart`
  (`showPendingIngredientSelectionSheet`) lets the cook check one or more
  Vorrat items for a row from a `PendingIngredientStock`
  (`application/pending_ingredient_stock.dart`) and returns their ids in the
  order checked. The candidates among `selected` start checked and come
  first.
- `presentation/widgets/inventory_list/inventory_entry_row.dart`
  (`InventoryEntryRow`, shown for an `InventoryFoodEntry` from
  `presentation/models/inventory_list_entry.dart`): one Vorrat row as the
  list shows it. An optional `status` text
  replaces the amount on the right.
- `presentation/widgets/inventory_list/inventory_sort_sheet.dart`
  (`showInventorySortSheet`, `InventoryListPreferencesBuilder`),
  `compareInventoryEntries` in `presentation/models/inventory_list_content.dart`,
  and `InventoryReceiptGroup`: the Vorrat's sort sheet with its saved
  preferences, its order, and its receipt groups. The sheet can leave out
  "Verbrauchte ausblenden". The Kochmodus picker sorts and groups with them.
- `presentation/widgets/plan_shortage_reminder_settings_builder.dart`
  (`PlanShortageReminderSettingsBuilder`) gives another feature's surface the
  day-before reminder's on/off and time with their setters, whether the
  system blocks its notifications, and a callback that opens the system
  notification settings. Settings uses it for its rows.
- `presentation/widgets/rest_to_stock_question_settings_builder.dart`
  (`RestToStockQuestionSettingsBuilder`) gives another feature's surface the
  on/off choice of the account's rest question ("in den Vorrat?") with
  its setter. Settings uses it for its row.
- `presentation/widgets/plan_shortage_reminder_listener.dart`
  (`PlanShortageReminderListener`) wraps the app in `lib/app.dart`: it keeps
  the day-before reminders for missing plan ingredients scheduled through
  `core/device/local_notifications.dart` and, on a tap, offers the missing
  ingredients through `ShoppingPlanNeedsFlow.offer`. Reminder ids are
  `100000000 + yyyymmdd` of the plan day (`domain/plan_shortage_reminders.dart`).
- `presentation/widgets/recipe_reminder_plan_listener.dart`
  (`RecipeReminderPlanListener`) wraps the app in `lib/app.dart` and keeps
  `RecipePlanLinker` running, so the own recipe plans follow what the
  household cooked, here or on another device.
- `application/recipe_picture_service.dart` (`RecipePictureService`): puts a
  picture onto a recipe and onto the meals of its last cookings.
  `saveOwnPhoto` uploads the cook's own photo (`RecipePhotoRepository`) and
  makes it the picture of the recipe; the meal it comes from keeps its own.
  It throws when the server does not have the recipe (yet); the photo card
  then offers "Erneut versuchen".
  With `replacesAssetId` the recipe only gets the photo while it still
  shows the old one. `saveOwnPhotoOfMeal` does the same for a cooked meal,
  and only when that meal belongs to the recipe's last cooking.
  `setAiPicture` puts an AI picture there, never over another picture. The AI picture is made by
  `cookbook_new`.
- `presentation/inventory_manual_product_save_flow.dart`:
  `saveManualProductResultToInventory` saves a product picked in the product
  search hub to the Vorrat: it asks for a missing barcode, then hands the rest
  to `ManualProductSaveController`. `shareCreatedManualProduct` writes a
  product with a barcode to the shared catalog at once, for "Erstellen", and
  does not wait for the network. `createdCatalogProductsProvider` remembers
  what it wrote, so entering the food adds no second entry; a failed write is
  repeated when the food is saved (#940).
- `presentation/widgets/eat_sheet/eat_top_row_layout.dart`:
  `EatTopRowLayout(whenAtStart:)` puts the day and meal control beside the
  close button, not at the right. The list of collected foods uses it.
- `presentation/inventory_manual_product_eat_completion_flow.dart`:
  `saveManualProductResultForEatFlow` eats a product picked in the product
  search hub, or plans it on a later day. When the Vorrat holds the product
  with its barcode, it asks from which pack the stock of the eat comes
  (`InventoryPackEatFlow`).
- `presentation/widgets/inventory_pack_choice_sheet.dart`
  (`showInventoryPackChoiceSheet`) asks from which Vorrat pack of a food the
  stock of an eat comes, or whether none gives it, and returns an
  `InventoryPackChoice`. The diary uses it for "Nochmal eintragen" with the packs of
  `InventorySameFoodService.loadPacksToRepeat`.
- `presentation/inventory_item_eat_flow.dart`: `InventoryItemEatFlow.eat` opens
  the eat sheet for an inventory item and logs the calorie entry; the hub,
  manual-add, and combined flows pass the item as the Vorrat list shows it
  (`InventoryItemEatController.shownStock`) as the stock. The controller stays
  alive until `confirm` or `cancel` of a calorie editor eat ran. No
  presentation flow holds a `PendingInventoryConsumption`. `logRequest` logs
  an amount picked before for an item, a plan from its stock on a later day;
  the product search hub plans a product from the Vorrat page with it after
  storing it (#946).
  `undoPlans` deletes the plans of one save for an undo, and `failureMessage` names what failed
  for an eat failure.
- `presentation/inventory_collected_eat_flow.dart`: `eatCollectedProduct`
  eats or plans a found product, `eatCollectedStock` a food from a Vorrat
  pack, both for one of several foods collected in the product search (#940).
  They ask nothing and show no message; they return the saved plans (empty
  for a diary entry, null on failure), so the search can keep the rest.
- `presentation/widgets/eat_sheet/eat_sheet.dart`: `pushEatPage` pushes the
  eat page route of an item on the root navigator, after it has read the
  food's learned servings, so the page starts right from its first frame;
  `product_search_hub` uses it. `showInventoryItemEatSheet` opens the eat sheet for an item and returns the
  entered `InventoryItemEatRequest`, with the day and meal and a
  `plansOnly` mode. The product search uses it for the page of one collected
  food.
- `presentation/models/food_pick_route_args.dart` (`FoodPickRouteArgs`):
  `genericFoodOrder` says whether the food pick asks for plain foods as
  eaten (for "Kombinieren") or as bought (for an open line of a meal).
- `presentation/inventory_stock_add_page.dart`: for a plain food counted in
  pieces (`isPlainFoodInPieces`) the page shows one piece and counts pieces
  instead of packages (#940).
- `presentation/inventory_combined_eat_flow.dart`: `InventoryCombinedEatFlow.eat`
  logs a stock item together with other stock items as one combined calorie
  entry, written in one batch with every stock change.
- `presentation/inventory_template_create_flow.dart`:
  `InventoryTemplateCreateFlow.create` opens the Vorrat in selection mode for
  "Neue Vorlage" in the Kochbuch, asks for the name, and saves the picked
  foods with all of their stock as a cookbook template; the Vorrat stays as
  it is.
- `presentation/prepared_meal_detail_flow.dart`: `PreparedMealDetailFlow.open`
  opens the detail page of a Vorrat meal with its open and ignored rows, the
  x that takes a food out again, and the meal actions.
- `presentation/prepared_meal_gone_flow.dart`:
  `PreparedMealGoneFlow.closeWhenGone` closes a meal page with "Mahlzeit nicht
  mehr im Vorrat" when its meal leaves the Vorrat; every meal page, including
  the Kochbuch's "Gekocht" page, uses it. A meal in
  `thrownAwayMealsControllerProvider`, which this device throws away whole,
  closes it without that message, because the throw-away shows its own; the
  mark ends once a page has closed on it. `closeWhenOutOfPot` closes a meal
  page with the caller's message and snack bar key when its meal leaves the
  pot while the page is open, unless the page saves it itself; the "Gekocht"
  page uses it for a meal cooked on another device. `close` takes an
  optional message and key.
- `presentation/widgets/prepared_meals/prepared_meal_split_sheet.dart`
  (`showPreparedMealSplitSheet`) opens "Anders teilen" for a meal that allows
  `PreparedMealAction.split`: the number of new portions, what one holds, and
  the button that saves them through
  `PreparedMealsController.splitPreparedMeal`. It returns the number once it is
  saved. It is the last row of the meal's portion list in the dock; when the meal
  is gone or used up while the sheet is open, the sheet closes with that page.
- `presentation/prepared_meal_pending_food_flow.dart`:
  `PreparedMealPendingFoodFlow.fill` finds a food through the food pick
  (`PreparedMealFoodSource` in `presentation/models/`), adds it to the Vorrat
  with the entered amount, and hands it to the caller. `query` starts the
  search. For a recipe line (`ingredient`, such as "250 g Mehl") the pick asks
  which food it is (`product_search_hub`'s recipe view); `need` carries the
  line's amount and unit, and a food kept in pieces without a piece weight
  starts with `pieceWeight` (`pieceWeightEstimated` marks it as only the AI's
  estimate). With `onTake` the pick also offers the Vorrat: a
  food that is in the Vorrat already (a hit, "Aus dem Vorrat nehmen", a scan
  of a pack that is there) goes to `onTake` and nothing is added or removed.
  `heldItemIds` names Vorrat items with nothing left for the line: the pick
  does not offer them, and their product goes in as a new pack.
  When `onFill` fails, the added food is removed again; `remove` does the same
  for a caller that decides later. `recount` reopens the amount page for a
  food `fill` just added ("Ändern") and saves the new stock. `add` is the
  first half of `fill` for a caller with a pick of its own (the window
  "Welches nimmst du?" of `kochmodus`): it adds the picked food with exactly
  its entered amount and says whether the cook canceled or the save failed.
- `presentation/inventory_stock_amount_page.dart` (`InventoryStockAmountPage`),
  opened by `countInventoryStockForRecipe`: asks how much of a food is at home
  for a recipe line, one big number, and returns an `InventoryStockCount`.
  `StockAmountQuestion` says what it asks: `howMuch` (the amount in the
  food's unit), `packWeight` (the app cannot tell the pack's weight), or
  `howMany` (a count of pieces). Its widgets sit under `widgets/stock_amount/`.
  `presentation/widgets/stock_amount_text.dart` (`stockAmountText`) writes an
  amount of a food for it, for `kochmodus`, and for `cookbook_new`.
- `InventoryPage.openMealId`: the Vorrat meal whose page opens once the meals
  are loaded, once per id. The route `AppRoutes.homeInventoryMealPath` sets it
  through the query parameter `?meal=<id>`; "Jetzt essen" of the cooking uses it.
- `InventoryPage.openedAfterCooking`: set by the query parameter `cooked`
  (`AppRoutes.homeInventoryAfterCookingParam`). The opened meal page then does
  not offer the recipe photo (`offersRecipePhoto` false), because the end page
  of the cooking asked already.
- `InventoryPage.header`: a notice at the top of the stock list, below the home
  shell chrome. The home shell route passes the scanner's
  `ReceiptDraftResumeHint` for unfinished receipts; Inventory does not know it.
- `presentation/prepared_meal_eat_flow.dart`: `PreparedMealEatFlow.eat` opens
  the eat sheet for a prepared meal and logs the eaten portions as one bundle
  entry.
- `PreparedMealCover` and the receipt review sheets listed above.
- `presentation/widgets/eat_sheet/eat_dock_amount.dart` (`EatDockAmount`,
  `EatDockRow`): the amount of an eat page, one number with a portion list
  beside it. A page builds it and passes it to
  `EatPageScaffold(dockAmount:)`, which puts `EatDock` directly above the
  keyboard (at the bottom of the page while the keyboard is closed): number,
  portion list (`EatDockPortionField`, last row "+ Neue Portion" or, for a cooked meal, "Anders teilen", with
  `EatDockNewPortion`), the optional bin, and the main button. The diary's
  entry and plan pages build their own and take their portions from
  `domain/eat_portion.dart` (`EatPortion`). There is no amount ruler anywhere: the rows of a combined meal
  and of the meal editor open `eat_row_amount_field.dart`, one number field.
  The Vorrat selection keeps the amounts entered before Kombinieren
  (`InventoryCombinePickFlow`, the selection state) and drops them for a
  deselected food or at the end of the selection.
- `presentation/widgets/eat_sheet/`: `InventoryItemEatSheetBody` (the eat
  page for one item, with header overrides, a custom second action, an
  optional trash button ("Aussortieren": the amount only, no reason), and a selection callback),
  `EatPageScaffold` (the day and meal control is optional; `onPlan` plans at once for that day and meal, `onPlanDays` adds an arrow that opens the days sheet, `planHidden` keeps the hidden plan button's place so the top row keeps its height), `EatPageHeader`, `EatLabelTable` (the diary's meal page uses it too; `EatLabelColumns`, eat_label_columns.dart, same folder, measures its columns, so numbers with their units and words stay whole at large text, labels move above the values when they no longer fit beside them, and the table keeps its arrangement while the amount changes),
  `EatSheetTextField`, `EatWhenMenu` (the day and meal pill, or with
  `buttonLabel` a button such as "Ändern" or, on the diary's entry and plan
  pages, "Verschieben"; the scaffold takes it as `whenButton` and shows the
  day and meal beside it as text, `EatWhenText`) with `eatWhenDayText` ("Heute" or the
  date) and `showEatPlanDayPicker` (a date picker from today on; the diary's plan
  page, the stock add page, "Nochmal planen" on the diary entry page, and
  the Kochbuch's plan of a Vorlage uses it),
  `EatPlanDaysSheet` with `showEatPlanDaysSheet`
  (`eat_plan_days_sheet.dart`, the sheet "Für welche Tage?": it shown with
  `AppSheet`, it names the food, returns the picked days and saves nothing)
  and `showEatPlanDaysMealSheet` (the same sheet with the choice of the
  meal, picked at first by the time of day, for a page without a meal of its
  own; it returns the days and the meal; the Kochbuch plans a recipe with it),
  `EatActionCard`, `EatChip`, `EatComponentsList`, `EatCountRow`,
  `EatMealPortionsRow` (the portion counter, with an optional maximum), `EatImageTile`,
  `EatInlineAmountField`, `EatFramedBox`, `EatLabelTitle`, `EatLabelInputRow`
  (one editable row of a food label), `EatTextLink`, `EatMissingValuesHint`
  with `productMissingValuesText` (the line that names a product's missing
  values), `consumedUnitSymbol`, `EatPagePlanButton` (the "Planen" pill with an
  optional days arrow; `eat_page_plan_button.dart`; `product_search_hub` uses
  it), `planDayLabel` ("heute", "morgen" or the date; `product_search_hub` uses
  it), `planSavedMessage`, `plansSavedMessage` (the snack bar text after planning:
  it names the food and the day, or the day count; `product_search_hub` uses
  it), `showPlansSaved` (that text with the food's picture and an undo;
  `plans_saved_snack_bar.dart`; `product_search_hub` uses it) and
  `formatQuickChipAmount`
  (the amount with a quarter glyph such as "½"; `eat_sheet_l10n.dart`),
  `eatPortionNames` (the names the portion list gives what the food data does
  not name: portion, piece, package and its halves; `eat_sheet_l10n.dart`; the
  diary uses it),
  `EatHead` (eat_head.dart, what the head of an eat page shows: name, nutrition
  rows, picture; the diary's entry and plan pages build it), `EatIngredientList`
  (eat_ingredient_list.dart, the frame "Zutaten" around the shared ingredient
  rows of `lib/core/widgets/ingredients/`; the diary's entry page and the
  product search's food estimate page use them), `eatMealIngredients`
  (`eat_meal_ingredients_box.dart`, the foods of a cooked meal as ingredient
  rows; the "Gekocht" page of `cookbook_new` uses it), `eatFoodPicture`,
  `eatIngredientPicture`, `eatListedValue` and `eatRowIds`
  (`eat_ingredient.dart`, what a food puts into an ingredient row; the diary
  uses them), `inventoryKcalComparison`, `inventoryItemKcalComparison`,
  `preparedMealKcalComparison` and `kcalComparisonWidth`
  (`presentation/widgets/inventory_kcal_comparison.dart`, the comparison bar
  of a Vorrat food or meal; the diary's "Aus Vorrat essen" uses them),
  `foodEstimateLevelLabel` and `foodEstimateIngredients` (the name of an AI
  food's preparation level and its ingredient rows at that level;
  `eat_food_estimate_section.dart`), so later
  features can show and edit foods in the same food label look.
- `RecipePhotoCard` and `showRecipePhotoSourceSheet`
  (`presentation/widgets/recipe_photo_card.dart`,
  `recipe_photo_source_sheet.dart`): the card "Möchtest du für das Rezept ein
  Foto hinzufügen?" with "Ja" and "Später". "Ja" asks for the camera or the
  files and saves the photo through `RecipePictureService.saveOwnPhoto`; an
  error stays in the card with "Erneut versuchen". The card shows only for a
  recipe without an own photo: an AI picture is no photo. "Später" holds for
  this card only. Three places show it: the eat page of a cooked meal
  (`PreparedMealEatHeader`, for the recipe of the meal's last cooking), the
  end page of `kochmodus`, and `cookbook_new`'s "Gekocht" page after "Ins
  Kochbuch". `onDone` runs once when the card is through ("Später" or a saved
  photo); "Gekocht" closes itself with it. The eat page leaves it out when
  `PreparedMealActions.offersRecipePhoto` is false.
  `PreparedMealTemplateSaveController.shareRecipePhoto` saves the meal's photo
  as the recipe's own (`RecipePictureService.saveOwnPhotoOfMeal`); a failure is
  only logged.

## Rules

- Two kinds of document share `users/{uid}/global_food_item_serving_prefs`,
  told apart by the item key. Per food (fingerprint, and global id when it
  has one) one document keeps the total eaten last time, in g or ml, and the
  name of the portion it was counted in; the eat page starts with it and
  lists it as "Zuletzt". A portion the user names with "+ Neue Portion" is a
  document of its own (item key `portion_…`, amount, unit, label), one per
  food and name, read back by the food's fingerprint through
  `OwnServingPortionRepository`. It belongs to the user,
  not to a pack or the household. The shared serving votes are separate.
- After an eat that takes from the Vorrat and leaves the food at or below the
  "Fast leer" mark, the app shows it with its picture, asks "Auf die
  Einkaufsliste setzen?" and can put the food on the shopping list. It asks once until the food is
  restocked, and not when the food is on the list already.
- `domain/product_missing_values.dart` is the one completeness check for a
  product: the seven EU label values, and the package size where stock
  matters. A size in pieces counts only with grams per piece (a serving in g
  or ml). Every missing-values hint uses it, also the "Nährwerte
  unvollständig" note of a meal ingredient, and so will the search list.
- A recipe line takes a food into the Vorrat without a question when the
  app knows its amount: a food with a package size enters as one full pack
  (`recipeFullPackAmount` in `product_search_hub`). The amount page opens only
  for a food without a package size, for a food kept in pieces without a piece
  weight on a line in g or ml, or behind "Ändern". A food without a package
  size that gets a piece weight there is stored as a piece item
  (`inventoryPieceAmountScale`), the weight as its serving quantity. The eat
  page has no stock mode: it only logs what is eaten.
- `preparedMealNutritionFactor` is the one factor from an item's per-100
  values to a meal food's nutrients: grams or ml per 100, also for pieces with
  a piece weight (their weight in grams per 100), else the label once per
  piece. The meal editor's draft follows it.
- A Vorrat meal stores only energy and the macros. Its other nutrients come
  from the label of each ingredient's source item
  (`PreparedMealComponent.nutritionFacts`), scaled like the stored totals.
- `domain/prepared_meal_rules.dart` is the one place that decides what a
  Vorrat meal allows now: eat only when it is out of the pot, has no open
  rows and has portions left; plan when it has no open rows and portions
  left, also as a share of a meal in the pot; ingredients stay editable until
  the first portion is gone. Sheets, the Kochbuch, the diary picker, plan
  accept and the commit store ask it instead of combining the meal's flags.
  `withPortionsTaken` is the one portion change: eating, throwing away and
  taking portions back all go through it. `ingredientsGrams` (the sum of a
  combined meal's ingredients) and `hasIngredientsSumWeight` (the weight is
  only that sum, so `withComponents` recomputes it when the foods change)
  live here too. `editedWholeWeight(portions)` is what the whole meal will
  weigh once the meal editor saved it (null when the weight follows the
  ingredients or there is none). The editor's table passes it to
  `EatMealNutrition.combine(grams:)`, so the table and the saved meal show
  one weight (K160). `withTotalPortions` is the meal editor's change of the
  number of portions, used by the save and by that rule: with every portion
  there it keeps a weighing and scales it as `withPortionsSplit` does; with
  portions eaten, a new number voids it. `withWeightLeft` is the one
  change of the meal's weight after "Gekocht": the grams of food left with
  the portions left when the cook weighed (the weight dialog's meal, so an
  eat in between does not move them), and the whole meal scaled from them;
  nutrients and diary entries stay. The weighing on the eat page
  (`withFoodWeighed`) keeps the weight from "Gekocht".
- A cooked meal is divided anew ("Anders teilen", `PreparedMealAction.split`,
  `withPortionsSplit`) only while every portion of it is there, it is out of
  the pot, in portions, and has no open row. The food, its nutrients, and its
  weight stay; only the portions change, and a weighing counts its portions
  anew. "Every portion is there" (`PreparedMealRules.hasEveryPortion`, also for
  "editIngredients") holds up to a rounding rest
  (`preparedMealPortionRest`, 1e-9): eating by grams and giving it back leaves
  rests such as 5.999999999999999 of 6, and without the tolerance "Anders
  teilen" and the ingredient edit would stay off after the entry is deleted. A
  meal with every portion left again drops that rest. The commit store of a
  diary entry uses the same tolerance, so an entry eaten by grams can always be
  deleted again. Afterwards the eat page's amount is one portion again. The reason is
  the return of a portion: after eating, deleting the diary entry could give
  the right food back only with a new stored field, which older app versions
  would misread, or with a second meal for the rest; and a second meal cannot
  carry the plans of other household members, which only their owner can read
  or change. Splitting after eating needs its own decision.
- `domain/prepared_meal_rows.dart` moves a meal's rows: open rows keep the
  meal from being eaten, ignored rows stay on it and count for nothing.
  A food remembers the row it fills (`PreparedMealComponent.openRow`, its
  share of the row when several foods fill it); taking it out of the meal,
  on the detail page or in the editor, opens that row again and gives its
  stock back. Meal totals are always summed from the foods, never patched,
  so taking a food out restores the totals from before it came in.
- A new manual product keeps its pending id until its catalog write
  succeeds (`application/manual_product_catalog_service.dart`); only then the
  barcode is recorded and the Vorrat item points at the catalog product,
  through the Vorrat queue. Offline, the product stays private (#806).
- `domain/food_sharing.dart` is the one place that decides what saving a
  picked food shares with other users: a catalog product, a barcode
  candidate, and whether the item points at the catalog id at once. The
  manual save and the product swap only carry out its answer, and both
  share alike. A product the user typed without a search hit reaches the
  catalog only with a barcode; without one it stays the user's own.

- Running cook runs count as "verplant"
  (`InventoryPlanDemand.runReservedByItemId`, capped at the stock the plans
  leave) and appear in the Verplant filter. They change nothing that is
  missing: no shopping suggestion, no reminder.

## Providers

- Repository providers live in `data/`.
- Use-case/service providers live in `application/`.
- Controller providers live in `presentation/controllers/`.
- `application/inventory_entry_amount_service.dart` changes the amount of a
  diary entry: items measured in grams or milliliters consume or return the
  difference in the same write as the entry, while items counted in pieces
  keep their stock.
- `provider/` is legacy and should stay empty; do not add new files there.

## Inventory Activity

Activity events are append-only household timeline entries stored under the
active household. They record shared stock facts only: actor, item,
amount, timestamp, and before/after stock. Personal calorie diary data remains
owned by `calories` and is not exposed through the activity timeline.

## Shopping Recommendations

- `domain/inventory_replenishment.dart` aggregates product batches by brand and
  product-name matching. Exact names and sufficiently specific whole-word
  variants such as `Eiweißbrot` and `Eiweißbrot - Proteinkorn` share their stock
  total. Partial words and short generic names do not match. Distinct nonempty
  receipt IDs within 180 days are purchase evidence; manual additions and
  duplicate rows on one receipt do not inflate frequency. Only retained
  inventory records can contribute receipt evidence.
- Remaining amounts are normalized to pack equivalents across all batches.
  At most 0.25 packs with activity in the last 60 days triggers replenishment.
  Empty stock is labeled separately from a small positive remaining amount. Additional
  full batches prevent false low-stock suggestions. Deposits, discounts and
  future entries are excluded. Low stock sorts before purchase frequency.
- A food that was only made to eat it at once into the diary
  (`InventoryItem.neverStocked`) is never suggested and never asks about the
  Vorrat running low.
- A food made only for a cooking (`InventoryItem.neverStocked`, kept in the
  component snapshot) never takes from and never gives to the Vorrat from a
  meal, whatever is changed: "Auflösen", discard, taking it out, editing amounts
  or portions, and undoing an edit (`prepared_meal_inventory_math.dart`,
  `prepared_meal_edit.dart`, `prepared_meal_edit_components.dart`).
- `application/inventory_shopping_suggestions.dart` owns the live repository
  input and adapts these facts to shoppinglist's public suggestion model. It
  also provides `inventoryShoppingImagesProvider`, the image of each Vorrat
  item by item id. `InventoryReplenishment.stockedLast` is the item stocked
  last among equal ones. Suggestions and plan needs carry a `stock` link,
  built with `shoppingStockLinkOf`.
- `InventoryShoppingListPage` injects that source and retry action into the
  finished shopping page, together with the item images. Shoppinglist
  does not import inventory.

## Accepted Dependencies

Inventory currently has explicit dependencies on:

- `auth` and `household` for current data owner resolution.
- `calories` for meal type, calorie entry handoff, and prepared meal calorie
  logging. `application/inventory_calorie_nutrient_details.dart` maps an
  item's label nutrients into the calories `CalorieNutrientDetails` so logged
  entries keep them. `calorieNutrientDetailsOfMeal` does the same for the
  entry or plan of a cooked or combined meal, with the values some food does
  not list marked as minimums (`atLeast`).
- `shoppinglist` for add-to-shopping-list actions from inventory rows.
- `recipes` for template ingredient parsing.

These dependencies are migration-reviewed. New dependencies should be added only
with a README note and should avoid new cycles.

## Tests

Inventory tests live under `test/features/inventory/`. Controller tests live
under `test/features/inventory/presentation/controllers/`.

## Migration Notes

- Legacy controller files were moved from `lib/features/inventory/provider/` to
  `lib/features/inventory/presentation/controllers/`.
- Manual Riverpod providers were migrated to code-generated providers where the
  feature owned the implementation.
- Hand-written UI `part` files were split into normal widget files. Generated
  `*.g.dart` and `*.freezed.dart` parts remain allowed.
