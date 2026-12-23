# Shopping List

## Purpose

Shopping List keeps the household's grocery list and the user's private
one: what to buy and how many, what was bought last, saved favorites, and
products that come back on a schedule. The list has two states, "Zuhause"
(adding and changing) and "Im Laden" (ticking off).

## Owns

- Shopping list items with their favorite and recurrence settings, stored
  encrypted with the household key, and private items stored under the user
  encrypted with the user's data key. An entry stores `added_at` (the list
  stands in this order), `done_at` (when it was ticked off last) and
  `recipes` (the recipes it is on the list for).
- An entry is open (on the list), ticked off (under "Zuletzt verwendet"), or
  archived (saved as a favorite or schedule, not on the list).
- The product catalog (known product names, German and English) and the
  name lookup on it.
- The list import: reading a pasted or photographed list with the
  `shopping-list-import-template` AI template and the review before adding.
- List saves: the one writer and queue for every save of the list.
- List mutations: adding and merging products, quantities, ticking off and
  bringing back, reverting an addition, and the calendar recurrence rules.
- The list shown (household, private, both), kept on the device.
- The list page view (`shoppingPageView`; `shoppingTrayListsProvider` holds
  the three words of the tray apart from it, and
  `ShoppingOwnAdditionsController` tells the page to scroll after an own add):
  the open entries in the order of adding, the recipe
  chips, the ticks not saved yet, the counts per list, and the tiles of the
  tray ("Zuletzt verwendet", "Favoriten", "Geht aus"). Widgets only render
  it.
- What a typed text becomes: name, count and note, and the hits for it.
- Adding products by name for later features. Each name takes the catalog
  name and merges into the entry on the list, and the entry's `sources` tell
  a repeat from the same source (a cook run, a meal row) from a new one,
  which is skipped.
