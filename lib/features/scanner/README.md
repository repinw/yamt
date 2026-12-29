# Scanner Feature

Scanner owns receipt capture, AI receipt structuring,
and the interactive receipt review flow.

## Owns

- Receipt input selection for camera, gallery, files (PDF/images), and platform share intents.
- Parsing receipt photos and PDFs into structured receipt models (`ScannedReceipt`, `ReceiptLineItem`) with the Firebase AI server prompt template `receipt-parse-template` (`ReceiptAiRepository`).
- Interactive receipt review flow, item editing, status management, price adjustments, and review state (`ReceiptReviewController`).
- Flow coordination and UI transitions (`ReceiptScanFlowCoordinator`).
- Receipt drafts: every receipt becomes a draft on the phone before the analysis (`ReceiptDraftRepository`, provided by `receiptDraftRepositoryProvider`; `receiptDraftsProvider` follows the signed-in account). The draft keeps its own copy of the photos or PDF, the analysis result, and every review change. Drafts never leave the phone and show only for the account that made them.
- The draft flow: resume, analyze again, and discard (`ReceiptDraftFlow`). Discard asks first, and after a partial save it also asks whether the saved Vorrat items stay.
- The resume hint for unfinished receipts (`ReceiptDraftResumeHint`), which the Vorrat page shows at its top.
- The analysis without a dialog: it runs detached, and `ReceiptAnalysisController` and `ReceiptAnalysisBar` tell the cook how it ended.
- The repeatable save: a retry after a failed or partial save writes no line twice.
- What a receipt line's product shares: the save decides it with `FoodSharing.forNewItem`, like a new Vorrat item from the product search.

## Draft Storage

`ReceiptDraftRepository` (`data/receipt_draft_repository.dart`) is one concrete
class. `receiptDraftRepositoryProvider` throws unless it is overridden;
`main.dart` overrides it with a directory under the app documents. It keeps
one directory per draft under a root directory:
`<uid>/<takenAt in microseconds>_<draft id>/`. `ReceiptDraftDirectory`
(`data/receipt_draft_directory.dart`) holds the layout and the parsing. A new
draft is written under a `.tmp` name and renamed when complete.

- `page_<index><extension>`: the draft's own copies of the photos or the PDF.
  Account, time and page order come from these names alone, so a draft whose
  other files cannot be read still lists with its photos (`unreadable`).
- `receipt.json`: the analysis result with the review changes.
- `saved_lines.json`: the lines whose Vorrat item a save wrote.
- `alias_lines.json`: the lines whose alias a save wrote. The two markers are
  set separately, so a retry after an alias failure writes only aliases.
- `shared_products.json`: a map from line id to the id of the product that a
  save shared for it (catalog product and barcode record). A line is shared
  again when its product changed; the same product on two lines of one save is
  shared once.
- `finished`: an empty file that ends the draft after a successful save. The
  photos stay.

Only `discard` deletes a draft and its files: it renames the directory to
`.trash`, then deletes it. Leftover `.tmp` and `.trash` directories are swept
on first use.

## Draft Flow

1. A camera, file, or shared receipt is copied into a new draft before the
   analysis starts. The analysis runs detached with no dialog: the cook stays
   where the scan started, and a shared receipt opens the Vorrat.
2. Each analysis run is tagged (`beginAnalysis`, then
   `saveAnalysis(draftId, run, ...)`); the result of a run that a newer run
   replaced is dropped. A failed or cancelled analysis leaves the draft;
   "Erneut analysieren" uses the kept photos.
3. Every change in the review (`ReceiptReviewController`) is saved into the
   draft at once. "Fortsetzen" opens the review with that state and requests
   no new analysis.
4. A save needs a draft and writes line by line. The Vorrat item of a line has
   the id `receiptItemId(draftId, lineId)` (`domain/receipt_item_id.dart`, UUID
   v5), so a retry finds the item it wrote before. Per line the gateway first
   shares the product (`FoodSharing.forNewItem`, written through
   `ManualProductCatalogService`: catalog product and barcode record), marks it
   in `shared_products.json` (`markProductsShared`), then writes the item (`saved_lines.json`) and its
   alias (`alias_lines.json`); a retry skips marked work and never overwrites
   the item of a line that is already in the Vorrat. A product the cook created
   with a barcode goes into the shared catalog; one without a barcode, an AI
   estimate, or a plain food (`CandidateSource.created`, `aiEstimate`,
   `plainFood`), stays private. `removeSavedLines` throws when the Vorrat refuses.
   A temporary migration (`_withPickerProductsCreated` in
   `receipt_draft_directory.dart`, added in 3.12.0, removed in 3.15.0) reads
   picker products of old drafts as `created`.
