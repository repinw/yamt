# Domain Glossary

The words the app and its code use for the food a user owns and eats. Code
names are in parentheses.

- **Vorrat** (inventory): the food a household has at home. An item
  (`InventoryItem`) counts pieces or holds an amount in g or ml. A Vorrat
  meal (`PreparedMeal`) is cooked food kept in portions.
- **Portion** (portion): one equal share of a cooked meal, also when it is
  filled into a container. Texts never call that share "Dose": "Dose" is a
  can of food, such as "1 Dose Mais".
- **Tagebuch** (diary, calories): what a user ate, one entry
  (`CalorieEntry`) per food or meal and day. Entries are private to the user;
  the Vorrat belongs to the household.
- **Plan** (planned entry, `PlannedEntryRepository`): a `CalorieEntry` on a
  future day, stored apart from the diary. It takes no stock.
- **Rezeptplan** (recipe plan): a Plan of one portion of a recipe, made in
  the sheet "<Name> planen". It counts the recipe's values (last cooking, else
  estimate "≈"), never Vorrat foods found by name. After a cooking it is
  linked to a portion of the cooked meal ("Gekocht, im Vorrat"); only a
  linked plan takes stock when it is ticked off.
- **KI-Bild** (AI picture, `recipe_ai_pictures`): the picture the app makes
  for a recipe without a picture. It costs money, so tries are counted and
  limited. It is no photo: the card asks for the cook's own photo
  (**Eigenes Foto**) while only an AI picture exists, and an own photo always
  wins.
- **Reservierung** (pending consumption, `PendingInventoryConsumption`):
  stock held back for an eat that is not saved yet. It is committed with the
  diary entry or released when the eat fails or is cancelled.
- **Eintrag mit Vorrat-Abzug** (stock-taking entry): a diary entry that took
  stock from the Vorrat. It keeps the amount it took
  (`sourceInventoryAmountToRestore`), so deleting it can give the stock
  back. Inventory owns these entries: `InventoryEatService` saves them
  together with their stock in one write,
  `InventoryEntryAmountService` changes their amount together with the
  stock, and `InventoryEntryDeleteService` deletes them together with their
  Rückbuchung.
- **Rückbuchung** (restore): giving the stock of a deleted or reduced
  stock-taking entry back to the Vorrat.
- **Utensilien** (kitchen utensils, `KitchenUtensil`): the pots, pans, and
  dishes a household cooks in, each with its empty weight. The area is always
  called Utensilien; "Topf" names a single one while cooking.
- **Einkaufsliste** (shoppinglist, `ShoppingListItem`): what the household or
  one user has to buy. An entry is open, ticked off, or archived (saved as a
  favorite or Dauerauftrag, not on the list). There are no shelves.
- **Zuhause** and **Im Laden**: the two states of the list page. "Zuhause"
  adds and changes entries; "Im Laden" ticks them off in the shop.
- **Ablage** (tray): the panel at the foot of "Zuhause" with the input and
  the words "Zuletzt verwendet", "Favoriten" and "Geht aus".
- **Zuletzt verwendet**: the ticked-off entries, the last first, then Vorrat
  items that are used up or nearly empty. A tap puts one back on the list.
- **Geht aus**: what the planned meals need and the Vorrat cannot cover, then
  Vorrat items that run out.
- **Letztes Kochen** (last cooking, `recipe_last_cooks`): the record of what
  the most recent cooking of a recipe or Fassung gave: values per portion,
  date, and lines. The recipe page shows these values for the shown version.
  Before the first cooking it shows an estimate, marked with "≈".
- **Favorit** (favourite): a recipe the cook marked with the heart; it has a
  card under "Favoriten" in the Kochbuch, for everyone in the household. The
  stored field is `pinned`.
- **Rezept** (recipe, `PreparedMeal` in the Kochbuch): what a dish needs and
  how it is cooked. Its name and photo hold for all its Fassungen.
- **Original**: the recipe as it was imported or first written. A change to
  ingredients, amounts, portions, or steps never alters it.
- **Fassung** (recipe version): a copy of a recipe with its own changes, kept
  under its own name beside the Original. It has its own nutrition.
- **Wie letztes Mal** (as last time): the version of a recipe made from what
  its last cooking put into the pot, with its portions. It replaces itself with every cooking and
  is no Fassung until the user keeps it as one.
- **Kochvorgang** (cooking, `CookRun`): one cooking from "Vorbereiten" to the
  end. What the cook changes in it holds for this cooking only.
- **Austauschen** (swap): another food takes the place of an ingredient, which
  then carries the new name ("Chinakohl", "statt Spitzkohl").
- **Nicht wiegen** (not weighed): the ingredient goes into the pot without
  being weighed and counts with an estimate ("≈"). It takes nothing from the
  Vorrat, unless the line already has a food from there. Not the same as
  **Weglassen**, where it does not go into the pot.
- **Meldung** (feedback report, `FeedbackReport`): a text with up to three
  pictures that a user sends to us from the app. We can read it, unlike the
  encrypted diary. Its state is Gesendet, Gelesen or Behoben, and it can carry one
  answer from us. Not a chat, and not an error message of the app.
