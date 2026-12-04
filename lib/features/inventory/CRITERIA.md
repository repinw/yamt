# Inventory – Acceptance Criteria

## Old piece items and the diary (finding "diary-writer-drops-piece-scale")

Sources used below:

- **Finding** = "diary-writer-drops-piece-scale" in the Kochmodus read-only
  check of 2026-11-13: an old Vorrat item counted in "Stück", stored before
  the app saved a piece scale, shows 1000 times its stock after the cook eats
  from it through a diary entry, or after a diary entry that took from it
  gives stock back.
- **User 2026-12-04** = the user's yes to fix it (relayed by the orchestrator
  session).

### K10 – The diary keeps an old Stück item at its real count
Source: finding "diary-writer-drops-piece-scale"; user 2026-12-04.
Given: an old Vorrat item "Eier" in Stück, stored before the app saved a piece
scale, with 6 of 6 Stück. Nothing has been cooked from it since.
When: the diary takes from it or gives back to it.
Then:

| Step (in order)                                           | Vorrat shows "Eier"  |
| --------------------------------------------------------- | -------------------- |
| Start                                                     | 6 of 6 Stück         |
| I eat 1 Eier from the diary                                | 5 of 6 Stück         |
| I delete that diary entry                                  | 6 of 6 Stück         |
| Again from 6 of 6: I eat 1                                 | 5 of 6 Stück         |
| The Kochmodus then offers "Eier" for "3 Eier"              | 5 Stück available    |

Must not happen: after any of these steps the stock jumps to thousands of
Stück (e.g. 5000), or the Kochmodus offers more eggs than the 6 that were
there.

Phone only: a regression check on a current (new) Stück item, because an old
item without a piece scale cannot be made on the phone: eat 1 from the diary,
delete the entry, and the Vorrat shows the same counts as above.
