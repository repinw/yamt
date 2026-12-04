# Scanner – Acceptance Criteria

## Document scanner (#984, with #764)

Sources used below:

- **Issue** = GitHub issue text of #984 ("Dokumentscanner öffnet seit
  Paket-Upgrade nur die normale Kamera") and #764 with its comment on
  master 31940cef4 (PR #768).
- **User 2026-12-04** = the user's report: "das interface für dokument
  scannen ist seit letztem update vom dokumentscanner nicht mehr erreichbar.
  es öffnet sich die normale kamera".

The document scanner is shared: the same behavior holds wherever a scan
starts (receipt scan in the Vorrat, product photo, "Zettel scannen" in the
shopping list, ingredient list scan in the new cookbook) (issue #984).

### K1 – "Scannen" opens the document scanner, not the plain camera
Source: issue #984; issue #764 and its comment (PR #768); user 2026-12-04.
Given: I start a scan in any of the places above.
When: the scanner opens and I finish or leave it.
Then:

| Situation                                              | Expected                                                  |
| ------------------------------------------------------ | --------------------------------------------------------- |
| Device has the document scanner, it works              | The document scanner with edge detection opens; the plain camera does not |
| I scan 1 page and confirm                              | That page comes back as the photo                          |
| I cancel the scanner                                   | I am back where I started, with no photo; no camera opens  |
| The scan ends with OK but 0 pages (not a cancel)       | The plain camera opens, so the photo is not lost silently (#764) |
| Device has no document scanner, or the scanner fails   | Android: the plugin's own crop screen opens; iOS, or a failing scanner: the plain camera opens |

Must not happen: after a package upgrade, every scan falls back to the plain
camera without anyone noticing (issue #984: a test compares our scanner call
with the package's own call, and a broken call shows an error, not the camera).

Phone only: that the native scanner really shows edge detection, and the
three places named in #984 (receipt, product photo, Einkaufszettel) open it
on a real phone.
