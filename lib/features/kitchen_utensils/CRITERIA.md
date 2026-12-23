# Kitchen Utensils – acceptance criteria

Criteria for kitchen utensil photos: that a saved photo loads and shows, and
the small picture made at upload; since 2026-12-23 also the page
"Utensilien", its tile, and the sheets to add and edit a utensil (section
"Utensilien: Seite, Kachel, Hinzufügen").
Changed 2026-12-23: the page is called "Utensilien" everywhere, no longer
"Küchenutensilien" (User 2026-12-23, "Utensilien"); the criteria below say so.

Sources: issue #298 "Bilder von Utensilien werden nicht geladen" (title and
comment of 2026-10-26, which names the check: a new utensil with a photo, the
picture shows in the list and in the edit sheet); user decisions 2026-12-10
("mach echte Thumbnails beim Hochladen", after being told that the small
covers load the full photo of up to 1600 px; then the answers on old photos,
a failed small picture, size, and storage place); "Entscheidung der Session,
vom User delegiert 2026-12-10" for a photo that does not load (the user said
"überleg dir was"); "Entschieden 2026-12-10 nach Handytest-Befund des Users"
that saving does not wait for the small picture (U5, U9); orchestrator order
2026-12-10 "F5 (offline sind geladene Fotos weg) bauen", decided by the
session as a delegated small decision, for photos offline (U14).

Not covered (no source): the Kochmodus "Töpfe" cover, except that a photo
shown once stays visible offline (U14).

## Foto laden und zeigen

### U1 – A new utensil's photo shows in the list
Source: issue #298 (title; comment 2026-10-26).
Given: on "Utensilien" I add a utensil with a name, a weight, and a
photo, and save it.
When: the list shows the new utensil.
Then: its tile shows that photo, not the place holder of a utensil without
a photo.

### U2 – The photo shows when I edit the utensil
Source: issue #298 (comment 2026-10-26).
Given: a saved utensil with a photo.
When: I open it, so the sheet "Utensil bearbeiten" opens.
Then: the sheet shows that photo.

### U3 – The photo still shows after I come back
Source: issue #298 (title: the photos do not load).
Given: a saved utensil with a photo.
When: I leave "Utensilien" and open it again.
Then: the tile shows the photo again.

### U4 – A photo from the phone's camera shows in list and sheet
Source: issue #298 (comment 2026-10-26: "Braucht einen Test auf dem Gerät";
the check is done on the phone with the current version).
Given: I take a photo with "Foto machen" (U18) for a new utensil and save it.
When: I look at the list and open "Utensil bearbeiten".
Then: the photo shows in both places.
Phone only: real camera, real photo size, real upload to the household's
storage.

## Kleines Vorschaubild

### U5 – Saving a photo also saves a small picture of it
Source: user decision 2026-12-10 ("mach echte Thumbnails beim Hochladen").
Given: I add a utensil with a photo, or give a saved utensil a new photo with
"Anderes Foto" (U18).
When: I save it.
Then: a small picture of the same photo is stored with it, besides the full
photo. A utensil with no photo gets no small picture.
Changed 2026-12-10 (Entschieden 2026-12-10 nach Handytest-Befund des Users,
see U9): the small picture is made and stored after saving, in the
background; saving does not wait for it.

### U6 – The small covers show the small picture, not the full photo
Source: user decision 2026-12-10 (the covers must not load the full photo).
Changed 2026-12-10: holds only once the small picture exists (see U8, U9).
Given: a utensil saved with a photo after U5, whose small picture exists.
When: its cover shows on the tile in "Utensilien" or in "Utensil
bearbeiten".
Then: the cover loads the small picture; the full photo is not loaded for it.
And: the tile and the edit sheet use the same small picture (proposal
2026-12-23, user may object).

### U7 – The small picture loads fast and looks sharp on the phone
Source: user decision 2026-12-10 (reason for the small picture: the covers
loaded the full photo).
Given: several utensils with camera photos.
When: I open "Utensilien" on mobile data.
Then: the covers appear quickly and are not blurry.
Phone only: how fast and how sharp it looks on a real screen and network.

