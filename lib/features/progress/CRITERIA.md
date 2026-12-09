# Progress – Acceptance Criteria

## Foto hinzufügen, auch wenn schon Fotos da sind (#944)

Sources used below:

- **Issue** = GitHub issue #944, written from the user's phone test of
  2026-11-01, including its "Handytest" steps (1) to (3).
- **Minimal UI** = the user's standing wish for a minimal, space-saving
  mobile UI without duplicate titles or labels (orchestrator brief,
  2026-12-09).

Words used below:

- **Photo area**: the part of Fortschritt with the pose chips "Vorne",
  "Seitlich", "Hinten", the tiles "Vorher" and "Nachher", and the buttons
  "Alle Fotos" and "Vergleichen".
- **Capture sheet**: the sheet "Foto hinzufügen" with pose, day, optional
  weight, "Kamera" and "Aus Galerie".
- **Scope**: the chip chosen at the top of Fortschritt ("Aktuelles Ziel",
  "Gesamt", or a goal from "Ziel").

Open questions (see the report of 2026-12-09) decide: the button in a past
goal, the button's label, and the hint in an empty "Vorher"/"Nachher" tile.
None of these is covered below.

### K1 – An add button stands next to "Alle Fotos" and "Vergleichen"
Source: issue ("Wunsch", first point; Handytest step 1).
Given: Fortschritt in the scope "Aktuelles Ziel" or "Gesamt", with at least
one progress photo in that scope.
When: I look at the photo area.
Then: next to "Alle Fotos" and "Vergleichen" there is a button to add a
photo, shown with the add-a-photo icon (camera with a plus).

### K2 – The add button opens the capture sheet with the chosen pose
Source: issue ("Wunsch", second point; Handytest step 2).
Given: the photo area shows the add button (K1).
When: I choose a pose chip and tap the add button.
Then: the capture sheet opens with that pose already selected.
| Pose chip chosen | Pose selected in the capture sheet |
| ---------------- | ---------------------------------- |
| Vorne            | Vorne                              |
| Seitlich         | Seitlich                           |
| Hinten           | Hinten                             |

### K3 – The button is there even when the chosen pose has no photo
Source: issue (Problem: "Ein Seiten- oder Rückenfoto lässt sich dann nur
noch über das ＋ in der Mitte oder im Check-in hinzufügen"; Handytest steps 1
and 2).
Given: the scope holds photos of the pose "Vorne" only.
When: I choose the pose chip "Seitlich".
Then: the add button is still shown, and tapping it opens the capture sheet
with "Seitlich" selected.

### K4 – A photo saved from the add button shows under its pose
Source: issue (Handytest step 3).
Given: I chose "Seitlich" and opened the capture sheet with the add button.
When: I take or pick a photo and it is saved.
Then: back in the photo area, with the pose chip "Seitlich" chosen, the new
photo is shown.
Phone only: the real camera and the real gallery picker.