5. The receipt JSON is read strictly: an explicit null on a required key
   throws, and the draft reads as unreadable. A failed load in "Erneut
   analysieren" shows an error snackbar.
6. The review state has `saveFailed` and `openItemsBlockSave`; the page shows
   the texts, the state holds no error text.
7. A successful save calls `finish`: no hint any more, the files stay.

## Analysis State

`ReceiptAnalysisController` is `keepAlive` and holds its state in memory only:
which drafts are being analysed, and which analyses ended and wait for the
cook's answer. Nothing is stored, so after an app restart nothing runs and no
bar waits; the hint then shows the draft as not analysed. Each `start` gives a
run token per draft; `end` with an older token changes nothing, so an older run
never speaks for a newer one. The state resets when the signed-in account
changes. `forget` removes a draft when the cook acts on it or discards it.

`ReceiptAnalysisBar` is hosted in `lib/app.dart` outside the Navigator, so it
stays tappable over dialogs and sheets. It shows one bar at a time, in the
order the analyses ended: "Analyse ist fertig" (Beleg öffnen / Später) or
"Analyse fehlgeschlagen" (Erneut analysieren / Später). It never times out.

## Resume Hint

`ReceiptDraftResumeHint` is the `header` of the Vorrat page (wired in
`home_shell_routes.dart`). One draft shows store and date with "Fortsetzen" and
"Verwerfen". A draft without an analysis result or one that cannot be read
shows "Erneut analysieren" and "Verwerfen". While an analysis runs, the hint
and the list entry show a loading circle and only "Verwerfen". An unreadable
draft keeps the markers of the lines a save already wrote; after a partial
save it offers only "Verwerfen", because analysing again would write those
lines twice. Several drafts show as one line that opens a list. When the list cannot be loaded, the hint shows an error line.

## Does Not Own

- Inventory item storage and global food catalog persistence. Scanner delegates
  all writes to inventory services via `ReceiptStorageGateway`.
- Product catalog search and fuzzy matching internals. Scanner resolves candidates
  via `ReceiptProductResolver` and delegates manual product creation / catalog editing via `ReceiptManualProductPicker`.
- Calorie diary editing or nutrition cache persistence.

## Public UI

- `ReceiptAnalysisBar`: the bar at the bottom of the app for an ended analysis;
  `lib/app.dart` wraps the app in it.
- `ReceiptDraftResumeHint`: the hint for unfinished receipts; the router
  (`lib/core/router/home_shell_routes.dart`) puts it above the Vorrat as the
  `header` of `InventoryPage`.

## Public Edge

Other features may consume these scanner entry points:

- Domain models: `ScannedReceipt`, `ReceiptLineItem`, `ProductCandidate`.
- Decoupled contracts: `ReceiptProductResolver`, `ReceiptManualProductPicker`, `ReceiptStorageGateway`.
- Presentation flow & UI:
  - `ReceiptScanFlowCoordinator` (entry point for camera scan and file upload flows)
  - `ReceiptReviewPage` (primary review screen)
  - `SharedReceiptListener` (app-level shell listener for incoming file share intents)
  - `receiptCameraSupportedProvider` (platform camera check)

## Providers

- **Data Layer** (`data/receipt_gateway_providers.dart`):
  - `receiptProductResolverProvider` (host adapter)
  - `receiptManualProductPickerProvider` (host adapter)
  - `receiptStorageGatewayProvider` (host adapter)
  - `receiptAiRepositoryProvider` (`data/receipt_ai_repository.dart`)
