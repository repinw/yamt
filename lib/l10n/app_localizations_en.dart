// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeInventory => 'Inventory';

  @override
  String get homeShopping => 'Shopping';

  @override
  String get homeCalories => 'Diary';

  @override
  String get homeCookbook => 'Cookbook';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeProfile => 'Profile';

  @override
  String get homeProgress => 'Progress';

  @override
  String get homeMenuTool => 'Menu';

  @override
  String get aiChefIdeaTitle => 'Recipe idea';

  @override
  String get aiChefUseInventoryTitle => 'Inventory first';

  @override
  String get aiChefUseInventorySubtitle =>
      'We use what you have at home first.';

  @override
  String get aiChefWishesLabel => 'Wishes';

  @override
  String get aiChefWishesHint => 'e.g. salmon, quick';

  @override
  String get aiChefExclusionsLabel => 'No way';

  @override
  String get aiChefExclusionsAddAction => 'Ingredient';

  @override
  String get aiChefExclusionsInputHint => 'e.g. cilantro';

  @override
  String aiChefExclusionsRemoveTooltip(String ingredient) {
    return 'Remove $ingredient';
  }

  @override
  String get aiChefExclusionsSaveError => 'We could not save your list.';

  @override
  String get aiChefExclusionsLoadError => 'We could not load your list.';

  @override
  String get aiChefWishesAddAction => 'Wish';

  @override
  String get aiChefMustUseLabel => 'Must go in';

  @override
  String get aiChefMustUseSearchHint => 'Search your inventory';

  @override
  String get aiChefMustUseOldestFirst => 'Longest in stock';

  @override
  String aiChefMustUseDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String aiChefMustUseApply(int count) {
    return 'Apply ($count)';
  }

  @override
  String get aiChefMustUseEmpty => 'Your inventory is empty.';

  @override
  String get aiChefMustUseLoadError => 'We could not load your inventory.';

  @override
  String get aiChefGenerateAction => 'Suggest a recipe';

  @override
  String get aiChefGeneratingTitle => 'We\'re putting a recipe together …';

  @override
  String get aiChefSaveAction => 'Save to cookbook';

  @override
  String get aiChefSaveSuccess => 'Saved to the cookbook.';

  @override
  String get aiChefSaveError => 'Failed to save recipe.';

  @override
  String get productSearchHubAiAction => 'AI';

  @override
  String get productSearchHubCreateOwnAction => 'Create';

  @override
  String get productSearchHubSearchHint => 'Name, brand…';

  @override
  String get productSearchHubClearSearchAction => 'Clear search';

  @override
  String get productSearchHubSearchLoading => 'Searching products';

  @override
  String get productSearchHubSearchLoadFailed => 'Product search failed.';

  @override
  String get productSearchHubSearchRetryAction => 'Retry';

  @override
  String get productSearchHubSearchEmptyState => 'No matching products found.';

  @override
  String get productSearchHubSearchOfflineState =>
      'No search without a connection. The search runs again once you are online.';

  @override
  String get eatPageAmountUnknown => '–';

  @override
  String get productSearchHubMissingNutritionHint =>
      'Required values are missing. Every EU nutrition label lists them.';

  @override
  String get productEditorPhotosHint =>
      'Two photos fill in the product. You only check it.';

  @override
  String get productEditorFrontPhoto => 'Front';

  @override
  String get productEditorCreateAction => 'Create';

  @override
  String get productEditorSaveAction => 'Save';

  @override
  String get productEditorSaveChangesAction => 'Save changes';

  @override
  String get productEditorDiscardNewQuestion => 'Discard the product?';

  @override
  String get productEditorDiscardNewConsequence =>
      'We do not save the product.';

  @override
  String get productEditorDiscardChangesConsequence =>
      'The product stays as it was.';

  @override
  String get productEditorDoneAction => 'Done';

  @override
  String get productEditorFrontPhotoHint => 'Name, brand, size';

  @override
  String get productEditorNutritionTablePhoto => 'Nutrition table';

  @override
  String get productEditorNutritionTablePhotoHint => 'Nutrition values';

  @override
  String get productEditorPhotoReading => 'Reading …';

  @override
  String productEditorMissing(String fields) {
    return 'Still missing: $fields';
  }

  @override
  String productEditorMissingValues(int count) {
    return '$count nutrition values';
  }

  @override
  String get productEditorMissingBarcode => 'Barcode – scan or “Has none”';

  @override
  String productMissingValuesHint(String values) {
    return 'Missing: $values – add';
  }

  @override
  String get productPieceWeightLabel => 'Grams per piece';

  @override
  String get productServingChoiceLabel => 'Serving';

  @override
  String productServingAmount(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String get productEditorPhotoReadName => 'Name';

  @override
  String productEditorPhotoReadValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count values',
      one: '1 value',
    );
    return '$_temp0';
  }

  @override
  String get productEditorPhotoRead => 'Read';

  @override
  String get productEditorPhotoRetake => 'Retake';

  @override
  String get productEditorScanBarcode => 'Scan';

  @override
  String get productEditorNoBarcode => 'Has none';

  @override
  String get productEditorBarcodeFromPhoto => 'Found on the photo';

  @override
  String get productEditorBarcodeFromAi => 'Read by the AI, please check';

  @override
  String get productEditorBarcodeMissing => 'No barcode on the photos';

  @override
  String get productEditorCameraFailed => 'Could not take the photo.';

  @override
  String get productEditorCameraUnsupported =>
      'This device cannot take photos.';

  @override
  String get productEditorPhotosNotSaved =>
      'The photos could not be stored. The product is saved without them.';

  @override
  String get productEditorPhotoLost =>
      'The photo didn\'t reach us. Please take it again.';

  @override
  String get photoUploadQueued => 'Photos will be uploaded later.';

  @override
  String get productEditorTakeNutritionTablePhoto =>
      'Photograph the nutrition table';

  @override
  String productSearchHubStoredInVorrat(String name) {
    return '$name is in stock';
  }

  @override
  String get inventoryRestToStockNo => 'No';

  @override
  String get inventoryRestToStockYes => 'To stock';

  @override
  String get inventoryLowStockQuestion => 'Put it on the shopping list?';

  @override
  String get inventoryLowStockRunningLow => 'Stock is running low';

  @override
  String get inventoryLowStockEmpty => 'Out of stock';

  @override
  String get inventoryLowStockAddAction => 'Add to list';

  @override
  String get inventoryLowStockSkipAction => 'Not now';

  @override
  String get inventoryPackChoiceTitle => 'Take from inventory?';

  @override
  String get inventoryPackChoiceSkip => 'Don\'t take';

  @override
  String get productSearchHubRecentlySelectedLoading =>
      'Loading recent products';

  @override
  String get productSearchHubRecentlySelectedLoadFailed =>
      'Could not load recent products.';

  @override
  String get productSearchHubRecentlySelectedRetryAction => 'Retry';

  @override
  String get productSearchHubRecentlySelectedEmptyState =>
      'Your latest foods will show up here.';

  @override
  String get productSearchHintEat => 'Search foods';

  @override
  String get productSearchHintInventory => 'Fill up your stock';

  @override
  String get productSearchHintCombine => 'What goes with it?';

  @override
  String productSearchHintReceiptLine(String line) {
    return 'What is $line?';
  }

  @override
  String get productSearchHintRecipe => 'Search foods';

  @override
  String get productSearchHintReplace => 'Replace with what?';

  @override
  String get productSearchReplaceAction => 'Replace';

  @override
  String get productSearchReplaceCancel => 'Cancel';

  @override
  String productSearchReplaceQuestion(String oldName, String newName) {
    return 'Replace $oldName with $newName?';
  }

  @override
  String productSearchReplaceAfterAmount(
    String amount,
    String food,
    String amountIsOne,
    String kcal,
    String unit,
  ) {
    String _temp0 = intl.Intl.selectLogic(amountIsOne, {
      'one': 'is',
      'other': 'are',
    });
    return 'Afterwards $amount of $food $_temp0 in stock, $kcal kcal per 100 $unit.';
  }

  @override
  String productSearchReplaceKcalOnly(String food, String kcal, String unit) {
    return '$food has $kcal kcal per 100 $unit.';
  }

  @override
  String get productSearchHintMore => 'Anything else?';

  @override
  String get productSearchHintListening => 'We are listening …';

  @override
  String get productSearchCloseCamera => 'Close camera';

  @override
  String receiptLineQuantity(num quantity) {
    final intl.NumberFormat quantityNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantityString = quantityNumberFormat.format(quantity);

    return '${quantityString}x';
  }

  @override
  String get productSearchFromReceipt => 'From the receipt';

  @override
  String get barcodeCameraHint => 'Hold a barcode in view';

  @override
  String get barcodeLampOn => 'Turn on the flashlight';

  @override
  String get barcodeLampOff => 'Turn off the flashlight';

  @override
  String get barcodeCameraNeeded => 'We need the camera to scan.';

  @override
  String get barcodeCameraAllow => 'Allow camera';

  @override
  String get barcodeCameraFailed =>
      'The camera is not working right now. Close it and try again.';

  @override
  String get productSearchScanAction => 'Scan';

  @override
  String get productSearchRecent => 'Recent';

  @override
  String get commonPer100g => 'per 100 g';

  @override
  String get commonPer100ml => 'per 100 ml';

  @override
  String get productSearchBrandHeading => 'Specific brand';

  @override
  String get productSearchNoBrand => 'No brand';

  @override
  String productSearchMacroFat(String value) {
    return 'F $value';
  }

  @override
  String productSearchMacroCarbs(String value) {
    return 'C $value';
  }

  @override
  String productSearchMacroProtein(String value) {
    return 'P $value';
  }

  @override
  String get productSearchNoValue => '–';

  @override
  String productSearchKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String productSearchForAmount(String amount) {
    return 'for $amount';
  }

  @override
  String productSearchStock(String amount) {
    return '$amount in stock';
  }

  @override
  String get productSearchStockLoadFailed => 'We couldn\'t load your stock.';

  @override
  String productSearchPackageCount(int count, String size) {
    return '$count × $size';
  }

  @override
  String productSearchBarItem(String name, String amount) {
    return '$name, $amount';
  }

  @override
  String productSearchBarTotal(String kcal) {
    return 'total $kcal kcal';
  }

  @override
  String get productSearchSaveDiary => 'To diary';

  @override
  String get productSearchSaveStock => 'To stock';

  @override
  String productSearchBarPackage(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs, $size',
      one: '1 pack, $size',
    );
    return '$_temp0';
  }

  @override
  String productSearchBarPieces(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces, $size',
      one: '1 piece, $size',
    );
    return '$_temp0';
  }

  @override
  String productSearchListSaveDiaryKcal(String kcal) {
    return 'To diary $kcal kcal';
  }

  @override
  String get productSearchMoreRow => 'Add more';

  @override
  String productSearchListPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs',
      one: '1 pack',
    );
    return '$_temp0';
  }

  @override
  String productSearchListPerAmount(String amount) {
    return 'per $amount';
  }

  @override
  String productSearchListPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String productSearchOnlyLeft(String amount) {
    return 'Only $amount left';
  }

  @override
  String productSearchAmountTitle(String food) {
    return 'How much $food?';
  }

  @override
  String get productSearchCollectAddAction => 'Add';

  @override
  String get productSearchApplyAction => 'Apply';

  @override
  String get productSearchUnitPieces => 'Pieces';

  @override
  String get productSearchUnitGrams => 'Grams';

  @override
  String productSearchSheetTotal(String amount) {
    return 'total $amount';
  }

  @override
  String productSearchSheetApprox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count pieces',
      one: 'about 1 piece',
    );
    return '$_temp0';
  }

  @override
  String get productSearchDiscardTitle => 'Discard what you collected?';

  @override
  String get productSearchDiscardKeepAction => 'Keep collecting';

  @override
  String productSearchDiscardDiary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We won\'t log the $count foods.',
      one: 'We won\'t log the food.',
    );
    return '$_temp0';
  }

  @override
  String productSearchDiscardStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We won\'t put the $count foods into stock.',
      one: 'We won\'t put the food into stock.',
    );
    return '$_temp0';
  }

  @override
  String get productSearchSaveDiaryFailed =>
      'We could not log the foods in your diary. What is still missing stays collected.';

  @override
  String get productSearchSaveStockFailed =>
      'We could not put the foods into stock. What is still missing stays collected.';

  @override
  String get productSearchNutritionMissing => 'Nutrition missing';

  @override
  String productSearchLabelFillIn(String food) {
    return 'Complete $food';
  }

  @override
  String productSearchPlanDaysTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods',
      one: '1 food',
    );
    return 'Plan · $_temp0';
  }

  @override
  String productSearchPlanDaysTitleFood(String food) {
    return 'Plan · $food';
  }

  @override
  String get productSearchPlanFailed =>
      'We could not plan the foods. What is still missing stays collected.';

  @override
  String productSearchPlanDaySaved(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods planned for $day',
      one: '1 food planned for $day',
    );
    return '$_temp0';
  }

  @override
  String productSearchPlanDaysSaved(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods planned for $days days',
      one: '1 food planned for $days days',
    );
    return '$_temp0';
  }

  @override
  String productSearchLabelAdd(String food) {
    return 'Add $food';
  }

  @override
  String productSearchLabelInCollection(String food) {
    return '$food is added';
  }

  @override
  String productSearchLabelOpenList(int count) {
    return 'Open list, $count collected';
  }

  @override
  String productSearchLabelChangeAmount(String food) {
    return 'Change amount of $food';
  }

  @override
  String productSearchLabelChangeCount(String food) {
    return 'Change number of $food';
  }

  @override
  String productSearchLabelRemove(String food) {
    return 'Remove $food';
  }

  @override
  String get productSearchLabelBackToSearch => 'Back to search';

  @override
  String get productSearchLabelBack => 'Back';

  @override
  String productSearchLabelMacro(String label, String grams) {
    return '$label $grams';
  }

  @override
  String get inventoryPageTitle => 'Inventory';

  @override
  String get inventorySortAction => 'Sort';

  @override
  String get inventoryQuickFilterAll => 'All';

  @override
  String get inventoryQuickFilterPlanned => 'Planned';

  @override
  String get inventoryQuickFilterOpen => 'Open';

  @override
  String get inventoryQuickFilterMeals => 'Meals';

  @override
  String get inventoryQuickFilterLow => 'Almost empty';

  @override
  String inventoryRowOfAmount(String amount) {
    return 'of $amount';
  }

  @override
  String stockAmountKilograms(String amount) {
    return '$amount kg';
  }

  @override
  String stockAmountLiters(String amount) {
    return '$amount l';
  }

  @override
  String get stockAmountCountQuestion => 'How many do you have?';

  @override
  String stockAmountPack(String size) {
    return 'Pack $size';
  }

  @override
  String stockAmountNeedRest(String need, String rest) {
    return 'The recipe needs $need. The rest, $rest, stays in stock.';
  }

  @override
  String stockAmountNeedAll(String need) {
    return 'The recipe needs all of it: $need.';
  }

  @override
  String stockAmountMissing(String need, String missing) {
    return 'The recipe needs $need. You are $missing short.';
  }

  @override
  String stockAmountNutrition(String kcal, String unit) {
    return 'Nutrition · $kcal kcal per 100 $unit';
  }

  @override
  String get stockAmountEnterValue => 'Enter how much you have.';

  @override
  String get stockAmountLess => 'One less';

  @override
  String get stockAmountMore => 'One more';

  @override
  String get stockAmountPieceWeightHint => 'Weight, if you know it';

  @override
  String inventoryRowPlanMissing(String amount) {
    return '$amount missing';
  }

  @override
  String inventoryRowPlanned(String amount) {
    return '$amount planned';
  }

  @override
  String get inventoryRowLow => 'almost empty';

  @override
  String inventoryRowMealFromRecipe(String left, int total) {
    return 'From recipe · $left of $total portions';
  }

  @override
  String inventoryRowMealCooked(String left, int total) {
    return 'Cooked · $left of $total portions';
  }

  @override
  String inventoryRowMealCookedPieces(String left, int total) {
    return 'Cooked · $left of $total pieces';
  }

  @override
  String inventoryRowMealCombined(String left, int total) {
    return 'Combined · $left of $total portions';
  }

  @override
  String get inventoryMealInPot => 'In the pot';

  @override
  String inventoryRowMealMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients missing',
      one: '1 ingredient missing',
    );
    return '$_temp0';
  }

  @override
  String get inventorySortNewestFirst => 'Newest first';

  @override
  String get inventorySortOldestFirst => 'Oldest first';

  @override
  String get inventorySortLeastFirst => 'Least first';

  @override
  String get inventorySortMostFirst => 'Most first';

  @override
  String get inventoryActionManualSearch => 'Search';

  @override
  String get inventoryActionAiSuggestion => 'AI suggestion';

  @override
  String get inventoryActionUploadImagePdf => 'Upload image/PDF';

  @override
  String get inventoryDockAddAction => 'Add';

  @override
  String get inventoryDockReceiptTool => 'Receipt';

  @override
  String get inventoryAddManualSearchDescription =>
      'Find a food by name or brand';

  @override
  String get inventoryAddAiDescription =>
      'Describe a food and the AI estimates its nutrition';

  @override
  String get inventoryAddCreateDescription =>
      'Add your own product, from photos or by hand';

  @override
  String get inventoryAddUploadDescription =>
      'Read a receipt from an image or PDF';

  @override
  String get inventoryReceiptPhotoAction => 'Photograph receipt';

  @override
  String get inventoryReceiptPhotoDescription =>
      'Take a photo of the receipt with the camera';

  @override
  String get inventorySharedReceiptConfirmTitle => 'Scan shared receipt?';

  @override
  String get inventorySharedReceiptConfirmSingleMessage =>
      'Do you want to scan this shared file as a receipt?';

  @override
  String inventorySharedReceiptConfirmMultipleMessage(int count) {
    return 'Do you want to scan $count shared files as receipts?';
  }

  @override
  String get inventorySharedReceiptConfirmAction => 'Scan';

  @override
  String get inventoryReceiptReviewEditAction => 'Edit';

  @override
  String get inventoryReceiptReviewFieldName => 'Name';

  @override
  String get inventoryReceiptReviewFieldQuantity => 'Quantity';

  @override
  String get inventoryReceiptReviewFieldWeightUnit => 'Unit';

  @override
  String get inventoryReceiptReviewWeightUnitPiece => 'Piece';

  @override
  String get inventoryUnitGram => 'g';

  @override
  String get inventoryUnitMilliliter => 'ml';

  @override
  String get inventoryUnitPiece => 'pc';

  @override
  String get inventoryReceiptReviewFieldBrand => 'Brand';

  @override
  String get inventoryReceiptReviewInvalidNumber =>
      'Please enter valid numbers.';

  @override
  String get inventoryReceiptReviewManualDataSaveAction => 'Apply';

  @override
  String get inventoryReceiptReviewManualDataRequired =>
      'Please select a product, scan a barcode, or add nutrition.';

  @override
  String get inventoryReceiptReviewCancelAction => 'Cancel';

  @override
  String get inventoryReceiptReviewSaveAction => 'Save';

  @override
  String get inventoryListModeByReceipt => 'By receipt';

  @override
  String get inventoryViewStock => 'Stock';

  @override
  String get inventoryViewHistory => 'History';

  @override
  String get inventoryActivityLoading => 'Loading history…';

  @override
  String get inventoryActivityLoadFailed => 'Could not load history.';

  @override
  String get inventoryActivityEmptyTitle => 'No inventory history yet';

  @override
  String get inventoryActivityActorFallback => 'Household member';

  @override
  String inventoryActivityPieceAmount(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String inventoryActivityItemAdded(String actor, String item, String amount) {
    return '$actor added $amount of $item.';
  }

  @override
  String inventoryActivityItemConsumed(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor ate $amount of $item.';
  }

  @override
  String inventoryActivityItemDiscarded(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor discarded $amount of $item.';
  }

  @override
  String inventoryActivityItemDeleted(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor deleted $amount of $item.';
  }

  @override
  String inventoryActivityItemRestored(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor restored $amount of $item.';
  }

  @override
  String inventoryActivityItemUsedInPreparedMeal(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor used $amount of $item for a prepared meal.';
  }

  @override
  String inventoryActivityItemReturnedFromPreparedMeal(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor returned $amount of $item from a prepared meal.';
  }

  @override
  String get inventorySearchHint => 'Search';

  @override
  String get inventorySearchClearAction => 'Clear search';

  @override
  String get inventoryViewListAction => 'List';

  @override
  String get inventoryViewTilesAction => 'Tiles';

  @override
  String get inventorySortAdded => 'Added';

  @override
  String get inventorySortEaten => 'Eaten';

  @override
  String get inventorySortAlphabetical => 'Alphabetical';

  @override
  String get inventorySortQuantity => 'Amount';

  @override
  String get inventorySortDirectionAlphaAscending => 'A to Z';

  @override
  String get inventorySortDirectionAlphaDescending => 'Z to A';

  @override
  String get inventoryHideConsumedFilterTitle => 'Hide consumed';

  @override
  String get inventoryReceiptGroupTitle => 'Receipt';

  @override
  String get inventoryReceiptGroupNoReceipt => 'No receipt';

  @override
  String get inventoryReceiptGroupItems => 'items';

  @override
  String inventoryItemRemovedMessage(String name) {
    return '$name removed.';
  }

  @override
  String inventoryPartRemovedMessage(String amount, String name) {
    return '$amount $name removed.';
  }

  @override
  String inventoryAmountAboveStockMessage(String amount) {
    return 'Only $amount left.';
  }

  @override
  String get inventoryAmountInvalidMessage => 'Please enter an amount above 0.';

  @override
  String get inventoryAmountInvalidWholeMessage =>
      'Please enter a whole number above 0.';

  @override
  String get inventoryAmountDialogAllRemainingAction => 'All/Rest';

  @override
  String get inventoryItemEatSheetDecreasePortionCountAction =>
      'Decrease portions';

  @override
  String get inventoryItemEatSheetIncreasePortionCountAction =>
      'Increase portions';

  @override
  String get inventoryItemEatSheetDefaultPortionLabel => 'Portion';

  @override
  String get inventoryItemEatSheetUnitPiece => 'Piece';

  @override
  String get inventoryItemEatSheetInedibleAmountLabel =>
      'Subtract inedible part';

  @override
  String get inventoryItemEatSheetInedibleAmountFieldLabel => 'Inedible amount';

  @override
  String get inventoryItemEatSheetInedibleAmountError =>
      'The deducted amount must be smaller than the eaten amount.';

  @override
  String get inventoryItemEatSheetConfirmAction => 'To diary';

  @override
  String get eatPagePlanIconTooltip => 'Plan';

  @override
  String get eatPageStoreIconTooltip => 'To stock';

  @override
  String get eatDockGrams => 'Grams';

  @override
  String get eatDockMilliliters => 'Milliliters';

  @override
  String get eatDockPackage => 'Pack';

  @override
  String get eatDockHalfPackage => '½ pack';

  @override
  String get eatDockQuarterPackage => '¼ pack';

  @override
  String eatDockPickedPortion(String name, String amount) {
    return '$name ($amount)';
  }

  @override
  String get eatDockNewPortionRow => '+ New portion';

  @override
  String get eatDockNewPortionTitle => 'New portion';

  @override
  String get eatDockPortionName => 'Name';

  @override
  String get eatDockSaveFailed => 'We couldn\'t save the portion.';

  @override
  String get eatDockDeleteFailed => 'Couldn\'t delete the portion';

  @override
  String eatDockDeletePortionQuestion(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get eatDockDeletePortionConsequence =>
      'We take the portion off your list. Your diary stays as it is.';

  @override
  String get eatDockDeletePortionAction => 'Delete';

  @override
  String eatDockOnlyLeft(String amount) {
    return 'Only $amount left';
  }

  @override
  String eatPageHeadLine(String brand, String details) {
    return '$brand · $details';
  }

  @override
  String get eatPotWeighTitle => 'Pot on the scale';

  @override
  String get eatPotWeighReminder =>
      'Water may have evaporated since the last weighing. Weigh the pot again so it is right for everyone.';

  @override
  String eatPotNetWeight(int tare, int net) {
    return '− empty pot $tare g = $net g in the pot';
  }

  @override
  String get eatPotTakeOutHint =>
      'Then set the scale to 0 and enter the grams you took.';

  @override
  String get eatPotTooLight => 'Not heavier than the empty pot';

  @override
  String get eatPageRest => 'Rest';

  @override
  String get eatPageRestHint =>
      'Rest takes everything in the pot, so the sum is right without a scale.';

  @override
  String get eatPagePlanReminderHint =>
      'A plan counts only once every row is filled. Until then it is a reminder without kcal.';

  @override
  String eatPageMealPortionGrams(String portions, int grams) {
    return '$portions · $grams g';
  }

  @override
  String get eatPagePotUnit => 'pot';

  @override
  String get eatPagePlanAction => 'Plan';

  @override
  String get eatPageNutritionTitle => 'Nutrition';

  @override
  String get eatPageItemTitle => 'Item';

  @override
  String get eatPageMealTitle => 'Meal';

  @override
  String get eatPageIngredientMissing => 'Missing – not taken from stock';

  @override
  String get eatPageIngredientIgnored => 'Ignored – not counted';

  @override
  String get eatPageIngredientNutritionIncomplete =>
      'Nutrition values incomplete';

  @override
  String get eatPageReplaceProduct => 'Replace product';

  @override
  String get eatPageOnShoppingList => 'On the shopping list';

  @override
  String get eatPageCombineLink => 'Combine with another food';

  @override
  String get eatPageCombineAdd => '+ Add food';

  @override
  String get eatPageCombinePickConfirm => 'Add';

  @override
  String get eatPageCombineNoMoreStock =>
      'Every fitting food from your stock is already in the meal.';

  @override
  String get eatPageCombineNeedsNutrition =>
      'This food has no nutrition values to add up.';

  @override
  String get eatPageCombineAddFood => 'Add';

  @override
  String get eatPageCombineStore => 'Keep in stock';

  @override
  String eatPageMealTotal(String amount) {
    return 'total $amount';
  }

  @override
  String inventoryStockAddConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add to stock ($count packages)',
      one: 'Add to stock (1 package)',
    );
    return '$_temp0';
  }

  @override
  String get eatPagePackages => 'Packages';

  @override
  String get eatPageRemovePackage => 'One package less';

  @override
  String get eatPageAddPackage => 'One package more';

  @override
  String inventoryStockAddPieceConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add to stock ($count pieces)',
      one: 'Add to stock (1 piece)',
    );
    return '$_temp0';
  }

  @override
  String inventoryStockAddPieceSize(String size) {
    return 'Piece: $size';
  }

  @override
  String get eatPagePieces => 'Pieces';

  @override
  String get eatPageRemovePiece => 'One piece less';

  @override
  String get eatPageAddPiece => 'One piece more';

  @override
  String get eatPageMealPortions => 'Portions';

  @override
  String eatPageMealPerPortion(String amount) {
    return 'portion $amount';
  }

  @override
  String get eatPageMealUnknownValue => '–';

  @override
  String get eatPageCombineConfirm => 'Meal to diary';

  @override
  String get eatPageCombineRemove => 'Remove from the list';

  @override
  String get eatPageCombineAmount => 'Amount';

  @override
  String get eatPageCombineFailed => 'Could not log the meal.';

  @override
  String eatPageWhen(String day, String meal) {
    return '$day · $meal';
  }

  @override
  String get eatPageChangeWhenAction => 'Change';

  @override
  String get eatPagePickDay => 'Other day…';

  @override
  String get eatPagePlanDayTitle => 'Plan for';

  @override
  String get eatPagePortionNameHint => 'e.g. slice';

  @override
  String get eatPageSavePortion => 'Save';

  @override
  String eatPageInStock(String amount) {
    return '$amount in stock';
  }

  @override
  String eatPageKcal(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get eatPageAll => 'All';

  @override
  String get eatPageRecentMark => 'Last';

  @override
  String eatPageMark(String label, String amount) {
    return '$label ($amount)';
  }

  @override
  String eatPageApprox(String amount) {
    return '≈ $amount';
  }

  @override
  String get eatPageStockQuestion => 'How much of it do you have at home?';

  @override
  String eatPageStockPerPiece(String unit) {
    return '$unit per piece';
  }

  @override
  String get eatPageStockPackWeightMissing => 'How heavy is one pack?';

  @override
  String get eatPageStockApply => 'Apply';

  @override
  String get eatPagePortionsUnit => 'port.';

  @override
  String inventoryEatSheetPortionsHeader(num count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount portions',
      one: '$amount portion',
    );
    return '$_temp0';
  }

  @override
  String inventoryEatSheetAmountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String inventoryItemEatSheetInedibleAmountSummary(String amount) {
    return 'Inedible part: $amount';
  }

  @override
  String get inventorySplitTitle => 'Split differently';

  @override
  String inventorySplitPortionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions are still there.',
      one: '1 portion is still there.',
    );
    return '$_temp0';
  }

  @override
  String inventorySplitPortionWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'portions',
      one: 'portion',
    );
    return '$_temp0';
  }

  @override
  String inventorySplitPerPortion(String grams, String kcal) {
    return '$grams g each · $kcal kcal';
  }

  @override
  String inventorySplitPerPortionNoWeight(String kcal) {
    return '$kcal kcal each';
  }

  @override
  String inventorySplitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split into $count portions',
      one: 'Split into 1 portion',
    );
    return '$_temp0';
  }

  @override
  String get inventorySplitFailed => 'We couldn’t split it. Try again.';

  @override
  String get inventoryItemAddToListAction => 'Add to list';

  @override
  String get inventoryItemAddToShoppingListAction => 'Add to shopping list';

  @override
  String get inventoryItemBuyAgainSucceeded => 'Item added to shopping list.';

  @override
  String get inventoryItemRemoveAction => 'Remove';

  @override
  String inventoryItemRemoveQuestion(String name) {
    return 'Remove $name?';
  }

  @override
  String get inventoryItemRemoveConsequence =>
      'We delete the item from the inventory.';

  @override
  String get inventoryItemThrowAwayAction => 'Throw away';

  @override
  String get inventoryItemUpdatedMessage => 'Inventory item updated.';

  @override
  String get inventoryItemEditRequiresFullItem =>
      'You can edit the item only while it is still fully available.';

  @override
  String get inventoryItemSwapCandidateRequiresFullItem =>
      'You can swap the candidate only while the item is still fully available.';

  @override
  String get inventoryItemActionFailed => 'Action failed. Please try again.';

  @override
  String get inventoryItemReanalyzeFailed =>
      'The new estimate could not be applied.';

  @override
  String get inventoryItemCannotPlan =>
      'Could not plan: this amount needs the calorie editor';

  @override
  String get inventoryBarcodeScanUnsupported =>
      'Barcode scanning is currently supported on Android and iOS.';

  @override
  String get inventoryManualAddHint =>
      'Scan a barcode. Then you can review the product, save it, or add nutrition values.';

  @override
  String get inventoryManualAddScanBarcodeAction => 'Scan barcode';

  @override
  String get inventoryManualAddResolving => 'Looking up barcode…';

  @override
  String get inventoryManualAddCandidateTitle => 'Select product';

  @override
  String get inventoryManualAddCandidateSubtitle =>
      'Multiple matching products were found for this barcode.';

  @override
  String get inventoryManualAddCandidateSourceLearned => 'Community';

  @override
  String get inventoryManualAddCandidateSourceOff => 'OFF';

  @override
  String get inventoryManualAddNotFound =>
      'No matching product was found for this barcode.';

  @override
  String get inventoryManualAddLookupFailed =>
      'Barcode lookup failed. Please try again.';

  @override
  String get inventoryManualAddLookupOffline =>
      'Without a connection, the barcode cannot be looked up. Try again once you are online.';

  @override
  String get inventoryManualAddSaveFailed =>
      'The product could not be added to the inventory.';

  @override
  String get inventoryManualAddPackageSizeLabel => 'Package size';

  @override
  String get inventoryManualAddResultActionInventory => 'Inventory';

  @override
  String get inventoryManualAddResultActionEat => 'Eat';

  @override
  String get inventoryManualAddNutritionMissing => 'Nutrition missing';

  @override
  String get inventoryManualAddNutritionMissingCalories => 'Calories missing';

  @override
  String get inventoryManualAddNutritionIncomplete => 'Nutrition incomplete';

  @override
  String get inventoryManualAddNutritionComplete => 'Nutrition complete';

  @override
  String get inventoryManualAddNutritionVerified => 'Nutrition verified';

  @override
  String get inventoryManualAddCreateOwnAction => 'Create manually';

  @override
  String get inventoryManualAddEatNowRequiresNutrition =>
      'Only available when nutrition values are present.';

  @override
  String get inventoryManualAddMissingBarcodeTitle => 'Add barcode?';

  @override
  String get inventoryManualAddMissingBarcodeMessage =>
      'This product has no barcode yet. Enter one now so it can be recognized next time, or save it without a barcode.';

  @override
  String get inventoryManualAddMissingBarcodeLabel => 'Barcode';

  @override
  String get inventoryManualAddMissingBarcodeRequired =>
      'Enter a barcode or save without one.';

  @override
  String get inventoryManualAddMissingBarcodeSaveWithout =>
      'Save without barcode';

  @override
  String get inventoryManualAddMissingBarcodeSave => 'Save';

  @override
  String get inventoryManualAddVoiceSearchStartTooltip => 'Start voice search';

  @override
  String get inventoryManualAddVoiceSearchStopTooltip => 'Stop voice search';

  @override
  String get inventoryManualAddVoiceSearchUnavailable =>
      'Voice search is not currently supported on this device.';

  @override
  String get inventoryManualAddVoiceSearchPermissionDenied =>
      'Please allow microphone access to use voice search.';

  @override
  String get inventoryManualAddVoiceSearchFailed =>
      'Voice search could not be started. Please try again.';

  @override
  String get inventoryManualAddStoreName => 'Added manually';

  @override
  String get inventoryEmptyState =>
      'No items in your fridge yet. Scan a receipt or add foods manually.';

  @override
  String get inventoryFilteredEmptyState =>
      'No items match your search or active filters.';

  @override
  String get inventoryLoadFailed => 'Could not load inventory items.';

  @override
  String get inventoryRetryAction => 'Retry';

  @override
  String get preparedMealEditDiscardConsequence => 'The meal stays as it was.';

  @override
  String get preparedMealEditLockedHint =>
      'Portions of this meal are already eaten, so its ingredients and portions stay fixed. You can still change the name and picture.';

  @override
  String get preparedMealNameLabel => 'Meal name';

  @override
  String get preparedMealInvalidPortionsRange =>
      'Please enter a valid portion count within the available range.';

  @override
  String get preparedMealImageLabel => 'Cover image';

  @override
  String get preparedMealAddImageAction => 'Add image';

  @override
  String get preparedMealChangeImageAction => 'Change image';

  @override
  String get preparedMealRemoveImageAction => 'Remove image';

  @override
  String get preparedMealImageCameraAction => 'Take photo';

  @override
  String get preparedMealImagePickFailed => 'Could not pick the meal image.';

  @override
  String get preparedMealImageTooLarge => 'The selected image is too large.';

  @override
  String get preparedMealIngredientsTitle => 'Ingredients';

  @override
  String get preparedMealEmptyIngredientsMessage =>
      'Add at least one ingredient before saving.';

  @override
  String get preparedMealBindAction => 'Combine foods';

  @override
  String get preparedMealSelectionNeedsStockFood =>
      'Pick a food from the inventory';

  @override
  String preparedMealSelectionCount(int count) {
    return '$count selected';
  }

  @override
  String get inventorySelectionCatalogSearch => 'Search the catalog';

  @override
  String inventorySelectionCatalogSearchQuery(String query) {
    return 'Search “$query” in the catalog';
  }

  @override
  String get inventorySelectionCatalogFoodRemove => 'Remove from the meal';

  @override
  String get preparedMealUpdatedMessage => 'Prepared meal updated.';

  @override
  String get preparedMealActionFailed =>
      'Prepared meal action failed. Please try again.';

  @override
  String preparedMealIngredientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String get preparedMealPendingIngredientAddAction => 'Add ingredient';

  @override
  String get preparedMealPendingIngredientIgnoreAction => 'Ignore ingredient';

  @override
  String get preparedMealPendingIngredientSelectionTitle =>
      'Add ingredient from stock';

  @override
  String get preparedMealPendingIngredientSelectionEmpty =>
      'No item in stock fits this ingredient.';

  @override
  String get preparedMealPendingIngredientSelectionUnitHint =>
      'Only items that supply the amount in its unit.';

  @override
  String get preparedMealPendingIngredientFillFailed =>
      'Ingredient could not be added to the meal.';

  @override
  String get preparedMealPendingIngredientIgnoreFailed =>
      'Ingredient could not be ignored.';

  @override
  String get preparedMealPendingIngredientUnignoreAction => 'Stop ignoring';

  @override
  String get preparedMealPendingIngredientUnignoreFailed =>
      'Ingredient could not be opened again.';

  @override
  String get preparedMealUnassignAction => 'Remove assignment';

  @override
  String get preparedMealUnassignFailed => 'Assignment could not be removed.';

  @override
  String get preparedMealEditDeleteRowAction => 'Delete row';

  @override
  String preparedMealPortionsRemaining(String remaining, int total) {
    return '$remaining of $total portions';
  }

  @override
  String preparedMealUnbundleQuestion(String name) {
    return 'Break up $name?';
  }

  @override
  String get preparedMealUnbundleConsequence =>
      'We put the remaining ingredients back into the Vorrat and delete the meal.';

  @override
  String get preparedMealUnbundleAction => 'Return to inventory';

  @override
  String get preparedMealWeightAction => 'Change weight';

  @override
  String get preparedMealWeightWholeHint =>
      'Weigh the whole dish, ideally once it has cooled. Grams per portion and per 100 g are worked out again from it.';

  @override
  String preparedMealWeightLeftHint(String portions, int total) {
    return 'Weigh what is left: $portions of $total portions. Grams per portion and per 100 g are worked out again from it. Diary entries stay as they are.';
  }

  @override
  String get preparedMealWeightFoodLabel => 'Weight of the food';

  @override
  String preparedMealWeightCurrent(int grams) {
    return 'So far $grams g';
  }

  @override
  String get preparedMealWeightInvalid => 'Enter a weight in grams.';

  @override
  String get preparedMealWeightFailed => 'The weight could not be saved.';

  @override
  String get preparedMealThrowAwayTitle => 'Throw away portions';

  @override
  String preparedMealThrowAwayQuestion(String name) {
    return 'Throw away $name?';
  }

  @override
  String get preparedMealThrowAwayConsequence =>
      'We delete the meal from the inventory.';

  @override
  String preparedMealPortionsThrownAwayMessage(
    num count,
    String portions,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$portions portions of $name thrown away.',
      one: '1 portion of $name thrown away.',
    );
    return '$_temp0';
  }

  @override
  String preparedMealPiecesThrownAwayMessage(
    num count,
    String pieces,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pieces pieces of $name thrown away.',
      one: '1 piece of $name thrown away.',
    );
    return '$_temp0';
  }

  @override
  String preparedMealThrownAwayMessage(String name) {
    return '$name thrown away.';
  }

  @override
  String get preparedMealPiecesLabel => 'Pieces';

  @override
  String get preparedMealSaveTemplateAction => 'Save as template';

  @override
  String get preparedMealTemplateNameSave => 'Save';

  @override
  String get preparedMealTemplateNoFoods =>
      'No food in your stock has an amount left and full nutrition values.';

  @override
  String get preparedMealTemplateCreateFailed => 'Could not save the template.';

  @override
  String get preparedMealTemplateSavedMessage => 'Template saved.';

  @override
  String get preparedMealTemplateCreateFromRecipeAction => 'Create from recipe';

  @override
  String get preparedMealTemplateCreateFailedMessage =>
      'Template could not be created.';

  @override
  String get preparedMealTemplateRecipeImportFailedMessage =>
      'Recipe data could not be imported.';

  @override
  String get preparedMealTemplateRecipeSheetTitle =>
      'Create template from recipe';

  @override
  String get preparedMealTemplateRecipeSheetSubtitle =>
      'Paste a recipe link, for example from Chefkoch.';

  @override
  String get preparedMealTemplateRecipeGreetingSubtitle =>
      'Simply copy the web address of your favorite recipe and we will read all ingredients automatically.';

  @override
  String get preparedMealTemplateClipboardTitle => 'Paste from clipboard';

  @override
  String get preparedMealTemplateClipboardPasteHelper =>
      'Tap here to check your clipboard for a recipe link.';

  @override
  String preparedMealTemplateClipboardPasteSuccess(String url) {
    return 'Pasted recipe from $url';
  }

  @override
  String get preparedMealTemplateClipboardNoLinkFound =>
      'No valid recipe link found in clipboard.';

  @override
  String get preparedMealTemplateAdvancedOptionsTitle =>
      'More Options (Optional)';

  @override
  String get preparedMealTemplateRecipeUrlLabel => 'Recipe link';

  @override
  String get preparedMealTemplateRecipeUrlHint => 'https://www.chefkoch.de/…';

  @override
  String get preparedMealTemplateRecipeUrlInvalid =>
      'Please enter a valid recipe link.';

  @override
  String get preparedMealTemplateNameLabel => 'Template name';

  @override
  String get preparedMealTemplateNameHelper =>
      'Optional. If empty, the name is derived from the link.';

  @override
  String get preparedMealTemplatePortionsLabel => 'Portions';

  @override
  String get preparedMealTemplatePortionsHelper =>
      'Optional. If empty, the servings from the recipe are used.';

  @override
  String get kitchenUtensilsPageTitle => 'Utensils';

  @override
  String get kitchenUtensilsToolLabel => 'Utensils';

  @override
  String get kitchenUtensilsEmptyState => 'No utensils saved yet.';

  @override
  String get kitchenUtensilsLoadFailed => 'Could not load utensils.';

  @override
  String get kitchenUtensilEditTitle => 'Edit utensil';

  @override
  String get kitchenUtensilAddTitle => 'Add utensil';

  @override
  String get kitchenUtensilDeleteAction => 'Delete utensil';

  @override
  String get kitchenUtensilSavedMessage => 'Utensil saved.';

  @override
  String get kitchenUtensilUpdatedMessage => 'Utensil updated.';

  @override
  String get kitchenUtensilDeletedMessage => 'Utensil deleted.';

  @override
  String get kitchenUtensilUnnamedLabel => 'Unnamed utensil';

  @override
  String get kitchenUtensilNameLabel => 'Name';

  @override
  String get kitchenUtensilWeightLabel => 'Weight, empty';

  @override
  String kitchenUtensilWeightValue(int grams) {
    final intl.NumberFormat gramsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String gramsString = gramsNumberFormat.format(grams);

    return '$gramsString g';
  }

  @override
  String get kitchenUtensilRemoveImageAction => 'Remove photo';

  @override
  String get kitchenUtensilImageCameraAction => 'Take photo';

  @override
  String get kitchenUtensilImageGalleryAction => 'Gallery';

  @override
  String get kitchenUtensilImagePickFailed =>
      'Could not pick the utensil photo.';

  @override
  String get kitchenUtensilImageUploadFailed =>
      'Utensil photo could not be uploaded.';

  @override
  String get kitchenUtensilSaveFailed => 'Utensil could not be saved.';

  @override
  String get kitchenUtensilDeleteFailed => 'Utensil could not be deleted.';

  @override
  String get kitchenUtensilInvalidWeight =>
      'Please enter a weight greater than 0.';

  @override
  String kitchenUtensilDeleteQuestion(String name) {
    return 'Delete $name?';
  }

  @override
  String get kitchenUtensilDeleteConsequence =>
      'Its name, weight and photo will be gone.';

  @override
  String get kitchenUtensilDiscardNewQuestion => 'Discard the utensil?';

  @override
  String get kitchenUtensilDiscardNewConsequence =>
      'We do not save the utensil.';

  @override
  String get kitchenUtensilDiscardChangesConsequence =>
      'The utensil stays as it was.';

  @override
  String get kitchenUtensilIdentityRequired => 'Add a name or photo.';

  @override
  String get preparedMealTemplateImportReviewTitle => 'Review recipe';

  @override
  String get preparedMealTemplateImportReviewInstructionsTitle =>
      'Short instructions';

  @override
  String get preparedMealTemplateImportReviewSavingAction => 'Saving…';

  @override
  String preparedMealTemplatePortions(int count) {
    return '$count portions';
  }

  @override
  String get shoppingAddLineImportAction => 'Import';

  @override
  String get shoppingSheetAddToListAction => 'Add to list';

  @override
  String get shoppingAddFavoritesTitle => 'Favorites';

  @override
  String get shoppingImportTitle => 'Import a list';

  @override
  String get shoppingImportModeText => 'Paste text';

  @override
  String get shoppingImportModeScan => 'Scan a note';

  @override
  String get shoppingImportTextTitle => 'Paste your list';

  @override
  String get shoppingImportTextHint =>
      'From a chat, a note or a recipe, just as it is. We pick out the products and amounts.';

  @override
  String get shoppingImportFieldHint => 'Milk\n2 peppers\n500 g minced meat';

  @override
  String shoppingImportLineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines pasted',
      one: '1 line pasted',
      zero: 'No lines yet',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportClear => 'Clear';

  @override
  String get shoppingImportPaste => 'Paste from clipboard';

  @override
  String get shoppingImportReadAction => 'Read with AI';

  @override
  String get shoppingImportScanTitle => 'Scan your note';

  @override
  String get shoppingImportScanHint =>
      'We read handwriting, printed lists and recipe pages. Then you check what we found.';

  @override
  String get shoppingImportScanAction => 'Scan';

  @override
  String get shoppingImportScanFailed => 'The scan did not work.';

  @override
  String get shoppingImportReading => 'Reading your list …';

  @override
  String get shoppingImportReadFailed => 'We could not read the list.';

  @override
  String get shoppingImportNothingFound => 'We found no products.';

  @override
  String get shoppingImportRetry => 'Try again';

  @override
  String get shoppingImportReviewTitle => 'Products found';

  @override
  String shoppingImportFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products found',
      one: '1 product found',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportReviewHint =>
      'Tap a name to change it; unselected products stay off the list.';

  @override
  String shoppingImportAlreadyListed(int count) {
    return 'Already on the list ($count×)';
  }

  @override
  String shoppingImportRowNote(String note) {
    return 'Note: $note';
  }

  @override
  String shoppingImportRowWithNote(String place, String note) {
    return '$place · Note: $note';
  }

  @override
  String shoppingImportQuantity(int count) {
    return '$count×';
  }

  @override
  String shoppingImportQuantityOnTop(int count) {
    return '+$count more';
  }

  @override
  String shoppingImportSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines skipped:',
      one: '1 line skipped:',
    );
    return '$_temp0';
  }

  @override
  String shoppingImportAddAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count products to the list',
      one: 'Add 1 product to the list',
      zero: 'Nothing selected',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportRenameTitle => 'Change name';

  @override
  String get itemIconChangeTitle => 'Change icon';

  @override
  String get itemIconChangeQuestion => 'Which icon fits?';

  @override
  String get itemIconChangeDone => 'Done';

  @override
  String get itemIconChangeFailed =>
      'Could not save the icon. Check your connection and try again.';

  @override
  String get shoppingListScopeHousehold => 'Household';

  @override
  String get shoppingListScopePrivate => 'Private';

  @override
  String get shoppingListScopeBoth => 'Both';

  @override
  String shoppingListScopeCount(String scope, int count) {
    return '$scope · $count';
  }

  @override
  String get shoppingListScopeHouseholdHint =>
      'Shared with everyone in your household.';

  @override
  String get shoppingListScopePrivateHint => 'Only you see this list.';

  @override
  String get shoppingListScopeBothHint =>
      'Both lists together, for one trip through the shop.';

  @override
  String get shoppingListAddAction => 'Add item';

  @override
  String get shoppingListEmptyState => 'Nothing on the list yet.';

  @override
  String get shoppingListAddFailedError =>
      'Could not add item. Please try again.';

  @override
  String get shoppingListLoadFailed => 'Could not load shopping list items.';

  @override
  String get shoppingListRetryAction => 'Retry';

  @override
  String get shoppingListIncreaseQuantityAction => 'Increase quantity';

  @override
  String get shoppingListDecreaseQuantityAction => 'Decrease quantity';

  @override
  String shoppingListOpenCount(int count) {
    return '$count open';
  }

  @override
  String get shoppingListAtHome => 'At home';

  @override
  String get shoppingListInShop => 'In the shop';

  @override
  String get shoppingListAllRecipes => 'All';

  @override
  String shoppingListQuantity(int count) {
    return '$count×';
  }

  @override
  String shoppingListQuantityOfNote(int count, String note) {
    return '$count × $note';
  }

  @override
  String shoppingListQuantityOfName(int count, String name) {
    return '$count× $name';
  }

  @override
  String get shoppingTileEditHint => 'Change quantity and note';

  @override
  String get shoppingTileRemoveHint => 'take off the list';

  @override
  String get shoppingTrayInputHint => 'What is missing? e.g. mince 500 g';

  @override
  String get shoppingTrayRecent => 'Recently used';

  @override
  String get shoppingTrayRunningOut => 'Running out';

  @override
  String shoppingTrayShowAll(int count) {
    return 'All $count';
  }

  @override
  String get shoppingTrayShowLess => 'Fewer';

  @override
  String get shoppingTrayRecentEmpty =>
      'What you tick off lies here afterwards.';

  @override
  String get shoppingTrayFavoritesEmpty =>
      'No favorites yet. Tap an item at the top and save it as a favorite.';

  @override
  String get shoppingTrayRunningOutEmpty =>
      'Nothing in your inventory is running out right now.';

  @override
  String get shoppingTrayUsedUp => 'Empty';

  @override
  String get shoppingTrayNew => 'new';

  @override
  String shoppingTrayNeededOn(String day) {
    return 'For $day';
  }

  @override
  String shoppingTrayOkAdds(String item) {
    return 'OK adds to the list: $item';
  }

  @override
  String get shoppingTrayExpand => 'Expand tray';

  @override
  String get shoppingTrayEnlarge => 'Make tray larger';

  @override
  String get shoppingTrayShrink => 'Make tray smaller';

  @override
  String get shoppingShopHint => 'Tap what you have packed.';

  @override
  String get shoppingShopTakeBack => 'Take back';

  @override
  String get shoppingShopAdd => 'Add more';

  @override
  String get shoppingShopAllBought => 'All bought.';

  @override
  String get shoppingNoteLabel => 'Note, e.g. 500 g';

  @override
  String get shoppingNotePick250g => '250 g';

  @override
  String get shoppingNotePick500g => '500 g';

  @override
  String get shoppingNotePick1kg => '1 kg';

  @override
  String get shoppingSheetDone => 'Done';

  @override
  String get shoppingRecentDeleteAction => 'Delete';

  @override
  String shoppingRecentDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get shoppingRecentDeleteMessage =>
      'We delete the item from “Recently used”.';

  @override
  String get shoppingListTickOffHint => 'tick off';

  @override
  String get shoppingListPutBackHint => 'put back on the list';

  @override
  String get shoppingDetailSeparator => ' · ';

  @override
  String shoppingListRemoveQuestion(String name) {
    return 'Take $name off the list?';
  }

  @override
  String get shoppingListRemoveConsequence =>
      'We delete the entry from the shopping list.';

  @override
  String get shoppingListRemoveFromListAction => 'Take off the list';

  @override
  String get shoppingPrivateListLoadFailed =>
      'Could not load your private list.';

  @override
  String get shoppingListSaveFailed => 'Could not save the shopping list.';

  @override
  String get caloriesOcrFailed =>
      'Nutrition label scan failed. Please try again.';

  @override
  String get caloriesOcrAppCheckThrottled =>
      'Nutrition scan is temporarily blocked. Please try again later.';

  @override
  String get caloriesOcrRetakePhoto =>
      'Not every mandatory value of the nutrition table was clearly readable. Please take a sharp photo of the whole table without glare.';

  @override
  String get caloriesOcrRetakePhotoAction => 'New photo';

  @override
  String get caloriesLoadFailed => 'Could not load calorie entries.';

  @override
  String get caloriesRetryAction => 'Retry';

  @override
  String get caloriesAuthRequired => 'Please sign in to manage calories.';

  @override
  String get caloriesTodayAction => 'Today';

  @override
  String get caloriesShiftGoalStartAction => 'Goal counts from';

  @override
  String get caloriesCalculatorAction => 'Recalculate goal';

  @override
  String get caloriesGoalSaveFailed => 'Could not save calorie goal.';

  @override
  String get caloriesGoalStartDialogTitle => 'Goal counts from';

  @override
  String get caloriesGoalStartDateLabel => 'Date';

  @override
  String get caloriesGoalStartSaveFailed => 'Could not change the date.';

  @override
  String get caloriesCalculatorSheetTitle => 'Calorie calculator';

  @override
  String get settingsGoalCalculatorSubtitle => 'From a few details about you';

  @override
  String caloriesCalculatorStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get caloriesCalculatorBackAction => 'Back';

  @override
  String get caloriesCalculatorNextAction => 'Continue';

  @override
  String get caloriesCalculatorSexLabel => 'Sex';

  @override
  String get caloriesCalculatorSexMale => 'Male';

  @override
  String get caloriesCalculatorSexFemale => 'Female';

  @override
  String get caloriesCalculatorWeightLabel => 'Weight (kg)';

  @override
  String get caloriesCalculatorWeightEmpty => 'Please enter your weight.';

  @override
  String get caloriesCalculatorWeightInvalid => 'Please enter a valid weight.';

  @override
  String get caloriesCalculatorHeightLabel => 'Height (cm)';

  @override
  String get caloriesCalculatorHeightEmpty => 'Please enter your height.';

  @override
  String get caloriesCalculatorHeightInvalid => 'Please enter a valid height.';

  @override
  String get caloriesCalculatorAgeLabel => 'Age (years)';

  @override
  String get caloriesCalculatorAgeEmpty => 'Please enter your age.';

  @override
  String caloriesCalculatorAgeInvalid(int minimum, int maximum) {
    return 'Please enter an age from $minimum to $maximum.';
  }

  @override
  String get caloriesCalculatorActivityLevelLabel => 'Activity level (PAL)';

  @override
  String get caloriesCalculatorActivityLevelHelp =>
      'Choose what matches your daily life. Training counts separately through your training days.';

  @override
  String get caloriesCalculatorActivityLevelNoneTitle => 'Sedentary';

  @override
  String get caloriesCalculatorActivityLevelNoneDescription =>
      'Office work, lots of sitting, few steps.';

  @override
  String get caloriesCalculatorActivityLevelLowTitle => 'Lightly active';

  @override
  String get caloriesCalculatorActivityLevelLowDescription =>
      'Mostly sitting, but with some daily movement.';

  @override
  String get caloriesCalculatorActivityLevelMediumTitle => 'Moderately active';

  @override
  String get caloriesCalculatorActivityLevelMediumDescription =>
      'On your feet a lot, at work or in daily life.';

  @override
  String get caloriesCalculatorActivityLevelHighTitle => 'Very active';

  @override
  String get caloriesCalculatorActivityLevelHighDescription =>
      'A physically active job with lots of walking and carrying.';

  @override
  String get caloriesCalculatorActivityLevelExtremeTitle => 'Extremely active';

  @override
  String get caloriesCalculatorActivityLevelExtremeDescription =>
      'Heavy physical work all day.';

  @override
  String get caloriesCalculatorGoalModeLabel => 'Goal mode';

  @override
  String get caloriesCalculatorGoalModeLose => 'Lose';

  @override
  String get caloriesCalculatorGoalModeMaintain => 'Maintain';

  @override
  String get caloriesCalculatorGoalModeGain => 'Gain';

  @override
  String get caloriesCalculatorGoalSpeedLabel => 'Goal speed (kg/week)';

  @override
  String get caloriesCalculatorGoalSpeedHint => 'For example 0.25, 0.5 or 0.75';

  @override
  String get caloriesCalculatorGoalSpeedEmpty => 'Please enter a goal speed.';

  @override
  String get caloriesCalculatorGoalSpeedInvalid =>
      'Please enter a valid goal speed.';

  @override
  String get tdeeWeightStatTrend => 'Trend weight';

  @override
  String get caloriesCalculatorTargetWeightLabel => 'Target weight (kg)';

  @override
  String get caloriesMaintainUntilTitle => 'Maintain weight until';

  @override
  String get caloriesMaintainUntilUnlimited =>
      'No end date – until you choose a new goal';

  @override
  String get caloriesMaintainUntilChoose => 'Choose end date';

  @override
  String get caloriesMaintainUntilClear => 'Remove end date';

  @override
  String get caloriesGoalReachedTitle => 'Goal reached';

  @override
  String get caloriesGoalReachedBody =>
      'You reached your target weight. Would you like to continue the current 7-day run or set a new goal now?';

  @override
  String get caloriesGoalReachedContinue => 'Continue run';

  @override
  String get caloriesGoalReachedNewGoal => 'Set new goal';

  @override
  String get caloriesNewGoalTitle => 'New goal';

  @override
  String caloriesNewGoalStartsOn(String date) {
    return 'Daily target from $date';
  }

  @override
  String caloriesNewGoalTdee(String kcal) {
    return 'TDEE $kcal kcal';
  }

  @override
  String caloriesNewGoalTargetDetail(String weight, String mode) {
    return 'Current weight: $weight kg · $mode';
  }

  @override
  String get caloriesNewGoalTargetLabel => 'Target weight';

  @override
  String get caloriesTrainingDaysTitle => 'Training days and calorie cycling';

  @override
  String get caloriesTrainingDaysHint =>
      'Every session counts toward your burn and lands on its training day.';

  @override
  String get caloriesTrainingDaysPickLabel => 'Choose training days';

  @override
  String get caloriesTrainingDaysKcalLabel => 'Calories per session';

  @override
  String get caloriesTrainingDaysNoOffset => 'Don\'t count';

  @override
  String caloriesTrainingDaysTrainingResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Training ($_temp0)';
  }

  @override
  String caloriesTrainingDaysRestResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Rest day ($_temp0)';
  }

  @override
  String get caloriesCalculatorResultsTitle => 'Results';

  @override
  String get caloriesCalculatorBmrLabel => 'Basal metabolic rate';

  @override
  String get caloriesCalculatorTdeeLabel => 'Maintenance calories';

  @override
  String get caloriesCalculatorDailyGoalLabel => 'Daily calorie target';

  @override
  String get caloriesCalculatorGoalStartLabel => 'Goal start';

  @override
  String get caloriesCalculatorGoalStartHint =>
      'Your calorie target history begins from this day.';

  @override
  String get caloriesCalculatorGoalStartChangeAction => 'Change';

  @override
  String caloriesCalculatorMinimumGoalWarning(int minimumKcal) {
    return 'For weight loss, the daily target cannot go below $minimumKcal kcal. The result was capped at this minimum.';
  }

  @override
  String get caloriesCalculatorSaveAction => 'Save target';

  @override
  String get caloriesCalculatorSaveFailed =>
      'Could not save the calculated calorie target.';

  @override
  String get caloriesGoalStartFoodTrackingTitle =>
      'Did you track today\'s food?';

  @override
  String caloriesGoalStartFoodTrackingBody(int entryCount) {
    return 'I found $entryCount food entries today. Count today as a full tracking day for this new target?';
  }

  @override
  String get caloriesGoalStartNoFoodTrackingTitle => 'No food tracked today';

  @override
  String get caloriesGoalStartNoFoodTrackingBody =>
      'Today will be a starter day. Your new target starts now, but weekly learning starts tomorrow.';

  @override
  String get caloriesGoalStartFoodTrackingNoAction => 'Start fresh';

  @override
  String get caloriesGoalStartFoodTrackingYesAction => 'Count today';

  @override
  String get caloriesGoalStartFoodTrackingOkAction => 'OK';

  @override
  String get caloriesLearnedTdeeSheetTitle => 'Recalculate from learned TDEE';

  @override
  String get caloriesLearnedTdeeSheetSubtitle =>
      'Use your last successful weekly check-in instead of an activity estimate.';

  @override
  String get caloriesLearnedTdeeLabel => 'Learned TDEE';

  @override
  String get caloriesLearnedTdeeResultLabel => 'New daily target';

  @override
  String get caloriesLearnedTdeeUseProfileResetAction => 'Use profile reset';

  @override
  String get caloriesLearnedTdeeSaveFailed =>
      'Could not save the learned TDEE target.';

  @override
  String get caloriesLearnedTdeeRunRestartFailed =>
      'Goal saved, but the run could not restart.';

  @override
  String get caloriesWeeklyCheckInDialogTitle => 'Weekly check-in';

  @override
  String get caloriesWeeklyCheckInDialogBlockedBody =>
      'We still need a bit more data before this weekly summary is complete.';

  @override
  String get caloriesWeeklyCheckInDialogLowConfidence =>
      'Low confidence: only start and end weights were available.';

  @override
  String get caloriesWeeklyCheckInBlockedUnstableWeight =>
      'Weight data was too noisy this week for a reliable TDEE update. Add steadier weigh-ins and try again.';

  @override
  String get caloriesWeeklyCheckInLaterAction => 'Later';

  @override
  String get caloriesWeeklyCheckInApplyFailed =>
      'Could not close the weekly check-in.';

  @override
  String get caloriesWeeklyCheckInHintReadyTitle => 'Weekly check-in ready';

  @override
  String get caloriesWeeklyCheckInHintReadyBody =>
      'Your last 7 completed days are ready to review.';

  @override
  String get caloriesWeeklyCheckInHintBlockedTitle =>
      'Weekly check-in needs data';

  @override
  String get caloriesWeeklyCheckInHintBlockedBody =>
      'Finish the missing intake or weight data to complete the summary.';

  @override
  String get caloriesWeeklyCheckInHintContinueAction => 'Continue';

  @override
  String get caloriesWeeklyCheckInHintStaleTitle => 'Target getting stale';

  @override
  String get caloriesWeeklyCheckInHintStaleBody =>
      'Use your next weekly check-in to keep your target current.';

  @override
  String get caloriesWeeklyCheckInHintUrgentTitle => 'Target needs refresh';

  @override
  String get caloriesWeeklyCheckInHintUrgentBody =>
      'You have been using older target data for a while now.';

  @override
  String get caloriesWeeklyCheckInRedoAction => 'Redo check-in';

  @override
  String get caloriesWeeklyCheckInShowAgainAction => 'Show weekly check-in';

  @override
  String get caloriesWeeklyCheckInShowAgainFailed =>
      'Could not reopen the weekly check-in.';

  @override
  String get caloriesWeeklyCheckInSkipDayAction => 'Mark day as skipped';

  @override
  String get caloriesWeeklyCheckInUnskipDayAction => 'Undo skipped day';

  @override
  String get caloriesWeeklyCheckInAutoAdjustedHint =>
      'Target updated from weekly check-in:';

  @override
  String get caloriesWeeklyCheckInTrackMissingWeightAction =>
      'Add missing weight';

  @override
  String get caloriesWeeklyCheckInBlockedMissingIntake =>
      'One or more days in this window have no intake yet. Log them or mark 1 or 2 empty days as skipped.';

  @override
  String get caloriesWeeklyCheckInBlockedTooManyMissingIntake =>
      'This window has 3 or more missing intake days. We will keep your last learned target until you log more complete days.';

  @override
  String get caloriesWeeklyCheckInBlockedSkippedWithoutAverage =>
      'A skipped day needs earlier logged intake in the same window before we can estimate it.';

  @override
  String caloriesWeeklyCheckInBlockedMissingStartWeightOn(Object date) {
    return 'Add a weight for the first day of this window ($date) to continue.';
  }

  @override
  String caloriesWeeklyCheckInBlockedMissingEndWeightOn(Object date) {
    return 'Add a weight for the last day of this window ($date) to continue.';
  }

  @override
  String caloriesWeeklyCheckInBlockedMissingWeightDates(Object dates) {
    return 'Add weights for these dates to continue: $dates.';
  }

  @override
  String get caloriesDebugActionsTooltip => 'Calorie debug actions';

  @override
  String get caloriesDebugDumpAction => 'Download calorie debug TXT';

  @override
  String get caloriesDebugDumpSaveDialogTitle => 'Save calorie debug TXT';

  @override
  String caloriesDebugDumpPrinted(int rowCount) {
    return 'Downloaded calorie debug TXT ($rowCount rows).';
  }

  @override
  String get caloriesDebugDumpCanceled =>
      'Calorie debug TXT download canceled.';

  @override
  String get caloriesDebugDumpFailed => 'Could not download calorie debug TXT.';

  @override
  String get caloriesSettingsDebugDumpAction => 'Print calorie settings JSON';

  @override
  String caloriesSettingsDebugDumpPrinted(int entryCount) {
    return 'Printed calorie settings debug dump ($entryCount goal entries).';
  }

  @override
  String get caloriesSettingsDebugDumpFailed =>
      'Could not print calorie settings debug dump.';

  @override
  String get caloriesWeeklyCheckInDebugDumpAction =>
      'Print weekly check-in state';

  @override
  String get caloriesWeeklyCheckInDebugDumpPrinted =>
      'Printed weekly check-in debug dump.';

  @override
  String get caloriesWeeklyCheckInDebugDumpFailed =>
      'Could not print weekly check-in debug dump.';

  @override
  String burnWeekPracticeDayBadge(Object date) {
    return 'Practice day · counts from $date';
  }

  @override
  String get caloriesProteinLabel => 'Protein';

  @override
  String get caloriesCarbsLabel => 'Carbs';

  @override
  String get caloriesCarbsShortLabel => 'Carbs';

  @override
  String get caloriesFatLabel => 'Fat';

  @override
  String diaryWeightDialogTitle(String date) {
    return 'Set weight for $date';
  }

  @override
  String get diaryWeightSaveAction => 'Save';

  @override
  String get diaryWeightSaveFailed => 'Could not save weight.';

  @override
  String get caloriesRemoveEntryAction => 'Remove entry';

  @override
  String get caloriesRemoveEntryDialogTitle => 'Remove entry';

  @override
  String get caloriesRemoveEntryDialogMessage =>
      'Would you like to return this food to the inventory?';

  @override
  String get caloriesRemoveEntryPreparedMealMessage =>
      'Would you like to return this meal to the inventory?';

  @override
  String get caloriesRemoveEntryOnlyAction => 'Delete from diary only';

  @override
  String get caloriesRemoveAndRestoreAction => 'Return to inventory';

  @override
  String get caloriesReturnPreparedMealFailed =>
      'The meal could not be returned to inventory.';

  @override
  String get caloriesDeleteRestoreFailed =>
      'The food could not be added back to inventory.';

  @override
  String get caloriesMissingInventorySourceDialogTitle =>
      'Food no longer in inventory';

  @override
  String caloriesMissingInventorySourceDialogMessage(String name) {
    return '\"$name\" is no longer in inventory, so it cannot be returned. Delete it from the diary only?';
  }

  @override
  String get caloriesDeleteDiaryOnlyConfirmAction => 'Delete from diary';

  @override
  String caloriesRemoveEntryQuestion(String name) {
    return 'Remove $name?';
  }

  @override
  String get caloriesRemoveEntryConsequence =>
      'We delete the entry from the diary.';

  @override
  String get caloriesDeleteFailed => 'Could not delete entry.';

  @override
  String get caloriesAddEntryTitle => 'Add calorie entry';

  @override
  String get caloriesEntryDetailsTitle => 'Calorie entry details';

  @override
  String get caloriesEntryUpdatedMessage => 'Entry updated';

  @override
  String get caloriesNutritionTableEnergy => 'Energy';

  @override
  String get caloriesUnitKilojoule => 'kJ';

  @override
  String get caloriesNutritionTableSaturatedFat => 'of which saturates';

  @override
  String get caloriesNutritionTablePolyunsaturatedFat =>
      'of which polyunsaturates';

  @override
  String get caloriesNutritionTableSugar => 'of which sugars';

  @override
  String get caloriesNutritionTableFiber => 'Fibre';

  @override
  String get caloriesNutritionTableSalt => 'Salt';

  @override
  String caloriesNutritionTableAtLeast(String value) {
    return '≥ $value';
  }

  @override
  String get caloriesEntryDeletedMessage => 'Entry removed';

  @override
  String get caloriesEntryReturnedToInventoryMessage => 'Returned to inventory';

  @override
  String get caloriesEatAgainMissedStockMessage =>
      'Logged again. Your inventory ran out, so it is empty now.';

  @override
  String get diaryEntryDiscardConsequence => 'The entry stays as it was.';

  @override
  String get diaryEntryAgainAction => 'Log again';

  @override
  String get diaryEntryMoveAction => 'Move';

  @override
  String get diaryMoveDayTitle => 'Move to';

  @override
  String diaryMovedToMeal(String name, String meal) {
    return '$name moved to $meal';
  }

  @override
  String diaryMovedToDay(String name, String day) {
    return '$name moved to $day';
  }

  @override
  String diaryMovedToToday(String name) {
    return '$name moved to today';
  }

  @override
  String caloriesEntryPer100Label(String unit) {
    return 'Per 100 $unit';
  }

  @override
  String get caloriesEntryAmountStockExhaustedMessage =>
      'Amount changed. Your inventory ran out, so it is empty now.';

  @override
  String get caloriesEntryAmountSourceMissingMessage =>
      'Amount changed. The product is no longer in your inventory.';

  @override
  String get caloriesEntryNotFound => 'Entry not found.';

  @override
  String get caloriesEntryNameLabel => 'Name';

  @override
  String get caloriesEntryBrandLabel => 'Brand (optional)';

  @override
  String get caloriesEntryMealLabel => 'Meal';

  @override
  String get caloriesEntryAmountLabel => 'Consumed amount';

  @override
  String get caloriesEntryUnitLabel => 'Unit';

  @override
  String get caloriesPer100SectionTitle => 'Nutrition per 100';

  @override
  String get caloriesPer100KcalLabel => 'Energy (kcal)';

  @override
  String get caloriesPer100ProteinLabel => 'Protein (g)';

  @override
  String get caloriesPer100CarbsLabel => 'Carbs (g)';

  @override
  String get caloriesPer100FatLabel => 'Fat (g)';

  @override
  String get inventoryReceiptReviewManualAddNutritionAction =>
      'Add more nutrients';

  @override
  String get caloriesEntryDateTimeLabel => 'Date and time';

  @override
  String get caloriesSaveEntryAction => 'Save';

  @override
  String get caloriesSaveFailed => 'Could not save entry.';

  @override
  String get caloriesRequiredField => 'This field is required.';

  @override
  String get caloriesInvalidNumber => 'Please enter valid numbers.';

  @override
  String get caloriesPositiveNumberValidation =>
      'Please enter a number greater than zero.';

  @override
  String get caloriesNonNegativeNumberValidation =>
      'Please enter a number equal to or greater than zero.';

  @override
  String get caloriesMealBreakfast => 'Breakfast';

  @override
  String get caloriesMealLunch => 'Lunch';

  @override
  String get caloriesMealDinner => 'Dinner';

  @override
  String get caloriesMealSnack => 'Snack';

  @override
  String get caloriesUnitKcal => 'kcal';

  @override
  String get caloriesUnitKg => 'kg';

  @override
  String get caloriesUnitGram => 'g';

  @override
  String get caloriesUnitMilliliter => 'ml';

  @override
  String get diaryTodayTitle => 'Today';

  @override
  String get diaryJumpToTodayAction => 'Go to today';

  @override
  String get diaryYesterdayTitle => 'Yesterday';

  @override
  String get diaryTomorrowTitle => 'Tomorrow';

  @override
  String get diaryDayAfterTomorrowTitle => 'In 2 days';

  @override
  String diaryDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String diaryInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String diaryDateLine(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get diaryDayTypeTraining => 'Training day';

  @override
  String get diaryDayTypeNormal => 'Normal day';

  @override
  String get diaryDayTypePause => 'Pause day';

  @override
  String get diaryDayTypeTrainingShort => 'Training';

  @override
  String get diaryDayTypeNormalShort => 'Normal';

  @override
  String get diaryDayTypePauseShort => 'Pause';

  @override
  String get diaryMealsLoadFailed => 'Meals could not be loaded';

  @override
  String get diaryQuickEatSourceBarcode => 'Barcode';

  @override
  String get diaryQuickEatSourceManualSearch => 'Search';

  @override
  String get diaryQuickEatSourceAi => 'AI';

  @override
  String get diaryQuickEatInventoryTitle => 'Eat from inventory';

  @override
  String get diaryQuickEatInventoryEmpty => 'No available food in inventory.';

  @override
  String get diaryQuickEatSourceQuickEntry => 'Quick';

  @override
  String get diaryQuickEntryDefaultName => 'Quick entry';

  @override
  String get diaryQuickEntryKcalLabel => 'Calories';

  @override
  String get diaryQuickEntryValuesHeader => 'Eaten';

  @override
  String get diaryQuickEntryKcalMissing => 'Still missing: calories';

  @override
  String get diaryQuickEntryAiHint =>
      'Missing macros count as 0 g. The AI estimate is more precise.';

  @override
  String get diaryQuickEntryDiscardQuestion => 'Discard the quick entry?';

  @override
  String get diaryQuickEntryDiscardConsequence => 'We do not save the entry.';

  @override
  String get diaryQuickEntryAiAction => 'Estimate with AI instead';

  @override
  String diaryPlanSavedFor(String day) {
    return 'Planned for $day';
  }

  @override
  String get diaryPlanSavedToday => 'today';

  @override
  String get diaryPlanSavedTomorrow => 'tomorrow';

  @override
  String get diaryPlanSaved => 'Planned for the day';

  @override
  String diaryPlanDeleted(String name) {
    return '$name removed from the plan';
  }

  @override
  String get diaryPlanDeleteFailed => 'Plan could not be deleted';

  @override
  String get diaryPlanSaveAction => 'Save plan';

  @override
  String get diaryPlanChanged => 'Plan changed';

  @override
  String get diaryPlanChangeFailed => 'Plan could not be changed';

  @override
  String get diaryPlanCopyAction => 'Also plan for…';

  @override
  String get diaryPlanCopyTitle => 'Also plan for';

  @override
  String diaryPlanCopyRange(String month) {
    return '$month · 2 weeks';
  }

  @override
  String get diaryPlanCopyPlannedLegend => '• already planned';

  @override
  String diaryPlanCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plan $count days',
      one: 'Plan 1 day',
      zero: 'Pick days',
    );
    return '$_temp0';
  }

  @override
  String diaryPlanCopyConfirmKcal(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plan $count days',
      one: 'Plan 1 day',
    );
    return '$_temp0 · $kcal kcal';
  }

  @override
  String diaryPlanCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Planned on $count more days',
      one: 'Planned on 1 more day',
    );
    return '$_temp0';
  }

  @override
  String get diaryMealCopyLine => 'Copy meal';

  @override
  String get diaryMealCopyAction => 'Copy as plan';

  @override
  String get diaryMealCopyPickMeal => 'Pick a meal';

  @override
  String get diaryMealCopyDaysLabel => 'To which days';

  @override
  String get diaryPlanCopyFailed => 'Plans could not be saved';

  @override
  String get diaryPlanSemanticsLabel => 'Plan';

  @override
  String get diaryPlanAcceptAction => 'Eaten as planned';

  @override
  String get diaryPlanAcceptedWithoutStock => 'Logged – no longer in stock';

  @override
  String get diaryPlanAcceptedRecipe => 'Logged – stock not deducted';

  @override
  String get diaryPlanAcceptFailed => 'Plan could not be logged';

  @override
  String get diaryPlanRemoveAction => 'Remove from plan';

  @override
  String diaryOverduePlansHint(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Open plans on $count days, last $day',
      one: 'Open plans from $day',
    );
    return '$_temp0';
  }

  @override
  String diaryPlanAcceptFromHint(String date) {
    return 'Possible from $date';
  }

  @override
  String get diaryPlanAcceptAllAction => 'Eat all as planned';

  @override
  String diaryPlansAccepted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans eaten',
      one: '1 plan eaten',
    );
    return '$_temp0';
  }

  @override
  String diaryPlansAcceptedPartly(int eaten, int total) {
    return '$eaten of $total plans eaten';
  }

  @override
  String diaryPlansAcceptedWithoutStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans eaten – not all in stock',
      one: '1 plan eaten – not all in stock',
    );
    return '$_temp0';
  }

  @override
  String get diaryPlanAcceptMealInPot => 'Mark the meal as cooked first';

  @override
  String get diaryPlanAcceptMealGone => 'The meal is no longer in stock';

  @override
  String get diaryPlanAcceptNutritionPending =>
      'Fill the open rows of the meal first';

  @override
  String get diaryPlanAcceptRecipePending =>
      'The recipe has no nutrition values yet.';

  @override
  String get diaryPlanNutritionPending => 'kcal open';

  @override
  String get diaryPlanRowEstimatedNotCooked => 'Estimated, not cooked yet';

  @override
  String get diaryPlanRowCookedInStock => 'Cooked, in stock';

  @override
  String get diaryPlanTakeAmountTitle => 'How much did you take?';

  @override
  String get diaryPlanLogAction => 'Log';

  @override
  String get diaryPlanShortTag => 'Not in stock';

  @override
  String get diaryPlanMealQuestion => 'Which meal?';

  @override
  String get diaryPlanSectionTitle => 'Planned';

  @override
  String diaryPlanForMeal(String meal) {
    return 'Plan for $meal';
  }

  @override
  String diaryPlanForMealDone(String meal) {
    return 'Planned for $meal';
  }

  @override
  String diaryMoveToMeal(String meal) {
    return 'Move to $meal';
  }

  @override
  String diaryMoveToMealDone(String meal) {
    return 'Moved to $meal';
  }

  @override
  String diaryDropHint(String action) {
    return 'Let go: $action';
  }

  @override
  String get diaryIntroTitle => 'How your diary works';

  @override
  String get diaryIntroPlannedTitle => 'Plans are at the top';

  @override
  String get diaryIntroPlannedText =>
      'What you plan goes to the section “Planned” first.';

  @override
  String get diaryIntroDragTitle => 'Hold and drag';

  @override
  String get diaryIntroDragText =>
      'This puts it into a meal. It works with eaten food too.';

  @override
  String get diaryIntroEatenTitle => 'Eaten? Tap the check';

  @override
  String get diaryIntroEatenText => 'Only then does it count as eaten.';

  @override
  String get diaryIntroConfirm => 'Got it';

  @override
  String get diaryPlanMealPrepTag => 'Pre-cooked';

  @override
  String get diaryDashboardDone => 'Done';

  @override
  String get diaryDashboardTileKcal => 'Calories';

  @override
  String get diaryDashboardKcalModeNumber => 'Number';

  @override
  String get diaryDashboardKcalModeBar => 'Bar';

  @override
  String get diaryDashboardKcalModeRing => 'Ring';

  @override
  String get diaryDashboardTileMacros => 'Macros';

  @override
  String get diaryDashboardMacrosModeBars => 'Bars';

  @override
  String get diaryDashboardMacrosModeRings => 'Rings';

  @override
  String get diaryDashboardMacrosModeNumbers => 'Numbers';

  @override
  String get diaryDashboardMacroProteinShort => 'P';

  @override
  String get diaryDashboardMacroCarbsShort => 'C';

  @override
  String get diaryDashboardMacroFatShort => 'F';

  @override
  String get diaryDashboardResetQuestion => 'Reset the tile layout?';

  @override
  String get diaryDashboardResetConsequence =>
      'We delete your layout and show the tiles as at the start.';

  @override
  String get diaryDashboardReset => 'Reset';

  @override
  String get diaryDashboardAddTile => 'Add tile';

  @override
  String get diaryDashboardTileMeals => 'Meals';

  @override
  String get diaryDashboardMealsModeBars => 'Bars';

  @override
  String get diaryDashboardMealsModeList => 'List';

  @override
  String get diaryDashboardTileEntries => 'Food list';

  @override
  String get diaryDashboardTileOverdue => 'Open plans';

  @override
  String get diaryDashboardOverdueModeCount => 'Count';

  @override
  String get diaryDashboardOverdueModeDays => 'Days';

  @override
  String diaryDashboardOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days with open plans',
      one: 'day with open plans',
    );
    return '$_temp0';
  }

  @override
  String get diaryDashboardOverdueNone => 'No open plans';

  @override
  String get diaryDashboardSaveFailed => 'Could not save the tile layout.';

  @override
  String get diaryDashboardTileLoadFailed => 'Could not load this tile.';

  @override
  String get diaryDashboardResizeTile => 'Resize';

  @override
  String get diaryDashboardTileDayType => 'Day type';

  @override
  String get diaryDashboardModeIcon => 'Icon';

  @override
  String get diaryDashboardModeToggle => 'Buttons';

  @override
  String diaryDayTypeTileSemantics(String type) {
    return '$type, tap to switch training';
  }

  @override
  String get diaryDashboardHideTile => 'Hide';

  @override
  String get diaryDashboardTileBackground => 'Background';

  @override
  String get diaryDashboardStackCreate => 'Create stack';

  @override
  String get diaryDashboardStackAdd => 'Add to stack';

  @override
  String get diaryDashboardModesLabel => 'View';

  @override
  String get diaryEntriesViewPictures => 'With pictures';

  @override
  String get diaryEntriesViewTable => 'Table';

  @override
  String get diaryDashboardTileWeight => 'Weight';

  @override
  String get diaryDashboardWeightModeNumber => 'Number';

  @override
  String get diaryDashboardWeightModeSparkline => 'Trend line';

  @override
  String diaryDashboardWeightPerWeek(String kg) {
    return '$kg kg/week';
  }

  @override
  String get diaryDashboardTileTdee => 'Energy use (TDEE)';

  @override
  String get diaryDashboardTdeeModeNumber => 'Number';

  @override
  String get diaryDashboardTdeeModeCompare => 'Against the goal';

  @override
  String get diaryDashboardTdeePerDay => 'burned per day';

  @override
  String get diaryDashboardTdeeDeficit => 'deficit';

  @override
  String get diaryDashboardTdeeSurplus => 'surplus';

  @override
  String diaryDashboardTdeeAgainst(String goal, String tdee) {
    return 'goal $goal · TDEE $tdee';
  }

  @override
  String get diaryDashboardSizesLabel => 'Size';

  @override
  String diaryDashboardSizeLabel(int columns, int rows) {
    return '$columns×$rows';
  }

  @override
  String get diaryDashboardSizeWide => 'Full width';

  @override
  String get diaryDashboardEditHint => 'Tap a tile for options · hold to move';

  @override
  String get diaryDashboardTileBudget => 'Daily budget';

  @override
  String get diaryDashboardMainTilesLabel => 'Main tiles';

  @override
  String get diaryDashboardExtraTilesLabel => 'Extra tiles';

  @override
  String get diaryBalanceLoadFailed => 'Balance could not be loaded';

  @override
  String get diaryBalanceEatenLabel => 'Eaten';

  @override
  String get diaryBalanceLeftLabel => 'Left';

  @override
  String get diaryBalanceAfterPlanChip => 'After plan';

  @override
  String get diaryBalanceLeftAfterPlanLabel => 'Left after plan';

  @override
  String get diaryMealsEmptyTitle => 'Nothing eaten yet';

  @override
  String get diaryMealsEmptyHint =>
      'Tap “Eat” below to log food by barcode, from the inventory, search, or AI.';

  @override
  String get diaryMealsPlanEmptyTitle => 'Nothing planned yet';

  @override
  String get diaryMealsPlanEmptyHint =>
      'Tap “Eat” below to add what you want to eat on this day.';

  @override
  String get diaryMealPageWithPlanned => 'Incl. planned';

  @override
  String get diaryMealPageAdd => 'Add';

  @override
  String diaryMealPageKcalPlanned(String kcal) {
    return '+$kcal planned';
  }

  @override
  String get diaryMealPageEatAll => 'Eat all';

  @override
  String get diaryMealPageEmpty => 'Nothing logged yet';

  @override
  String diaryMealPageKcalTarget(String kcal) {
    return '/ $kcal kcal';
  }

  @override
  String diaryMacroEatenOfTarget(String eaten, String target) {
    return '$eaten / $target g';
  }

  @override
  String diaryMealEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get progressScopeThisGoal => 'This goal';

  @override
  String get progressScopeEarlier => 'Earlier';

  @override
  String progressGoalTime(String start, String end) {
    return '$start to $end';
  }

  @override
  String get progressTileWeight => 'Weight';

  @override
  String get progressTileTdee => 'Energy use';

  @override
  String get progressTileWeek => 'This 7-day run';

  @override
  String get progressTilePhotos => 'Photos';

  @override
  String get progressTileTraining => 'Training days';

  @override
  String progressPace(String kg) {
    return '$kg kg per week';
  }

  @override
  String progressWayLeft(String kg, String target) {
    return '$kg kg left to $target';
  }

  @override
  String progressWayBack(String kcal) {
    return 'To the goal: $kcal kcal a day';
  }

  @override
  String get progressWayReached => 'Goal reached';

  @override
  String get progressWayMaintain => 'Keep your weight';

  @override
  String progressWayArrival(String date) {
    return 'around $date';
  }

  @override
  String progressWayTarget(String kg) {
    return '$kg kg';
  }

  @override
  String progressWayTargetLine(String kg) {
    return 'Goal $kg kg';
  }

  @override
  String progressWayFromTo(String from, String to) {
    return '$from → $to kg';
  }

  @override
  String get progressWayEmpty => 'Enter your weight and we draw your way.';

  @override
  String get progressWayLabel =>
      'Weight from the start to today and the way to the goal';

  @override
  String get progressTdeeFairlySure => 'fairly certain';

  @override
  String get progressTdeeGettingSurer => 'getting more certain';

  @override
  String get progressTdeeUnsure => 'not certain yet';

  @override
  String progressTdeeNotWeighed(String days) {
    return 'uncertain: not weighed for $days days';
  }

  @override
  String progressTdeeOnDay(String date) {
    return 'on $date';
  }

  @override
  String get progressTdeeFirstGoal => 'The value starts with your first goal.';

  @override
  String get progressTdeeLabel =>
      'Energy use over time. The narrower the area, the more certain.';

  @override
  String progressWeekPerDay(String kcal) {
    return 'a day, goal $kcal';
  }

  @override
  String progressWeekToday(String kcal) {
    return 'today, goal $kcal';
  }

  @override
  String get progressWeekNoGoal => 'a day';

  @override
  String progressPhotoChange(String kg, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
      zero: 'less than 1 week',
    );
    return '$kg kg, $_temp0';
  }

  @override
  String get progressPhotosNone => 'No photos yet';

  @override
  String get progressTrainingAgainst => 'against normal days';

  @override
  String get progressTrainingNoTraining =>
      'No training days with food in the diary yet.';

  @override
  String get progressTrainingNoNormal =>
      'No normal days with food in the diary yet.';

  @override
  String get progressDetailWeightLabel =>
      'Weight over time: trend and weigh-ins';

  @override
  String get progressDetailTrendInPeriod => 'Trend in this period';

  @override
  String progressDetailTrend(String kg) {
    return 'Trend $kg kg';
  }

  @override
  String get progressDetailNotWeighed => 'Trend, not weighed';

  @override
  String get progressDetailNoWeights => 'No weights in this period.';

  @override
  String get progressLegendTrend => 'Trend';

  @override
  String get progressLegendWeighed => 'weighed';

  @override
  String get progressLegendTdee => 'Energy use';

  @override
  String get progressLegendLikely => 'likely';

  @override
  String get progressLegendEaten => 'eaten per day (weekly average)';

  @override
  String get progressPeriodThreeMonths => '3 months';

  @override
  String get progressPeriodBack => 'Earlier period';

  @override
  String get progressPeriodOn => 'Later period';

  @override
  String progressDetailToTarget(String kg) {
    return 'To $kg kg';
  }

  @override
  String progressDetailLeft(String kg) {
    return '$kg kg left';
  }

  @override
  String progressDetailLeftBy(String kg, String date) {
    return '$kg kg left, around $date';
  }

  @override
  String progressDetailTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String progressDetailDayAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get progressDetailToday => 'Today';

  @override
  String progressDetailLikely(String low, String high) {
    return 'likely $low to $high';
  }

  @override
  String get progressDetailEatenPerDay => 'Eaten per day';

  @override
  String get progressDetailEatenOnDay => 'Eaten';

  @override
  String get progressDetailEatenSoFar => 'Eaten so far';

  @override
  String get progressDetailNothingLogged => 'nothing entered';

  @override
  String get progressDetailWhyArea => 'Why an area?';

  @override
  String get progressDetailWhyAreaBody =>
      'Nobody can measure your exact energy use. We work it out from your weight and your food. The narrower the area, the more certain the value. Every weigh-in and every full day helps.';

  @override
  String get progressDetailNextReview => 'Next review';

  @override
  String get progressWeekLeft => 'kcal left';

  @override
  String get progressWeekOver => 'kcal over';

  @override
  String get progressWeekEaten => 'kcal eaten';

  @override
  String progressWeekDay(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String progressWeekEatenOf(String eaten, String goal) {
    return '$eaten of $goal kcal eaten';
  }

  @override
  String progressWeekDays(
    String firstDay,
    String lastDay,
    String start,
    String end,
  ) {
    return '$start – $lastDay';
  }

  @override
  String progressWeekGoalGrams(String grams) {
    return 'Goal $grams g';
  }

  @override
  String get progressWeekDayByDay => 'Day by day';

  @override
  String get progressWeekGoal => 'Goal';

  @override
  String progressWeekOf(String goal) {
    return 'of $goal';
  }

  @override
  String get progressWeekPause => 'Pause';

  @override
  String get progressWeekWhyGoal =>
      'Your goal is higher on training days. It also rises or falls with your energy use.';

  @override
  String progressWeekAverage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days full days',
      one: '1 full day',
    );
    return 'On average, $_temp0';
  }

  @override
  String progressWeekOfKcal(String goal) {
    return 'of $goal kcal';
  }

  @override
  String get progressTrainingOnDays => 'on training days';

  @override
  String get progressTrainingKcal => 'Calories';

  @override
  String get progressTrainingBar => 'Training';

  @override
  String get progressTrainingNormalBar => 'Normal';

  @override
  String progressTrainingSince(String date) {
    return 'since $date';
  }

  @override
  String progressTrainingFromTo(String start, String end) {
    return 'from $start to $end';
  }

  @override
  String progressTrainingCount(String period, int training, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      training,
      locale: localeName,
      other: '$training training days',
      one: '1 training day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rest,
      locale: localeName,
      other: '$rest normal days',
      one: '1 normal day',
    );
    return 'Eaten per day on average, $period: $_temp0 and $_temp1.';
  }

  @override
  String get progressScopeGoal => 'Current goal';

  @override
  String get progressScopeAll => 'Everything';

  @override
  String progressGoalMarker(int number) {
    return 'Goal $number';
  }

  @override
  String progressGoalMenuSince(String date) {
    return 'since $date';
  }

  @override
  String progressGoalMenuRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String progressGrams(String grams) {
    return '$grams g';
  }

  @override
  String progressWeightPerWeek(String kg) {
    return '$kg kg / week';
  }

  @override
  String get progressToday => 'today';

  @override
  String get progressTdeeCheckInOpen => 'Review waits in the diary';

  @override
  String progressKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get progressLoadFailed => 'Could not load this section.';

  @override
  String get diaryBalanceBaseLabel => 'Base';

  @override
  String get diaryBalancePlannedLabel => 'Planned';

  @override
  String diaryPreviousDayCloseAction(String weekday) {
    return 'Close $weekday';
  }

  @override
  String diaryPreviousDayClosed(String weekday) {
    return '$weekday closed';
  }

  @override
  String get diaryDayTypeSaveFailed => 'Could not change the day type.';

  @override
  String diaryPreviousDayCloseFailed(String weekday) {
    return 'Could not close $weekday.';
  }

  @override
  String diaryPreviousDayReopenFailed(String weekday) {
    return 'Could not reopen $weekday.';
  }

  @override
  String diaryPreviousDayReopenAction(String weekday) {
    return 'Reopen $weekday';
  }

  @override
  String get diaryBalancePauseDayValue => 'Pause day';

  @override
  String get diaryBalancePauseDaySubtitle => 'Ignored for learning';

  @override
  String get diaryBudgetDetailsTitle => 'Daily budget details';

  @override
  String get diaryBudgetDetailsButtonLabel => 'Details';

  @override
  String get diaryBudgetDetailsTodaySectionTitle => 'Day\'s calculation';

  @override
  String get diaryBudgetDetailsWeeklyAverageGoalLabel =>
      'Base goal (weekly average)';

  @override
  String get diaryBudgetDetailsTrainingDayAdjustmentLabel =>
      'Training day adjustment';

  @override
  String get diaryBudgetDetailsRestDayAdjustmentLabel =>
      'Normal day adjustment';

  @override
  String get diaryBudgetDetailsBaseGoalLabel => 'Base daily goal';

  @override
  String get diaryBudgetDetailsCarryoverLabel =>
      'Evened out from previous days';

  @override
  String get diaryBudgetDetailsEffectiveGoalLabel => 'Effective daily goal';

  @override
  String get diaryBudgetDetailsEatenLabel => 'Food eaten so far';

  @override
  String get diaryBudgetDetailsPlannedLabel => 'Open plans';

  @override
  String get diaryBudgetDetailsLeftLabel => 'Left';

  @override
  String get diaryBudgetDetailsCarryoverSectionTitle => 'How it evens out';

  @override
  String get diaryBudgetDetailsCarryoverExplanation =>
      'This is the balance of completed days spread across the remaining days in this 7-day run.';

  @override
  String get diaryBudgetDetailsDaySavedLabel => 'saved';

  @override
  String get diaryBudgetDetailsDayOverLabel => 'over';

  @override
  String get diaryBudgetDetailsDayExactLabel => 'on target';

  @override
  String get diaryBudgetDetailsPauseDayLabel => 'Pause day';

  @override
  String get diaryBudgetDetailsTotalCarryoverLabel =>
      'Total previous-day balance';

  @override
  String diaryBudgetDetailsDistributionFormula(
    String total,
    int days,
    String daily,
  ) {
    return '$total spread across $days remaining days = $daily / day';
  }

  @override
  String diaryBudgetDetailsMacroAdjustment(String carbs, String fat) {
    return 'Macro impact: Carbs $carbs · Fat $fat';
  }

  @override
  String get diaryBudgetDetailsSafetyCapActive =>
      'Safety limit active: Daily reduction was capped to prevent extreme restriction.';

  @override
  String get diaryBudgetDetailsNoPreviousDays =>
      'This is the first day of your active run. There is nothing to even out yet.';

  @override
  String get diaryWeightTitle => 'Weight';

  @override
  String get diaryWeightMissingPrompt =>
      'Log your weight for better calculation.';

  @override
  String get diaryWeightTrackNowAction => 'Track now';

  @override
  String get diaryWeightAddAction => 'Log weight';

  @override
  String get diaryOkAction => 'OK';

  @override
  String caloriesCombinedFoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods',
      one: '1 food',
    );
    return '$_temp0';
  }

  @override
  String get caloriesCombinedEntryLabel => 'Combined';

  @override
  String caloriesCountedPieces(String count, String name) {
    return '$count $name';
  }

  @override
  String caloriesCountedPortion(
    String count,
    String amount,
    String unit,
    String label,
  ) {
    return '$count× $amount $unit $label';
  }

  @override
  String caloriesBundlePortions(String consumed, int total) {
    return '$consumed of $total portions';
  }

  @override
  String get settingsProfileGuestSubtitle => 'Guest mode';

  @override
  String get settingsProfileSummaryHeightLabel => 'Height';

  @override
  String settingsProfileSummaryHeightValue(String height) {
    return '$height cm';
  }

  @override
  String get settingsProfileSummaryAgeLabel => 'Age';

  @override
  String settingsProfileSummaryAgeValue(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get settingsProfileSummaryNoProfile =>
      'No body data yet. The calorie calculator saves it.';

  @override
  String settingsProfileSummaryCaloriesValue(String kcal) {
    return '$kcal kcal/day';
  }

  @override
  String settingsProfileSummaryWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get settingsProfileSummaryLoadFailed => 'Could not load profile.';

  @override
  String get settingsHealthGoalsSectionTitle => 'Health and goals';

  @override
  String get settingsMacroGoalsTitle => 'Macro Goals';

  @override
  String get settingsMacroGoalsSubtitle => 'Fat, carbs and protein';

  @override
  String get settingsMacroGoalsSportActiveLabel => 'Sport & workouts active';

  @override
  String get settingsMacroGoalsSportActiveSubtitle =>
      'Adjusts recommendations for training';

  @override
  String get settingsMacroGoalsProteinLabel => 'Protein per kg of body weight';

  @override
  String get settingsMacroGoalsFatLabel => 'Fat per kg of body weight';

  @override
  String settingsMacroGoalsCarbsAutoLabel(int percent) {
    return 'Carbohydrates fill the remaining calories, up to $percent%';
  }

  @override
  String macroAdjustedWeightNote(String weight) {
    return 'For protein and fat we use an adjusted body weight of $weight kg, because fat tissue needs hardly any protein. These are guidelines, not medical advice. With severe overweight or conditions such as diabetes or kidney disease, talk to your doctor about your diet.';
  }

  @override
  String get settingsMacroGoalsPreviewTitle => 'Daily target preview';

  @override
  String get settingsMacroGoalsResetButton => 'Reset to recommendations';

  @override
  String get settingsMacroGoalsSaveButton => 'Save';

  @override
  String settingsMacroGoalsGramPerKg(String value) {
    return '$value g/kg';
  }

  @override
  String get settingsMacroGoalsWarningBudgetExceeded =>
      'Protein and fat exceed the daily calorie goal';

  @override
  String get settingsMacroGoalsNoticeMore => 'More';

  @override
  String get settingsMacroGoalsNoticeLess => 'Less';

  @override
  String get settingsMacroGoalsSaved => 'Saved.';

  @override
  String get settingsMacroGoalsSaveError => 'Could not save macro goals.';

  @override
  String get settingsMacroGoalsFatLowered =>
      'We lower fat so that enough carbs remain.';

  @override
  String settingsMacroGoalsFatRaised(int percent) {
    return 'We raise fat because carbs make up at most $percent%.';
  }

  @override
  String settingsMacroGoalsGrams(String value) {
    return '$value g';
  }

  @override
  String settingsMacroGoalsPercent(int percent) {
    return '$percent%';
  }

  @override
  String settingsMacroGoalsPreviewBasis(String kcal, String weight) {
    return '$kcal kcal · $weight kg';
  }

  @override
  String get settingsAppearanceSectionTitle => 'Appearance';

  @override
  String get settingsAppSectionTitle => 'App';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageGerman => 'German';

  @override
  String get settingsThemeModeTitle => 'Theme';

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsAccentTitle => 'Accent color';

  @override
  String get settingsAccentLime => 'Lime';

  @override
  String get settingsAccentPink => 'Pink';

  @override
  String get settingsAccentViolet => 'Violet';

  @override
  String get settingsAccentCyan => 'Cyan';

  @override
  String get settingsAccentEmerald => 'Emerald';

  @override
  String get settingsDesignCustom => 'Custom';

  @override
  String get settingsCustomBaseTitle => 'Start from which design?';

  @override
  String get settingsCustomBaseMessage =>
      'Custom starts as a copy. Then you can change every color.';

  @override
  String get settingsCustomColorsTitle => 'Edit colors';

  @override
  String get settingsCustomColorsBasedOnLight => 'Based on Light';

  @override
  String get settingsCustomColorsBasedOnDark => 'Based on Dark';

  @override
  String get settingsCustomColorsReset => 'Reset colors';

  @override
  String get settingsCustomColorsUndo => 'Undo last change';

  @override
  String get settingsCustomColorApply => 'Apply';

  @override
  String get settingsCustomColorRecent => 'Recent';

  @override
  String settingsCustomColorRecentSwatch(String hex) {
    return 'Recently used: $hex';
  }

  @override
  String get settingsCustomColorPaper => 'Background';

  @override
  String get settingsCustomColorCard => 'Cards';

  @override
  String get settingsCustomColorInk => 'Text';

  @override
  String get settingsCustomColorMuted => 'Secondary text';

  @override
  String get settingsCustomColorLines => 'Lines';

  @override
  String get settingsCustomColorAccent => 'Accent';

  @override
  String get settingsCustomColorPlan => 'Plan';

  @override
  String get settingsCustomColorSignal => 'Signal';

  @override
  String get settingsCustomPreviewCurry => 'Lentil curry';

  @override
  String get settingsCustomPreviewBar => 'Protein bar';

  @override
  String get settingsCustomPreviewScan => 'Scan';

  @override
  String get colorPickerHue => 'Hue';

  @override
  String get colorPickerSaturation => 'Saturation';

  @override
  String get colorPickerBrightness => 'Brightness';

  @override
  String colorPickerPercent(int value) {
    return '$value%';
  }

  @override
  String colorPickerDegrees(int value) {
    return '$value°';
  }

  @override
  String get settingsDiaryGoalSetGoalFirst => 'Set a goal first';

  @override
  String get settingsPrivacyTitle => 'Privacy';

  @override
  String get settingsPrivacySubtitle => 'Which data we store and what for';

  @override
  String get settingsPrivacyUrl => 'https://yamt.de/datenschutz-app/en/';

  @override
  String get settingsHouseholdTitle => 'Household';

  @override
  String get settingsHouseholdSubtitle => 'Invite members and share';

  @override
  String get settingsAccountTitle => 'Account';

  @override
  String get settingsHealthConnectPlatformTitle => 'Health Connect';

  @override
  String get settingsHealthConnectSubtitle =>
      'Allow us to read and save your weight in Health Connect.';

  @override
  String get settingsAppleHealthTitle => 'Apple Health';

  @override
  String get settingsAppleHealthConnectSubtitle =>
      'Allow us to read and save your weight in Apple Health.';

  @override
  String get settingsHealthHistorySubtitle =>
      'Allow older Health Connect history so earlier weigh-ins can load.';

  @override
  String get settingsHealthInstallSubtitle =>
      'Install Health Connect before you can connect health data here.';

  @override
  String get settingsHealthConnectedSubtitle =>
      'We read and save your weight there.';

  @override
  String get settingsHealthConnectedStepsSubtitle =>
      'We read your weight and steps there and save your weight.';

  @override
  String get settingsHealthConnectedLabel => 'Connected';

  @override
  String get settingsHealthDisconnectDialogTitle => 'Disconnect health access?';

  @override
  String get settingsHealthDisconnectDialogBody =>
      'We will no longer read or save your weight there until you connect Health Connect again.';

  @override
  String get settingsAppleHealthDisconnectDialogBody =>
      'We will stop using your Apple Health data until you connect it again. The permissions on your iPhone stay unchanged.';

  @override
  String settingsHealthDisconnectStepsNote(String switchTitle) {
    return 'This also turns off “$switchTitle”.';
  }

  @override
  String get settingsHealthDisconnectAction => 'Disconnect';

  @override
  String get settingsHealthDisconnectSuccess =>
      'Health access disconnected. Restart the app before reconnecting Health Connect.';

  @override
  String get settingsAppleHealthDisconnectSuccess =>
      'Apple Health disconnected. You can reconnect it anytime in Settings.';

  @override
  String get settingsHealthDisconnectOpenedSettings =>
      'Opened Settings so you can manage Apple Health access.';

  @override
  String get settingsHealthDisconnectFailed =>
      'Health access could not be disconnected.';

  @override
  String get settingsHealthConnectFailed =>
      'Health access could not be connected.';

  @override
  String get accountPageNoSession => 'No active account session.';

  @override
  String get accountPageGuestTitle => 'Guest account';

  @override
  String get accountPageGuestDescription =>
      'Link your guest account with Google to keep access across devices.';

  @override
  String get accountPageLinkGoogle => 'Link with Google';

  @override
  String get accountPageLinkEmailPassword => 'Link with email & password';

  @override
  String get accountPageLinkEmailPasswordTitle => 'Link guest account';

  @override
  String get accountPageLinkEmailPasswordDescription =>
      'Create email sign-in credentials for this guest account.';

  @override
  String get accountPageLinkEmailPasswordConfirmAction => 'Link account';

  @override
  String get healthUnsupportedHint =>
      'Health Connect or Apple Health is not available on this device.';

  @override
  String get accountPageLinkSuccess => 'Account linked successfully.';

  @override
  String get accountPageLinkNotCompleted =>
      'Account linking was not completed. Please try again.';

  @override
  String get accountPageLinkConflictTitle => 'Account already in use';

  @override
  String get accountPageLinkConflictDescription =>
      'This sign-in credential is already linked to another profile. Choose how to continue.';

  @override
  String get accountPageLinkConflictOverwriteAction =>
      'Overwrite with this guest';

  @override
  String get accountPageLinkConflictOverwriteSubtitle =>
      'Keep this guest account and replace the old linked account.';

  @override
  String get accountPageLinkConflictDeleteGuestAction =>
      'Delete guest and sign in';

  @override
  String get accountPageLinkConflictDeleteGuestSubtitle =>
      'Delete this guest account and continue with the existing account.';

  @override
  String get accountPageLinkConflictOverwriteDone =>
      'Credential moved to this guest account.';

  @override
  String get accountPageLinkConflictDeleteGuestDone =>
      'Guest account deleted. Signed in with existing account.';

  @override
  String get accountPageGuestSessionRequired =>
      'This action is only available for guest accounts.';

  @override
  String get accountPageSignOut => 'Sign out';

  @override
  String get accountPageDeleteAction => 'Delete account';

  @override
  String get accountPageDeleteDialogTitle => 'Delete account?';

  @override
  String get accountPageDeleteDialogMessage =>
      'This permanently deletes your account and cannot be undone.';

  @override
  String get accountPageDeleteDialogConfirmAction => 'Delete';

  @override
  String get accountPageDeleteSuccess => 'Account deleted.';

  @override
  String get accountPageDisplayName => 'Display name';

  @override
  String get accountPageEmail => 'Email';

  @override
  String get accountPageUserId => 'User ID';

  @override
  String get accountPageNotSet => 'Not set';

  @override
  String get householdTitle => 'Household';

  @override
  String get householdJoinLinkLabel => 'Invite link';

  @override
  String get householdJoinLinkHint => 'Paste link or scan QR code';

  @override
  String get householdJoinAction => 'Join';

  @override
  String get householdJoinSuccess => 'Household joined.';

  @override
  String get householdJoinInvalidCode => 'Invalid invite.';

  @override
  String get householdJoinExpiredCode => 'This invite has expired.';

  @override
  String get householdJoinOwnCode => 'You are already in this household.';

  @override
  String get householdJoinNameDialogTitle => 'Enter your name';

  @override
  String get householdJoinNameDialogMessage =>
      'Please enter your name so other household members can recognize you.';

  @override
  String get householdJoinNameDialogFieldLabel => 'Your name';

  @override
  String get householdJoinNameDialogRequiredError => 'Please enter a name.';

  @override
  String get householdJoinNameDialogAction => 'Save & Join';

  @override
  String get householdInviteCreate => 'Invite members';

  @override
  String get householdInviteValidFor => 'For one person, valid for 24 hours';

  @override
  String get householdInviteCopyLink => 'Copy link';

  @override
  String get householdInviteLinkCopied => 'Link copied.';

  @override
  String get householdInviteRefresh => 'Create new invite';

  @override
  String get householdInviteVerificationRequired =>
      'Verify your account with Google or email before you invite people.';

  @override
  String get householdJoinScanQr => 'Scan QR code';

  @override
  String get householdKeyUnavailable =>
      'Your key is still loading. Please try again in a moment.';

  @override
  String householdKeyRestoreMemberMessage(Object name) {
    return '$name started fresh and can no longer read the shared pantry. Create an unlock code and give it to them.';
  }

  @override
  String get householdKeyRestoreCodeLabel => 'Unlock code';

  @override
  String get householdKeyRestoreAction => 'Unlock pantry';

  @override
  String get householdKeyRestoreSuccess => 'Pantry unlocked.';

  @override
  String get householdKeyRestoreInvalidCode =>
      'This unlock code does not work.';

  @override
  String get householdKeyRestoreCreateAction => 'Create unlock code';

  @override
  String householdKeyRestoreCodeHint(Object name) {
    return 'Give this code to $name. It works until it is used or you create a new one.';
  }

  @override
  String get householdKeyRestoreCopyAction => 'Copy code';

  @override
  String get householdKeyRestoreCopied => 'Code copied.';

  @override
  String get householdHostVerificationHint =>
      'To invite other people into your household, link your guest account with Google or email & password.';

  @override
  String get householdRemoveMemberTitle => 'Remove member?';

  @override
  String householdRemoveMemberMessage(Object name) {
    return 'Remove $name from this household? The shared items stay here.';
  }

  @override
  String get householdRemoveMemberAction => 'Remove';

  @override
  String get householdRemoveMemberSuccess => 'Member removed.';

  @override
  String get householdLeaveTitle => 'Leave household?';

  @override
  String get householdLeaveMessage =>
      'You go back to your own household. The shared items stay here.';

  @override
  String get householdLeaveAction => 'Leave household';

  @override
  String get householdLeaveSuccess => 'Household left.';

  @override
  String get householdActionFailed =>
      'Household action failed. Please try again.';

  @override
  String get householdLoadFailed => 'Could not load the household.';

  @override
  String get householdKeyRestoreSelfMessage =>
      'You started fresh, so the pantry of this household is locked. Ask another member for an unlock code and enter it here.';

  @override
  String get householdAdminBadge => 'Admin';

  @override
  String householdMemberSelf(Object name) {
    return '$name (you)';
  }

  @override
  String get householdMemberNoName => 'No name';

  @override
  String get householdMemberActions => 'Member actions';

  @override
  String get householdMakeAdminAction => 'Make admin';

  @override
  String householdMakeAdminTitle(Object name) {
    return 'Make $name admin?';
  }

  @override
  String householdMakeAdminMessage(Object name) {
    return '$name will invite and remove members. You stay in the household as a member.';
  }

  @override
  String householdMakeAdminSuccess(Object name) {
    return '$name is now the admin.';
  }

  @override
  String get householdMemberNotFound =>
      'This person is no longer in the household.';

  @override
  String get householdChanged =>
      'The household changed in the meantime. Check it and try again.';

  @override
  String get householdAdminOnly => 'Only the admin can do that.';

  @override
  String get householdJoinLeaveFirst =>
      'Leave your shared household before you join another one.';

  @override
  String get householdLeaveOwnMessage =>
      'You get a new, empty household. The others keep everything here.';

  @override
  String get householdLeaveSuccessorLabel =>
      'Who leads the household after you?';

  @override
  String get householdDeleteTitle => 'Delete household?';

  @override
  String get householdDeleteMessage =>
      'You are the last member. Leaving deletes this household with all its items.';

  @override
  String get householdDeleteAction => 'Leave and delete';

  @override
  String get householdAccessLostTitle => 'No longer in the household';

  @override
  String get householdAccessLostBody =>
      'You no longer have access to the shared household. We are showing your own household again.';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsSourcesTitle => 'Sources';

  @override
  String get settingsSourcesSubtitle => 'Where our product data comes from';

  @override
  String get settingsSourcesUse =>
      'Many product details and product photos come from Open Food Facts, a free database that anyone can contribute to.';

  @override
  String get settingsSourcesNotice =>
      'Contains information from Open Food Facts, which is made available here under the Open Database License (ODbL).';

  @override
  String get settingsSourcesOpenFoodFacts => 'Open Food Facts';

  @override
  String get settingsSourcesDatabase => 'Database license';

  @override
  String get settingsSourcesDatabaseLicense =>
      'Open Database License (ODbL) 1.0';

  @override
  String get settingsSourcesContents => 'Contents license';

  @override
  String get settingsSourcesContentsLicense =>
      'Database Contents License (DbCL) 1.0';

  @override
  String get settingsSourcesPhotos => 'Photo license';

  @override
  String get settingsSourcesPhotosLicense =>
      'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)';

  @override
  String get settingsSourcesLinkFailed => 'The link could not be opened.';

  @override
  String get settingsSourcesOpensInBrowser => 'Opens in the browser';

  @override
  String get settingsSourcesPlainFoodsUse =>
      'The nutrition values of foods without a brand come from the Bundeslebensmittelschlüssel, the portion sizes from a Norwegian and a Dutch table.';

  @override
  String get settingsSourcesPlainFoodsNotice =>
      'For some foods we recalculated the calories following the correction by the Max Rubner-Institut of August 2026.';

  @override
  String get settingsSourcesBls => 'German nutrition table';

  @override
  String get settingsSourcesBlsCredit =>
      'Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI: 10.25826/Data20251217-134202-0';

  @override
  String get settingsSourcesMatvaretabellen => 'Norwegian portion sizes';

  @override
  String get settingsSourcesMatvaretabellenCredit =>
      'Matvaretabellen, Mattilsynet, www.matvaretabellen.no';

  @override
  String get settingsSourcesPortieOnline => 'Dutch portion sizes';

  @override
  String get settingsSourcesPortieOnlineCredit =>
      'Voedingseenheden en matenbestand, Portie-online versie 2026/2.1, Rijksinstituut voor Volksgezondheid en Milieu';

  @override
  String get settingsSourcesTables => 'License of the three tables';

  @override
  String get settingsSourcesTablesLicense =>
      'Creative Commons Attribution 4.0 International (CC BY 4.0)';

  @override
  String get settingsHomeWidgetVerboseModeTitle => 'More on the home screen';

  @override
  String get settingsHomeWidgetVerboseModeSubtitle =>
      'Show meals and macros too';

  @override
  String get settingsPlanShortageReminderTitle =>
      'Remind me of missing ingredients';

  @override
  String get settingsPlanShortageReminderSubtitle =>
      'The day before, when planned food lacks something';

  @override
  String get settingsPlanShortageReminderBlocked =>
      'Notifications are off. Tap to allow them.';

  @override
  String get settingsPlanShortageReminderTimeTitle => 'Time';

  @override
  String get commonOr => 'Or';

  @override
  String get login => 'Login';

  @override
  String get loginWithGoogle => 'Login with Google';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authBrandTitle => 'yamt';

  @override
  String get authBrandSubtitle => 'Track what you eat and cook what you have.';

  @override
  String get authContinueAsGuest => 'Continue as Guest';

  @override
  String get authForgotPassword => 'Forgot?';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmKeep => 'Keep';

  @override
  String get confirmKeepEditing => 'Keep editing';

  @override
  String get confirmNotNow => 'Not now';

  @override
  String get validationPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authFailed => 'Authentication failed';

  @override
  String get authErrorInvalidEmail => 'The email address is not valid.';

  @override
  String get authErrorUserDisabled => 'This user account has been disabled.';

  @override
  String get authErrorUserNotFound => 'No account found for this email.';

  @override
  String get authErrorWrongPassword => 'The password is incorrect.';

  @override
  String get authErrorInvalidCredential => 'The login credentials are invalid.';

  @override
  String get authErrorEmailAlreadyInUse =>
      'An account already exists for this email.';

  @override
  String get authErrorWeakPassword => 'The password is too weak.';

  @override
  String get authErrorOperationNotAllowed =>
      'This sign-in method is not enabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many requests. Please try again later.';

  @override
  String get authErrorNetworkRequestFailed =>
      'Network error. Please check your connection.';

  @override
  String get authErrorRequiresRecentLogin => 'Please log in again to continue.';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'An account already exists with a different sign-in method.';

  @override
  String get authErrorCredentialAlreadyInUse =>
      'This credential is already used by another account.';

  @override
  String get authErrorProviderAlreadyLinked =>
      'This sign-in provider is already linked to your account.';

  @override
  String get authErrorGoogleSignInCanceled =>
      'Google sign-in failed. Please try again.';

  @override
  String get authErrorGoogleIdTokenMissing =>
      'Google sign-in did not return a valid token.';

  @override
  String loggedEntryMessage(String name) {
    return '$name logged';
  }

  @override
  String loggedEntryDetail(String amount) {
    return '$amount · just now';
  }

  @override
  String get commonUndoAction => 'Undo';

  @override
  String get commonDiscardAction => 'Discard';

  @override
  String get commonDiscardChangesQuestion => 'Discard changes?';

  @override
  String get commonUndoFailed => 'Could not undo.';

  @override
  String get commonNotImplementedYet => 'Not implemented yet';

  @override
  String get commonPerPortion => 'per serving';

  @override
  String get commonPerPiece => 'per piece';

  @override
  String get commonApproximately => 'about';

  @override
  String commonKcalValue(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '$kcalString kcal';
  }

  @override
  String get onboardingNextAction => 'Next';

  @override
  String get onboardingFinishOffline =>
      'No internet connection. Your answers are kept, so try again once you are online.';

  @override
  String get onboardingGoalWeightSubtitle => 'Let\'s set your goal weight.';

  @override
  String get onboardingGoalWeightTargetLabel => 'Goal weight (kg)';

  @override
  String get onboardingGoalWeightLoseFeedback => 'You want to lose weight.';

  @override
  String get onboardingGoalWeightGainFeedback => 'You want to gain weight.';

  @override
  String get onboardingGoalWeightMaintainFeedback =>
      'You want to maintain your weight.';

  @override
  String get onboardingPaceTitle => 'Your Pace';

  @override
  String get onboardingPaceSubtitle =>
      'How fast do you want to reach your goal?';

  @override
  String get onboardingPaceMaintainMessage =>
      'Since you want to maintain your weight, we will simply calculate your maintenance calories. You don\'t need to set a pace.';

  @override
  String get onboardingPaceWarningLoseMessage =>
      'Losing more than 0.5 kg per week is quite high. Make sure you still get enough nutrients!';

  @override
  String get onboardingPaceWarningGainMessage =>
      'Gaining more than 0.5 kg per week is quite high. A more moderate pace helps build muscle without adding too much fat.';

  @override
  String trainingWeekDepotTrainingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Training ($_temp0)';
  }

  @override
  String trainingWeekDepotRestDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Normal day ($_temp0)';
  }

  @override
  String onboardingTrainingDaysTrainingResult(int days) {
    return '🏋️ Training ($days days)';
  }

  @override
  String onboardingTrainingDaysRestResult(int days) {
    return '🛋️ Normal day ($days days)';
  }

  @override
  String get onboardingReadyTitle => 'All set!';

  @override
  String get introWelcomeTitle => 'Welcome to YAMT';

  @override
  String get introWelcomeBody =>
      'Track what you eat, learn what your body really burns, and keep your kitchen in order.';

  @override
  String get introStartAction => 'Get started';

  @override
  String get introLoginAction => 'I already have an account';

  @override
  String get introCalorieModelTitle => 'It all starts with what you put in.';

  @override
  String get introCalorieModelBody =>
      'Your weight follows a simple equation: the energy you eat against the energy your body burns. Eat more than you burn and you gain. Eat less and you lose.';

  @override
  String get introInputQualityTitle =>
      'Your body is a furnace that never sleeps.';

  @override
  String get introInputQualityBody =>
      'Around the clock you burn energy: for your heartbeat, your brain, your breathing and steady warmth. On top comes every small motion of the day — stairs, fidgeting, shivering, walking.';

  @override
  String get introFollowTargetTitle => 'Your scale corrects the estimate.';

  @override
  String get introFollowTargetBody =>
      'After the first seven days we compare that starting value with how your weight actually moved, and correct it. Then again week after week.';

  @override
  String get introGoalDirectionBody =>
      'To lose weight we subtract calories from your burn, to gain weight we add some. To maintain, your target simply matches it.';

  @override
  String get introGoalDirectionTitle => 'Your goal bends the number.';

  @override
  String get introTrendTitle =>
      'One weigh-in says nothing. The week says everything.';

  @override
  String get introTrendBody =>
      'Water, salt and a late dinner move the scale by a kilo overnight. That is noise, not fat.';

  @override
  String get introExtrasTitle => 'And the rest of your kitchen comes along.';

  @override
  String get introExtrasBody =>
      'Save recipes and plan with a shopping list, scan barcodes to see what is in stock, take food off a receipt, or describe it and let the AI fill in the details.';

  @override
  String get introIdentityTitle => 'First we need a rough picture of you.';

  @override
  String get introIdentitySubtitle =>
      'Before the app learns your real numbers, we need a scientific starting point for your basal metabolism.';

  @override
  String get introBirthDateLabel => 'Birthday';

  @override
  String get introBirthDateEmpty => 'Please pick your birthday.';

  @override
  String get introCalorieModelHighlight => 'what you put in';

  @override
  String get introCalorieModelNote =>
      'The food half of the equation is tangible: what you eat can be weighed, seen and logged almost to the gram.';

  @override
  String get introInputQualityHighlight => 'never sleeps';

  @override
  String get introInputQualityNote =>
      'The catch: nobody can measure that burn directly. So we begin with a starting value, estimated from your details.';

  @override
  String get introFollowTargetHighlight => 'corrects the estimate';

  @override
  String get introFollowTargetNote =>
      'So the first week is a measurement, not a verdict. Do not read too much into it.';

  @override
  String get introGoalDirectionHighlight => 'bends the number';

  @override
  String get introGoalDirectionNote =>
      'You pick the pace. We do the arithmetic every single day.';

  @override
  String get introTrendHighlight => 'The week says everything';

  @override
  String get introTrendNote =>
      'That is why the correction reads the trend across the whole week, so a bad morning never rewrites your plan.';

  @override
  String get introExtrasHighlight => 'the rest of your kitchen';

  @override
  String get introExtrasNote =>
      'Logging stops being homework when the food is already in the app.';

  @override
  String get introSummarySubtitle =>
      'This is your estimated starting value. From your start day YAMT compares your food with your weight for seven days and corrects the number, then again every week.';

  @override
  String get introBodyTitle => 'What are your current numbers?';

  @override
  String get introBodySubtitle =>
      'Body weight and height decide how many cells have to be supplied with oxygen and glucose at rest.';

  @override
  String get introWeightKgUnit => 'kg';

  @override
  String get introSportTitle => 'On which days do you train?';

  @override
  String get introSportSubtitle =>
      'Every session counts toward your energy use. Training days get it, normal days a little less.';

  @override
  String get introWeekDepotTitle => 'Calories per day across the week';

  @override
  String get introIdentityPrivacyNote =>
      'Your details are used for the energy calculation only.';

  @override
  String get introBodyWeighInNote =>
      'Weigh yourself in the morning after getting up. That keeps your values comparable.';

  @override
  String get introSummaryDepotHint =>
      'Your sessions are part of the weekly budget. A training day gets one session more than a normal day.';

  @override
  String get introStartDayTitle => 'When does your first week start?';

  @override
  String get introStartDayToday => 'Today';

  @override
  String get introStartDayTodayHint =>
      'Also log what you have already eaten today.';

  @override
  String get introStartDayTomorrow => 'Tomorrow';

  @override
  String get introStartDayTomorrowHint =>
      'Try the app today. It does not count yet.';

  @override
  String get introStartDayOther => 'Another day';

  @override
  String get introStartDayOtherHint =>
      'Until then you practice and nothing counts.';

  @override
  String get introStartTodayAction => 'Start today';

  @override
  String get introStartTomorrowAction => 'Start tomorrow';

  @override
  String introStartOnDateAction(String date) {
    return 'Start on $date';
  }

  @override
  String get introCategoryHowItWorks => 'How YAMT calculates';

  @override
  String get introCategoryYourProfile => 'Your profile';

  @override
  String get introCategoryYourStart => 'Your start';

  @override
  String get introCategoryBeyondCalories => 'Beyond calories';

  @override
  String get introChapterEnergyBalance => 'Energy balance';

  @override
  String get introChapterStartValue => 'The starting value';

  @override
  String get introChapterCorrection => 'The correction';

  @override
  String get introChapterGoalDirection => 'Your goal';

  @override
  String get introChapterTrend => 'The trend';

  @override
  String get introChapterKitchen => 'Your kitchen';

  @override
  String get introChapterProfile => 'About you';

  @override
  String get introChapterBody => 'Body measurements';

  @override
  String get introChapterTargetWeight => 'Target weight';

  @override
  String get introChapterActivity => 'Everyday activity';

  @override
  String get introChapterTraining => 'Training';

  @override
  String get introChapterPace => 'Pace';

  @override
  String get introChapterResult => 'Your starting value';

  @override
  String introChapterKicker(int number, String name) {
    return 'Chapter $number · $name';
  }

  @override
  String introNextChapterAction(String name) {
    return 'Next: $name';
  }

  @override
  String introChapterCounter(String current, String total) {
    return '$current / $total';
  }

  @override
  String get introTargetWeightHint =>
      'Turn the wheel, or leave it to maintain your weight.';

  @override
  String get introTargetTitle => 'Where do you want to go?';

  @override
  String get introBirthDayLabel => 'Day';

  @override
  String get introBirthMonthLabel => 'Month';

  @override
  String get introBirthYearLabel => 'Year';

  @override
  String get introHeightCmUnit => 'cm';

  @override
  String get introCurrentWeightLabel => 'Current weight';

  @override
  String get introPaceLabel => 'Pace';

  @override
  String get introPacePerWeekUnit => 'kg / week';

  @override
  String get introActivityTitle => 'How active is your typical week?';

  @override
  String get introActivitySubtitle =>
      'Only your daily life: job and getting around. We ask about your training next.';

  @override
  String get introActivitySittingTitle => 'Barely active';

  @override
  String get introActivitySittingBody => 'Desk, car, sofa, few steps';

  @override
  String get introActivityLightTitle => 'Lightly active';

  @override
  String get introActivityLightBody => 'Mostly sitting, some walking every day';

  @override
  String get introActivityOnFeetTitle => 'Moderately active';

  @override
  String get introActivityOnFeetBody =>
      'On your feet a lot, e.g. retail or care work';

  @override
  String get introActivityHardLabourTitle => 'Very active';

  @override
  String get introActivityHardLabourBody =>
      'Hard physical work, e.g. construction or warehouse';

  @override
  String get introSummaryExpenditureLabel => 'Your calculated expenditure';

  @override
  String get introSummaryExpenditureHint =>
      'What your body burns on a normal day.';

  @override
  String get introSummaryTargetLabel => 'Your daily target';

  @override
  String get introSummaryTargetMaintainHint =>
      'Matches your expenditure, so your weight stays where it is.';

  @override
  String introSummaryKcalValue(int kcal) {
    return '$kcal kcal';
  }

  @override
  String introSummaryTargetDeficitHint(int kcal) {
    return '$kcal kcal below your expenditure, so you lose weight.';
  }

  @override
  String introSummaryTargetSurplusHint(int kcal) {
    return '$kcal kcal above your expenditure, so you gain weight.';
  }

  @override
  String introBirthDateValue(String date, String age) {
    return '$date ($age years)';
  }

  @override
  String introTargetDateEstimate(String date) {
    return 'At this pace you reach your goal around $date.';
  }

  @override
  String get caloriesProteinShortLetter => 'P';

  @override
  String get caloriesCarbsShortLetter => 'C';

  @override
  String get caloriesFatShortLetter => 'F';

  @override
  String shoppingListPlanNeedMissing(String amount) {
    return '$amount missing';
  }

  @override
  String shoppingListPlanNeedAmount(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String shoppingListPlannedFor(String day, String meal) {
    return 'For $day · $meal';
  }

  @override
  String shoppingListPlanNeedBrand(String brand, String amount) {
    return '$brand · $amount';
  }

  @override
  String get shoppingListLowStock => 'Low stock';

  @override
  String get shoppingListSchedule => 'Recurring item';

  @override
  String get shoppingListStopSchedule => 'Stop repeating';

  @override
  String get shoppingListSaveSettings => 'Save';

  @override
  String get shoppingListRemoveFavorite => 'Remove favorite';

  @override
  String get shoppingListAddFavorite => 'Save as favorite';

  @override
  String shoppingListSchedulePieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String shoppingListScheduleSummary(String schedule, String next) {
    return '$schedule · $next';
  }

  @override
  String shoppingListScheduleComesBack(String name) {
    return '$name will come back onto the list by itself.';
  }

  @override
  String get shoppingListScheduleHowOften => 'How often?';

  @override
  String get shoppingListScheduleEveryWeek => 'Every week';

  @override
  String get shoppingListScheduleEveryTwoWeeks => 'Every 2 weeks';

  @override
  String get shoppingListScheduleEveryFourWeeks => 'Every 4 weeks';

  @override
  String get shoppingListScheduleOther => 'Other';

  @override
  String get shoppingListScheduleEvery => 'Every';

  @override
  String shoppingListScheduleDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListScheduleHowMany => 'How many?';

  @override
  String get shoppingListScheduleFirstTime => 'First time';

  @override
  String shoppingListScheduleInterval(String preset, int days) {
    String _temp0 = intl.Intl.selectLogic(preset, {
      'day': 'every day',
      'week': 'every week',
      'twoWeeks': 'every 2 weeks',
      'fourWeeks': 'every 4 weeks',
      'other': 'every $days days',
    });
    return '$_temp0';
  }

  @override
  String get shoppingListScheduleDayLess => 'One day less';

  @override
  String get shoppingListScheduleDayMore => 'One day more';

  @override
  String get shoppingListScheduleNumberOfDays => 'Number of days';

  @override
  String shoppingListNextDue(String date) {
    return 'Next due: $date';
  }

  @override
  String get receiptReviewTitle => 'Review receipt';

  @override
  String get receiptReviewAddItem => 'Add item';

  @override
  String get receiptReviewSaveAction => 'Add to inventory';

  @override
  String get receiptReviewStoreEdit => 'Edit store';

  @override
  String get receiptReviewStoreLabel => 'Store name';

  @override
  String get receiptReviewProcessingFailed => 'Could not process the receipt.';

  @override
  String get receiptCameraFailed =>
      'Could not open the camera for the receipt.';

  @override
  String get receiptReviewNoDate => 'No date detected';

  @override
  String get receiptReviewUnknownStore => 'Unknown store';

  @override
  String get receiptReviewPrintedTotal => 'Receipt total';

  @override
  String get receiptReviewCalculatedTotal => 'Calculated total';

  @override
  String receiptReviewDifference(String difference) {
    return 'Difference: $difference';
  }

  @override
  String get receiptReviewSumMatches => 'Total matches';

  @override
  String receiptReviewDiscount(String amount) {
    return 'Discount: -$amount';
  }

  @override
  String receiptReviewDeposit(String amount) {
    return 'Deposit: $amount';
  }

  @override
  String receiptReviewOpenItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 still pending';
  }

  @override
  String get receiptReviewReceiptPrefix => 'Receipt';

  @override
  String get receiptReviewDepositBadge => 'Deposit';

  @override
  String get receiptReviewConfirmSuggestionTooltip => 'Accept suggestion';

  @override
  String get receiptReviewAcceptSuggestionAction => 'Accept';

  @override
  String get receiptReviewOriginalReceiptText => 'Original text from receipt';

  @override
  String get receiptReviewQuantityLabel => 'Quantity:';

  @override
  String get receiptReviewScanBarcode => 'Scan barcode';

  @override
  String get receiptReviewSearchProduct => 'Search product';

  @override
  String get receiptReviewIncludeItem => 'Include';

  @override
  String get receiptReviewIgnoreItem => 'Ignore';

  @override
  String get receiptReviewDeleteItem => 'Delete';

  @override
  String get receiptReviewSuggestedAlternatives => 'Suggested alternatives:';

  @override
  String get receiptReviewSelectCandidateAction => 'Select';

  @override
  String get receiptReviewNoProductAssigned => 'No product assigned';

  @override
  String get receiptReviewSuggestionsUnavailable =>
      'Suggestions could not be loaded.';

  @override
  String get receiptReviewClearProductMatchTooltip => 'Clear assignment';

  @override
  String get receiptReviewSwitchProductAction => 'Switch product';

  @override
  String get receiptReviewSearchProductAction => 'Search product';

  @override
  String get receiptReviewItemNameLabel => 'Item name';

  @override
  String get receiptReviewItemNameHint => 'e.g. Oat Milk Barista';

  @override
  String get receiptReviewItemQuantityLabel => 'Quantity';

  @override
  String get receiptReviewPriceLabel => 'Price';

  @override
  String get receiptReviewIsDepositLabel => 'Deposit item';

  @override
  String get receiptReviewAddAction => 'Add';

  @override
  String get receiptReviewPriceEditTitle => 'Edit price';

  @override
  String get receiptReviewNutritionPer100g => 'Nutrition per 100 g/ml';

  @override
  String receiptReviewPackageSize(String size) {
    return 'Package: $size';
  }

  @override
  String get receiptReviewNutritionFat => 'Fat';

  @override
  String get receiptReviewNutritionCarbs => 'Carbs';

  @override
  String get receiptReviewNutritionProtein => 'Protein';

  @override
  String receiptDraftUnfinished(String store, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Receipt from $store, $dateString not finished yet';
  }

  @override
  String receiptDraftNotAnalyzed(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH:mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Receipt from $dateString, $timeString not analyzed yet';
  }

  @override
  String receiptDraftUnreadable(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH:mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return 'We can no longer read the receipt from $dateString, $timeString';
  }

  @override
  String receiptDraftCount(int count) {
    return '$count receipts not finished yet';
  }

  @override
  String get receiptDraftResume => 'Continue';

  @override
  String get receiptDraftReanalyze => 'Analyze again';

  @override
  String get receiptDraftDiscard => 'Discard';

  @override
  String get receiptDraftDiscardTitle => 'Discard receipt?';

  @override
  String get receiptDraftDiscardMessage =>
      'We delete the receipt and its photos from this phone.';

  @override
  String receiptDraftDiscardSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'We already put $_temp0 into your stock. Should they stay there?';
  }

  @override
  String get receiptDraftKeepSaved => 'Keep';

  @override
  String get receiptDraftRemoveSaved => 'Remove';

  @override
  String get receiptDraftDiscardFailed => 'We could not discard the receipt.';

  @override
  String get receiptSaveFailed =>
      'We could not save the receipt. Your changes are kept.';

  @override
  String get receiptDraftsLoadFailed =>
      'We could not load your unfinished receipts.';

  @override
  String get receiptReviewResolveOpenItems =>
      'Please confirm or ignore all open items.';

  @override
  String receiptDraftAnalyzing(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH:mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Receipt from $dateString, $timeString is being analyzed…';
  }

  @override
  String get receiptAnalysisDone => 'Analysis finished';

  @override
  String get receiptAnalysisFailed => 'Analysis failed';

  @override
  String get receiptAnalysisOpen => 'Open receipt';

  @override
  String get receiptAnalysisLater => 'Later';

  @override
  String get recoveryKeyTitle => 'Recovery key';

  @override
  String get recoveryKeyExplanation =>
      'Your diary, weight, and body data are encrypted before they leave this phone. A new phone with the same Google or Apple account usually gets the key automatically. You need this recovery key only when you switch between Android and iPhone or lose your phone. Nobody can recover it for you, not even us.';

  @override
  String get recoveryKeySaveToPasswordManagerAction =>
      'Save in password manager';

  @override
  String get recoveryKeySaved => 'Recovery key saved';

  @override
  String get recoveryKeySaveFailed => 'Could not save the recovery key.';

  @override
  String get recoveryKeyNotSavedHint => 'Not saved yet';

  @override
  String get recoveryKeyCopyTooltip => 'Copy recovery key';

  @override
  String get recoveryKeyCopied => 'Recovery key copied';

  @override
  String get recoveryKeyConfirmAction => 'I saved it';

  @override
  String get recoveryKeyConfirmFailed => 'Could not save your confirmation.';

  @override
  String get recoveryKeyUnavailable =>
      'Guests have no recovery key. Link an account to get one.';

  @override
  String get dataKeyRestoreTitle => 'Restore your data';

  @override
  String get dataKeyRestoreExplanation =>
      'Your data is encrypted. Enter the recovery key that you saved when you created your account.';

  @override
  String get dataKeyRestoreAction => 'Restore';

  @override
  String get dataKeyRestoreInvalid => 'This recovery key is not correct.';

  @override
  String get dataKeyRestoreFailed => 'Could not restore your data.';

  @override
  String get dataKeyStartFreshAction => 'Start fresh without old data';

  @override
  String get dataKeyStartFreshDialogTitle => 'Delete old data?';

  @override
  String get dataKeyStartFreshDialogMessage =>
      'Without the recovery key, your diary, weight, and goals cannot be read. They will be deleted. Your pantry is deleted too, unless other members share your household: then a member can unlock it for you again.';

  @override
  String get dataKeyStartFreshConfirmAction => 'Delete and start fresh';

  @override
  String get dataKeyStartFreshFailed => 'Could not start fresh.';

  @override
  String get dataKeyLoadFailed =>
      'Could not load your data key. Check your connection.';

  @override
  String get dataKeyRetryAction => 'Try again';

  @override
  String get calorieGoalLoadFailed =>
      'Could not load your goal. Check your connection.';

  @override
  String get calorieGoalLoadRetryAction => 'Try again';

  @override
  String get calorieGoalLoadFailedSignOutAction => 'Sign out';

  @override
  String get calorieGoalLoadFailedSignOutFailed =>
      'Could not sign out. Check your connection.';

  @override
  String get dataKeyPickFromPasswordManagerAction =>
      'Paste from password manager';

  @override
  String get dataKeyPickFailed => 'Could not open the password manager.';

  @override
  String get foodEstimateHeadline => 'What are you eating?';

  @override
  String get foodEstimateHint => 'Photo, text, or both. One is enough.';

  @override
  String get foodEstimateDescriptionHint =>
      'e.g. no onions, extra sauce, large plate';

  @override
  String get foodEstimateChipLargePortion => 'large portion';

  @override
  String get foodEstimateChipRestaurant => 'restaurant';

  @override
  String get foodEstimateChipHomemade => 'homemade';

  @override
  String get foodEstimateChipHalfEaten => 'half eaten';

  @override
  String get foodEstimateAnalyze => 'Analyze';

  @override
  String get foodEstimateAnalyzing => 'Analyzing …';

  @override
  String get foodEstimateNotFood => 'The photos show no food.';

  @override
  String get foodEstimateUnclear =>
      'The food cannot be recognized. Take a brighter photo or describe it.';

  @override
  String get foodEstimateFailed =>
      'The estimate did not work. Please try again.';

  @override
  String get foodEstimateOverline => 'AI estimate';

  @override
  String get foodEstimateReanalyze => 'Analyze again';

  @override
  String get foodEstimateAddToStock => 'Add to stock';

  @override
  String get foodEstimateApply => 'Apply';

  @override
  String get foodEstimateLevelLean => 'lean';

  @override
  String get foodEstimateLevelNormal => 'normal';

  @override
  String get foodEstimateLevelRich => 'rich';

  @override
  String get foodEstimateTakePhoto => 'Take a photo';

  @override
  String get foodEstimateTakePhotoHint => 'Plate, package or menu';

  @override
  String get foodEstimateFromGallery => 'or pick from gallery';

  @override
  String get foodEstimateAnotherPhoto => 'One more';

  @override
  String get foodEstimatePhotoNotSaved =>
      'The photo could not be saved. The food is saved without an image.';

  @override
  String get foodEstimateDiscardQuestion => 'Discard the AI search?';

  @override
  String get foodEstimateDiscardConsequence =>
      'We do not save your photos and your description.';

  @override
  String foodEstimateRemovePhoto(int index) {
    return 'Remove photo $index';
  }

  @override
  String get homeMenuClose => 'Close menu';

  @override
  String get homeMenuSectionYou => 'You';

  @override
  String get homeMenuSectionKitchen => 'Kitchen';

  @override
  String get homeMenuSectionApp => 'App';

  @override
  String get homeMenuLinkAccount => 'Link account';

  @override
  String get homeMenuGuest => 'Guest mode';

  @override
  String get appName => 'YAMT';

  @override
  String get profileNoValue => '–';

  @override
  String profileWeightChartDays(int days) {
    return '$days days';
  }

  @override
  String get profileWeightMeasuredLabel => 'Measured';

  @override
  String profileWeighInDay(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get profileWeightStartLabel => 'Start';

  @override
  String get profileWeightStartNote => 'at goal start';

  @override
  String get profileWeightTrendLabel => 'Trend';

  @override
  String get profileWeightPerWeek => 'per week';

  @override
  String get profileBodySection => 'Body';

  @override
  String get profileTrainingLabel => 'Training';

  @override
  String get profileTrainingNone => 'None';

  @override
  String profileTrainingOffset(String kcal) {
    return '$kcal kcal per session';
  }

  @override
  String get profileMacroWeightLabel => 'Macro weight';

  @override
  String profileMacroWeightSince(String date) {
    return 'since $date';
  }

  @override
  String get profileTdeeLabel => 'Expenditure';

  @override
  String get profileTdeeLearned => 'learned';

  @override
  String get profileTdeeEstimated => 'estimated';

  @override
  String progressGoalLose(String weight) {
    return 'Lose weight to $weight kg';
  }

  @override
  String progressGoalGain(String weight) {
    return 'Gain weight to $weight kg';
  }

  @override
  String get progressGoalMaintain => 'Maintain weight';

  @override
  String get profileHeightTitle => 'Height';

  @override
  String get profileBirthDateTitle => 'Birthday';

  @override
  String get profileSexTitle => 'Sex';

  @override
  String get profileStartWeightTitle => 'Start weight';

  @override
  String get profileWeightSection => 'Weight';

  @override
  String get profileUnitCm => 'cm';

  @override
  String get profileUnitKg => 'kg';

  @override
  String profileHeightRange(String min, String max) {
    return 'Between $min and $max cm';
  }

  @override
  String profileStartWeightRange(String min, String max) {
    return 'Between $min and $max kg';
  }

  @override
  String get profileEditCancel => 'Cancel';

  @override
  String get profileEditApply => 'Apply';

  @override
  String get profileEditSaveFailed => 'Could not save the change.';

  @override
  String get profileEditEffectToday => 'What changes from today';

  @override
  String profileEditEffectFromGoalStart(String date) {
    return 'What changes from the goal start on $date';
  }

  @override
  String get profileEditKcalLabel => 'Calorie goal';

  @override
  String profileEditKcalStays(String kcal) {
    return 'stays $kcal kcal';
  }

  @override
  String profileEditKcalChange(String before, String after) {
    return '$before → $after kcal';
  }

  @override
  String profileEditGramsChange(String before, String after) {
    return '$before → $after g';
  }

  @override
  String get profileEditMacrosLabel => 'Macros';

  @override
  String get profileEditMacrosStay => 'stay the same';

  @override
  String get profileEditNoteLearned =>
      'Your expenditure is learned. So only the macro split changes.';

  @override
  String get profileEditNoteManual =>
      'You set your calorie goal by hand. So only the macro split changes.';

  @override
  String get profileEditNoteCorrection =>
      'No expenditure is learned yet. So the app works out your calorie goal again from the goal start.';

  @override
  String get profileEditNoteNoGoal =>
      'You have no goal right now. The change counts from your next goal.';

  @override
  String profileTrainingRunRange(String start, String end) {
    return 'Run $start – $end';
  }

  @override
  String profileTrainingRunNote(String date) {
    return 'this run until $date';
  }

  @override
  String get profileTrainingEffectTitle => 'What changes in this run';

  @override
  String profileTrainingBecomesTraining(String date) {
    return '$date becomes a training day';
  }

  @override
  String profileTrainingBecomesRest(String date) {
    return '$date becomes a normal day';
  }

  @override
  String get profileTrainingRunSum => 'Run total';

  @override
  String get profileTrainingNote =>
      'Counts for this run only, like a day type in the diary. The run total stays. With evening out turned on, we spread over the days left how far past days ran over or under.';

  @override
  String get profileTrainingPauseDay => 'Pause day';

  @override
  String profileTrainingOtherRestDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other normal days',
      one: 'Other normal day',
    );
    return '$_temp0';
  }

  @override
  String profileTrainingOtherTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other training days',
      one: 'Other training day',
    );
    return '$_temp0';
  }

  @override
  String get caloriesGoalBodyStepTitle => 'Your body data';

  @override
  String get caloriesGoalBodyEditInProfile => 'Edit in profile';

  @override
  String caloriesGoalBodyHeightValue(String height) {
    return '$height cm';
  }

  @override
  String caloriesGoalBodyAgeValue(int age) {
    return '$age years';
  }

  @override
  String caloriesGoalBodyAgeWithBirthday(int age, String birthday) {
    return '$age years · $birthday';
  }

  @override
  String get homeActionEat => 'Eat';

  @override
  String get inventoryAddBarcodeDescription =>
      'Scan a package and put it into stock';

  @override
  String get diaryQuickEatBarcodeDescription =>
      'Scan a package and log what you ate';

  @override
  String get diaryQuickEatInventoryDescription =>
      'Eat something from your stock';

  @override
  String get diaryQuickEatQuickEntryDescription =>
      'Enter calories and macros by hand';

  @override
  String get diaryQuickEatAiDescription =>
      'Describe a meal, the AI estimates it';

  @override
  String get diaryQuickEatSearchDescription => 'Find a food by name or brand';

  @override
  String diaryCheckInRunKicker(int run, String range) {
    return 'Run $run · $range';
  }

  @override
  String diaryCheckInRangeKicker(String range) {
    return '$range';
  }

  @override
  String get diaryCheckInReviewTitle => 'Week done';

  @override
  String get diaryCheckInBlockedTitle => 'Check-in needs data';

  @override
  String diaryCheckInGoalSince(String weight, String date) {
    return 'Goal $weight kg · since $date';
  }

  @override
  String diaryCheckInSince(String date) {
    return 'Since $date';
  }

  @override
  String get diaryCheckInTrendFact => 'Trend';

  @override
  String diaryCheckInTrendChange(String change) {
    return '$change kg since start';
  }

  @override
  String get diaryCheckInEatenFact => 'Eaten';

  @override
  String get diaryCheckInPerDay => 'kcal / day';

  @override
  String get diaryCheckInTrainingFact => 'Training';

  @override
  String get diaryCheckInTrainingDaysCaption => 'days in the run';

  @override
  String get diaryCheckInWeightChart => 'Weight';

  @override
  String get diaryCheckInTrend => 'Trend';

  @override
  String get diaryCheckInTdeeChart => 'Expenditure (TDEE) per run';

  @override
  String get diaryCheckInMeasuredTdee => 'Measured TDEE';

  @override
  String diaryCheckInMeasuredTdeeDetail(String kcal) {
    return 'TDEE $kcal from this run';
  }

  @override
  String get diaryCheckInGoalKcalCaption => 'kcal goal';

  @override
  String get diaryCheckInChangeGoal => 'Change goal';

  @override
  String get diaryCheckInChangeGoalDetail => 'Set a new goal weight or pace';

  @override
  String get diaryCheckInNext => 'Next';

  @override
  String get diaryCheckInBack => 'Back';

  @override
  String get diaryCheckInTrainingTitle => 'When do you train?';

  @override
  String get diaryCheckInTrainingSubtitle => 'Tap the days you train';

  @override
  String get diaryCheckInSessions => 'Sessions';

  @override
  String get diaryCheckInSameAsLastRun => 'Like last run';

  @override
  String get diaryCheckInNoSession => 'No session';

  @override
  String get diaryCheckInAverageGoal => 'Daily goal on average';

  @override
  String get diaryCheckInMeasuredSource => 'measured';

  @override
  String get diaryCheckInPreviousSource => 'previous';

  @override
  String diaryCheckInGoalChange(String change) {
    return '$change to last week';
  }

  @override
  String diaryCheckInDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get diaryCheckInMacros => 'Macros';

  @override
  String get diaryCheckInMacrosPrevious => 'before';

  @override
  String get diaryCheckInMacrosNew => 'new';

  @override
  String diaryCheckInGramsValue(int grams) {
    return '$grams g';
  }

  @override
  String diaryCheckInMacroWeightDetail(String weight) {
    return 'Protein and fat count against $weight kg.';
  }

  @override
  String get diaryCheckInStartWeek => 'Start the week';

  @override
  String get diaryCheckInGoalReachedKicker => 'Goal reached';

  @override
  String diaryCheckInGoalReachedBody(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    return 'You reached your goal weight in $_temp0.';
  }

  @override
  String get diaryCheckInStartFact => 'Start';

  @override
  String get diaryCheckInTodayFact => 'Now';

  @override
  String get diaryCheckInDoneFact => 'Done';

  @override
  String diaryCheckInPerWeek(String change) {
    return '$change kg / week';
  }

  @override
  String get diaryCheckInStartNewGoal => 'Start a new goal';

  @override
  String get diaryCheckInClose => 'Close';

  @override
  String get diaryCheckInLoadFailed => 'Could not load the check-in.';

  @override
  String get diaryHoloPreviewAction => 'Preview holo budget card';

  @override
  String get diaryCheckInPreviewAction => 'Preview weekly check-in';

  @override
  String get diaryCheckInGoalReachedPreviewAction => 'Preview goal reached';

  @override
  String diaryCheckInPreviewResult(String action, int days) {
    return 'Preview: $action, $days training days, nothing saved';
  }

  @override
  String get diaryCheckInMissingDataPreviewAction => 'Preview missing data';

  @override
  String get homeMenuDebugSection => 'Debug';

  @override
  String get diaryCheckInFixedDaysHint =>
      'Past days and pause days keep their type.';

  @override
  String cookbookOpenMealRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows open',
      one: '1 row open',
    );
    return 'In stock · $_temp0';
  }

  @override
  String get cookbookContinueAction => 'Continue';

  @override
  String cookbookInPotOpenRows(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows open',
      one: '1 row open',
    );
    return 'In the pot since $time · $_temp0';
  }

  @override
  String get cookbookNewTemplateTitle => 'New template';

  @override
  String get cookbookRecipesEmpty =>
      'No recipes yet. Take a photo of one, paste it, type it, or use a link.';

  @override
  String get cookbookRecipePlanAction => 'Plan';

  @override
  String get cookbookRecipeMoreTooltip => 'More';

  @override
  String get cookbookPinFailed =>
      'Could not save the favourite. Please try again.';

  @override
  String get cookbookAllRecipesTitle => 'All recipes';

  @override
  String get cookbookSwitchFavorites => 'Favorites';

  @override
  String get cookbookSwitchTemplates => 'Templates';

  @override
  String get cookbookFavoriteLabel => 'Favorite';

  @override
  String get cookbookEmptyLastCookedLine => 'We show what you cook here.';

  @override
  String get cookbookEmptyFavoritesLine =>
      'Tap the heart on a recipe and we show it here.';

  @override
  String get cookbookSortLastCooked => 'Last cooked';

  @override
  String get cookbookSortNewestFirst => 'Newest first';

  @override
  String get cookbookSortAlphabetical => 'A–Z';

  @override
  String get cookbookSortFewestKcal => 'Fewest kcal first';

  @override
  String get cookbookLoadFailed => 'Could not load the cookbook.';

  @override
  String get cookbookRemoveAction => 'Remove';

  @override
  String get cookbookEntryMenuHint => 'Show actions';

  @override
  String cookbookRemovedMessage(String name) {
    return '$name removed';
  }

  @override
  String cookbookRemoveQuestion(String name) {
    return 'Remove $name?';
  }

  @override
  String get cookbookRemoveRecipeConsequence =>
      'We delete the recipe from the cookbook.';

  @override
  String get cookbookRemoveTemplateConsequence =>
      'We delete the template from the cookbook.';

  @override
  String cookbookRemoveFailed(String name) {
    return 'Could not remove $name.';
  }

  @override
  String get homeActionWeigh => 'Weigh in';

  @override
  String get homeActionProgress => 'Log';

  @override
  String get cookbookFreeCookingAction => 'Cook freely';

  @override
  String recipeIngredientsPortions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'for $count servings',
      one: 'for 1 serving',
    );
    return '$_temp0';
  }

  @override
  String get cookingIngredientsTitle => 'Ingredients';

  @override
  String cookingAmountWithUnit(int amount, String unit) {
    return '$amount $unit';
  }

  @override
  String cookingPieces(int count) {
    return '$count pcs';
  }

  @override
  String get cookingTypeAction => 'Type';

  @override
  String get cookingTypeHint => 'e.g. 200 g rice';

  @override
  String get cookingAddAction => 'Add';

  @override
  String get cookingCookAction => 'Cook';

  @override
  String get cookingSaveFailed => 'Could not save the meal.';

  @override
  String get cookingDiscardTitle => 'Discard the meal?';

  @override
  String get cookingDiscardAction => 'Discard';

  @override
  String get cookingVoiceUnavailable =>
      'Voice input does not work on this device.';

  @override
  String get cookingVoicePermissionDenied =>
      'Allow the microphone to say ingredients.';

  @override
  String get cookingVoiceFailed => 'Voice input could not start.';

  @override
  String get preparedMealFillTitle => 'Fill row';

  @override
  String get preparedMealFillStockMatch => 'Found in stock';

  @override
  String get preparedMealFillTake => 'Use';

  @override
  String get preparedMealFillStock => 'Stock';

  @override
  String get preparedMealFillStockDescription => 'Pick another food';

  @override
  String get preparedMealFillSearch => 'Search';

  @override
  String get preparedMealFillSearchDescription =>
      'Find a product in the catalog';

  @override
  String get preparedMealFillBarcode => 'Barcode';

  @override
  String get preparedMealFillBarcodeDescription => 'Scan the package';

  @override
  String get preparedMealFillAi => 'AI';

  @override
  String get preparedMealFillAiDescription => 'Estimate from a photo or text';

  @override
  String get preparedMealFillShoppingList => 'Add to shopping list';

  @override
  String get preparedMealFillShoppingListFailed =>
      'Could not put the row on the shopping list.';

  @override
  String get preparedMealFillShoppingListDescription =>
      'The row stays as it is';

  @override
  String get preparedMealFillIgnore => 'Ignore row';

  @override
  String preparedMealFillStockLeft(String amount) {
    return '$amount left';
  }

  @override
  String get keyboardDoneAction => 'Done';

  @override
  String get cookedKicker => 'Cooked';

  @override
  String cookedOpenRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows open',
      one: '1 row open',
    );
    return '$_temp0';
  }

  @override
  String get cookedFillRows => 'Fill';

  @override
  String get cookedPotTitle => 'Split';

  @override
  String get cookedPortions => 'Portions';

  @override
  String get cookedPortionsLess => 'One portion less';

  @override
  String get cookedPortionsMore => 'One portion more';

  @override
  String get cookedUtensil => 'Container';

  @override
  String get cookedPickUtensil => 'Pick';

  @override
  String cookedUtensilOption(String name, int grams) {
    return '$name · $grams g';
  }

  @override
  String cookedUtensilWeight(int grams) {
    return '$grams g';
  }

  @override
  String get cookedGrossWeight => 'On the scale';

  @override
  String get cookedWeighTip => 'Tip: weigh once the food has cooled.';

  @override
  String cookedNetWeight(int grams) {
    return '$grams g food';
  }

  @override
  String get cookedTooLight => 'Not heavier than the empty container';

  @override
  String cookedPerPortionWeighed(int grams, int kcal) {
    return 'Portion $grams g · $kcal kcal';
  }

  @override
  String cookedPerPortion(int kcal) {
    return '$kcal kcal per portion';
  }

  @override
  String get cookedPieces => 'Pieces';

  @override
  String get cookedPiecesLess => 'One piece less';

  @override
  String get cookedPiecesMore => 'One piece more';

  @override
  String cookedPiecesHint(int count) {
    return 'Pieces need no weight. Each piece is 1/$count of the nutrients.';
  }

  @override
  String cookedPerPiece(int kcal) {
    return '$kcal kcal per piece';
  }

  @override
  String inventoryRowMealFromRecipePieces(String left, int total) {
    return 'From recipe · $left of $total pieces';
  }

  @override
  String inventoryEatSheetPiecesHeader(num count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount pieces',
      one: '$amount piece',
    );
    return '$_temp0';
  }

  @override
  String preparedMealPiecesRemaining(String remaining, int total) {
    return '$remaining/$total pieces';
  }

  @override
  String get cookedCombinedKicker => 'Combined';

  @override
  String get cookedWeight => 'Weight';

  @override
  String cookedIngredientsWeight(int grams) {
    return '$grams g from the ingredients';
  }

  @override
  String get cookedWeighInstead => 'Weight wrong? Weigh with a container';

  @override
  String get cookedDiscardBody => 'The ingredients go back to the stock.';

  @override
  String get cookedDiscardFailed =>
      'Could not discard the meal. Its foods are not back in the stock yet.';

  @override
  String get cookedSave => 'To stock';

  @override
  String get cookedNeedsUtensil => 'Pick the container first';

  @override
  String cookedSaved(String name) {
    return '$name is in stock';
  }

  @override
  String get cookedToCookbook => 'Add to cookbook';

  @override
  String get cookedToCookbookNote => 'Today’s ingredients and amounts';

  @override
  String cookedSavedWithCookbook(String name) {
    return '$name is in stock and in the cookbook';
  }

  @override
  String get cookedCookbookFailed =>
      'The meal is in stock, but could not be added to the cookbook.';

  @override
  String recipeOriginalPortions(int count) {
    return 'Original for $count';
  }

  @override
  String recipeVersionDiffSwap(String food, String originalFood) {
    return '$food instead of $originalFood';
  }

  @override
  String recipeVersionDiffSwapAmount(
    String amount,
    String food,
    String originalAmount,
    String originalFood,
  ) {
    return '$amount $food instead of $originalAmount $originalFood';
  }

  @override
  String recipeVersionDiffSwapNewAmount(
    String amount,
    String food,
    String originalFood,
  ) {
    return '$amount $food instead of $originalFood';
  }

  @override
  String recipeVersionDiffSwapOriginalAmount(
    String food,
    String originalAmount,
    String originalFood,
  ) {
    return '$food instead of $originalAmount $originalFood';
  }

  @override
  String recipeVersionDiffAmount(
    String food,
    String amount,
    String originalAmount,
    String unit,
  ) {
    return '$food $amount instead of $originalAmount $unit';
  }

  @override
  String recipeVersionDiffAmountFull(
    String food,
    String amount,
    String originalAmount,
  ) {
    return '$food $amount instead of $originalAmount';
  }

  @override
  String recipeVersionDiffWithout(String food) {
    return 'without $food';
  }

  @override
  String recipeVersionDiffAdded(String food) {
    return '+ $food';
  }

  @override
  String recipeVersionDiffFor(int count) {
    return 'For $count';
  }

  @override
  String get recipeVersionDiffStepsChanged => 'Steps changed';

  @override
  String get recipeVersionDiffSameAsOriginal => 'Same as the original';

  @override
  String get recipeVersionOriginal => 'Original';

  @override
  String get recipeVersionTitle => 'Version';

  @override
  String recipeVersionLastTime(String date) {
    return 'Like last time · $date';
  }

  @override
  String get recipeVersionDelete => 'Delete version';

  @override
  String recipeVersionLastTimeOmitted(String food) {
    return '$food (left out last time)';
  }

  @override
  String get recipeVersionLastTimeName => 'Like last time';

  @override
  String recipeVersionOriginalAmount(String amount) {
    return 'Original: $amount';
  }

  @override
  String recipeVersionKeepAmountQuestion(String amount, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: '$portions portions',
      one: '1 portion',
    );
    return 'Last time $amount for $_temp0. Keep it?';
  }

  @override
  String recipeVersionKeepAmount(String amount) {
    return 'Keep $amount';
  }

  @override
  String get recipeVersionNameLabel => 'Name of the version';

  @override
  String recipeVersionNameDefault(int number) {
    return 'Version $number';
  }

  @override
  String get recipeVersionNameTaken => 'A version already has this name.';

  @override
  String get recipeVersionSaveTitle => 'Save version';

  @override
  String get recipeVersionSaveAsNew => 'As new version';

  @override
  String get recipeVersionKeepAsVersion => 'Keep as version';

  @override
  String recipeVersionSaveChanges(String name) {
    return 'Change “$name”';
  }

  @override
  String recipeVersionSaved(String name) {
    return '“$name” saved. The original stays.';
  }

  @override
  String recipeVersionChangedSaved(String name) {
    return '“$name” saved';
  }

  @override
  String get recipeVersionOriginalStays => 'The original stays as it is.';

  @override
  String get recipeVersionSaveFailed => 'We could not save the version.';

  @override
  String recipeVersionDeleteQuestion(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get recipeVersionDeleteConsequence =>
      'We delete this version. The original stays.';

  @override
  String recipeVersionDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get recipeCookingEditTitle => 'Change for this cooking';

  @override
  String get recipeCookingEditSave => 'Apply to this cooking';

  @override
  String get recipeCookingEditNote =>
      'The original stays as it is. After cooking you can keep this as a version.';

  @override
  String recipeChangedForCooking(String changes) {
    return 'Changed for this cooking: $changes';
  }

  @override
  String recipePortionsHint(int count, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Amounts in the text are for $count portions. You\'re cooking $portions.',
      one: 'Amounts in the text are for 1 portion. You\'re cooking $portions.',
    );
    return '$_temp0';
  }

  @override
  String get recipeRowReady => 'ready';

  @override
  String recipeRowSwapped(String food) {
    return 'instead of $food';
  }

  @override
  String recipeRowInRecipe(String amount) {
    return 'In the recipe $amount';
  }

  @override
  String recipeVersionGone(String name) {
    return '“$name” no longer exists.';
  }

  @override
  String get recipeStepsTitle => 'Preparation';

  @override
  String get recipeNotFound => 'This recipe is gone.';

  @override
  String get recipeLoadFailed => 'Could not load the recipe or the stock.';

  @override
  String get recipeAssignmentNoAnswer =>
      'We couldn\'t sort the ingredients right now. We\'ll do it later.';

  @override
  String get cookedDoneElsewhere =>
      'This meal is already cooked and in your stock.';

  @override
  String get cookedLoadFailed => 'Could not load the meal.';

  @override
  String get preparedMealGone => 'Meal is no longer in stock';

  @override
  String cookbookInPotSince(String time) {
    return 'In the pot since $time';
  }

  @override
  String get cookbookRunningTitle => 'In progress';

  @override
  String get cookbookRunFreeName => 'Free cooking';

  @override
  String get cookbookRunStatusPots => 'Choose utensils';

  @override
  String cookbookRunStatusPausedShopping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paused until shopped · $count to buy',
      one: 'Paused until shopped · 1 to buy',
      zero: 'Paused until shopped',
    );
    return '$_temp0';
  }

  @override
  String get cookbookRunStatusCook => 'Cooking';

  @override
  String cookbookRunStatusCookTimer(String time) {
    return 'Cooking · timer until $time';
  }

  @override
  String cookbookRunStatusCookStep(int step) {
    return 'Cooking · step $step';
  }

  @override
  String get cookbookRunStatusPortion => 'Portioning';

  @override
  String cookbookRunStartedBy(String who, String since) {
    return '$who · since $since';
  }

  @override
  String get cookbookRunStartedByYou => 'you';

  @override
  String get cookbookRunStartedBySomeone => 'Someone';

  @override
  String get appUpdateRequiredTitle => 'Update yamt';

  @override
  String get appUpdateRequiredBody =>
      'This version of yamt is too old for your data. Update the app to go on.';

  @override
  String get appUpdateAction => 'Update';

  @override
  String appUpdateAvailable(String version) {
    return 'yamt $version is available';
  }

  @override
  String get appUpdateStoreOpenFailed => 'The store could not be opened.';

  @override
  String whatsNewNotice(String version, String point) {
    return 'New in $version: $point';
  }

  @override
  String get whatsNewShowAll => 'See all';

  @override
  String whatsNewTitle(String version) {
    return 'New in $version';
  }

  @override
  String get whatsNewAdded => 'New';

  @override
  String get whatsNewImproved => 'Improved';

  @override
  String get whatsNewFixed => 'Fixed';

  @override
  String whatsNewPoint(String point) {
    return '• $point';
  }

  @override
  String get connectivityOfflineBanner => 'Offline – no connection';

  @override
  String get connectivityBackOnline => 'Back online';

  @override
  String get progressPhotoCaptureTitle => 'Add photo';

  @override
  String get progressPhotoPoseLabel => 'Pose';

  @override
  String get progressPhotoPoseFront => 'Front';

  @override
  String get progressPhotoPoseSide => 'Side';

  @override
  String get progressPhotoPoseBack => 'Back';

  @override
  String get progressPhotoDayLabel => 'Day';

  @override
  String get progressPhotoWeightLabel => 'Weight in kg (optional)';

  @override
  String get progressPhotoWeightHelper => 'Leave empty: weight of the day';

  @override
  String progressPhotoWeightInvalid(String min, String max) {
    return 'Enter a weight between $min and $max kg.';
  }

  @override
  String get progressPhotoReplaceHint =>
      'This day and pose already have a photo. A new one replaces it.';

  @override
  String get progressPhotoSaveFailed => 'Could not save the photo.';

  @override
  String get progressPhotoFromGallery => 'From gallery';

  @override
  String get progressPhotoCamera => 'Camera';

  @override
  String get progressPhotoPrivacy => 'Encrypted. Only you see your photos.';

  @override
  String get progressPhotoSaved => 'Photo saved';

  @override
  String progressPhotoCaption(String day, String kg) {
    return '$day · $kg kg';
  }

  @override
  String get progressPhotosLoadFailed => 'The photos could not be loaded.';

  @override
  String get progressPhotoLoadFailed => 'The photo could not be loaded.';

  @override
  String get progressPhotoLabel => 'Progress photo';

  @override
  String get progressActionWeighDescription => 'Enter today\'s weight';

  @override
  String get progressActionPhoto => 'Photo';

  @override
  String get progressActionPhotoDescription =>
      'Take a progress photo or pick one from the gallery';

  @override
  String get diaryCheckInPhotoTitle => 'Your way so far';

  @override
  String get diaryCheckInPhotoSubtitle => 'Same pose and light as last time.';

  @override
  String get diaryCheckInPhotoFirst => 'First';

  @override
  String get diaryCheckInPhotoMiddle => 'Middle';

  @override
  String get diaryCheckInPhotoNew => 'New';

  @override
  String get diaryCheckInPhotoAdd => 'Photo';

  @override
  String get progressPhotosEmpty =>
      'No photos yet. Add one, or take it at the next check-in.';

  @override
  String get progressPhotosEmptyPastGoal => 'No photos from this goal.';

  @override
  String get progressPhotoEmptyHint => 'No photo';

  @override
  String get progressPhotosAdd => 'Add photo';

  @override
  String get progressPhotosAll => 'All photos';

  @override
  String get progressPhotosCompare => 'Compare';

  @override
  String get progressPhotosBefore => 'Before';

  @override
  String get progressPhotosAfter => 'After';

  @override
  String get progressPhotosTitle => 'Photos';

  @override
  String progressPhotosGoalGroup(int number, String date) {
    return 'Goal $number · since $date';
  }

  @override
  String get progressPhotosBeforeGoals => 'Before the first goal';

  @override
  String progressPhotosWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'in $weeks weeks',
      one: 'in 1 week',
      zero: 'in less than 1 week',
    );
    return '$_temp0';
  }

  @override
  String get progressPhotoDeleteTitle => 'Delete photo?';

  @override
  String get progressPhotoDeleteBody => 'The photo is deleted for good.';

  @override
  String get progressPhotoDelete => 'Delete';

  @override
  String get progressPhotoDeleteFailed => 'Could not delete the photo.';

  @override
  String get progressPhotoReplace => 'Replace';

  @override
  String get progressPhotoMove => 'Move';

  @override
  String get progressPhotoOpen => 'Open photo';

  @override
  String get progressPhotoMoveTitle => 'Move photo';

  @override
  String get progressPhotoMoveReplaceTitle => 'Replace photo?';

  @override
  String get progressPhotoMoveReplaceBody =>
      'There is already a photo of this pose on this day. It will be deleted.';

  @override
  String get progressPhotoMoveFailed => 'Could not move the photo.';

  @override
  String get progressPhotoMissing => 'This photo no longer exists.';

  @override
  String progressPhotoViewerCaption(String pose, String caption) {
    return '$pose · $caption';
  }

  @override
  String get progressPhotoCompareTitle => 'Compare';

  @override
  String get progressPhotoCompareSlider => 'Compare before and after';

  @override
  String get progressWeightsTitle => 'Weights';

  @override
  String get progressWeightsAll => 'All weights';

  @override
  String get progressWeightsRangeGoal => 'Goal';

  @override
  String get progressWeightsRangeFourWeeks => '4 weeks';

  @override
  String get progressWeightsRangeAll => 'All';

  @override
  String progressWeightsSinceGoal(String date) {
    return 'Since goal start $date';
  }

  @override
  String progressWeightsSince(String date) {
    return 'Since $date';
  }

  @override
  String progressWeightsTrend(String kg) {
    return 'Trend $kg kg';
  }

  @override
  String progressWeightsToTarget(String kg) {
    return '$kg kg to goal';
  }

  @override
  String progressWeightsTarget(String kg) {
    return 'Goal $kg kg';
  }

  @override
  String progressWeightsRun(int number, String date) {
    return 'Run $number · since $date';
  }

  @override
  String progressWeightsRunTrend(String trend, String change) {
    return 'Trend $trend kg · $change kg';
  }

  @override
  String get progressWeightsSourceManual => 'Manual';

  @override
  String get progressWeightsSourceScale => 'Scale';

  @override
  String get progressWeightsEmpty => 'No weights in this period yet.';

  @override
  String get progressWeightsHealthTitle => 'Take weights from your scale';

  @override
  String get progressWeightsHealthBody =>
      'Connect Health and the weights of your scale arrive on their own.';

  @override
  String get progressWeightsHealthConnect => 'Connect Health';

  @override
  String get progressWeightsHealthDismiss => 'Hide';

  @override
  String shoppingPlanNeedsDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients missing',
      one: '1 ingredient missing',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPlanNeedsDialogMessage => 'Put them on the shopping list?';

  @override
  String get shoppingPlanNeedsDialogSkip => 'Not now';

  @override
  String get shoppingPlanNeedsDialogAdd => 'Add to list';

  @override
  String get shoppingPlanNeedsDialogNeverAsk => 'Don\'t ask again';

  @override
  String get planShortageReminderChannelName => 'Missing ingredients';

  @override
  String planShortageReminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients missing for tomorrow',
      one: '1 ingredient missing for tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get planShortageReminderBody => 'Put them on the shopping list?';

  @override
  String get planShortageReminderCheckFailed =>
      'Could not check the missing ingredients.';

  @override
  String get planShortageReminderSettingsFailed =>
      'Could not open the notification settings.';

  @override
  String get planShortageReminderAllThere =>
      'Everything for the plan is there.';

  @override
  String get progressWeighingEditTitle => 'Edit weight';

  @override
  String get progressWeighingDayLabel => 'Day';

  @override
  String get progressWeighingTimeLabel => 'Time';

  @override
  String get progressWeighingDelete => 'Delete';

  @override
  String get progressWeighingIgnore => 'Ignore';

  @override
  String get progressWeighingCount => 'Count again';

  @override
  String get progressWeighingOpenHealth => 'Open in Health';

  @override
  String get progressWeighingOtherDevice =>
      'Saved to Health on another device. You can change it only there.';

  @override
  String get progressWeighingDeleteQuestion => 'Delete the weight?';

  @override
  String get progressWeighingDeleteConsequence => 'We delete this weight.';

  @override
  String get progressWeighingDiscardConsequence =>
      'The weight stays as it was.';

  @override
  String get progressWeighingDeleteFailed => 'Could not delete the weight.';

  @override
  String get progressWeighingIgnoreFailed => 'Could not change the weight.';

  @override
  String get progressWeighingOpenHealthFailed => 'Could not open Health.';

  @override
  String get progressWeighingHealthReadFailed => 'Could not read Health.';

  @override
  String get diaryBudgetKcalLeft => 'kcal left';

  @override
  String get diaryBudgetKcalLeftAfterPlan => 'kcal left after plan';

  @override
  String get diaryBudgetKcalOver => 'kcal over';

  @override
  String diaryBudgetOverValue(String kcal) {
    return '+$kcal';
  }

  @override
  String diaryBudgetPauseEaten(String kcal) {
    return '$kcal kcal eaten';
  }

  @override
  String diaryBudgetPausePlanned(String kcal) {
    return '+ $kcal planned';
  }

  @override
  String diaryBudgetMacroLeft(String grams) {
    return '$grams g';
  }

  @override
  String diaryBudgetMacroOver(String grams) {
    return '+$grams g';
  }

  @override
  String get diaryBudgetCarbsLabel => 'Carbs';

  @override
  String get diaryBudgetViewLeft => 'Left';

  @override
  String get diaryBudgetViewEaten => 'Eaten';

  @override
  String diaryBudgetKcalEatenOf(String target) {
    return 'kcal eaten\nof $target';
  }

  @override
  String diaryBudgetKcalWithPlanOf(String target) {
    return 'kcal with plan\nof $target';
  }

  @override
  String diaryBudgetKcalEatenOfTarget(String eaten, String target) {
    return '$eaten / $target kcal';
  }

  @override
  String diaryBudgetMacroEaten(String grams) {
    return '$grams g eaten';
  }

  @override
  String diaryBudgetMacroPlanned(String grams) {
    return '$grams planned';
  }

  @override
  String get diaryBudgetBufferRow => 'Buffer adjustment';

  @override
  String get diaryBudgetCarryoverRow => 'Evened out over the week';

  @override
  String get weekBalanceTitle => 'Weekly budget';

  @override
  String get weekBalanceOff => 'Off';

  @override
  String get weekBalanceOffHint => 'Every day stands on its own.';

  @override
  String get weekBalanceShow => 'Show only';

  @override
  String get weekBalanceShowHint =>
      'Shows the week. Your daily budget stays the same.';

  @override
  String get weekBalanceCarryover => 'Even out';

  @override
  String weekBalanceCarryoverHint(String kcal) {
    return 'Evens out the week, at most $kcal kcal per day.';
  }

  @override
  String get weekBalanceChangeLater => 'Change later: in the settings.';

  @override
  String get weekBalanceSaveFailed => 'Could not change the weekly budget.';

  @override
  String get diaryWeekCardMenuOpen => 'Open weekly budget';

  @override
  String get diaryWeekToday => 'Today';

  @override
  String get diaryWeekDayPause => 'Pause';

  @override
  String get diaryWeekDayEmpty => 'empty';

  @override
  String diaryWeekDayOver(String kcal) {
    return '+$kcal';
  }

  @override
  String diaryWeekDayUnder(String kcal) {
    return '−$kcal';
  }

  @override
  String get diaryBudgetPlannedCountedRow => 'Planned · counted';

  @override
  String get diaryBudgetOverRow => 'Over';

  @override
  String get diaryBudgetAllDays => 'All days';

  @override
  String get diaryBudgetWeekTitle => 'Day types in the run';

  @override
  String diaryBudgetRunEndedNotice(String date) {
    return 'Run ended · new run counts from $date';
  }

  @override
  String diaryBudgetWeekDaySemantics(String day, String type) {
    return '$day: $type, tap to change';
  }

  @override
  String diaryBudgetWeekPauseDaySemantics(String day, String type) {
    return '$day: $type, set with the pause button';
  }

  @override
  String diaryBudgetTrainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days',
      one: '1 training day',
    );
    return '$_temp0';
  }

  @override
  String diaryMealKcalOfTarget(String eaten, String target) {
    return '$eaten / $target kcal';
  }

  @override
  String get diaryMealSharesTitle => 'Parts of the day';

  @override
  String diaryMealSharesPart(String percent, String kcal) {
    return '$percent % · $kcal kcal';
  }

  @override
  String get diaryMealSharesResetQuestion => 'Reset the meals?';

  @override
  String get diaryMealSharesResetConsequence =>
      'We set the shares and times of all meals back to the standard.';

  @override
  String get diaryMealSharesReset => 'Reset';

  @override
  String diaryMealSharesPercent(String percent) {
    return '$percent %';
  }

  @override
  String diaryMealSharesBorder(String before, String after) {
    return 'Border between $before and $after';
  }

  @override
  String diaryMealSharesBorderValue(String before, String after) {
    return '$before % / $after %';
  }

  @override
  String get diaryMealSharesOff => 'Off';

  @override
  String get diaryMealTimesDayStart => 'Day starts';

  @override
  String diaryMealTimesFrom(String time) {
    return 'from $time';
  }

  @override
  String diaryMealTimesBy(String time) {
    return 'by $time';
  }

  @override
  String get diaryBudgetNowWord => 'now';

  @override
  String get diaryBudgetGoalWord => 'Goal';

  @override
  String get diaryBudgetMenuOpen => 'Open the daily budget menu';

  @override
  String get diaryBudgetMenuTitle => 'Daily budget';

  @override
  String get diaryBudgetMenuPace => 'Pace marker';

  @override
  String get diaryBudgetMenuPaceHint =>
      'Marks on today\'s kcal line where you should be by now and shows each meal\'s target';

  @override
  String get diaryBudgetMenuPaceOffNote =>
      'Off: the food list shows the list instead of the bars.';

  @override
  String get diaryBudgetMenuPaceNotice => 'Notify on free kcal';

  @override
  String get diaryBudgetMenuPaceNoticeHint =>
      'At the start of each part of the day, when you have kcal free';

  @override
  String get diaryBudgetMenuPaceNoticeBlocked =>
      'Notifications are off in the system settings';

  @override
  String get diaryBudgetMenuPaceNoticeDebug =>
      'Test notification in 5 s (debug)';

  @override
  String get diaryStepsLabel => 'steps';

  @override
  String get diaryStepsUnknown => '–';

  @override
  String get diaryStepsLoadFailed => 'Steps could not be read';

  @override
  String diaryStepsSemantics(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String diaryStepsValue(String count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: 'steps',
      one: 'step',
    );
    return '$count $_temp0';
  }

  @override
  String diaryStepsOfGoal(String steps, String goal) {
    return '$steps of $goal steps';
  }

  @override
  String diaryStepsGoalSemantics(int steps, int goal) {
    return '$steps of $goal steps';
  }

  @override
  String get diaryStepsMenuTitle => 'Steps';

  @override
  String get diaryStepsMenuGoal => 'Steps goal';

  @override
  String get diaryStepsMenuGoalNone => 'No goal';

  @override
  String get diaryStepsMenuPerDay => 'steps a day';

  @override
  String diaryStepsMenuLess(String steps) {
    return '$steps fewer';
  }

  @override
  String diaryStepsMenuMore(String steps) {
    return '$steps more';
  }

  @override
  String get diaryStepsMenuShow => 'Show in the diary';

  @override
  String get diaryStepsMenuGoalFailed => 'The steps goal could not be saved';

  @override
  String get diaryStepsMenuShowHint =>
      'Turn them on again in the settings under Health';

  @override
  String diaryStepsRaiseText(String steps) {
    return 'In your last 7-day run you met your steps goal on average. Do you take the challenge of $steps more steps a day?';
  }

  @override
  String get diaryStepsRaiseYes => 'Yes';

  @override
  String get diaryStepsRaiseNo => 'No';

  @override
  String get settingsStepsTitle => 'Steps in the diary';

  @override
  String get settingsStepsSubtitle => 'Below the daily budget';

  @override
  String get settingsStepsDenied =>
      'No access to your steps. Allow it in Health and try again.';

  @override
  String get settingsStepsFailed => 'Steps could not be changed';

  @override
  String get diaryPaceNoticeChannelName => 'Free kcal';

  @override
  String diaryPaceNoticeTitle(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Hey, you have $kcalString kcal free again';
  }

  @override
  String diaryPaceNoticeMacro(String macro) {
    String _temp0 = intl.Intl.selectLogic(macro, {
      'protein': 'protein',
      'carbs': 'carbs',
      'other': 'fat',
    });
    return 'Try to eat more $_temp0.';
  }

  @override
  String get dataExportTitle => 'Export';

  @override
  String get dataExportActionDescription =>
      'Share food, weight, and goals with an AI, an advisor, or yourself';

  @override
  String get settingsDataExportTitle => 'Export data';

  @override
  String get dataExportPurposeHeader => 'For whom';

  @override
  String get dataExportPurposeAi => 'My AI';

  @override
  String get dataExportPurposeAiDescription =>
      'Text with a question and explained fields · .txt';

  @override
  String get dataExportPurposeAdvisor => 'Nutrition advisor';

  @override
  String get dataExportPurposeAdvisorDescription =>
      'Report and table · .pdf + .xlsx';

  @override
  String get dataExportPurposeSelf => 'For me';

  @override
  String get dataExportPurposeSelfDescription => 'Report with charts · .pdf';

  @override
  String get dataExportRangeHeader => 'Period';

  @override
  String get dataExportRangeSevenDays => '7 days';

  @override
  String get dataExportRangeFourWeeks => '4 weeks';

  @override
  String get dataExportRangeThreeMonths => '3 months';

  @override
  String get dataExportRangeCustom => 'Custom …';

  @override
  String dataExportSummary(
    String from,
    String to,
    int days,
    int entries,
    int weighings,
  ) {
    return '$from – $to · days: $days · entries: $entries · weighings: $weighings';
  }

  @override
  String get dataExportPrivacyNote =>
      'The file is not encrypted. Whoever gets it sees your health data.';

  @override
  String get dataExportShare => 'Share';

  @override
  String get dataExportShareFailed => 'Could not create the export.';

  @override
  String get dataExportLoadFailed => 'Could not load the data.';

  @override
  String get dataExportReportTitle => 'Nutrition report';

  @override
  String dataExportReportPeriod(String from, String to, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$from – $to · $_temp0';
  }

  @override
  String get dataExportAiPrompt =>
      'I track my food with the app yamt. Below is my data for this period. Please rate my eating: what do I do well, what do I do wrong, and what should I change to reach my goal? Take training and pause days into account.';

  @override
  String get dataExportFieldsHeader => 'Fields';

  @override
  String get dataExportFieldsText =>
      '- kcal: kilocalories. P, C, F: protein, carbohydrates, fat in grams.\n- Goal: kcal and macro goal of the day. Training days have a higher kcal goal, rest days a lower one, so the week stays on target.\n- Pause day: a day without a goal, for example when ill or on holiday.\n- TDEE: estimated daily energy use, learned from weight and food, as in Progress. Training is already part of it; training days only move the day\'s goal.\n- Daily value: the TDEE that the smoothed food and the weight trend of the day imply, before the TDEE\'s daily cap; it swings a lot, and the TDEE follows it slowly.\n- Weight: weighing of the day; trend: smoothed weight.\n- Parts of the day: how the day\'s kcal goal splits over the meals.';

  @override
  String get dataExportGoalsHeader => 'Goals';

  @override
  String dataExportGoalLine(
    int number,
    String mode,
    String start,
    String end,
    String startWeight,
    String targetWeight,
    String speed,
    String kcal,
  ) {
    return 'Goal $number: $mode, $start – $end, start weight $startWeight kg, target weight $targetWeight kg, $speed kg per week, $kcal kcal per day before training and rest day cycling';
  }

  @override
  String get dataExportGoalRunning => 'running';

  @override
  String get dataExportNoGoal => 'No goal in this period.';

  @override
  String dataExportMealShares(String shares) {
    return 'Parts of the day: $shares';
  }

  @override
  String dataExportMealShare(String meal, int percent) {
    return '$meal $percent %';
  }

  @override
  String get dataExportOverviewHeader => 'Overview';

  @override
  String dataExportOverviewLine(
    String kcal,
    String protein,
    String carbs,
    String fat,
    String tdee,
    String dayValue,
  ) {
    return 'Average per logged day: $kcal kcal, protein $protein g, carbohydrates $carbs g, fat $fat g. TDEE $tdee kcal (as in Progress), average daily value $dayValue kcal (from smoothed food and the weight trend, not smoothed further).';
  }

  @override
  String dataExportWeightLine(String first, String last, String change) {
    return 'Weight: $first kg → $last kg ($change kg)';
  }

  @override
  String dataExportDayTypesLine(int training, int normal, int pause) {
    return 'Days: $training training, $normal normal, $pause pause';
  }

  @override
  String get dataExportDaysHeader => 'Days';

  @override
  String dataExportDayLine(
    String date,
    String type,
    String kcal,
    String goal,
    String protein,
    String proteinGoal,
    String carbs,
    String carbsGoal,
    String fat,
    String fatGoal,
  ) {
    return '$date · $type · $kcal / $goal kcal · P $protein/$proteinGoal g · C $carbs/$carbsGoal g · F $fat/$fatGoal g';
  }

  @override
  String dataExportDayWeight(String weight, String trend) {
    return 'Weight $weight kg, trend $trend kg';
  }

  @override
  String dataExportDayTdee(String tdee) {
    return 'TDEE $tdee kcal';
  }

  @override
  String dataExportDayTdeeDayValue(String dayValue) {
    return 'Daily value $dayValue kcal';
  }

  @override
  String get dataExportNoEntries => 'No entries';

  @override
  String dataExportMealLine(String meal, String kcal) {
    return '$meal · $kcal kcal';
  }

  @override
  String dataExportFoodLine(
    String name,
    String amount,
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return '$name · $amount · $kcal kcal · P $protein g · C $carbs g · F $fat g';
  }

  @override
  String get dataExportKpiEaten => 'Average eaten';

  @override
  String get dataExportKpiTdee => 'Average TDEE';

  @override
  String dataExportKpiTdeeDayValue(String dayValue) {
    return 'kcal · daily value avg $dayValue';
  }

  @override
  String get dataExportKpiWeight => 'Weight';

  @override
  String get dataExportKpiDays => 'Training / pause';

  @override
  String dataExportKpiGoal(String kcal) {
    return 'kcal · goal $kcal';
  }

  @override
  String get dataExportChartCombined => 'Food, weight, and TDEE together';

  @override
  String get dataExportChartWeight => 'Weight';

  @override
  String get dataExportChartTdee => 'TDEE';

  @override
  String get dataExportChartKcal => 'kcal eaten vs. goal';

  @override
  String get dataExportChartMacros => 'Macros on average vs. goal';

  @override
  String get dataExportLegendEaten => 'eaten';

  @override
  String get dataExportLegendGoal => 'goal';

  @override
  String get dataExportLegendWeight => 'weight';

  @override
  String get dataExportLegendTdee => 'TDEE';

  @override
  String get dataExportColumnDate => 'Date';

  @override
  String get dataExportColumnDayType => 'Day type';

  @override
  String get dataExportColumnGoal => 'Goal kcal';

  @override
  String get dataExportColumnKcal => 'kcal';

  @override
  String get dataExportColumnProtein => 'Protein g';

  @override
  String get dataExportColumnProteinGoal => 'Protein goal g';

  @override
  String get dataExportColumnCarbs => 'Carbs g';

  @override
  String get dataExportColumnCarbsGoal => 'Carbs goal g';

  @override
  String get dataExportColumnFat => 'Fat g';

  @override
  String get dataExportColumnFatGoal => 'Fat goal g';

  @override
  String get dataExportColumnWeight => 'Weight kg';

  @override
  String get dataExportColumnTrend => 'Trend kg';

  @override
  String get dataExportColumnTdee => 'TDEE kcal';

  @override
  String get dataExportColumnTdeeDayValue => 'TDEE daily value kcal';

  @override
  String get dataExportColumnMeal => 'Meal';

  @override
  String get dataExportColumnMealGoal => 'Part of the day kcal';

  @override
  String get dataExportColumnFood => 'Food';

  @override
  String get dataExportColumnBrand => 'Brand';

  @override
  String get dataExportColumnAmount => 'Amount';

  @override
  String get dataExportColumnUnit => 'Unit';

  @override
  String get dataExportColumnNumber => 'Goal';

  @override
  String get dataExportColumnMode => 'Mode';

  @override
  String get dataExportColumnStart => 'Start';

  @override
  String get dataExportColumnEnd => 'End';

  @override
  String get dataExportColumnStartWeight => 'Start weight kg';

  @override
  String get dataExportColumnTargetWeight => 'Target weight kg';

  @override
  String get dataExportColumnSpeed => 'kg per week';

  @override
  String get dataExportColumnBaseKcal => 'Base kcal';

  @override
  String get dataExportColumnShare => 'Share %';

  @override
  String get dataExportSheetDays => 'Days';

  @override
  String get dataExportSheetMeals => 'Meals';

  @override
  String get dataExportSheetFoods => 'Foods';

  @override
  String get dataExportSheetGoals => 'Goals';

  @override
  String get dataExportFooter => 'Made with yamt';

  @override
  String dataExportMacroBar(String name, String value, String goal) {
    return '$name $value / $goal g';
  }

  @override
  String dataExportKpiWeightRange(String first, String last) {
    return '$first → $last kg';
  }

  @override
  String get dataExportCopy => 'Copy';

  @override
  String get dataExportCopied => 'Copied. Paste it into your AI chat.';

  @override
  String get dataExportSave => 'Save';

  @override
  String get dataExportSaved => 'Saved.';

  @override
  String get dataExportRangeAll => 'All data';

  @override
  String get dataExportRangeGoals => 'Goals';

  @override
  String dataExportRangeGoalSpan(int first, int last) {
    return 'Goals $first–$last';
  }

  @override
  String dataExportFoodPending(String name) {
    return '$name · nutrition still open';
  }

  @override
  String dataExportFoodEstimated(String name) {
    return '$name · estimated nutrition';
  }

  @override
  String get dataExportListSeparator => ', ';

  @override
  String get dataExportPartsSeparator => ' · ';

  @override
  String dataExportWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String dataExportValueOfGoal(String value, String goal) {
    return '$value / $goal';
  }

  @override
  String dataExportTrainingPauseCount(int training, int pause) {
    return '$training / $pause';
  }

  @override
  String get dataExportKcalUnit => 'kcal';

  @override
  String get cookStepCooking => 'Cooking';

  @override
  String cookPortionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String get cookFewer => 'Fewer';

  @override
  String get cookMore => 'More';

  @override
  String get cookIngredients => 'Ingredients';

  @override
  String get cookAssign => 'Assign';

  @override
  String get cookPortionTitle => 'Done cooking';

  @override
  String get cookMealName => 'Name';

  @override
  String cookNetWeight(int grams) {
    return 'Food: $grams g';
  }

  @override
  String cookWeightTooLow(int grams) {
    return 'Heavier than the empty pot ($grams g)';
  }

  @override
  String get cookCountPortions => 'Portions';

  @override
  String get cookCountPieces => 'Pieces';

  @override
  String get cookToStock => 'Put into the stock';

  @override
  String get cookPickerApply => 'Apply';

  @override
  String kochmodusEnteredPack(String pack, String need, String rest) {
    return '$pack added. We use $need of it, $rest is left.';
  }

  @override
  String kochmodusEnteredPackAll(String pack) {
    return '$pack added. We use all of it.';
  }

  @override
  String kochmodusEnteredEstimated(String need) {
    return 'Values estimated. We use $need.';
  }

  @override
  String kochmodusEnteredFromStock(String amount) {
    return 'From your stock. $amount there.';
  }

  @override
  String get kochmodusEnteredChange => 'Change';

  @override
  String macroFatGrams(String grams) {
    return '$grams g fat';
  }

  @override
  String macroCarbsGrams(String grams) {
    return '$grams g carbs';
  }

  @override
  String macroCarbsGramsLong(String grams) {
    return '$grams g carbs';
  }

  @override
  String macroProteinGrams(String grams) {
    return '$grams g protein';
  }

  @override
  String macroGramsSemanticLabel(int fat, int carbs, int protein) {
    return 'Fat $fat grams, carbohydrates $carbs grams, protein $protein grams';
  }

  @override
  String get macroGramsCarbsShort => 'C';

  @override
  String get recipeLineNotCounted => 'not weighed';

  @override
  String get kochmodusPickerHeld => 'planned';

  @override
  String kochmodusPickerHeldFor(String name) {
    return 'planned for $name';
  }

  @override
  String get recipeFoodGuessWorking => 'Looking up typical values …';

  @override
  String get aiChefIdeaFailed => 'We couldn\'t put a recipe together just now.';

  @override
  String get kochmodusEnteredNothing => 'Added. We still need the amount.';

  @override
  String recipeLineNutritionPortions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count portions',
      one: 'For 1 portion',
    );
    return '$_temp0';
  }

  @override
  String kochmodusWeightEstimated(String amount) {
    return '≈ $amount estimated';
  }

  @override
  String get recipeNutritionPortionEstimated => '1 portion · estimated';

  @override
  String recipeNutritionPortionCooked(String date) {
    return '1 portion · last cooked on $date';
  }

  @override
  String get recipeNutritionPortionCooking => '1 portion · this cooking';

  @override
  String get recipeNutritionEstimating => 'Nutrition is being estimated …';

  @override
  String get recipeNutritionFailed =>
      'We could not estimate the nutrition yet.';

  @override
  String kochmodusWeighPotsAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weigh the pots',
      one: 'Weigh the pot',
    );
    return '$_temp0';
  }

  @override
  String get kitchenUtensilAddShort => 'Add';

  @override
  String get kochmodusTakeAskTitle => 'How much do you take?';

  @override
  String kochmodusTakeAskRecipe(String amount) {
    return '$amount · as in the recipe';
  }

  @override
  String kochmodusTakeAskAmountAll(String amount) {
    return '$amount · all of it';
  }

  @override
  String kochmodusTakeAskAmountFood(String amount, String food) {
    return '$amount $food here';
  }

  @override
  String get kochmodusTakeAskOther => 'Another amount';

  @override
  String get kochmodusTakeAskLater => 'Weigh while cooking';

  @override
  String kochmodusEnteredFromStockTake(String take, String there) {
    return 'From your stock. We take $take of $there.';
  }

  @override
  String kochmodusEnteredFromStockWeigh(String amount) {
    return 'From your stock. $amount there. You weigh it while cooking.';
  }

  @override
  String get kochmodusPickerSuggested => 'Might fit';

  @override
  String get kochmodusPickerTypical => 'typical values';

  @override
  String get kochmodusPickerNewest => 'Newly added';

  @override
  String get kochmodusPickerSortAZ => 'A–Z';

  @override
  String kochmodusPickerFor(String amount, String name) {
    return 'For $amount $name';
  }

  @override
  String get kochmodusPickerItemGone => 'This item is no longer in the Vorrat.';

  @override
  String get kochmodusLineGone =>
      'This ingredient is no longer in this cooking.';

  @override
  String get kochmodusPickerAll => 'Everything in stock';

  @override
  String get kochmodusNutritionPortionEstimated => 'Portion · estimated';

  @override
  String get kochmodusCardWeighWhileCooking =>
      'No weight yet: weigh it while cooking';

  @override
  String get kochmodusGuideAddedSettled => 'Just added';

  @override
  String get kochmodusBlockNoFood => 'No ingredient from your stock yet';

  @override
  String get kochmodusEstimatesMustWeigh =>
      'Lines without a weight must be weighed. For the others weighing is optional.';

  @override
  String kochmodusEnteredPackWeigh(String pack) {
    return '$pack entered. You weigh it while cooking.';
  }

  @override
  String kochmodusPotGrossOptional(String pot) {
    return '$pot with food (g) · optional';
  }

  @override
  String get kochmodusToWeighNote =>
      'You still need to weigh these ingredients.';

  @override
  String get recipeIdeaPictureComing => 'Generating the picture …';

  @override
  String kochmodusVoiceTyped(String text) {
    return 'Typed: $text';
  }

  @override
  String kochmodusMealPerCount(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Per portion'});
    return '$_temp0: $grams g';
  }

  @override
  String kochmodusMealPerCountEstimated(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Per portion'});
    return '$_temp0: ≈ $grams g';
  }

  @override
  String get kochmodusTimerCountdownChannelName => 'Running cooking timers';

  @override
  String recipePlannedKcal(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '$kcalString kcal per portion';
  }

  @override
  String kochmodusTimerCountdownTitle(String label) {
    return '$label is running';
  }

  @override
  String cookAmountGrams(String amount) {
    return '$amount g';
  }

  @override
  String cookAmountMilliliters(String amount) {
    return '$amount ml';
  }

  @override
  String cookAmountPieces(String amount) {
    return '$amount pcs';
  }

  @override
  String cookAmountOf(String amount, String food) {
    return '$amount $food';
  }

  @override
  String get kochmodusAmountKicker => 'Amount for this cooking';

  @override
  String kochmodusAmountRecipe(String amount, int portions) {
    return 'Recipe: $amount for $portions';
  }

  @override
  String get kochmodusAmountNote =>
      'Applies to this cooking. The recipe stays as it is.';

  @override
  String kochmodusAmountPresetAvailable(String amount) {
    return 'Available · $amount';
  }

  @override
  String kochmodusAmountPresetRecipe(String amount) {
    return 'Recipe · $amount';
  }

  @override
  String get kochmodusEstimateKicker => 'Change estimate';

  @override
  String get kochmodusWeigh => 'Weigh';

  @override
  String kochmodusWeighConfirm(int grams) {
    return 'Weighed: $grams g';
  }

  @override
  String kochmodusEstimateConfirm(int grams) {
    return 'Use: $grams g';
  }

  @override
  String get kochmodusSaveFailed => 'We could not save the cooking.';

  @override
  String get kochmodusDiscardFailed => 'We could not discard the cooking.';

  @override
  String get kochmodusFinishFailed =>
      'We could not put the meal into the stock. Check the lines and try again.';

  @override
  String get kochmodusDiscardQuestion => 'Discard this cooking?';

  @override
  String get kochmodusDiscardConsequence =>
      'We delete this cooking; whatever you put into the Vorrat only for it, we delete too.';

  @override
  String get kochmodusDiscarded => 'Cooking discarded';

  @override
  String get kochmodusLoadFailed => 'We could not load the cooking.';

  @override
  String get kochmodusGone => 'This cooking is gone.';

  @override
  String get kochmodusBackToCookbook => 'To the cookbook';

  @override
  String kochmodusRunKicker(String name, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: '$portions servings',
      one: '1 serving',
    );
    return '$name · $_temp0';
  }

  @override
  String get kochmodusPotsTitle => 'What are you cooking in?';

  @override
  String get kochmodusPotsAdd => 'Add a pot or pan';

  @override
  String get kochmodusPotsOr => 'or';

  @override
  String get kochmodusPotsCountedTitle => 'No pot';

  @override
  String get kochmodusPotsCountedHint =>
      'We count the finished pieces, such as pancakes or meatballs';

  @override
  String get kochmodusPotsResultLabel => 'Makes:';

  @override
  String get kochmodusPotsResultCounted => 'finished pieces, counted';

  @override
  String kochmodusPotsResultTogether(String pot) {
    return 'all together in $pot';
  }

  @override
  String kochmodusPotsResultSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pots, separate',
      one: '1 pot, separate',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusPotsNextCook => 'Next · Cook';

  @override
  String get kochmodusPotsShowAll => 'Show all';

  @override
  String get kochmodusPotsChooseHint => 'Pick a pot or “No pot”';

  @override
  String get kochmodusAssignTitle => 'What do you have?';

  @override
  String get kochmodusAssignSettledTitle => 'All set';

  @override
  String kochmodusAssignToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients go on the shopping list.',
      one: 'One ingredient goes on the shopping list.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusAssignAlmostTitle => 'Almost everything here';

  @override
  String get kochmodusAssignAll => 'All ingredients';

  @override
  String kochmodusAssignReadyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions. You can start.',
      one: 'One portion. You can start.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusCardAsk => 'Do you have this?';

  @override
  String get kochmodusCardReady => 'Ready';

  @override
  String get kochmodusCardChangeAmount => 'Change amount';

  @override
  String get kochmodusCardOtherFood => 'Take something else';

  @override
  String get kochmodusCardUnpick => 'Undo choice';

  @override
  String get kochmodusCardUnpicked => 'The ingredient is open again';

  @override
  String get kochmodusCardNotWeighedNote => 'Goes in, we estimate the amount';

  @override
  String get kochmodusCardIgnoredNote => 'Does not go in';

  @override
  String kochmodusCardBackToRecipe(String amount) {
    return 'Going back to $amount works here too';
  }

  @override
  String kochmodusRecipeAmountChanged(String recipeAmount, String amount) {
    return 'In recipe $recipeAmount, changed to $amount';
  }

  @override
  String get kochmodusKeepVersionTitle => 'Keep as version?';

  @override
  String get kochmodusKeepSaveAction => 'Keep';

  @override
  String get kochmodusKeepOnlyThisTime => 'Only this time';

  @override
  String kochmodusStockOf(String total) {
    return 'of $total';
  }

  @override
  String kochmodusStockApprox(String amount, String total) {
    return 'about $amount of $total';
  }

  @override
  String get kochmodusRowShopping => 'on the list';

  @override
  String get kochmodusRowIgnored => 'left out';

  @override
  String get kochmodusRowNotCounted => 'not weighed';

  @override
  String get kochmodusRowOpen => 'open';

  @override
  String get kochmodusRowShort => 'not enough';

  @override
  String get kochmodusRowUnclear => 'amount unclear';

  @override
  String get kochmodusAssignReopenedHint =>
      'Back from shopping: what was on the shopping list is open again.';

  @override
  String get kochmodusAssignShop => 'Buy';

  @override
  String get kochmodusAssignIgnore => 'Leave out';

  @override
  String get kochmodusAssignHave => 'Have it';

  @override
  String get kochmodusAssignPendingShopping => 'Goes on the shopping list';

  @override
  String get kochmodusChange => 'Change';

  @override
  String get kochmodusChangeTitle => 'Change ingredient';

  @override
  String get kochmodusChangeHaveSub => 'From your stock or add it new';

  @override
  String get kochmodusChangeIgnoreSub => 'We cook without this ingredient';

  @override
  String get kochmodusAssignSetAmount => 'Enter amount';

  @override
  String kochmodusAssignItems(String name, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: ' + $more more',
      zero: '',
    );
    return '$name$_temp0';
  }

  @override
  String kochmodusAssignItemThere(String items, String amount) {
    return '$items · $amount at home';
  }

  @override
  String kochmodusAmountMissing(String amount) {
    return '$amount missing';
  }

  @override
  String kochmodusAmountBuyRest(String amount) {
    return 'Buy $amount';
  }

  @override
  String get kochmodusAmountSecondPack => 'Second pack';

  @override
  String kochmodusAmountTakeOnly(String amount) {
    return 'Take only $amount';
  }

  @override
  String kochmodusReadyOnly(String amount) {
    return 'Only $amount';
  }

  @override
  String get kochmodusReadyRestOnList => 'The rest goes on the shopping list';

  @override
  String kochmodusReadyPerPortion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return 'per portion · $_temp0';
  }

  @override
  String kochmodusOnlyAvailable(String amount) {
    return 'only $amount left';
  }

  @override
  String get kochmodusEntryMissing => 'Entry missing';

  @override
  String get kochmodusNutritionMissing => 'Nutrition missing';

  @override
  String get kochmodusToWeigh => 'Still to weigh';

  @override
  String get kochmodusWeightMissing => 'Weight missing';

  @override
  String get kochmodusAssignWithGuide => 'With instructions';

  @override
  String get kochmodusAssignWithGuideSub => 'Step by step through the method';

  @override
  String get kochmodusAssignLaterDone => 'Paused. The stock stays reserved.';

  @override
  String get kochmodusTopPauseAction => 'Pause';

  @override
  String get kochmodusPausedState => 'Paused.';

  @override
  String get kochmodusAssignCook => 'Cook';

  @override
  String get kochmodusAssignPause => 'Shop first';

  @override
  String get kochmodusPausedForShopping =>
      'It\'s on the shopping list. After shopping: Continue.';

  @override
  String get kochmodusShoppingListAction => 'Shopping list';

  @override
  String get kochmodusPauseFailed =>
      'We couldn\'t put the ingredients on the shopping list.';

  @override
  String get kochmodusFoodAddFailed =>
      'We could not add the food to the stock.';

  @override
  String get kochmodusToPortion => 'Done · Portion';

  @override
  String kochmodusTimerName(int number) {
    return 'Timer $number';
  }

  @override
  String get kochmodusShowGuide => 'Cook with the instructions';

  @override
  String get kochmodusTimerAction => 'Timer';

  @override
  String kochmodusCookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String kochmodusCookCountAdded(int count, int added) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0 · $added just added';
  }

  @override
  String get kochmodusCookEmptyTitle => 'Nothing in the pot yet';

  @override
  String get kochmodusCookEmptyHint => 'Just say what goes in: “200 g rice”.';

  @override
  String get kochmodusCookNewOpen => 'New · sorted out when portioning';

  @override
  String kochmodusWeightWeighed(int grams) {
    return '$grams g weighed';
  }

  @override
  String kochmodusCookLineSub(String food, String weight) {
    return '$food · $weight';
  }

  @override
  String get kochmodusAddLine => 'Add ingredient';

  @override
  String get kochmodusTileWeighState => 'weigh';

  @override
  String kochmodusTileReplacedState(String amount) {
    return 'instead of $amount';
  }

  @override
  String kochmodusTileEstimate(String amount) {
    return '≈ $amount';
  }

  @override
  String get kochmodusRemoveLine => 'Remove';

  @override
  String get kochmodusLineOptions => 'Options';

  @override
  String kochmodusLineInRecipe(String amount) {
    return 'In the recipe $amount';
  }

  @override
  String get kochmodusLineChangeAmountNote => 'Weigh it or type it in';

  @override
  String get kochmodusLineNotWeighNote => 'We estimate the weight';

  @override
  String get kochmodusLineWeighAgain => 'Weigh after all';

  @override
  String get kochmodusLineWeighAgainNote => 'Back to how it was';

  @override
  String get kochmodusLineLeaveOutNote => 'Doesn’t go in';

  @override
  String get kochmodusLineAddBackNote => 'Goes back in';

  @override
  String kochmodusLineReadySemantics(String line) {
    return '$line, ready';
  }

  @override
  String kochmodusLineNotReadySemantics(String line) {
    return '$line, not ready';
  }

  @override
  String kochmodusLineOptionsSemantics(String line) {
    return '$line, options';
  }

  @override
  String kochmodusLineRemoved(String line) {
    return '$line removed';
  }

  @override
  String kochmodusGuideTimerLabel(int step) {
    return 'Step $step';
  }

  @override
  String kochmodusGuideTimerLabelNumbered(int step, int number) {
    return 'Step $step · $number';
  }

  @override
  String kochmodusGuideProgress(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get kochmodusGuideAdded => 'Just added · sorted out when portioning';

  @override
  String get kochmodusGuideBack => 'Back';

  @override
  String get kochmodusGuideNext => 'Next step';

  @override
  String kochmodusGuidePortions(int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: 'Amounts in the text are for $portions servings.',
      one: 'Amounts in the text are for 1 serving.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusGuideTilesHaveAmounts => 'Your amounts are on the tiles.';

  @override
  String kochmodusTimerLeft(int minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get kochmodusTimerExtend => '+1 min';

  @override
  String get kochmodusTimerStop => 'Stop';

  @override
  String kochmodusTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String kochmodusTimerMinutesSeconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String kochmodusTimerSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String kochmodusTimerMinuteRange(int from, int to) {
    return '$from–$to min';
  }

  @override
  String get kochmodusTimerSheetHint => 'One tap starts it.';

  @override
  String get kochmodusTimerOtherTime => 'Other time';

  @override
  String get kochmodusTypeTitle => 'What goes in?';

  @override
  String kochmodusVoiceHeard(String text) {
    return 'Heard: $text';
  }

  @override
  String get kochmodusVoiceSpeak => 'Speak';

  @override
  String get kochmodusVoiceHintList =>
      '“200 g rice” · “no” takes the last line back';

  @override
  String kochmodusMealNameInPot(String recipe, String pot) {
    return '$recipe · $pot';
  }

  @override
  String kochmodusMealNameWith(String first, String second) {
    return '$first with $second';
  }

  @override
  String get kochmodusMealNameFree => 'Cooked freely';

  @override
  String kochmodusPotNumbered(int number) {
    return 'Pot $number';
  }

  @override
  String kochmodusPotGross(String pot) {
    return '$pot with food (g) · required';
  }

  @override
  String get kochmodusPotWeighHint => 'Tap to weigh';

  @override
  String kochmodusPotWeighSub(int grams) {
    return 'Empty $grams g · put the pot with the food on the scale';
  }

  @override
  String kochmodusMealCountQuestion(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'How many pieces are there?',
      'other': 'How many portions are there?',
    });
    return '$_temp0';
  }

  @override
  String get kochmodusPortionLinesSwitch => 'Ingredients · tap a pot to switch';

  @override
  String kochmodusNewLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new lines',
      one: '1 new line',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusLineNotAssigned => 'not assigned yet';

  @override
  String get kochmodusReview => 'View';

  @override
  String kochmodusEstimatedIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We estimated the weight of $count ingredients',
      one: 'We estimated the weight of one ingredient',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusEstimatesNote =>
      'Weighing is optional. The nutrition uses what is taken from the stock.';

  @override
  String kochmodusEstimateRow(String amount) {
    return 'not weighed · ≈ $amount';
  }

  @override
  String get kochmodusEstimateSub => 'Already cooked · only roughly';

  @override
  String get kochmodusEstimatesDone => 'Looks right';

  @override
  String get kochmodusToCookbookNote => 'keep as a recipe';

  @override
  String kochmodusBlockShort(String line, String amount) {
    return '$line: only $amount left';
  }

  @override
  String kochmodusBlockEntryMissing(String line) {
    return '$line: entry missing';
  }

  @override
  String kochmodusBlockNutritionMissing(String line) {
    return '$line: nutrition missing';
  }

  @override
  String kochmodusBlockWeighPots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weigh the pots first',
      one: 'Weigh the pot first',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusBlockPotEmpty => 'Pot without ingredients';

  @override
  String kochmodusBlockWithoutTake(String line) {
    return '$line: weigh or remove it first';
  }

  @override
  String kochmodusBlockOtherFood(String line) {
    return '$line: pick another food or remove it first';
  }

  @override
  String kochmodusBlockPotEmptyNamed(String pot) {
    return '$pot: no ingredients';
  }

  @override
  String get kochmodusTakesNothing =>
      'We can\'t tell how much of it goes into the pot.';

  @override
  String get kochmodusTakeOther => 'Take something else';

  @override
  String kochmodusUncounted(String food) {
    return '$food doesn\'t count yet: its weight is missing';
  }

  @override
  String get kochmodusBlockLinesOpen => 'Settle the new lines first';

  @override
  String kochmodusNutritionPer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'Piece',
      'other': 'Portion',
    });
    return '$_temp0';
  }

  @override
  String kochmodusNutritionPerWeight(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'Piece',
      'other': 'Portion',
    });
    return '$_temp0 · $grams g';
  }

  @override
  String kochmodusDonePortions(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions of $name are in the stock now.',
      one: 'One portion of $name is in the stock now.',
    );
    return '$_temp0';
  }

  @override
  String kochmodusDonePieces(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces of $name are in the stock now.',
      one: 'One piece of $name is in the stock now.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusDoneEat => 'Eat now';

  @override
  String get kochmodusDoneInCookbook =>
      'The recipe is in the cookbook now too.';

  @override
  String get kochmodusTimerInexactHint =>
      'Without permission for exact alarms, the timer may ring a few minutes late.';

  @override
  String get kochmodusTimerAllowExact => 'Allow';

  @override
  String get kochmodusTimerNotificationsOffHint =>
      'Notifications are off: the timer does not ring.';

  @override
  String get kochmodusTimerChannelName => 'Cooking timers';

  @override
  String kochmodusTimerAlarmTitle(String label) {
    return '$label is up';
  }

  @override
  String kochmodusTimerAlarmBody(String runName) {
    return '$runName · Tap to keep cooking';
  }

  @override
  String get kochmodusTimerAlarmBodyFree =>
      'Free cooking · Tap to keep cooking';

  @override
  String get kochmodusBarUtensils => 'Utensils';

  @override
  String get kochmodusBarGetReady => 'Get ready';

  @override
  String get kochmodusViewStep => 'Step';

  @override
  String get kochmodusPrepTitle => 'Mise en place';

  @override
  String get kochmodusPrepLead =>
      'Work like the pros: set everything out and read through what comes.';

  @override
  String get kochmodusPrepSteps => 'Here’s how';

  @override
  String get kochmodusPrepReady => 'Everything is ready';

  @override
  String get kochmodusPotsLeadEmpty =>
      'We subtract the empty weight later, so your portions come out right.';

  @override
  String kochmodusStepThen(String text) {
    return 'Then: $text';
  }

  @override
  String get kochmodusStepThenWeighPortion =>
      'Then: weigh the food and divide it into portions.';

  @override
  String get kochmodusStepThenPortion => 'Then: divide it into portions.';

  @override
  String kochmodusTimerStart(String time) {
    return 'Start $time';
  }

  @override
  String kochmodusLineSteps(String steps) {
    return 'Step $steps';
  }

  @override
  String get kochmodusTimerRungTitle => 'Time is up';

  @override
  String get kochmodusTimerDoneAction => 'Done';

  @override
  String get kochmodusVoiceListenAction => 'We’re listening';

  @override
  String get kochmodusVoiceSpeakExamples =>
      'Say for example “next”, “timer 5 minutes” or “200 g rice”.';

  @override
  String get kochmodusTypeExamples =>
      'Type for example “200 g rice” or “3 tbsp oil”.';

  @override
  String kochmodusWeighEstimateHint(String amount) {
    return 'Weighing is optional. Otherwise we use $amount.';
  }

  @override
  String get kochmodusWeighAskMoreOrLess => 'Did you take more or less?';

  @override
  String get kochmodusWeighAskAmount => 'How much did you take?';

  @override
  String kochmodusWeighTakeAction(String grams) {
    return 'Use $grams g';
  }

  @override
  String get kochmodusWeighNotWeighAction => 'Don’t weigh';

  @override
  String get kochmodusWeighAddBackAction => 'Add it after all';

  @override
  String get kochmodusDoneInEachPortion => 'Goes into each portion';

  @override
  String get kochmodusDoneInOnePortion => 'Goes into the portion';

  @override
  String kochmodusDonePortionsKcal(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions · $kcal kcal each',
      one: '1 portion · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String kochmodusDonePiecesKcal(int count, String kcal) {
    return '$count pieces · $kcal kcal each';
  }

  @override
  String kochmodusDoneMealInStock(String name) {
    return '$name is in the stock now.';
  }

  @override
  String get diaryEntryNutritionEstimated => '≈ Estimated values';

  @override
  String get cookbookNewRecipeTitle => 'New recipe';

  @override
  String get cookbookNewRecipeScan => 'Scan';

  @override
  String get cookbookNewRecipePaste => 'Paste a list';

  @override
  String get cookbookNewRecipeType => 'Type it yourself';

  @override
  String get cookbookNewRecipeLink => 'From a link';

  @override
  String get cookbookNewRecipeFab => 'Recipe';

  @override
  String get cookbookNewRecipeScanLine => 'Cookbook or paper page';

  @override
  String get cookbookNewRecipePasteLine => 'Paste copied text';

  @override
  String get cookbookNewRecipeTypeLine => 'We guide you through';

  @override
  String get cookbookNewRecipeLinkLine => 'Recipe from a website';

  @override
  String get cookbookNewRecipeIdeaLine => 'We suggest one to you';

  @override
  String get cookbookGuidedStep1Title => 'New recipe · 1 of 3';

  @override
  String cookbookGuidedStep2Title(String name) {
    return '$name · 2 of 3';
  }

  @override
  String cookbookGuidedStep3Title(String name) {
    return '$name · 3 of 3 · optional';
  }

  @override
  String get cookbookGuidedClose => 'Close';

  @override
  String get cookbookGuidedBack => 'Back';

  @override
  String get cookbookGuidedNameQuestion => 'What is your dish called?';

  @override
  String get cookbookGuidedNameHint => 'e.g. pasta salad';

  @override
  String get cookbookGuidedPortionsQuestion => 'For how many servings?';

  @override
  String get cookbookGuidedPhotoAction => 'Add photo';

  @override
  String get cookbookGuidedPhotoLaterNote => '· can also come later';

  @override
  String get cookbookGuidedToIngredients => 'Next: ingredients';

  @override
  String get cookbookGuidedIngredientsQuestion => 'What goes in?';

  @override
  String get cookbookGuidedIngredientsLead =>
      'Type an ingredient with its amount and tap the plus.';

  @override
  String get cookbookGuidedIngredientHint => 'e.g. 1 onion';

  @override
  String get cookbookGuidedAddIngredient => 'Add ingredient';

  @override
  String cookbookGuidedIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients. Several at once? Separate them with a comma.',
      one: '1 ingredient. Several at once? Separate them with a comma.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookGuidedPhotoList => 'Photograph a list';

  @override
  String get cookbookGuidedToSteps => 'Next: preparation';

  @override
  String get cookbookGuidedStepsQuestion => 'How do you make it?';

  @override
  String get cookbookGuidedStepsLead =>
      'Optional. Later, while cooking, we guide you through the recipe step by step.';

  @override
  String get cookbookGuidedStepHint => 'First step, e.g. boil the pasta';

  @override
  String get cookbookGuidedAddStep => 'Add step';

  @override
  String get cookbookGuidedNutritionNote =>
      'After saving we estimate the nutrition per serving.';

  @override
  String get cookbookGuidedSaveWithoutSteps => 'Save without instructions';

  @override
  String cookbookSplitNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From your line we made $count ingredients.',
      one: 'From your line we made 1 ingredient.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookSplitMerge => 'As one line';

  @override
  String get cookbookEditIngredientHint => 'Next ingredient, e.g. 1 onion';

  @override
  String get cookbookStepHintNext => 'Next step';

  @override
  String get cookbookEditStepsOptional => 'if you like';

  @override
  String get recipeEditorPhoto => 'Photo';

  @override
  String get recipeEditorEdit => 'Edit';

  @override
  String get recipeEditNameLabel => 'Name';

  @override
  String get recipeEditNameShared => 'Name and photo apply to all versions.';

  @override
  String get recipePortionsLabel => 'Portions';

  @override
  String recipeEditorMissing(String missing) {
    String _temp0 = intl.Intl.selectLogic(missing, {
      'both': 'Still needed: a name and an ingredient',
      'name': 'Still needed: a name',
      'other': 'Still needed: an ingredient',
    });
    return '$_temp0';
  }

  @override
  String get recipeEditorPaste => 'Paste';

  @override
  String get recipeEditorPasteEmpty => 'The clipboard holds no text.';

  @override
  String get recipeEditorPasteTooLong =>
      'This text is too long. Paste just the recipe.';

  @override
  String get recipeEditorDiscardTitle => 'Discard the recipe?';

  @override
  String get recipeEditorDiscardBody => 'Your changes will not be saved.';

  @override
  String get recipeLinkFailedTitle =>
      'We couldn\'t read anything from this page';

  @override
  String get recipeLinkFailedHint =>
      'Some pages hide their recipe. Copy the text from the page and paste it – or scan or type it.';

  @override
  String get recipeLinkRetry => 'Try again';

  @override
  String get recipeLinkReading => 'Reading the recipe …';

  @override
  String get recipeNutritionDetails => 'Nutrition in detail';

  @override
  String recipeEstimateKcal(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '≈ $kcalString kcal per serving · estimated';
  }

  @override
  String recipeValuesKcal(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '≈ $kcalString kcal';
  }

  @override
  String get recipeValuesNoteEstimated =>
      'per serving · estimated, never cooked';

  @override
  String recipeValuesNoteCooked(String date) {
    return 'per serving · last cooked on $date';
  }

  @override
  String recipeValuesNoteCookingOpen(int count) {
    return 'per serving · this cooking, $count still open';
  }

  @override
  String get recipeValuesNoteCooking => 'per serving · this cooking';

  @override
  String get recipeEditorSharedKicker => 'Shared';

  @override
  String get recipeShareUnreadable => 'We couldn\'t read that.';

  @override
  String get recipeEditorLineRemoved => 'Line removed';

  @override
  String get recipeEditorStepRemoved => 'Step removed';

  @override
  String recipeLinesOpenTitle(int count) {
    return '$count still open';
  }

  @override
  String get recipeLinesReadyTitle => 'All ready';

  @override
  String recipeLinesShopping(int count) {
    return '$count on the shopping list';
  }

  @override
  String get recipeLineOpen => 'open';

  @override
  String get recipeLineShopping => 'on the shopping list';

  @override
  String recipeLineStockAndRest(String stock, String rest) {
    return '$stock in stock · $rest on the shopping list';
  }

  @override
  String get recipeLineIgnored => 'left out';

  @override
  String get recipeLineSwapAction => 'Swap';

  @override
  String get recipeFromListScan => 'Scan';

  @override
  String get recipeFromListScanning => 'Reading the list …';

  @override
  String get recipeFromListScanFailed => 'Couldn\'t read the list.';

  @override
  String get recipeFromListSave => 'Save recipe';

  @override
  String get recipeFromListSaveFailed => 'Couldn\'t save the recipe.';

  @override
  String commonKcalEstimated(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '≈ $kcalString kcal';
  }

  @override
  String get recipePrepareAction => 'Prepare';

  @override
  String get recipeContinuePreparing => 'Continue preparing';

  @override
  String get recipeContinueCooking => 'Keep cooking';

  @override
  String recipeContinueCookingStep(int step) {
    return 'Keep cooking · Step $step';
  }

  @override
  String recipeFoodFor(String ingredient) {
    return 'For $ingredient';
  }

  @override
  String recipeFoodTitle(String food) {
    return 'What kind of $food do you have?';
  }

  @override
  String get recipeFoodTitleFallback => 'What do you use for this?';

  @override
  String get recipeFoodScanTitle => 'Scan package';

  @override
  String get recipeFoodScanLine =>
      'Hold the barcode in front of the camera. If it is already in stock, we take it from there.';

  @override
  String get recipeFoodOrPick => 'or pick one';

  @override
  String get recipeFoodFromStock => 'Take from stock';

  @override
  String get recipeFoodFromStockLine => 'Something else you already have';

  @override
  String recipeFoodInStock(String amount) {
    return '$amount in stock';
  }

  @override
  String recipeFoodBrandAndSize(String brand, String size) {
    return '$brand · $size';
  }

  @override
  String get recipeFoodOwnEntry => 'Enter it yourself';

  @override
  String get recipeFoodGuess => 'Any will do';

  @override
  String get recipeFoodGuessLine => 'We\'ll use typical values for you.';

  @override
  String get recipeFoodStockSheetTitle => 'What do you take from stock?';

  @override
  String get recipeFoodStockEmpty => 'Nothing is in stock right now.';

  @override
  String get recipeFoodStockLoadFailed => 'We couldn\'t load your stock.';

  @override
  String get recipePhotoPrompt =>
      'Would you like to add a photo to this recipe?';

  @override
  String get recipePhotoPromptAfterCooking =>
      'Would you like to add a photo to this recipe?\nYou can also do this later, when you log the meal in your diary.';

  @override
  String get recipePhotoYes => 'Yes';

  @override
  String get recipePhotoLater => 'Later';

  @override
  String get recipePhotoSaving => 'Saving photo …';

  @override
  String get recipePhotoSaveFailed => 'The photo could not be saved.';

  @override
  String get eatPlanDaysTitle => 'Which days?';

  @override
  String eatPlanDaysRange(int count) {
    return 'Next $count days';
  }

  @override
  String eatPlanDaysConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plan $count days',
      one: 'Plan 1 day',
      zero: 'Pick days',
    );
    return '$_temp0';
  }

  @override
  String get eatPlanDaysTooltip => 'Plan several days';

  @override
  String eatPlanDaySaved(String name, String day) {
    return '$name planned for $day';
  }

  @override
  String eatPlanDaysSaved(String name, int count) {
    return '$name planned for $count days';
  }

  @override
  String get inventoryRestToStockDontAskAgainAllFoods => 'Applies to all foods';

  @override
  String get settingsRestToStockQuestionTitle => 'Ask about leftovers';

  @override
  String get settingsItemIconRequestsTitle =>
      'Icons for items without a picture';

  @override
  String inventoryRestToStockTitle(String amount, String food) {
    return '$amount $food left – put it into stock?';
  }

  @override
  String get inventoryRestToStockDontAskAgain => 'Don\'t ask again';

  @override
  String get settingsQuestionsRemindersSection => 'Questions and reminders';

  @override
  String get settingsRestToStockQuestionSubtitle =>
      'Whether the rest of a package goes into stock';

  @override
  String get settingsItemIconRequestsSubtitle =>
      'The item\'s name goes to our server and an AI service for this';

  @override
  String get feedbackSendAction => 'Send feedback';

  @override
  String get feedbackShakeTitle => 'Something stuck?';

  @override
  String get feedbackShakeMessage =>
      'You shook the phone. Do you want to write to us?';

  @override
  String get feedbackShakeDecline => 'No';

  @override
  String get feedbackTextLabel => 'What happened, or what would you like?';

  @override
  String get feedbackTextMissing => 'Add a few words about what this is.';

  @override
  String get feedbackAttachHint => 'Attach a picture if you like';

  @override
  String get feedbackAttachPage => 'This page';

  @override
  String get feedbackAttachGallery => 'From gallery';

  @override
  String get feedbackMarkHint =>
      'Tap a picture to mark something or black it out.';

  @override
  String feedbackPictureOpen(int number) {
    return 'Edit picture $number';
  }

  @override
  String feedbackPictureRemove(int number) {
    return 'Remove picture $number';
  }

  @override
  String feedbackContext(
    String version,
    String platform,
    String page,
    String language,
  ) {
    return 'Sent along: version $version · $platform · $page · $language';
  }

  @override
  String get feedbackLanguage => 'English';

  @override
  String get feedbackPrivacyNote =>
      'We can read text and pictures. Your diary stays encrypted and is not sent.';

  @override
  String get feedbackSubmit => 'Send';

  @override
  String get feedbackSendFailed =>
      'We could not send your feedback. Check the connection and try again.';

  @override
  String get feedbackPictureFailed => 'We could not attach the picture.';

  @override
  String get feedbackThanksTitle => 'Thank you!';

  @override
  String get feedbackThanksMessage =>
      'We read every message. You find our answer in “History”.';

  @override
  String get feedbackDone => 'Done';

  @override
  String get feedbackShowReports => 'Show history';

  @override
  String get feedbackReportsTitle => 'History';

  @override
  String get feedbackReportsEmpty => 'You have not written to us yet.';

  @override
  String get feedbackReportsLoadFailed => 'We could not load your messages.';

  @override
  String get feedbackNews => 'New answer';

  @override
  String get feedbackStatusSent => 'Sent';

  @override
  String get feedbackStatusRead => 'Read';

  @override
  String feedbackStatusFixed(String version) {
    return 'Fixed in $version';
  }

  @override
  String feedbackAnswer(String answer) {
    return 'Us: $answer';
  }

  @override
  String get feedbackDiscardTitle => 'Discard feedback?';

  @override
  String get feedbackDiscardConsequence =>
      'Your text and pictures will be lost.';

  @override
  String get feedbackMarkTool => 'Mark';

  @override
  String get feedbackRedactTool => 'Black out';

  @override
  String get feedbackMarkTitle => 'Edit picture';

  @override
  String get settingsShakeFeedbackTitle => 'Shake for feedback';

  @override
  String get settingsShakeFeedbackSubtitle => 'Shake the phone to write to us';

  @override
  String get feedbackRetryAction => 'Try again';

  @override
  String get feedbackThisPage => 'this page';

  @override
  String get feedbackPlatformAndroid => 'Android';

  @override
  String get feedbackPlatformIos => 'iOS';

  @override
  String get feedbackShakeSaveFailed => 'We could not save the switch.';

  @override
  String diaryCalendarHitDays(String hits, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$hits of $count days',
      one: '$hits of 1 day',
    );
    return '$_temp0';
  }

  @override
  String get diaryCalendarOnTarget => 'on target';

  @override
  String get diaryCalendarNoCountedDays => 'No day counted yet';

  @override
  String get diaryCalendarLoadFailed => 'We could not load the days.';

  @override
  String diaryCalendarSectionEnd(String date) {
    return 'Run until $date';
  }

  @override
  String get diaryCalendarPlanned => 'planned';

  @override
  String get diaryCalendarPlanMissed => 'Plan open';
}
