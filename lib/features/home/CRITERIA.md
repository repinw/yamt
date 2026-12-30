# Home – acceptance criteria

Criteria for the bottom bar and the tab headers (issue #1002). The diary page
header and the meal header are in `lib/features/diary/CRITERIA.md`.

Mocks: `Leiste2.dc.html` (bottom bar 2b), `Schnell-D.dc.html` and
`Schnell-D-Tabs.dc.html` (variant D, tab headers). Where a mock and issue
#1002 disagree, the issue wins.

## Untere Leiste

### K1 – Four tabs in normal case
Source: issue #1002; mock Leiste2.dc.html.
Given: I am in any tab.
When: I look at the bottom bar.
Then: it shows the four tabs "Tagebuch", "Vorrat", "Kochbuch", "Fortschritt" in this order, written in normal case (not "TAGEBUCH").

### K2 – The bar floats as a capsule beside its own button
Source: issue #1002; mock Leiste2.dc.html; user decision 2026-11-19 (variant 2b).
Given: I am in any tab.
When: I look at the bottom bar.
Then: the four tabs lie in a floating capsule; the selected tab has a soft background and a lime icon; a separate lime button sits to the right of the capsule.
Phone only: how floating, soft and lime look on the screen.

### K3 – The lime button carries a plus and the tab's word
Source: issue #1002; mock Leiste2.dc.html; user decision 2026-11-19 (variant 2b). Kochbuch row: user decision 2026-11-25 ("ja genau" on "Taste + Rezept offen"); mock K-FAB; cookbook_new B4 (the button opens the menu "Neues Rezept").
| Selected tab | Word under the plus |
| ------------ | ------------------- |
| Tagebuch     | Essen               |
| Vorrat       | Hinzufügen          |
| Kochbuch     | Rezept              |
| Fortschritt  | Erfassen            |

### K4 – The lime button keeps its size for every word
Source: issue #1002; user decision 2026-11-19 (variant 2b). Word "Rezept": user decision 2026-11-25 ("ja genau" on "Taste + Rezept offen"); mock K-FAB; cookbook_new B4.
Given: I switch between the four tabs.
When: the word on the lime button changes from "Essen" to "Hinzufügen", "Rezept" or "Erfassen".
Then: the button has the same width and height in all four tabs.

### K5 – The lime button opens the tab's actions
Source: issue #1002. Kochbuch: user decision 2026-11-25 ("ja genau" on "Taste + Rezept offen"); mock K-FAB; cookbook_new B4.
Given: I am in a tab.
When: I tap the lime button.
Then: the actions of that tab open, the same ones the plus button opens there today.
In Kochbuch the button opens the menu "Neues Rezept" (entries as in cookbook_new B4).

## Köpfe der Tabs

### K6 – Menü button top left in every tab
Source: issue #1002; mocks Schnell-D.dc.html, Schnell-D-Tabs.dc.html; user decision 2026-11-19.
Given: I am in Tagebuch, Vorrat, Kochbuch or Fortschritt, also when the Vorrat holds no food at all.
When: I look at the top left of the page.
Then: the menu icon shows with the word "Menü" under it, written in normal case (not "MENÜ").

### K7 – The Menü button opens the same side menu from every tab
Source: issue #1002; user decision 2026-11-19 ("lass Menü wie es ist").
Given: I am in Tagebuch, Vorrat, Kochbuch or Fortschritt.
When: I tap "Menü".
Then: the side menu opens, unchanged from the one the diary opens today.

### K8 – Where Einkauf shows in the headers
Source: issue #1002 ("Ist der Einkaufszettel leer, steht Einkauf nur im Vorrat"); user decisions 2026-11-19 ("Fortschritt braucht keinen Einkauf"; "wenn kein Einkauf im Warenkorb ist, dann wird es nur auf Vorrat angezeigt"); user decision 2026-11-20 (ticked items).
"Empty" means: no item that is not ticked off; a list whose items are all ticked off (in the cart) is empty.
The Tagebuch row holds for today's date; on another day see diary R4.
| Tab         | Shopping list has open items | Shopping list is empty |
| ----------- | ---------------------------- | ---------------------- |
| Tagebuch    | Einkauf shows                | no Einkauf             |
| Vorrat      | Einkauf shows                | Einkauf shows          |
| Kochbuch    | Einkauf shows                | no Einkauf             |
| Fortschritt | no Einkauf                   | no Einkauf             |
| Tagebuch, 3 items all ticked off | — | no Einkauf          |
| Kochbuch, 3 items all ticked off | — | no Einkauf          |
| Vorrat, 3 items all ticked off   | — | Einkauf shows, no number |
| Vorrat holding no food at all    | Einkauf shows | Einkauf shows, no number |

### K9 – Einkauf opens the shopping list
Source: issue #1002 ("Im Vorrat ist er schon heute da, ins Tagebuch und ins Kochbuch kommt er neu"); user decision 2026-11-19 (shopping list in quick reach).
Given: Einkauf shows in the header of Tagebuch, Vorrat or Kochbuch.
When: I tap it.
Then: the shopping list opens, the same one Einkauf in Vorrat opens today.

### K10 – Einkauf stands rightmost in the header
Source: issue #1002; mock Schnell-D-Tabs.dc.html; user decision 2026-11-19.
Given: Einkauf shows in a header.
When: I look at the tools in that header.
Then: Einkauf is the last tool on the right; in Vorrat it stands after "Verlauf".

### K11 – Einkauf shows the number of open items
Source: issue #1002; mocks Schnell-D.dc.html, Schnell-D-Tabs.dc.html (badge "7"); user decision 2026-11-19 ("das ist aber gut"); user decision 2026-11-20 (no "0", "99+").
Open means not ticked off.
| Open items on the list         | Badge on Einkauf |
| ------------------------------ | ---------------- |
| 0 (empty, or all ticked off)   | no badge, never "0" |
| 1                              | 1                |
| 7                              | 7                |
| 99                             | 99               |
| 100                            | 99+              |
| 250                            | 99+              |
Changed 2026-12-30 (source: board 3, variant A, user 2026-12-30 "3a", #1021): the number stands beside the cart, no longer on it. The cart and the number are both seen whole, also at "99+" and at text size 2.0, and the words of all tools stay on one line. The screen reader reads "Einkauf" and the number as before.

### K12 – The count adds up both lists
Source: issue #1002; user decision 2026-11-19 (household plus private); user decision 2026-11-20 (ticked items not counted, "99+").
| Situation                                     | Number on Einkauf |
| --------------------------------------------- | ----------------- |
| no household, private list 7 open             | 7                 |
| household list 3 open, private list 4 open    | 7                 |
| household list 3 open, private list 0 open    | 3                 |
| household list 0 open, private list 1 open    | 1                 |
| private list 5 items, 2 of them ticked off    | 3                 |
| household list 60 open, private list 40 open  | 99+               |
| household list 2 ticked off, private list 0   | no number         |

### K13 – Tool names in the headers in normal case
Source: issue #1002 ("Die Namen unter den Werkzeugen … in normaler Schreibung"); user decision 2026-11-19 ("Normal, wie unten"). No "Neu" in Kochbuch: user decision 2026-11-25 ("+ Neu" oben rechts fällt weg); mock K-C; cookbook_new B3.
Given: I am in Vorrat or Kochbuch.
When: I look at the names under the header tools.
Then: each tool keeps its word as today, written in normal case, e.g. "Verlauf", "Einkauf", not "VERLAUF", "EINKAUF". The Kochbuch header has no tool "Neu".
Only the case changes, not the words. The tool word "Geräte" in mock Schnell-D-Tabs.dc.html and in the issue's list does not apply.

### K14 – Einkauf carries its word in every header
Source: user decision 2026-11-20 (icon plus word, correcting "nur Icon" the same day); mock Schnell-D-Tabs.dc.html. Mock Schnell-D.dc.html shows the diary icon without the word; that does not apply.
Given: Einkauf shows in the header of Tagebuch, Vorrat or Kochbuch.
When: I look at it.
Then: the shopping icon shows with the word "Einkauf" under it.

## Einheitlicher Look (#1021)

### K15 – "KI-Vorschlag" shows the KI icon
Source: User 2026-12-10 (phone test, variant F: a speech bubble with a small
camera at the lower right as a badge, one combined icon; the cutlery icon
rejected as "nichtssagend"); Session decision 2026-12-10 (user rule: small
things decided by the session: one KI icon everywhere, so the user recognizes
it).
Given: I am in the Vorrat tab.
When: I tap "Hinzufügen".
Then: the entry "KI-Vorschlag" shows the KI icon: the speech bubble with the
small camera badge at its lower right, the same icon as "KI" in the product
search (product_search_hub K1) and in the diary quick actions (diary L1).
Must not: a cutlery icon; a sparkle icon.
Phone only: whether the badge reads as a camera at its size.

## Inhalt über der Leiste (Handytest-Funde, 2026-12-16)

Bug fix, no issue. Phone tests 2026-12-11 to 2026-12-16 found nine times that
content lies under the bottom bar (Vorrat, Tagebuch, Fortschritt; details in
the comments of #1061 and #1062). User request 2026-12-16: "Behebe app-weit,
dass Inhalt unter der unteren Navigationsleiste verschwindet: Der letzte
Listeneintrag, Knöpfe oder Banner werden verdeckt, oder „Heute" steckt hinter
der Leiste." Done when no page named there shows content under the bar, also
at system font 1.3 and 2.0.

"The bar" means the capsule and the lime button together (K2); its top edge is
the higher of the two. "System font" is the phone's text size setting.

Not in this section: where snackbars appear (core/widgets SB1, SB2 and SB8);
the diary behavior when a meal is expanded and scrolled (diary #1015); the
shopping list page (its own page with its own footer, not under the bar).

### K16 – Scrolled to the end, the last element stands above the bar
Source: phone test findings 2026-12-12 to 2026-12-16 (#1061, #1062); user request 2026-12-16; proposal 2026-12-16, user may object (visible gap; all four tabs).
Given: I am in a tab whose content is longer than the screen.
When: I scroll to the very end.
Then: the last element stands fully above the top edge of the bar, with a visible gap between it and the bar. Nothing of it is cut or covered.
| Tab         | Last element at the end, for example | Found covered in a phone test |
| ----------- | ------------------------------------ | ----------------------------- |
| Vorrat      | the last food row                    | yes, half under the bar and "Hinzufügen" |
| Tagebuch    | the last row of the last meal        | yes, "…411" peeked out on the right |
| Kochbuch    | the last recipe                      | not reported |
| Fortschritt | the hint under the weight            | yes, at system font 1.3 |
Must not: the last element half behind the capsule or the lime button.

### K17 – The same at large system font
Source: phone test findings (#1061: weight hint at 1.3, "Heute" at 2.0); user request 2026-12-16 ("auch bei Systemschrift 1,3 und 2,0"); proposal 2026-12-16, user may object (the free space grows with the bar).
Given: the system font is set as in the table.
When: I scroll to the very end in each of the four tabs.
Then: K16 holds. When the bar grows with the larger text, the free space at the end grows with it.
| System font | Tagebuch, today                                     | Other tabs |
| ----------- | --------------------------------------------------- | ---------- |
| 1.0         | last element above the bar (K16)                    | as K16     |
| 1.3         | last element above the bar (K16)                    | as K16; in Fortschritt the weight hint is fully visible |
| 2.0         | "Heute" and the last element fully visible, not behind the bar | as K16 |

### K18 – The same with every system navigation
Source: user request 2026-12-16 ("app-weit"); proposal 2026-12-16, user may object.
Given: the phone shows the gesture bar, or the three-button bar, or no system navigation at the bottom.
When: I scroll to the very end in any of the four tabs.
Then: K16 holds in all three cases: the bar does not sit on the system navigation, and the last element stays above the bar.

### K25 (Look) – Little space below the bar
Source: user 2026-12-30 („Ist unter dem Menü extra so viel Platz? Ich glaube das ist uu viel“); the numbers and the iPhone row: proposal 2026-12-30, user may object. Before, the bar kept 20 in every case.
Given: any of the four tabs.
| Bottom of the phone            | System navigation | Space between it and the bar | Bar above the screen edge |
| ------------------------------ | ----------------- | ---------------------------- | ------------------------- |
| gesture bar, Android           | 24                | 4                            | 28                        |
| gesture bar, iPhone            | 34                | 4                            | 38                        |
| three buttons                  | 48                | 12                           | 60                        |
| no system navigation           | 0                 | 12                           | 12                        |
Then: the bar stands that high; 12 is also the space above the bar inside its frame. The snack bar still grows out of the bar without a gap, and the edit bar of the diary tiles stands where the bar stands.
When: the keyboard comes up over a tab (proposal 2026-12-30, user may object).
Then: the bar keeps its space of 4 or 12, now to the keyboard; it does not jump.
Must not: the bar on the system navigation (K18).

### K19 – Banners, hints and errors at a page's end stand above the bar
Source: phone test finding 2026-12-14 (banner „Offene Pläne vom …" half behind the bar); phone test findings (error message half behind the bar); proposal 2026-12-16, user may object (these count as content).
Given: a page in one of the four tabs shows a banner, a hint or an error message at its bottom, e.g. the banner "Offene Pläne vom …" in Tagebuch.
When: I scroll to the very end, or the page is short and does not scroll.
Then: the banner, hint or error message stands fully above the bar; its text and its buttons are fully visible and tappable.
Must not: a banner or error message half behind the bar.

### K20 – Nothing shows through or beside the bar
Changed 2026-12-28 (User, #1021: "nur ein rahmen mit schatten für das menü"): the solid ground is the menu's frame (K24), not the page background.
Source: phone test finding 2026-12-12 (Tagebuch: a cut "1", "411", "g" visible next to "Essen"); proposal 2026-12-16, user may object (solid background below the bar's top edge).
Given: I am in any of the four tabs and scroll so that content passes under the bar (not at the end).
When: I look at the bar and the space around it.
Then: content may pass under the bar while I scroll; that is intended. From the bottom of the screen up to the top edge of the bar, the frame is solid: no text, number, picture or line of the content shows beside the capsule, between the capsule and the lime button, right of the lime button, or below them.
Must not: parts of the content (e.g. "1", "411", "g") peeking out next to "Essen" or next to the capsule.

### K21 – Above the bar the page fades softly
Retired 2026-12-28: the frame with its shadow (K24) replaces the fade (User, #1021).
Source: proposal 2026-12-16, user may object.
Given: content passes under the bar while I scroll.
When: I look just above the top edge of the bar.
Then: the content fades softly into the page background there instead of ending at a hard line.
Phone only: whether the fade looks calm and does not hide content I want to read while scrolling.

### K24 – The menu sits in a frame with a shadow
Source: User 2026-12-28 ("nur ein rahmen mit schatten für das menü"); mock https://claude.ai/artifact/91Ars4NfF4geGScmhdk6mm, board `WahlUebersicht`.
Given: I am in any tab, with or without a snack bar.
When: I look at the bottom of the screen.
Then: the capsule and the lime button stand on a solid frame from the left to the right edge of the screen and down to its bottom, with round corners at the top and a soft shadow above it. The page ends at this frame.
And: it is the same in light and dark; a snack bar sits on it (core/widgets SB1).
Phone only: how soft the shadow looks.

## Menü „Hinzufügen" wie „Essen" (Handytest-Funde, 2026-12-25)

### K22 – The product search entry reads "Suche"
Source: User 2026-12-25, phone test of the eat page ("hier soll manuelle suche in suche umbeannt werden"). English "Search": the same word as in the menu "Essen".
Given: I am in the Vorrat tab.
When: I tap "Hinzufügen".
Then: the entry that opens the product search reads "Suche", in English "Search", the same word as in the menu "Essen".
Must not: "Manuelle Suche"; "Manual search".

### K23 – The menu "Hinzufügen" is ordered like the menu "Essen"
Source: User 2026-12-25, phone test of the eat page ("anordnung der menüpunkte beim fab sollen gleich sein wie bei tagebuch."); exact order: proposal 2026-12-25, user may object.
Given: I am in the Vorrat tab.
When: I tap "Hinzufügen".
Then: the menu shows, from top to bottom:
| Section      | Entries with a camera                        | Entries without a camera                  |
| ------------ | -------------------------------------------- | ----------------------------------------- |
| "Bon"        | Bon fotografieren, Bild/PDF hochladen        | Bild/PDF hochladen                        |
| "Hinzufügen" | Barcode, Erstellen, KI-Vorschlag, Suche      | Barcode, Erstellen, KI-Vorschlag, Suche   |
"Barcode", "KI-Vorschlag" and "Suche" follow the same order as in the menu "Essen", and "Suche" is at the bottom in both.