- **Presentation Layer**:
  - `receiptReviewControllerProvider` (`presentation/controllers/receipt_review_controller.dart`)
  - `receiptScanFlowCoordinatorProvider` (`presentation/flow/receipt_scan_flow_coordinator.dart`)
  - `receiptCameraSupportedProvider` (`presentation/flow/receipt_camera_supported.dart`)
  - `sharedReceiptServiceProvider` (`presentation/shared/shared_receipt_service.dart`)
  - `pendingSharedReceiptPathsProvider` (`presentation/shared/pending_shared_receipt_paths.dart`)
- **Domain Layer**:
  - Provider-free. Contains only pure models and `abstract interface class` contracts.

## Dependencies & Adapters

- The core scanner logic is decoupled from persistence and concrete backends via domain contracts (`abstract interface class`).
- Yamt-specific host adapters are colocated in `data/adapters/`:
  - `YamtReceiptStorageGateway` connects to `InventoryItemRepository`, `ManualProductCatalogService` and the receipt alias repository. `receipt_item_builders.dart` builds the item and the catalog product.
  - `YamtReceiptProductResolver` connects to `GlobalFoodItemMatcher` and `OffProductSearchRepository`.
  - `YamtReceiptManualProductPicker` opens the host product search / manual item creation sheets.
- `SharedReceiptListener` wraps the root router, listens for share intents, and runs the scan coordinator. The Vorrat list is snapshot-driven, so a save needs no invalidation.
- `ReceiptStoreNameDialog` owns its text controller.
- An open line (`ReceiptLineItem.isOpen`) has a barcode button on its card (`ReceiptItemScanButton`, B18). It opens the product search with the camera under the field (`ReceiptManualProductPicker.pickProduct` with `scans`); the scanner feature has no camera page of its own. The picker gives the search the printed name, quantity, and price of the line, and never the barcode of the product the line had (B15).

- Shared text or a shared url is not a receipt: `SharedReceiptService` puts it into `PendingSharedText` (`core/device/pending_shared_text.dart`), which the Kochbuch (`cookbook_new`) takes. A receipt file stays a receipt also when the sender adds a text to it, and any other file is no text then either. A link into the app, such as a household invite, goes to the router and never counts as text, even with words around it, and a share nothing can be read from raises a signal for the Kochbuch's message. On Android, a share that arrives before the service listens waits in `MainActivity.kt` until the service says so over `de.yamt.app/share_ready`.

## Rules

- Only a line the cook assigned before (own exact alias, same store) is pre-filled (`ReceiptLineItem.isPrefilled`). Every other line shows its first candidate as a suggestion (`ReceiptItemSuggestionTile`) that the cook taps to accept. There is no bulk "accept all" action.
- Candidates come in four groups: own exact alias, others' exact alias, server hits in server order, own and catalog hits. There is no shared score across the groups.
- A plain food (`CandidateSource.plainFood`, #967) stays private: it writes no catalog product, no barcode record, no alias, and no selection feedback to the search server, even with a barcode the user typed (`receipt_review_controller.dart`). Its size comes from the line or from a counted portion of the food, never from the pick (`ReceiptLineItem.productSize`, used by the save and the hint).
- A suggestion the cook did not touch writes no alias and sends no selection feedback. A pre-filled line the cook did not touch writes no alias again.
- The receipt search sends the printed line as `raw` and the AI's readable name as `name`, when it differs.
- A line that got no suggestion because the catalog or the product search failed shows the hint "Vorschläge konnten nicht geladen werden." (B10). The scan flow sets `ReceiptLineItem.suggestionsUnavailable` from `ReceiptProductResolver.resolveBatch` (`unavailableItemIds`), and the draft keeps it.

## Migration Notes

This reworked scanner feature completely replaces the legacy scanner architecture:
- Replaced the legacy monolithic `InventoryReceiptReviewSheet` (which had 760+ line widgets and 3400+ line test files) with 16 modular, focused widgets (< 270 lines each).
- Replaced the legacy manual provider architecture and state machines with clean Riverpod `@Riverpod` notifiers (`ReceiptReviewController`).
- Introduced decoupled contracts with dedicated fakes (`test/features/scanner/fakes/`), enabling isolated, blazing-fast unit and widget testing without Firestore or network dependencies.
- Unified single-image, multi-image, PDF, and share-intent inputs under `ReceiptScanFlowCoordinator`.

## Tests

All scanner unit and widget tests live under `test/features/scanner/`.
