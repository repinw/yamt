# Kitchen Utensils Feature

## Purpose

Kitchen Utensils owns the saved tare utensils (pots, boxes, bowls with their
empty weight and photo) and the page "Utensilien" that manages them.

## Owns

- Kitchen utensil models and their sort and validation rules. A utensil
  keeps when a cooking in it last landed in the Vorrat (`lastCookedAt`), absent
  until one did; Kochmodus writes it and sorts its short list by it.
- Utensil documents (`FirestoreKitchenUtensilRepository` holds only these).
- Utensil photos in Storage, owned by `KitchenUtensilPhotoRepository`: upload,
  small pictures, remembered download URLs and photo delete. Each photo
  `<imageId>.jpg` has a small picture `<imageId>_640.jpg` beside it: a 640 px
  square cut from the middle of the photo, not enlarged when the photo is
  smaller. The full photo stays stored; the document stores only the photo
  path. The 256 px `<imageId>_thumb.jpg` of earlier versions is never shown;
  it is deleted with its photo.
- Small pictures: saving does not wait for the small picture; it is made in
  the background, and a failure never fails the save. When it is missing
  (utensils saved before it existed), tiles and covers show the full photo and
  the repository makes it in the background, one photo at a time and once per
  path while the repository lives; a photo that is no image is not tried
  again.
- Replacing or removing a photo deletes nothing at once: the old photo and
  its small pictures go together once the undo is no longer offered. Photo
  delete returns as soon as the photo is deleted; its small pictures follow
  in the background, after small-picture work that still runs for that
  photo, so a late upload cannot leave an orphan.
- Remembered download URLs, per user, on the device (key
  `kitchen_utensil_image_url:<userId>:<storagePath>`), so that a photo shown
  once stays visible offline. A remembered small-picture URL answers at once;
  when only a remembered photo URL exists, the network gets 3 seconds.
- The read-only utensil list and image URLs that other features watch. The
  list stays loading, with its earlier value kept, while the household key
  loads.
- The utensils page, the add and edit sheet (delete included), and the
  controller.

## Does Not Own

- The pot weight on "Gekocht" that picks a utensil.
- Prepared-meal and inventory item storage.

## Public UI

- `KitchenUtensilTile`: a utensil as a tile without a frame: its photo as a
  square (the drawn pot when it has none or while it loads), its whole name,
  and its empty weight. `onTap` is called on tap. `selected` is a `bool?`:
  `null` for a tile that cannot be chosen; a chosen tile has a ring around the
  square and a check mark, both in the accent colour, and a screen reader
  reads it as chosen. On narrow tiles the caller passes `nameScaler` from
  `nameScalerFor`, so no word breaks.
- `KitchenUtensilPotIcon`: the drawn pot, the icon of the utensils.
- `KitchenUtensilsButton`: "Utensilien" in the Kochbuch header; opens the
  utensils page.
- `KitchenUtensilEditFlow` (`add`): adds a utensil and returns its id, or
  `null` when the cook cancels or the save fails. The sheet says
  "Utensil hinzufügen" unless the caller passes a `title`; the place
  "Utensilien" of Kochmodus passes "Topf oder Pfanne hinzufügen" and chooses
  the new pot at once. The button of a new utensil says "Hinzufügen".
