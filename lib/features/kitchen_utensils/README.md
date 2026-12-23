# Kitchen Utensils Feature

## Purpose

Kitchen Utensils owns the saved tare utensils (pots, boxes, bowls with their
empty weight and photo) and the page that manages them.

## Owns

- Kitchen utensil models and their sort and validation rules.
- Utensil documents (`FirestoreKitchenUtensilRepository` holds only these).
- Utensil photos in Storage, owned by `KitchenUtensilPhotoRepository`: upload,
  thumbnails, remembered download URLs and photo delete. Each photo
  `<imageId>.jpg` has a thumbnail `<imageId>_thumb.jpg` beside it: a 256 px
  square cut from the middle of the photo, not enlarged when the photo is
  smaller. The full photo stays stored; the document stores only the photo
  path.
- Thumbnails: saving does not wait for the thumbnail; it is made in the
  background, and a failed thumbnail never fails the save. When a thumbnail is
  missing (utensils saved before thumbnails), covers show the full photo and
  the repository makes the thumbnail in the background, one photo at a time
  and once per path while the repository lives; a photo that is no image is
  not tried again.
- Photo delete returns as soon as the photo is deleted. The thumbnail is
  deleted in the background, after thumbnail work that still runs for that
  photo, so a late thumbnail upload cannot leave an orphan.
- Remembered download URLs, per user, on the device (key
  `kitchen_utensil_image_url:<userId>:<storagePath>`), so that a photo shown
  once stays visible offline. A remembered thumbnail URL answers at once; when
  only a remembered photo URL exists, the network gets 3 seconds.
- The read-only utensil list and image URLs that other features watch. The
  list stays loading, with its earlier value kept, while the household key
  loads.
- The utensil management page, its edit flow, and its controller.

## Does Not Own

- The pot weight on "Gekocht" that picks a utensil.
- Prepared-meal and inventory item storage.

## Public UI

- `KitchenUtensilCover`: square utensil thumbnail.
- `KitchenUtensilPotIcon`: the drawn pot, the icon of the utensils.
- `KitchenUtensilsButton`: opens the utensil management page.
- `KitchenUtensilEditFlow` (`add`): adds a utensil and returns its id, or
  `null` when the cook cancels or the save fails. The sheet says
  "Utensil hinzufügen" unless the caller passes a `title`; the Töpfe step of
  Kochmodus passes "Topf oder Pfanne hinzufügen" and chooses the new pot at
  once. The button of a new utensil says "Hinzufügen", and a helper under the
  weight says how to find it ("Leer, ohne Deckel. …").
