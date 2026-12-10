# Kitchen Utensils – acceptance criteria

Criteria for kitchen utensil photos: that a saved photo loads and shows, and
the small picture made at upload. The rest of Kitchen Utensils has no
criteria yet.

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
Given: on "Küchenutensilien" I add a utensil with a name, a weight, and a
photo, and save it.
When: the list shows the new utensil.
Then: its card shows that photo, not the place holder of a utensil without
a photo.

### U2 – The photo shows when I edit the utensil
Source: issue #298 (comment 2026-10-26).
Given: a saved utensil with a photo.
When: I open it, so the sheet "Utensil bearbeiten" opens.
Then: the sheet shows that photo.

### U3 – The photo still shows after I come back
Source: issue #298 (title: the photos do not load).
Given: a saved utensil with a photo.
When: I leave "Küchenutensilien" and open it again.
Then: the card shows the photo again.

### U4 – A photo from the phone's camera shows in list and sheet
Source: issue #298 (comment 2026-10-26: "Braucht einen Test auf dem Gerät";
the check is done on the phone with the current version).
Given: I take a photo with "Foto aufnehmen" for a new utensil and save it.
When: I look at the list and open "Utensil bearbeiten".
Then: the photo shows in both places.
Phone only: real camera, real photo size, real upload to the household's
storage.

## Kleines Vorschaubild

### U5 – Saving a photo also saves a small picture of it
Source: user decision 2026-12-10 ("mach echte Thumbnails beim Hochladen").
Given: I add a utensil with a photo, or give a saved utensil a new photo with
"Foto ändern".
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
When: its cover shows on the card in "Küchenutensilien" or in "Utensil
bearbeiten".
Then: the cover loads the small picture; the full photo is not loaded for it.

### U7 – The small picture loads fast and looks sharp on the phone
Source: user decision 2026-12-10 (reason for the small picture: the covers
loaded the full photo).
Given: several utensils with camera photos.
When: I open "Küchenutensilien" on mobile data.
Then: the covers appear quickly and are not blurry.
Phone only: how fast and how sharp it looks on a real screen and network.

### U8 – An old photo without a small picture shows and gets one
Source: user decision 2026-12-10 ("ja, großes Foto zeigen und direkt ein
kleines anlegen für später").
Given: a utensil whose photo was saved before small pictures existed, so it
has only the full photo.
When: its cover shows in "Küchenutensilien" or in "Utensil bearbeiten".
Then: the cover shows the full photo, and a small picture of it is made and
stored right away. When the cover shows again later, it loads the small
picture (U6).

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

### U10 – The small picture is a 256 × 256 square from the middle
Source: user decision 2026-12-10 ("ok" to 256 × 256 px, square, cut from the
middle of the photo).
| Photo saved            | Small picture                                   |
| ---------------------- | ----------------------------------------------- |
| 1600 × 1200 (wide)     | 256 × 256, from the middle 1200 × 1200 square   |
| 1200 × 1600 (tall)     | 256 × 256, from the middle 1200 × 1200 square   |
| 1600 × 1600 (square)   | 256 × 256, the whole photo                      |
| 256 × 256              | 256 × 256, the whole photo                      |
| 200 × 150              | 150 × 150, from the middle; not enlarged        |
| 150 × 200              | 150 × 150, from the middle; not enlarged        |
| 100 × 100              | 100 × 100, the whole photo; not enlarged        |
A photo smaller than 256 px on a side is not enlarged: the small picture is
the largest square cut from its middle (source for these three rows:
proposal 2026-12-10, user may object).

### U11 – The small picture is stored next to the full photo
Source: user decision 2026-12-10 ("auch in firebase neben dem großen").
Given: a utensil saved with a photo.
When: its small picture is stored (U5, U8).
Then: the small picture is in the household's Firebase storage next to the
full photo, and the full photo stays stored.

### U12 – A photo that does not load yet shows the first letter, then itself
Source: Entscheidung der Session, vom User delegiert 2026-12-10.
Given: a saved utensil with a photo that was never shown on this device, and
the photo cannot be loaded when I open "Küchenutensilien" (for example
briefly no network).
Changed 2026-12-10: a photo already shown once on this device stays visible
offline instead (U14).
When: the card shows.
Then: the cover shows the first letter of the utensil's name. Once the photo
can be loaded, it appears on the card by itself, without my leaving the page.
Phone only (in part): a real cold start without network and the network
coming back.

### U13 – A utensil whose photo is gone shows the first letter
Source: Entscheidung der Session, vom User delegiert 2026-12-10.
Given: a saved utensil whose photo no longer exists in storage.
When: its cover shows in "Küchenutensilien".
Then: the cover shows the first letter of the utensil's name.
A photo already shown once on this device follows U14 while offline.

### U14 – A photo shown once stays visible offline
Source: orchestrator order 2026-12-10 "F5 (offline sind geladene Fotos weg)
bauen", decided by the session as a delegated small decision; phone-test
finding F5 2026-12-10 (photos loaded minutes earlier turned into first
letters in airplane mode).
Given: a saved utensil whose photo was shown once on this device, then the
phone has no network (airplane mode), also after the app was closed and
opened again.
When: its cover shows on the card in "Küchenutensilien", in "Utensil
bearbeiten", or in the cooking mode's pot picker.
Then: the cover shows that photo, not the first letter of the name.
And: a utensil whose photo was never shown on this device shows the first
letter offline and its photo once the network is back (U12).
Phone only (in part): real airplane mode and a real app restart on the phone.