- The drawn icon of an entry (#967), stored on the entry and shown while no
  Vorrat image is there.
- The shopping list page, its widgets, and its controllers.

## Does Not Own

- Inventory stock and the purchase interpretation of a list entry.
- Recipe and cooking ingredient parsing.
- Household membership and the household key.
- The drawn icons themselves and the server that names them (`core`).

## Public UI

- `ShoppingListPage` takes the `suggestions` of a later feature as
  `ShoppingSuggestion` values (what the plans need and the stock runs out
  of; they fill "Geht aus" and "Zuletzt verwendet" and the hits while
  typing), an `onRetrySuggestions` callback for the time they failed to
  load, and `stockImages` by item id. Inventory composes it as
  `InventoryShoppingListPage`.
  `ShoppingListItem.stock` links an entry to its Vorrat item and keeps its
  image, and `ShoppingListController.keepStockImages` keeps that stored
  image current. It writes only `image_url`, on the entries concerned,
  through `ShoppingListRepository.updateStockImages`: a transaction like the
  icons', not a save of the list through `ShoppingListWriter`.
- `shoppingSuggestionsWithPlan` (application) puts what the plans need in
  front of the suggestions, once per food, with `plannedFor` and `recipe` set
  from its first meal. `groupShoppingPlanNeeds` (application) groups
  `ShoppingPlanNeed` values by day and meal and drops foods that are already
  on the list.
- `ShoppingHeaderTool` (presentation/widgets) is the header tool that opens
  the shopping list. The diary, inventory, and cookbook_new headers use it.
  A badge shows the count of open entries on both lists, "99+" from 100.
  With `onlyWithOpenEntries` it hides while nothing is open.
- `showShoppingListImport` opens the list import.
- `shoppingItemIcon` (domain) names the drawn icon an entry shows: the user's
  own choice for its name, else the stored one, else that of a same-named
  item. An entry's picture shows its product image, else that icon, else
  its initial. `ShoppingPicture` (presentation/widgets/shopping_page) draws
  it on the tile on "Zuhause", the row "Im Laden" and the tray tiles;
  `ShoppingEntryPicture` (presentation/widgets) draws it in the header of the
  details sheet.
  `ShoppingItemIconsController` gives the entries without an image their icon
  while the list page watches it and stores it on the entry, without a
  message, in a transaction that changes only the icon. An entry taken from
  the Vorrat takes the icon of its item. The picture of an entry without an
  image opens "Icon ändern" (`AppItemIconButton` from `lib/core/widgets`) in
  the details sheet; a choice for an entry of the private list stays private.
- `ShoppingPlanNeedsFlow.offer` asks whether a plan's missing foods go on
  the list, each one tickable, and adds the ticked ones with their day and
  meal, Vorrat item, and recipe. `cookbook_new` calls it after planning a
  recipe. With `offerNeverAsk` it adds a "Nicht mehr fragen" button and
  returns whether the user picked it; inventory's day-before reminder turns
  itself off then.
- `ShoppingListNamesService` (application) puts products on the household
  list by name: `add` (inventory's "bald leer" question), `addMissing` and
  `addMissingLines` (a prepared meal's row, a Kochmodus pause), and the
  questions `isListed` and `listedKeys`. `ShoppingListController.addItem`
  and `addItemWithRevert` add with a `ShoppingListRevert`; inventory's
  "buy again" uses them through `addSourceItemToShoppingList`, and
  `activeShoppingListItemKeys` and `sourceItemInActiveShoppingList` tell
  inventory what is listed.

## Rules

- An entry is open, ticked off (`isDone`), or archived. Only open entries
  count as "on the list" for plan needs, suggestions and additions from
  other features. A ticked entry keeps its amount and note until it comes
  back.
- The open entries stand in the order of `added_at`, the oldest first;
  entries added at the same time stand by name. An entry without a time (from
  before the update) counts as added before everything else. A raised entry
  keeps its place; one that comes back stands last.
- "Zuletzt verwendet" holds the ticked entries, the last ticked first, then
  Vorrat items that are used up, then nearly empty ones. A name shows once,
  and not while it is on the list. "Geht aus" holds what the plans need,
  then what runs out. "Favoriten" holds every favorite from A to Z, also
  while it is on the list.
- Each word of the tray shows 40 tiles until the user unfolds it. The tray
  has three sizes: compact, normal, large.
- Recipe chips filter the open entries by the recipe they are on the list
  for. An entry for two recipes shows under both. There are no chips while no
  open entry has a recipe.
- A text typed in the tray reads a count at the front or the end ("2 Milch",
  "Milch 2", "3x Milch") as the quantity and an amount ("Hack 500 g") as the
  note. A comma ends an item unless it is part of a number. Only a hit is
  taken as a catalog name; a text with no hit is added as typed.
- There are no shelves. The catalog keeps names only, and a shelf that the
  import reading returns is ignored.
- Adding a product that is open puts the quantity on top. Adding one that is
  ticked off or archived brings it back as the newest entry with the new
  quantity alone. A due schedule does the same with the schedule's quantity.
- Taking a favorite with a quantity over one, a note, a plan or a recipe off
  the list asks first (`shoppingRemovalLosesSomething`).
- A new entry goes on the private list only while the private list is shown;
  in "both" it goes to the household. Adding merges only within the same
  list.
- Removing or clearing a saved product archives its entry and keeps the
  favorite and the schedule. Re-adding reuses the same entry and never
  duplicates an active item.
- Recurrence uses a local calendar interval of 1 to 365 days, a quantity of 1
  to 999, and a first due date. Due entries reactivate once at load, on
  resume, and at the next midnight. Missed intervals advance to the next
  future date without a backlog. Active quantities stay unchanged.
- Configuring a schedule and applying it when already due is one serialized
  save. A failed save rolls both back for a later retry. Widgets only submit
  the settings; activation does not depend on the widget staying mounted.
- Every save replaces the whole list in one serialized write, the household
  part and the private part each. `ShoppingListWriter` is the only caller of
  `ShoppingListRepository.saveAll`: the page controller and the name
  service (low stock, prepared meals, Kochmodus) save through its one queue,
  and the live controller gets each saved list at once. The writer provider
  is auto-dispose and does not hold itself alive. Every caller that writes
  holds the service for its whole operation (`ref.listen` or
  `ref.whileAlive`), as `KochmodusController.pauseForShopping` does; the
  header tool watches the controller on the main tabs. Known limit: when the
  calling controller is rebuilt in the middle of a write, its hold ends.
  While the user is signed out or the household key is not
  ready, reads return no items and writes fail. Without the user's data key
  there are no private items, and a save that holds one fails. A renewal
  save at build time keeps the private entries when the private list is
  unreadable.
- `shoppingEntryMatches` is the one name-only rule that compares a list
  entry with a product, for every caller: the name, trimmed and
  case-insensitive; the brand never counts. The "already on the list" keys
  (`activeShoppingListItemKeys`, `listedKeys`) are plain normalized names
  (`Set<String>`), and `isListed(name)` asks by name only.
- `ShoppingListAddition.mergeAddedItem` looks at the entries of the same name
  on the same list (household or private). When one is open, it is raised:
  the same brand first, else the first. It keeps its own name, brand and
  price; the added price counts only for an equal brand. Its note grows by
  the new note, its recipes by the new recipe. When none is open, a ticked or
  archived entry of the same name and brand comes back (any brand when the
  addition has none), takes the new note, plan and recipe alone, and stands
  last; anything else becomes a new entry.
- The names service skips a line for a source (K58) when any open entry of
  the name already carries that source.
- A start of the list controller that was replaced or never received the
  stored list stores nothing: `ShoppingListSubscription.start` returns null
  when replaced or stopped, and `renewStoredShoppingList` asks `mayStore`
  right before its save.
- A line from a recipe or a cook run brings the drawn icon it showed onto the
  entry it joins.

### Ways onto the list

Every way merges by name (see Rules). What each passes on:

| Way | Passes on |
| --- | --- |
| Typing or a tile in the tray | name, quantity, note; a tile of "Geht aus" also its plan note, Vorrat item and recipe |
| Bringing back from "Zuletzt verwendet" | name, brand and image; amount, note, plan and recipe start fresh |
| "Zurückholen" "Im Laden" | the entry as it was, with everything |
| `ShoppingPlanNeedsFlow.offer` | name, brand, day and meal, Vorrat item, recipe |
| Inventory's "buy again" and "bald leer" question | name, brand, Vorrat item; no recipe |
| `addMissing` for a prepared meal's row | line text, `source` (meal and row), the meal's name as recipe, drawn icon |
| `addMissingLines` for a Kochmodus pause | line text, `source` (the run), the run's name as recipe, drawn icon |
| The import | name, brand, note, quantity; no recipe |
| A standing order that is due | the schedule's quantity; no recipe |

### Temporary Code

Each piece goes in the version named.

- 3.14.0: `migrateStoredShoppingListItem` (the `is_done` field, added in
  3.11.0), `ShoppingListRepository.holdsUnmigratedItems` and
  `ShoppingListRewriteGate` (they keep an app below the minimum version from
  rewriting entries without `is_done`), and the empty-list read of `sources`
  in `shoppingStringListValue` (3.11.1).
- 3.15.0: `migrateStoredShoppingListTimes` (the fields `added_at` and
  `done_at`, added in 3.12.0) and `shoppingShelfCleanup` with
  `ShoppingShelfChoiceRepository` (it deletes the stored shelf choices of the
  household once, added in 3.12.0). `addedAt` and `doneAt` stay optional for
  good: an entry that cannot be read is skipped, and the next save would
  delete it.