### U8 – An old photo without a small picture shows and gets one
Source: user decision 2026-12-10 ("ja, großes Foto zeigen und direkt ein
kleines anlegen für später").
Given: a utensil whose photo was saved before small pictures existed, so it
has only the full photo.
When: its cover shows in "Utensilien" or in "Utensil bearbeiten".
Then: the cover shows the full photo, and a small picture of it is made and
stored right away. When the cover shows again later, it loads the small
picture (U6).
And: a utensil that has only an older small picture of 256 × 256 counts like
one without a small picture: the cover shows the full photo, and the small
picture of U10 is made and stored for later (proposal 2026-12-23, user may
object; the 256 picture was made for the old small cover, and on the new
tile, U16, it would look blurry, against U7).
| Utensil has                                 | Cover shows now | Made and stored for later |
| ------------------------------------------- | --------------- | ------------------------- |
| only the full photo                         | the full photo  | the 640 small picture     |
| the full photo and an old 256 small picture | the full photo  | the 640 small picture     |
| the full photo and the 640 small picture    | the 640 one     | nothing                   |
And: when a photo is replaced ("Anderes Foto"), removed ("Foto entfernen")
or the utensil is deleted, the old photo and its small pictures (256 and
640) go together, once "Rückgängig" is no longer offered; afterwards none of
them stays stored (proposal 2026-12-23, user may object).
And: while "Rückgängig" is offered, nothing of the old photo is deleted, so
after "Rückgängig" every phone of the household shows the old photo again:
also a second phone that remembers its small picture, a phone with an older
app version, and a phone without network that showed it before (U14)
(proposal 2026-12-23, user may object).
And: a phone with an older app version still shows a photo for a utensil
saved by this version (proposal 2026-12-23, user may object).

### U9 – Saving does not wait for the small picture, and works when it fails
Source: user decision 2026-12-10 ("nein" to "Soll das ganze Speichern
scheitern?"); Entschieden 2026-12-10 nach Handytest-Befund des Users
("drücken auf hinzufügen und das erscheinen in der liste hat eine massive
verzögerung").
Changed 2026-12-10: saving no longer waits for the small picture to be made
and uploaded; before, the utensil appeared only after it.
Given: I save a utensil with a photo.
When: the full photo is stored and the utensil is saved.
Then: the utensil appears in the list at once; it does not wait for the small
picture. The small picture is made afterwards in the background (U5). Until
it exists, the cover shows the full photo.
And: when the small picture cannot be made or cannot be uploaded, the utensil
stays saved with its full photo; saving does not fail.
The small picture is made later when the cover shows (U8).
Not changed: saving still waits for the full photo to be stored.

### U10 – The small picture is a 640 × 640 square from the middle
Source: user decision 2026-12-10 ("ok" to a square cut from the middle of
the photo); proposal 2026-12-23, user may object (640 × 640 in place of the
256 × 256 the user accepted on 2026-12-10 for the old small cover: the new
tile, U16, is about 180 to 190 dp wide, 500 to 600 real pixels, so 256 would
look blurry, against U7 and issue #1043 "die Bilder muss man entziffern").
Changed 2026-12-23: the small picture was 256 × 256.
| Photo saved            | Small picture                                   |
| ---------------------- | ----------------------------------------------- |
| 1600 × 1200 (wide)     | 640 × 640, from the middle 1200 × 1200 square   |
| 1200 × 1600 (tall)     | 640 × 640, from the middle 1200 × 1200 square   |
| 1600 × 1600 (square)   | 640 × 640, the whole photo                      |
| 640 × 640              | 640 × 640, the whole photo                      |
| 800 × 600              | 600 × 600, from the middle; not enlarged        |
| 600 × 800              | 600 × 600, from the middle; not enlarged        |
| 256 × 256              | 256 × 256, the whole photo; not enlarged        |
| 100 × 100              | 100 × 100, the whole photo; not enlarged        |
A photo smaller than 640 px on a side is not enlarged: the small picture is
the largest square cut from its middle (proposal 2026-12-10, user may
object; the limit moved from 256 to 640 on 2026-12-23).

### U11 – The small picture is stored next to the full photo
Source: user decision 2026-12-10 ("auch in firebase neben dem großen").
Given: a utensil saved with a photo.
When: its small picture is stored (U5, U8).
Then: the small picture is in the household's Firebase storage next to the
full photo, and the full photo stays stored.

### U12 – A photo that does not load yet shows the pot icon, then itself
Source: Entscheidung der Session, vom User delegiert 2026-12-10.
Given: a saved utensil with a photo that was never shown on this device, and
the photo cannot be loaded when I open "Utensilien" (for example
briefly no network).
Changed 2026-12-10: a photo already shown once on this device stays visible
offline instead (U14).
When: the tile shows.
Then: the cover shows the pot icon (U16). Once the photo
can be loaded, it appears on the tile by itself, without my leaving the page.
Changed 2026-12-23: the pot icon replaces the first letter (U16; proposal
2026-12-23, user may object).
Phone only (in part): a real cold start without network and the network
coming back.

### U13 – A utensil whose photo is gone shows the pot icon
Source: Entscheidung der Session, vom User delegiert 2026-12-10.
Given: a saved utensil whose photo no longer exists in storage.
When: its cover shows in "Utensilien".
Then: the cover shows the pot icon (U16).
Changed 2026-12-23: the pot icon replaces the first letter (U16; proposal
2026-12-23, user may object).
A photo already shown once on this device follows U14 while offline.

### U14 – A photo shown once stays visible offline
Source: orchestrator order 2026-12-10 "F5 (offline sind geladene Fotos weg)
bauen", decided by the session as a delegated small decision; phone-test
finding F5 2026-12-10 (photos loaded minutes earlier turned into first
letters in airplane mode).
Given: a saved utensil whose photo was shown once on this device, then the
phone has no network (airplane mode), also after the app was closed and
opened again.
When: its cover shows on the tile in "Utensilien", in "Utensil
bearbeiten", or in the cooking mode's pot picker.
Then: the cover shows that photo, not the pot icon.
And: a utensil whose photo was never shown on this device shows the pot
icon offline and its photo once the network is back (U12).
Phone only (in part): real airplane mode and a real app restart on the phone.

## Rückfrage vor Datenverlust (Issue: #1091)

Sources: **Decision A** (user, 2026-12-17, „a“): before any deed that takes
away saved data, the app asks with the choice sheet of #1040
(`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red row
named after the deed with one sentence of what happens, no „Abbrechen“;
X, scrim and back: nothing happens. The „Rückgängig“ snackbar stays where it
is today, unchanged. **Decision Eingabe** (user, 2026-12-17, „Ja, mit
dazu“): X/Zurück in an editor with typed, unsaved input also asks first,
with the same sheet. **Decision Dialog** (user, 2026-12-19; see the shared
rule in the diary file): since 2026-12-19 the question is the confirm
dialog (`lib/core/widgets/CRITERIA.md` C6–C11), a dialog in the middle
with the deed button on the left (grey, red text) and the safe button on
the right: „Behalten“ when deleting, „Weiter bearbeiten“ when leaving the
sheet; no X; scrim and back act like the safe button. The shared rule is
RA1–RA6 in
`lib/features/diary/CRITERIA.md` (section „Rückfrage vor Datenverlust
(gemeinsame Regel)“), the session decisions E21–E33 there. Titles
and sentences are a proposal of 2026-12-17 (E30, E31); the user may object.

### D1 – "Utensil löschen" asks first
Source: Decision A; proposal 2026-12-17 for title and sentence (E30).
Changed 2026-12-19: Decision Dialog (confirm dialog, safe button
"Behalten").
Given: "Utensilien" holds the utensil "Topf 24 cm".
When: I tap its tile, so "Utensil bearbeiten" opens, and tap "Utensil
löschen" there (U17).
Changed 2026-12-23: the tile has no menu any more; deleting sits in the edit
sheet (issue #1043 point 4; proposal 2026-12-23, user may object).
Then: the confirm dialog "Topf 24 cm löschen?" opens with the sentence
"Wir löschen das Utensil.", the deed button "Utensil löschen" and the safe
button "Behalten".
| What I do on the question          | Expected                                                                 |
| ---------------------------------- | ------------------------------------------------------------------------ |
| tap "Utensil löschen"              | the utensil is gone; "Utensil gelöscht." with "Rückgängig", as today      |
| tap "Behalten", the scrim, or back | "Topf 24 cm" stays, with its photo                                       |
And: after "Behalten", the scrim, or back on the question, the sheet
"Utensil bearbeiten" is still open with everything as it was, whether or not
I had typed something in it (proposal 2026-12-23, user may object).
And: "Rückgängig" brings it back with its photo, as today (diary RA3).
Must not: the utensil is gone before the deed button is tapped; an X; a
button "OK", "Ja" or "Abbrechen".

### D2 – Leaving the utensil sheet with input asks first
Source: Decision Eingabe; diary RA4; proposal 2026-12-17 for titles and
sentences (E31). Changed 2026-12-19: Decision Dialog (confirm dialog, deed
button "Verwerfen", safe button "Weiter bearbeiten").
| Sheet                                                    | What I did before leaving                   | Leaving                                                                                                         |
| -------------------------------------------------------- | ------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| "Utensil hinzufügen" (or "Topf oder Pfanne hinzufügen")  | nothing                                     | the sheet closes, no question                                                                                   |
| "Utensil hinzufügen"                                     | name "Topf 24 cm"                           | asks: "Utensil verwerfen?", deed button "Verwerfen", sentence "Wir speichern das Utensil nicht."                |
| "Utensil hinzufügen"                                     | only a photo                                | asks, the same                                                                                                  |
| "Utensil bearbeiten" of "Topf 24 cm", 850 g              | nothing                                     | the sheet closes, no question                                                                                   |
| "Utensil bearbeiten" of "Topf 24 cm", 850 g              | weight changed to 900                       | asks: "Änderungen verwerfen?", deed button "Verwerfen", sentence "Das Utensil bleibt, wie es war."              |
| "Utensil bearbeiten" of "Topf 24 cm", 850 g              | weight changed to 900, then back to 850     | the sheet closes, no question                                                                                   |
Every way out of the sheet counts: its X where it has one, a tap on the
scrim, dragging it down, system back.
| What I do on the question                   | Expected                                                     |
| ------------------------------------------- | ------------------------------------------------------------ |
| tap "Verwerfen"                             | the question and the sheet close; nothing is saved           |
| tap "Weiter bearbeiten", the scrim, or back | the question closes; the sheet stays open with my input      |
And: saving closes the sheet without a question, as today.
Must not: the typed name, weight or photo is lost without the question; an
X on the question; a button "OK", "Ja" or "Abbrechen".
Phone only: how the question looks above the utensil sheet (a dialog above
a sheet) on the device.

## Utensilien: Seite, Kachel, Hinzufügen (#1043)

Written 2026-12-23 for the package "Kochbuch, Planen, Utensilien". Sources:

- **Issue #1043** points 1–5 (phone test #298, 2026-12-10).
- **Mock 5A** = board "Töpfe, Liste", variant A "Zwei Spalten": back, the
  title, "Hinzufügen" with a plus at the top right; tiles in two columns,
  the photo on top, name and weight ("1.586 g") under it.
- **Mock 6** = board "Topf hinzufügen", "Neu, leer" (a large area "Foto
  machen" with a camera, "Aus der Galerie", fields "Name" and "Leer, in g",
  button "Hinzufügen") and "Neu, mit Foto" (the photo, "Anderes Foto").
- **Mock 7B** = "Überall „Utensilien“".
- **User 2026-12-23 (6)** = "Unter dem Foto": tile A, two columns, name and
  weight under the photo; holds for "Worin kochst du?" too.
- **User 2026-12-23 (7)** = "Utensilien": the area is called "Utensilien"
  on the button and on the page.
- **Agreement with Paket 2, 2026-12-23** = Paket 3 builds the tile and the
  sheet "Hinzufügen" here; Paket 2 puts them into the cooking step "Worin
  kochst du?" and builds that step (chosen state, "Ohne Topf", the step's
  "Hinzufügen").
- **proposal 2026-12-23, user may object** = the session's choices: a tap
  on a utensil opens editing and deleting sits there; a utensil without a
  photo shows the pot icon; the sheet has the photo on top, then name and
  empty weight.

None of these criteria needs the ingredient lines, the recipe cards, or the
icons of #967.

### U15 – The page "Utensilien"
Source: mock 5A; mock 7B; User 2026-12-23 (7); issue #1043 point 2.
Given: I tapped "Utensilien" in the Kochbuch header (cookbook_new B10).
When: the page opens.
Then: its title reads "Utensilien", with "Zurück" on the left and
"Hinzufügen" with a plus on the right.
And: the utensils stand as tiles in two columns.
And: no text on the page reads "Küchenutensilien" or "Töpfe".
Phone only: the page in light and dark.

### U16 – The tile: the photo on top, name and weight under it
Source: mock 5A; User 2026-12-23 (6); issue #1043 point 4 (large photo
tiles, name and weight under them); proposal 2026-12-23, user may object (no
photo: the pot icon).
| Utensil                               | Tile shows                                                  |
| ------------------------------------- | ----------------------------------------------------------- |
| "Großer Topf", 1586 g, with a photo   | the photo across the whole tile width, under it "Großer Topf" and "1.586 g" |
| "Großer Plastikbehälter", 89 g, photo | the photo, "Großer Plastikbehälter" in full, "89 g"         |
| "Kleiner Topf", 742 g, no photo       | the pot icon in place of the photo, "Kleiner Topf", "742 g" |
And: the name shows in full over as many lines as it needs, with no "…"
(issue #1043 point 5: "Großer Plastikbe…").
And: the weight keeps its number and "g" together on one line.
And: the tile shows no "⋮".
And: the photo on the tile is the small picture of U6 and U10, sharp at the
tile's size (U7).
Must not: the name or the weight on top of the photo (variant D); the cabinet
icon as a place holder.
Phone only: that the photos are easy to recognise (issue #1043 point 4:
"die Bilder muss man entziffern").

### U17 – A tap on a tile opens "Utensil bearbeiten", which holds "Utensil löschen"
Source: issue #1043 point 4 ("Antippen öffnet das Bearbeiten statt eines
⋮-Menüs"); proposal 2026-12-23, user may object ("Tipp auf einen Topf öffnet
das Bearbeiten, Löschen steht dort").
Given: the tile "Topf 24 cm", 850 g, with a photo.
When: I tap the tile.
Then: the sheet "Utensil bearbeiten" opens with the layout of U18: the
photo on top with "Anderes Foto", then "Name" with "Topf 24 cm" and "Leer,
in g" with "850", the button "Speichern" (U25), and "Utensil löschen".
Changed 2026-12-23: the save button read "Bearbeiten" (U25).
And: "Utensil löschen" asks first (D1).
And: leaving with changes asks first (D2).

### U18 – "Utensil hinzufügen": a large photo area, then name and empty weight
Source: mock 6; issue #1043 point 3 (a large photo area that opens camera
or gallery, then name and weight; no heading "Foto", no hint over three
lines, no cabinet icon); D2 (the sheet's name "Utensil hinzufügen"); User
2026-12-23 (7) and CONTEXT.md ("Topf" names a single one only while
cooking); proposal 2026-12-23, user may object (the title "Utensil
hinzufügen" against mock 6's "Topf hinzufügen"; a tap on a photo already
chosen works like "Anderes Foto").
Given: the page "Utensilien".
When: I tap "Hinzufügen".
Then: a sheet opens with the title "Utensil hinzufügen"; from top to
bottom: a large area "Foto machen" with a camera icon, the button "Aus der
Galerie", the fields "Name" and "Leer, in g" side by side, and the button
"Hinzufügen".
And: tapping "Foto machen" opens the camera; "Aus der Galerie" opens the
gallery.
When: I took a photo.
Then: the area shows the photo, and the button under it reads "Anderes
Foto".
When: I tap "Anderes Foto", or the photo itself (proposal 2026-12-23, user
may object).
Then: a small choice opens with "Foto machen", "Aus der Galerie" and "Foto
entfernen", in this order. The empty photo area has no such choice: it opens
the camera at once, and "Aus der Galerie" the gallery.
When: I tap "Foto entfernen" (proposal 2026-12-23, user may object; the same
in "Utensil hinzufügen" and in "Utensil bearbeiten", and only through this
choice).
Then: the sheet shows the empty area "Foto machen" and "Aus der Galerie"
again.
And: after saving, the tile shows the pot icon; the removed photo and its
small pictures go once "Rückgängig" is no longer offered (U8).
And: a photo added and removed again in the same sheet counts as no change,
so leaving asks nothing when nothing else changed (D2, as today).
When: I fill in "Große Pfanne" and "1077" and tap "Hinzufügen".
Then: the sheet closes, and the tile "Große Pfanne", "1.077 g" with the
photo stands on the page (U1, U9).
And: a utensil without a photo can be added too; it shows the pot icon.
And: "Hinzufügen" works only with an empty weight and at least one of name
or photo, as today.
| Name           | Photo | Leer, in g | "Hinzufügen" works |
| -------------- | ----- | ---------- | ------------------ |
| "Große Pfanne" | no    | 1077       | yes                |
| empty          | yes   | 1077       | yes                |
| empty          | no    | 1077       | no                 |
| "Große Pfanne" | yes   | empty      | no                 |
And: the tile of a utensil without a name shows under its photo the text
"Unbenanntes Utensil", as the app calls such a utensil today, then the
weight.
Must not: a heading "Foto", a hint over several lines, or the cabinet
icon.
Phone only: the sheet with the keyboard open, light and dark.

### U19 – The same tile in "Worin kochst du?"
Source: User 2026-12-23 (6) ("gilt auch für „Worin kochst du?“"); issue
#1043 point 5; agreement with Paket 2, 2026-12-23 (the tile can show that it
is chosen, several at once; the step itself is Paket 2's). Changed against
issue #1043 point 5, which proposed name and weight above a photo that fills
the tile: the user's later decision (6) puts them under the photo.
Testable on the tile alone; the step that shows it comes with Paket 2.
Given: the cooking step "Worin kochst du?" shows the utensils "Großer Topf"
and "Große Pfanne" as tiles.
Then: each tile is the tile of U16 (photo on top, name and weight under it,
the pot icon without a photo, whole name).
When: Paket 2's step marks "Großer Topf" and "Große Pfanne" as chosen.
Then: both tiles show at once that they are chosen; a screen reader reads
each as chosen.
And: a tap on a tile there does what Paket 2's step says, not U17.
Phone only: that the chosen state is easy to see on a photo, light and dark.

### U20 – Large text up to 2.0 keeps names and weights whole
Source: agreement with Paket 2, 2026-12-23 ("ganzer Name bei großer
Schrift"); U16; proposal 2026-12-23, user may object (two columns stay).
Given: the phone's text size is 2.0.
When: the page "Utensilien" shows "Großer Plastikbehälter", 89 g.
Then: the tiles stay in two columns; the name shows in full over several
lines, the weight shows whole; nothing is cut and no "…" shows.
And: the sheet "Utensil hinzufügen" shows its fields and buttons whole and
can still be filled in and saved.
Phone only: how the tiles and the sheet look at 2.0.

### U21 (Look) – One drawn pot is the icon of the utensils
Source: proposal 2026-12-23, user may object (the icon used so far read as a
takeaway box, and the menu showed another one).
Given: the places that show the utensils' icon: the button "Utensilien" in
the Kochbuch header, the place holder of a utensil without a photo (tile and
photo area), the small cover without a photo and without a name, and the menu
entry "Utensilien".
Then: each shows the same pot, drawn by the app as a line icon: a body, a
handle on each side, the lid and its knob. It has one colour, and takes this
colour and its size from its place.
Must not: the box icon or the other pot icon used before.
Phone only: that the drawing reads as a pot.

### U22 (Look) – The grey buttons show no underline
Source: proposal 2026-12-23, user may object.
Given: the page "Utensilien" and the sheets "Utensil hinzufügen" and "Utensil
bearbeiten".
Then: the text of the grey buttons "Hinzufügen" (page), "Aus der Galerie" and
"Anderes Foto" is not underlined.
And: "Utensil löschen" stays a text button, underlined as such buttons are.

### U23 (Look) – The green button stands clear of the fields
Source: proposal 2026-12-23, user may object.
Given: the sheet "Utensil hinzufügen" or "Utensil bearbeiten".
Then: between the fields "Name" and "Leer, in g" and the green button below
them is at least the gap that separates the photo part of the sheet from the
fields.

### U24 (Look) – A tile name breaks only between words
Source: proposal 2026-12-23, user may object.
Given: the phone's text size is 2.0.
When: the page "Utensilien" shows "Großer Plastikbehälter mit Deckel".
Then: no word of the name is broken in two. When the longest word does not
fit the width of the tile, the name is shown smaller until that word fits.
The name still shows in full (U16, U20).
And: a name whose words all fit keeps its size.

### U25 (Look) – The save button of "Utensil bearbeiten" reads "Speichern"
Source: proposal 2026-12-23, user may object.
Given: the sheet "Utensil bearbeiten".
Then: its green button reads "Speichern", not "Bearbeiten".
