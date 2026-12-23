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
