import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @homeInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get homeInventory;

  /// No description provided for @homeShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get homeShopping;

  /// No description provided for @homeCalories.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get homeCalories;

  /// No description provided for @homeCookbook.
  ///
  /// In en, this message translates to:
  /// **'Cookbook'**
  String get homeCookbook;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// No description provided for @homeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfile;

  /// No description provided for @homeProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get homeProgress;

  /// No description provided for @homeMenuTool.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenuTool;

  /// No description provided for @aiChefIdeaTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe idea'**
  String get aiChefIdeaTitle;

  /// No description provided for @aiChefUseInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory first'**
  String get aiChefUseInventoryTitle;

  /// No description provided for @aiChefUseInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We use what you have at home first.'**
  String get aiChefUseInventorySubtitle;

  /// No description provided for @aiChefWishesLabel.
  ///
  /// In en, this message translates to:
  /// **'Wishes'**
  String get aiChefWishesLabel;

  /// No description provided for @aiChefWishesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. salmon, quick'**
  String get aiChefWishesHint;

  /// No description provided for @aiChefExclusionsLabel.
  ///
  /// In en, this message translates to:
  /// **'No way'**
  String get aiChefExclusionsLabel;

  /// No description provided for @aiChefExclusionsAddAction.
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get aiChefExclusionsAddAction;

  /// No description provided for @aiChefExclusionsInputHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. cilantro'**
  String get aiChefExclusionsInputHint;

  /// No description provided for @aiChefExclusionsRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {ingredient}'**
  String aiChefExclusionsRemoveTooltip(String ingredient);

  /// No description provided for @aiChefExclusionsSaveError.
  ///
  /// In en, this message translates to:
  /// **'We could not save your list.'**
  String get aiChefExclusionsSaveError;

  /// No description provided for @aiChefExclusionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load your list.'**
  String get aiChefExclusionsLoadError;

  /// No description provided for @aiChefWishesAddAction.
  ///
  /// In en, this message translates to:
  /// **'Wish'**
  String get aiChefWishesAddAction;

  /// No description provided for @aiChefMustUseLabel.
  ///
  /// In en, this message translates to:
  /// **'Must go in'**
  String get aiChefMustUseLabel;

  /// No description provided for @aiChefMustUseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your inventory'**
  String get aiChefMustUseSearchHint;

  /// No description provided for @aiChefMustUseOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Longest in stock'**
  String get aiChefMustUseOldestFirst;

  /// No description provided for @aiChefMustUseDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{1 day} other{{days} days}}'**
  String aiChefMustUseDays(int days);

  /// No description provided for @aiChefMustUseApply.
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String aiChefMustUseApply(int count);

  /// No description provided for @aiChefMustUseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your inventory is empty.'**
  String get aiChefMustUseEmpty;

  /// No description provided for @aiChefMustUseLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load your inventory.'**
  String get aiChefMustUseLoadError;

  /// No description provided for @aiChefGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Suggest a recipe'**
  String get aiChefGenerateAction;

  /// No description provided for @aiChefGeneratingTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'re putting a recipe together …'**
  String get aiChefGeneratingTitle;

  /// No description provided for @aiChefSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save to cookbook'**
  String get aiChefSaveAction;

  /// No description provided for @aiChefSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to the cookbook.'**
  String get aiChefSaveSuccess;

  /// No description provided for @aiChefSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save recipe.'**
  String get aiChefSaveError;

  /// No description provided for @productSearchHubAiAction.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get productSearchHubAiAction;

  /// No description provided for @productSearchHubCreateOwnAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get productSearchHubCreateOwnAction;

  /// No description provided for @productSearchHubSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, brand…'**
  String get productSearchHubSearchHint;

  /// No description provided for @productSearchHubClearSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get productSearchHubClearSearchAction;

  /// No description provided for @productSearchHubSearchLoading.
  ///
  /// In en, this message translates to:
  /// **'Searching products'**
  String get productSearchHubSearchLoading;

  /// No description provided for @productSearchHubSearchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Product search failed.'**
  String get productSearchHubSearchLoadFailed;

  /// No description provided for @productSearchHubSearchRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get productSearchHubSearchRetryAction;

  /// No description provided for @productSearchHubSearchEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No matching products found.'**
  String get productSearchHubSearchEmptyState;

  /// Shown instead of the empty search result while the device is offline.
  ///
  /// In en, this message translates to:
  /// **'No search without a connection. The search runs again once you are online.'**
  String get productSearchHubSearchOfflineState;

  /// No description provided for @eatPageAmountUnknown.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get eatPageAmountUnknown;

  /// No description provided for @productSearchHubMissingNutritionHint.
  ///
  /// In en, this message translates to:
  /// **'Required values are missing. Every EU nutrition label lists them.'**
  String get productSearchHubMissingNutritionHint;

  /// No description provided for @productEditorPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Two photos fill in the product. You only check it.'**
  String get productEditorPhotosHint;

  /// No description provided for @productEditorFrontPhoto.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get productEditorFrontPhoto;

  /// No description provided for @productEditorCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get productEditorCreateAction;

  /// No description provided for @productEditorSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get productEditorSaveAction;

  /// No description provided for @productEditorSaveChangesAction.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get productEditorSaveChangesAction;

  /// Title of the question before a new product with unsaved input is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard the product?'**
  String get productEditorDiscardNewQuestion;

  /// Body of the question before a new product is discarded.
  ///
  /// In en, this message translates to:
  /// **'We do not save the product.'**
  String get productEditorDiscardNewConsequence;

  /// Body of the question before the product editor is left with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'The product stays as it was.'**
  String get productEditorDiscardChangesConsequence;

  /// No description provided for @productEditorDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get productEditorDoneAction;

  /// No description provided for @productEditorFrontPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Name, brand, size'**
  String get productEditorFrontPhotoHint;

  /// No description provided for @productEditorNutritionTablePhoto.
  ///
  /// In en, this message translates to:
  /// **'Nutrition table'**
  String get productEditorNutritionTablePhoto;

  /// No description provided for @productEditorNutritionTablePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Nutrition values'**
  String get productEditorNutritionTablePhotoHint;

  /// No description provided for @productEditorPhotoReading.
  ///
  /// In en, this message translates to:
  /// **'Reading …'**
  String get productEditorPhotoReading;

  /// No description provided for @productEditorMissing.
  ///
  /// In en, this message translates to:
  /// **'Still missing: {fields}'**
  String productEditorMissing(String fields);

  /// No description provided for @productEditorMissingValues.
  ///
  /// In en, this message translates to:
  /// **'{count} nutrition values'**
  String productEditorMissingValues(int count);

  /// No description provided for @productEditorMissingBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode – scan or “Has none”'**
  String get productEditorMissingBarcode;

  /// No description provided for @productMissingValuesHint.
  ///
  /// In en, this message translates to:
  /// **'Missing: {values} – add'**
  String productMissingValuesHint(String values);

  /// No description provided for @productPieceWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Grams per piece'**
  String get productPieceWeightLabel;

  /// Label before the choice between the serving the nutrition table read and the piece the package front read.
  ///
  /// In en, this message translates to:
  /// **'Serving'**
  String get productServingChoiceLabel;

  /// Chip of a serving without a name in the serving choice, such as "25 g".
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String productServingAmount(String amount, String unit);

  /// No description provided for @productEditorPhotoReadName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productEditorPhotoReadName;

  /// No description provided for @productEditorPhotoReadValues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 value} other{{count} values}}'**
  String productEditorPhotoReadValues(int count);

  /// No description provided for @productEditorPhotoRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get productEditorPhotoRead;

  /// No description provided for @productEditorPhotoRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get productEditorPhotoRetake;

  /// No description provided for @productEditorScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get productEditorScanBarcode;

  /// No description provided for @productEditorNoBarcode.
  ///
  /// In en, this message translates to:
  /// **'Has none'**
  String get productEditorNoBarcode;

  /// No description provided for @productEditorBarcodeFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Found on the photo'**
  String get productEditorBarcodeFromPhoto;

  /// No description provided for @productEditorBarcodeFromAi.
  ///
  /// In en, this message translates to:
  /// **'Read by the AI, please check'**
  String get productEditorBarcodeFromAi;

  /// No description provided for @productEditorBarcodeMissing.
  ///
  /// In en, this message translates to:
  /// **'No barcode on the photos'**
  String get productEditorBarcodeMissing;

  /// No description provided for @productEditorCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not take the photo.'**
  String get productEditorCameraFailed;

  /// No description provided for @productEditorCameraUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device cannot take photos.'**
  String get productEditorCameraUnsupported;

  /// No description provided for @productEditorPhotosNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The photos could not be stored. The product is saved without them.'**
  String get productEditorPhotosNotSaved;

  /// No description provided for @productEditorPhotoLost.
  ///
  /// In en, this message translates to:
  /// **'The photo didn\'t reach us. Please take it again.'**
  String get productEditorPhotoLost;

  /// No description provided for @photoUploadQueued.
  ///
  /// In en, this message translates to:
  /// **'Photos will be uploaded later.'**
  String get photoUploadQueued;

  /// No description provided for @productEditorTakeNutritionTablePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photograph the nutrition table'**
  String get productEditorTakeNutritionTablePhoto;

  /// No description provided for @productSearchHubStoredInVorrat.
  ///
  /// In en, this message translates to:
  /// **'{name} is in stock'**
  String productSearchHubStoredInVorrat(String name);

  /// No description provided for @inventoryRestToStockNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get inventoryRestToStockNo;

  /// No description provided for @inventoryRestToStockYes.
  ///
  /// In en, this message translates to:
  /// **'To stock'**
  String get inventoryRestToStockYes;

  /// Question of the dialog shown when stock items run low, below the picture and name of each.
  ///
  /// In en, this message translates to:
  /// **'Put it on the shopping list?'**
  String get inventoryLowStockQuestion;

  /// Line under the name of a food in the low-stock dialog, of which a little is left.
  ///
  /// In en, this message translates to:
  /// **'Stock is running low'**
  String get inventoryLowStockRunningLow;

  /// Line under the name of a food in the low-stock dialog, of which nothing is left.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get inventoryLowStockEmpty;

  /// Confirm button of the low-stock dialog that adds the item to the shopping list.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get inventoryLowStockAddAction;

  /// Dismiss button of the low-stock dialog.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get inventoryLowStockSkipAction;

  /// No description provided for @inventoryPackChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Take from inventory?'**
  String get inventoryPackChoiceTitle;

  /// No description provided for @inventoryPackChoiceSkip.
  ///
  /// In en, this message translates to:
  /// **'Don\'t take'**
  String get inventoryPackChoiceSkip;

  /// No description provided for @productSearchHubRecentlySelectedLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading recent products'**
  String get productSearchHubRecentlySelectedLoading;

  /// No description provided for @productSearchHubRecentlySelectedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent products.'**
  String get productSearchHubRecentlySelectedLoadFailed;

  /// No description provided for @productSearchHubRecentlySelectedRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get productSearchHubRecentlySelectedRetryAction;

  /// No description provided for @productSearchHubRecentlySelectedEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Your latest foods will show up here.'**
  String get productSearchHubRecentlySelectedEmptyState;

  /// Hint in the empty search field when the cook searches in the diary (Essen).
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get productSearchHintEat;

  /// Hint in the empty search field when the cook adds foods to the Vorrat.
  ///
  /// In en, this message translates to:
  /// **'Fill up your stock'**
  String get productSearchHintInventory;

  /// Hint in the empty search field when the cook searches to combine a food into a meal (Kombinieren).
  ///
  /// In en, this message translates to:
  /// **'What goes with it?'**
  String get productSearchHintCombine;

  /// Hint in the empty search field for a receipt line; {line} is the receipt text of the line, e.g. HAFERFL ZART.
  ///
  /// In en, this message translates to:
  /// **'What is {line}?'**
  String productSearchHintReceiptLine(String line);

  /// Hint in the empty search field for a recipe line; the line already names the food it needs, so the hint only asks to search.
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get productSearchHintRecipe;

  /// Hint in the empty search field when a wrong product of a Vorrat item is replaced by another product.
  ///
  /// In en, this message translates to:
  /// **'Replace with what?'**
  String get productSearchHintReplace;

  /// Button that finishes replacing a product: in the search form, on the AI page, and in the short question that asks before a generic food replaces an item (productSearchReplaceQuestion). Its other button is productSearchReplaceCancel.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get productSearchReplaceAction;

  /// Quiet button beside productSearchReplaceAction in the short question that asks before a generic food replaces an item; it closes the question and leaves the search as it was.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get productSearchReplaceCancel;

  /// Question in the short dialog before a generic food replaces an item. {oldName} is the item's name, {newName} the generic food's name, both as their rows name them; the names may contain commas, so they are not quoted.
  ///
  /// In en, this message translates to:
  /// **'Replace {oldName} with {newName}?'**
  String productSearchReplaceQuestion(String oldName, String newName);

  /// One sentence in the short dialog before a generic food replaces an item whose amount is known. {amount} is the ready-formatted amount with its unit or piece word, e.g. 1 piece, 1.5 kg, 500 g; {food} is the generic food's name; amountIsOne is one when the number shown is exactly 1 (1 piece, 1 kg, 1 l), otherwise other; {kcal} is the whole kcal of the generic food; {unit} is g or ml, the basis of the kcal.
  ///
  /// In en, this message translates to:
  /// **'Afterwards {amount} of {food} {amountIsOne, select, one{is} other{are}} in stock, {kcal} kcal per 100 {unit}.'**
  String productSearchReplaceAfterAmount(
    String amount,
    String food,
    String amountIsOne,
    String kcal,
    String unit,
  );

  /// One sentence in the short dialog before a generic food replaces an item whose amount cannot be known yet. {food} is the generic food's name; {kcal} is its whole kcal; {unit} is g or ml, the basis of the kcal.
  ///
  /// In en, this message translates to:
  /// **'{food} has {kcal} kcal per 100 {unit}.'**
  String productSearchReplaceKcalOnly(String food, String kcal, String unit);

  /// Hint in the empty search field after at least one food was collected, so the cook adds more.
  ///
  /// In en, this message translates to:
  /// **'Anything else?'**
  String get productSearchHintMore;

  /// Hint in the empty search field while the microphone listens.
  ///
  /// In en, this message translates to:
  /// **'We are listening …'**
  String get productSearchHintListening;

  /// Screen reader label of the button that closes the camera under the search field.
  ///
  /// In en, this message translates to:
  /// **'Close camera'**
  String get productSearchCloseCamera;

  /// How many of a product a receipt line holds, such as 2x.
  ///
  /// In en, this message translates to:
  /// **'{quantity}x'**
  String receiptLineQuantity(num quantity);

  /// Label above the printed text of the receipt line a product search is for.
  ///
  /// In en, this message translates to:
  /// **'From the receipt'**
  String get productSearchFromReceipt;

  /// Hint in the camera picture that reads a barcode.
  ///
  /// In en, this message translates to:
  /// **'Hold a barcode in view'**
  String get barcodeCameraHint;

  /// Read out for the button that turns on the lamp of the barcode camera.
  ///
  /// In en, this message translates to:
  /// **'Turn on the flashlight'**
  String get barcodeLampOn;

  /// Read out for the button that turns off the lamp of the barcode camera.
  ///
  /// In en, this message translates to:
  /// **'Turn off the flashlight'**
  String get barcodeLampOff;

  /// Shown in place of the camera picture while the app may not use the camera.
  ///
  /// In en, this message translates to:
  /// **'We need the camera to scan.'**
  String get barcodeCameraNeeded;

  /// Button that asks for the camera permission or opens the phone settings.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get barcodeCameraAllow;

  /// Shown in place of the camera picture when the camera does not start.
  ///
  /// In en, this message translates to:
  /// **'The camera is not working right now. Close it and try again.'**
  String get barcodeCameraFailed;

  /// Button in the product search that opens the barcode scan; shows its text only while the field is empty and nothing is collected.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get productSearchScanAction;

  /// Heading of the recently picked foods on the empty product search page.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get productSearchRecent;

  /// What the kcal in the bar at a food picture hold for: 100 g. Read by the screen reader, also shown as a basis label.
  ///
  /// In en, this message translates to:
  /// **'per 100 g'**
  String get commonPer100g;

  /// What the kcal in the bar at a food picture hold for: 100 ml. Read by the screen reader, also shown as a basis label.
  ///
  /// In en, this message translates to:
  /// **'per 100 ml'**
  String get commonPer100ml;

  /// Heading above the brand hits of a typed product search, shown only when a brand hit stands below it.
  ///
  /// In en, this message translates to:
  /// **'Specific brand'**
  String get productSearchBrandHeading;

  /// Name of a hit without a brand, shown instead of an empty name.
  ///
  /// In en, this message translates to:
  /// **'No brand'**
  String get productSearchNoBrand;

  /// Fat value of a food row or the bar, with its letter F; {value} is the number or the missing value sign. The number carries the fixed macro colour, the letter does not.
  ///
  /// In en, this message translates to:
  /// **'F {value}'**
  String productSearchMacroFat(String value);

  /// Carbohydrate value of a food row, with its letter (KH in German, C in English); {value} is the number or the missing value sign.
  ///
  /// In en, this message translates to:
  /// **'C {value}'**
  String productSearchMacroCarbs(String value);

  /// Protein value of a food row, with its letter (E in German, P in English); {value} is the number or the missing value sign.
  ///
  /// In en, this message translates to:
  /// **'P {value}'**
  String productSearchMacroProtein(String value);

  /// Shown in place of a value the food does not have (never 0), e.g. a missing fat value.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get productSearchNoValue;

  /// Kcal value of a food on its row, in the bar or in the list; {kcal} is the rounded number.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String productSearchKcal(String kcal);

  /// What the kcal of a search row hold for when an amount was typed, read by the screen reader, e.g. "for 200 g"; {amount} is already formatted.
  ///
  /// In en, this message translates to:
  /// **'for {amount}'**
  String productSearchForAmount(String amount);

  /// Stock text of a food that lies in the Vorrat with something left, in the accent colour; {amount} is the amount left, e.g. 500 g or 6 Stück.
  ///
  /// In en, this message translates to:
  /// **'{amount} in stock'**
  String productSearchStock(String amount);

  /// Shown in the product search when the Vorrat failed to load.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your stock.'**
  String get productSearchStockLoadFailed;

  /// Package of a food in the search, e.g. 6 × 1,5 l; {count} is the number of packages, {size} the size of one package.
  ///
  /// In en, this message translates to:
  /// **'{count} × {size}'**
  String productSearchPackageCount(int count, String size);

  /// First line of the bar when the cook eats: the food collected last with its amount.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount}'**
  String productSearchBarItem(String name, String amount);

  /// Second line of the bar when the cook eats and more than one food is collected; {kcal} is the sum.
  ///
  /// In en, this message translates to:
  /// **'total {kcal} kcal'**
  String productSearchBarTotal(String kcal);

  /// Button in the bar that saves all collected foods into the diary.
  ///
  /// In en, this message translates to:
  /// **'To diary'**
  String get productSearchSaveDiary;

  /// Button in the bar and the list that saves all collected foods into the Vorrat.
  ///
  /// In en, this message translates to:
  /// **'To stock'**
  String get productSearchSaveStock;

  /// Second line of the bar in the Vorrat for a pack that was collected last; {count} is the number of packs, {size} the size of one pack, e.g. 500 g.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pack, {size}} other{{count} packs, {size}}}'**
  String productSearchBarPackage(int count, String size);

  /// Second line of the bar in the Vorrat for pieces that were collected last; {count} is the number of pieces, {size} the weight of one piece, e.g. 125 g.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece, {size}} other{{count} pieces, {size}}}'**
  String productSearchBarPieces(int count, String size);

  /// Button in the diary list with the kcal sum of all collected foods.
  ///
  /// In en, this message translates to:
  /// **'To diary {kcal} kcal'**
  String productSearchListSaveDiaryKcal(String kcal);

  /// Row at the end of the collection list in the diary or the Vorrat; it goes back to the search.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get productSearchMoreRow;

  /// Amount of a pack food in the Vorrat list; its size stands in its own row (productSearchListPerAmount).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pack} other{{count} packs}}'**
  String productSearchListPackages(int count);

  /// Second amount line in the Vorrat list for packs or pieces: the size of one unit, e.g. je 250 g.
  ///
  /// In en, this message translates to:
  /// **'per {amount}'**
  String productSearchListPerAmount(String amount);

  /// Amount of a food counted in pieces in the Vorrat list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String productSearchListPieces(int count);

  /// Hint in the diary list when the amount is more than what the own pack has left in the Vorrat; {amount} is what is left.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} left'**
  String productSearchOnlyLeft(String amount);

  /// Title of the sheet that asks the amount of a food without pack or piece when the plus is tapped in the Vorrat; {food} is the food name.
  ///
  /// In en, this message translates to:
  /// **'How much {food}?'**
  String productSearchAmountTitle(String food);

  /// Main button of a food's page while foods are collected, and of the amount sheet; puts the food on the collection list.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get productSearchCollectAddAction;

  /// Main button of an amount sheet in the collection list that takes over the new amount.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get productSearchApplyAction;

  /// Segment of the unit switch in the amount sheet of a food for the Vorrat: counts in pieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get productSearchUnitPieces;

  /// Segment of the unit switch in the amount sheet of a food for the Vorrat: counts in grams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get productSearchUnitGrams;

  /// Line below the amount field in the sheet after a piece count; {amount} is the weight of all pieces, e.g. 750 g.
  ///
  /// In en, this message translates to:
  /// **'total {amount}'**
  String productSearchSheetTotal(String amount);

  /// Line below the amount field in the sheet after a gram amount; {count} is the rounded number of pieces, at least 1.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{about 1 piece} other{about {count} pieces}}'**
  String productSearchSheetApprox(int count);

  /// Title of the confirm dialog when the cook leaves the search with foods collected.
  ///
  /// In en, this message translates to:
  /// **'Discard what you collected?'**
  String get productSearchDiscardTitle;

  /// Safe button of the dialog that asks before the collected foods are discarded when leaving the search.
  ///
  /// In en, this message translates to:
  /// **'Keep collecting'**
  String get productSearchDiscardKeepAction;

  /// Sentence in the confirm dialog when leaving the search from the diary with foods collected; {count} is the number of collected foods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{We won\'t log the food.} other{We won\'t log the {count} foods.}}'**
  String productSearchDiscardDiary(int count);

  /// Sentence in the confirm dialog when leaving the search from the Vorrat with foods collected; {count} is the number of collected foods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{We won\'t put the food into stock.} other{We won\'t put the {count} foods into stock.}}'**
  String productSearchDiscardStock(int count);

  /// Message shown when saving the collected foods to the diary fails; the foods not saved stay collected.
  ///
  /// In en, this message translates to:
  /// **'We could not log the foods in your diary. What is still missing stays collected.'**
  String get productSearchSaveDiaryFailed;

  /// Message shown when saving the collected foods to the Vorrat fails; the foods not saved stay collected.
  ///
  /// In en, this message translates to:
  /// **'We could not put the foods into stock. What is still missing stays collected.'**
  String get productSearchSaveStockFailed;

  /// Second line of a search row whose food lacks kcal, fat, carbs or protein.
  ///
  /// In en, this message translates to:
  /// **'Nutrition missing'**
  String get productSearchNutritionMissing;

  /// Screen reader label of the pencil on a search row whose food lacks values; {food} is the name as the row shows it.
  ///
  /// In en, this message translates to:
  /// **'Complete {food}'**
  String productSearchLabelFillIn(String food);

  /// Title of the sheet that picks the days for planning the collected foods; {count} is the number of collected foods.
  ///
  /// In en, this message translates to:
  /// **'Plan · {count, plural, =1{1 food} other{{count} foods}}'**
  String productSearchPlanDaysTitle(int count);

  /// Title of the sheet that picks the days for planning one collected food; {food} is the food's name.
  ///
  /// In en, this message translates to:
  /// **'Plan · {food}'**
  String productSearchPlanDaysTitleFood(String food);

  /// Message shown when planning the collected foods fails; the foods not planned stay collected.
  ///
  /// In en, this message translates to:
  /// **'We could not plan the foods. What is still missing stays collected.'**
  String get productSearchPlanFailed;

  /// Snack bar shown after the collected foods were planned on one day; {day} is the day as the app shows it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 food planned for {day}} other{{count} foods planned for {day}}}'**
  String productSearchPlanDaySaved(int count, String day);

  /// Snack bar shown after the collected foods were planned on two or more days; {count} is the number of foods, {days} the number of days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 food planned for {days} days} other{{count} foods planned for {days} days}}'**
  String productSearchPlanDaysSaved(int count, int days);

  /// Screen reader label of the plus on a search row; {food} is the name as the row shows it.
  ///
  /// In en, this message translates to:
  /// **'Add {food}'**
  String productSearchLabelAdd(String food);

  /// Screen reader label of the check mark on a row whose food is already collected; {food} is the name as the row shows it.
  ///
  /// In en, this message translates to:
  /// **'{food} is added'**
  String productSearchLabelInCollection(String food);

  /// Screen reader label of the left part of the bar, which opens the list; {count} is the number of collected foods.
  ///
  /// In en, this message translates to:
  /// **'Open list, {count} collected'**
  String productSearchLabelOpenList(int count);

  /// Screen reader label of the amount of a food in the diary list; {food} is the food name.
  ///
  /// In en, this message translates to:
  /// **'Change amount of {food}'**
  String productSearchLabelChangeAmount(String food);

  /// Screen reader label of the amount of a food in the Vorrat list; {food} is the food name.
  ///
  /// In en, this message translates to:
  /// **'Change number of {food}'**
  String productSearchLabelChangeCount(String food);

  /// Screen reader label of the x in the collection list; {food} is the food name.
  ///
  /// In en, this message translates to:
  /// **'Remove {food}'**
  String productSearchLabelRemove(String food);

  /// Screen reader label of the back arrow of the collection list.
  ///
  /// In en, this message translates to:
  /// **'Back to search'**
  String get productSearchLabelBackToSearch;

  /// Screen reader label of the back arrow of the product search.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get productSearchLabelBack;

  /// One macro of a search row as the screen reader reads it, in the row's order after the kcal: the label (Fett, Kohlenhydrate, Eiweiß) and the grams without a unit, e.g. "Fett 0,5" (K40). {label} is the translated label; {grams} is the formatted number.
  ///
  /// In en, this message translates to:
  /// **'{label} {grams}'**
  String productSearchLabelMacro(String label, String grams);

  /// No description provided for @inventoryPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryPageTitle;

  /// No description provided for @inventorySortAction.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get inventorySortAction;

  /// No description provided for @inventoryQuickFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryQuickFilterAll;

  /// No description provided for @inventoryQuickFilterPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get inventoryQuickFilterPlanned;

  /// No description provided for @inventoryQuickFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get inventoryQuickFilterOpen;

  /// No description provided for @inventoryQuickFilterMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get inventoryQuickFilterMeals;

  /// No description provided for @inventoryQuickFilterLow.
  ///
  /// In en, this message translates to:
  /// **'Almost empty'**
  String get inventoryQuickFilterLow;

  /// No description provided for @inventoryRowOfAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String inventoryRowOfAmount(String amount);

  /// Amount in kilograms, used for 1000 g and more on several cooking pages, e.g. '1.5 kg'.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg'**
  String stockAmountKilograms(String amount);

  /// Amount in liters, used for 1000 ml and more on several cooking pages.
  ///
  /// In en, this message translates to:
  /// **'{amount} l'**
  String stockAmountLiters(String amount);

  /// Big question above the stock counter on the stock amount page, asking how much of a food is at home.
  ///
  /// In en, this message translates to:
  /// **'How many do you have?'**
  String get stockAmountCountQuestion;

  /// Caption under the food name on the stock amount page, showing the package size, e.g. 'Pack 500 g'.
  ///
  /// In en, this message translates to:
  /// **'Pack {size}'**
  String stockAmountPack(String size);

  /// Line under the stock counter when the stock covers the recipe need; {need} and {rest} are formatted amounts.
  ///
  /// In en, this message translates to:
  /// **'The recipe needs {need}. The rest, {rest}, stays in stock.'**
  String stockAmountNeedRest(String need, String rest);

  /// Line under the stock counter when the recipe uses the whole stock; {need} is a formatted amount.
  ///
  /// In en, this message translates to:
  /// **'The recipe needs all of it: {need}.'**
  String stockAmountNeedAll(String need);

  /// Warning line under the stock counter when the stock is below the recipe need; both are formatted amounts.
  ///
  /// In en, this message translates to:
  /// **'The recipe needs {need}. You are {missing} short.'**
  String stockAmountMissing(String need, String missing);

  /// Folded row on the stock amount page that opens the nutrition table; {kcal} is a formatted number, {unit} is g or ml.
  ///
  /// In en, this message translates to:
  /// **'Nutrition · {kcal} kcal per 100 {unit}'**
  String stockAmountNutrition(String kcal, String unit);

  /// Hint above the disabled apply button on the stock amount page, shown until an amount is entered.
  ///
  /// In en, this message translates to:
  /// **'Enter how much you have.'**
  String get stockAmountEnterValue;

  /// Tooltip of the minus button of the stock counter on the stock amount page.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get stockAmountLess;

  /// Tooltip of the plus button of the stock counter on the stock amount page.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get stockAmountMore;

  /// Hint of the optional grams-per-piece field on the stock amount page; the field suffix already says 'g pro Stück'.
  ///
  /// In en, this message translates to:
  /// **'Weight, if you know it'**
  String get stockAmountPieceWeightHint;

  /// No description provided for @inventoryRowPlanMissing.
  ///
  /// In en, this message translates to:
  /// **'{amount} missing'**
  String inventoryRowPlanMissing(String amount);

  /// No description provided for @inventoryRowPlanned.
  ///
  /// In en, this message translates to:
  /// **'{amount} planned'**
  String inventoryRowPlanned(String amount);

  /// No description provided for @inventoryRowLow.
  ///
  /// In en, this message translates to:
  /// **'almost empty'**
  String get inventoryRowLow;

  /// No description provided for @inventoryRowMealFromRecipe.
  ///
  /// In en, this message translates to:
  /// **'From recipe · {left} of {total} portions'**
  String inventoryRowMealFromRecipe(String left, int total);

  /// Row in the Vorrat for a meal cooked in the Kochmodus: how many of its portions are still there.
  ///
  /// In en, this message translates to:
  /// **'Cooked · {left} of {total} portions'**
  String inventoryRowMealCooked(String left, int total);

  /// Row in the Vorrat for a meal cooked in the Kochmodus and served in pieces: how many pieces are still there.
  ///
  /// In en, this message translates to:
  /// **'Cooked · {left} of {total} pieces'**
  String inventoryRowMealCookedPieces(String left, int total);

  /// No description provided for @inventoryRowMealCombined.
  ///
  /// In en, this message translates to:
  /// **'Combined · {left} of {total} portions'**
  String inventoryRowMealCombined(String left, int total);

  /// No description provided for @inventoryMealInPot.
  ///
  /// In en, this message translates to:
  /// **'In the pot'**
  String get inventoryMealInPot;

  /// No description provided for @inventoryRowMealMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient missing} other{{count} ingredients missing}}'**
  String inventoryRowMealMissing(int count);

  /// No description provided for @inventorySortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get inventorySortNewestFirst;

  /// No description provided for @inventorySortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get inventorySortOldestFirst;

  /// No description provided for @inventorySortLeastFirst.
  ///
  /// In en, this message translates to:
  /// **'Least first'**
  String get inventorySortLeastFirst;

  /// No description provided for @inventorySortMostFirst.
  ///
  /// In en, this message translates to:
  /// **'Most first'**
  String get inventorySortMostFirst;

  /// No description provided for @inventoryActionManualSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get inventoryActionManualSearch;

  /// No description provided for @inventoryActionAiSuggestion.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get inventoryActionAiSuggestion;

  /// No description provided for @inventoryActionUploadImagePdf.
  ///
  /// In en, this message translates to:
  /// **'Upload image/PDF'**
  String get inventoryActionUploadImagePdf;

  /// No description provided for @inventoryDockAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryDockAddAction;

  /// No description provided for @inventoryDockReceiptTool.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get inventoryDockReceiptTool;

  /// No description provided for @inventoryAddManualSearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Find a food by name or brand'**
  String get inventoryAddManualSearchDescription;

  /// No description provided for @inventoryAddAiDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe a food and the AI estimates its nutrition'**
  String get inventoryAddAiDescription;

  /// No description provided for @inventoryAddCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your own product, from photos or by hand'**
  String get inventoryAddCreateDescription;

  /// No description provided for @inventoryAddUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Read a receipt from an image or PDF'**
  String get inventoryAddUploadDescription;

  /// No description provided for @inventoryReceiptPhotoAction.
  ///
  /// In en, this message translates to:
  /// **'Photograph receipt'**
  String get inventoryReceiptPhotoAction;

  /// No description provided for @inventoryReceiptPhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the receipt with the camera'**
  String get inventoryReceiptPhotoDescription;

  /// No description provided for @inventorySharedReceiptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan shared receipt?'**
  String get inventorySharedReceiptConfirmTitle;

  /// No description provided for @inventorySharedReceiptConfirmSingleMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to scan this shared file as a receipt?'**
  String get inventorySharedReceiptConfirmSingleMessage;

  /// No description provided for @inventorySharedReceiptConfirmMultipleMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to scan {count} shared files as receipts?'**
  String inventorySharedReceiptConfirmMultipleMessage(int count);

  /// No description provided for @inventorySharedReceiptConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get inventorySharedReceiptConfirmAction;

  /// No description provided for @inventoryReceiptReviewEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get inventoryReceiptReviewEditAction;

  /// No description provided for @inventoryReceiptReviewFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get inventoryReceiptReviewFieldName;

  /// No description provided for @inventoryReceiptReviewFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryReceiptReviewFieldQuantity;

  /// No description provided for @inventoryReceiptReviewFieldWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get inventoryReceiptReviewFieldWeightUnit;

  /// No description provided for @inventoryReceiptReviewWeightUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get inventoryReceiptReviewWeightUnitPiece;

  /// No description provided for @inventoryUnitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get inventoryUnitGram;

  /// No description provided for @inventoryUnitMilliliter.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get inventoryUnitMilliliter;

  /// No description provided for @inventoryUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'pc'**
  String get inventoryUnitPiece;

  /// No description provided for @inventoryReceiptReviewFieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get inventoryReceiptReviewFieldBrand;

  /// No description provided for @inventoryReceiptReviewInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid numbers.'**
  String get inventoryReceiptReviewInvalidNumber;

  /// No description provided for @inventoryReceiptReviewManualDataSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get inventoryReceiptReviewManualDataSaveAction;

  /// No description provided for @inventoryReceiptReviewManualDataRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a product, scan a barcode, or add nutrition.'**
  String get inventoryReceiptReviewManualDataRequired;

  /// No description provided for @inventoryReceiptReviewCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inventoryReceiptReviewCancelAction;

  /// No description provided for @inventoryReceiptReviewSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get inventoryReceiptReviewSaveAction;

  /// No description provided for @inventoryListModeByReceipt.
  ///
  /// In en, this message translates to:
  /// **'By receipt'**
  String get inventoryListModeByReceipt;

  /// No description provided for @inventoryViewStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get inventoryViewStock;

  /// No description provided for @inventoryViewHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get inventoryViewHistory;

  /// No description provided for @inventoryActivityLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading history…'**
  String get inventoryActivityLoading;

  /// No description provided for @inventoryActivityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load history.'**
  String get inventoryActivityLoadFailed;

  /// No description provided for @inventoryActivityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No inventory history yet'**
  String get inventoryActivityEmptyTitle;

  /// No description provided for @inventoryActivityActorFallback.
  ///
  /// In en, this message translates to:
  /// **'Household member'**
  String get inventoryActivityActorFallback;

  /// No description provided for @inventoryActivityPieceAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount, plural, =1{1 item} other{{amount} items}}'**
  String inventoryActivityPieceAmount(int amount);

  /// No description provided for @inventoryActivityItemAdded.
  ///
  /// In en, this message translates to:
  /// **'{actor} added {amount} of {item}.'**
  String inventoryActivityItemAdded(String actor, String item, String amount);

  /// No description provided for @inventoryActivityItemConsumed.
  ///
  /// In en, this message translates to:
  /// **'{actor} ate {amount} of {item}.'**
  String inventoryActivityItemConsumed(
    String actor,
    String item,
    String amount,
  );

  /// No description provided for @inventoryActivityItemDiscarded.
  ///
  /// In en, this message translates to:
  /// **'{actor} discarded {amount} of {item}.'**
  String inventoryActivityItemDiscarded(
    String actor,
    String item,
    String amount,
  );

  /// No description provided for @inventoryActivityItemDeleted.
  ///
  /// In en, this message translates to:
  /// **'{actor} deleted {amount} of {item}.'**
  String inventoryActivityItemDeleted(String actor, String item, String amount);

  /// No description provided for @inventoryActivityItemRestored.
  ///
  /// In en, this message translates to:
  /// **'{actor} restored {amount} of {item}.'**
  String inventoryActivityItemRestored(
    String actor,
    String item,
    String amount,
  );

  /// No description provided for @inventoryActivityItemUsedInPreparedMeal.
  ///
  /// In en, this message translates to:
  /// **'{actor} used {amount} of {item} for a prepared meal.'**
  String inventoryActivityItemUsedInPreparedMeal(
    String actor,
    String item,
    String amount,
  );

  /// No description provided for @inventoryActivityItemReturnedFromPreparedMeal.
  ///
  /// In en, this message translates to:
  /// **'{actor} returned {amount} of {item} from a prepared meal.'**
  String inventoryActivityItemReturnedFromPreparedMeal(
    String actor,
    String item,
    String amount,
  );

  /// No description provided for @inventorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get inventorySearchHint;

  /// No description provided for @inventorySearchClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get inventorySearchClearAction;

  /// No description provided for @inventoryViewListAction.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get inventoryViewListAction;

  /// No description provided for @inventoryViewTilesAction.
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get inventoryViewTilesAction;

  /// No description provided for @inventorySortAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get inventorySortAdded;

  /// No description provided for @inventorySortEaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get inventorySortEaten;

  /// No description provided for @inventorySortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get inventorySortAlphabetical;

  /// No description provided for @inventorySortQuantity.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get inventorySortQuantity;

  /// No description provided for @inventorySortDirectionAlphaAscending.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get inventorySortDirectionAlphaAscending;

  /// No description provided for @inventorySortDirectionAlphaDescending.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get inventorySortDirectionAlphaDescending;

  /// No description provided for @inventoryHideConsumedFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide consumed'**
  String get inventoryHideConsumedFilterTitle;

  /// No description provided for @inventoryReceiptGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get inventoryReceiptGroupTitle;

  /// No description provided for @inventoryReceiptGroupNoReceipt.
  ///
  /// In en, this message translates to:
  /// **'No receipt'**
  String get inventoryReceiptGroupNoReceipt;

  /// No description provided for @inventoryReceiptGroupItems.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get inventoryReceiptGroupItems;

  /// SnackBar after an inventory item is removed without a reason and the whole item is gone. name is the item name.
  ///
  /// In en, this message translates to:
  /// **'{name} removed.'**
  String inventoryItemRemovedMessage(String name);

  /// SnackBar after part of an inventory item is removed. amount is the ready-formatted amount with unit, name is the item name.
  ///
  /// In en, this message translates to:
  /// **'{amount} {name} removed.'**
  String inventoryPartRemovedMessage(String amount, String name);

  /// Error under the amount field when more is entered than the item holds. amount is the ready-formatted amount with unit.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} left.'**
  String inventoryAmountAboveStockMessage(String amount);

  /// Error under the amount field of an item counted in pieces, which may be fractions such as 0.5 pieces, when it is empty, 0 or not a number. Use inventoryAmountInvalidWholeMessage for grams and millilitres.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount above 0.'**
  String get inventoryAmountInvalidMessage;

  /// Error under the amount field of an item measured in grams or millilitres, which are stored as whole numbers, when it is empty, 0 or not a whole number above 0. Use inventoryAmountInvalidMessage for pieces, which may be fractions.
  ///
  /// In en, this message translates to:
  /// **'Please enter a whole number above 0.'**
  String get inventoryAmountInvalidWholeMessage;

  /// No description provided for @inventoryAmountDialogAllRemainingAction.
  ///
  /// In en, this message translates to:
  /// **'All/Rest'**
  String get inventoryAmountDialogAllRemainingAction;

  /// No description provided for @inventoryItemEatSheetDecreasePortionCountAction.
  ///
  /// In en, this message translates to:
  /// **'Decrease portions'**
  String get inventoryItemEatSheetDecreasePortionCountAction;

  /// No description provided for @inventoryItemEatSheetIncreasePortionCountAction.
  ///
  /// In en, this message translates to:
  /// **'Increase portions'**
  String get inventoryItemEatSheetIncreasePortionCountAction;

  /// No description provided for @inventoryItemEatSheetDefaultPortionLabel.
  ///
  /// In en, this message translates to:
  /// **'Portion'**
  String get inventoryItemEatSheetDefaultPortionLabel;

  /// No description provided for @inventoryItemEatSheetUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get inventoryItemEatSheetUnitPiece;

  /// No description provided for @inventoryItemEatSheetInedibleAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtract inedible part'**
  String get inventoryItemEatSheetInedibleAmountLabel;

  /// No description provided for @inventoryItemEatSheetInedibleAmountFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Inedible amount'**
  String get inventoryItemEatSheetInedibleAmountFieldLabel;

  /// No description provided for @inventoryItemEatSheetInedibleAmountError.
  ///
  /// In en, this message translates to:
  /// **'The deducted amount must be smaller than the eaten amount.'**
  String get inventoryItemEatSheetInedibleAmountError;

  /// No description provided for @inventoryItemEatSheetConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'To diary'**
  String get inventoryItemEatSheetConfirmAction;

  /// No description provided for @eatPagePlanIconTooltip.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get eatPagePlanIconTooltip;

  /// No description provided for @eatPageStoreIconTooltip.
  ///
  /// In en, this message translates to:
  /// **'To stock'**
  String get eatPageStoreIconTooltip;

  /// Unit of the eat dock's gram row, the amount is entered in grams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get eatDockGrams;

  /// Unit of the eat dock's volume row, the amount is entered in milliliters.
  ///
  /// In en, this message translates to:
  /// **'Milliliters'**
  String get eatDockMilliliters;

  /// Quick amount chip on the eat dock: one whole package of the food.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get eatDockPackage;

  /// Quick amount chip on the eat dock: half a package.
  ///
  /// In en, this message translates to:
  /// **'½ pack'**
  String get eatDockHalfPackage;

  /// Quick amount chip on the eat dock: a quarter of a package.
  ///
  /// In en, this message translates to:
  /// **'¼ pack'**
  String get eatDockQuarterPackage;

  /// Chip on the eat dock for a remembered portion; {name} is the portion name, {amount} its amount.
  ///
  /// In en, this message translates to:
  /// **'{name} ({amount})'**
  String eatDockPickedPortion(String name, String amount);

  /// Last row of the portion chips on the eat dock; opens the sheet to remember a new portion.
  ///
  /// In en, this message translates to:
  /// **'+ New portion'**
  String get eatDockNewPortionRow;

  /// Title of the sheet where the cook remembers a new portion.
  ///
  /// In en, this message translates to:
  /// **'New portion'**
  String get eatDockNewPortionTitle;

  /// Label of the name field when the cook remembers a new portion.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eatDockPortionName;

  /// Error shown when a remembered portion could not be saved.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save the portion.'**
  String get eatDockSaveFailed;

  /// Error shown when a remembered portion could not be deleted from the eat dock.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the portion'**
  String get eatDockDeleteFailed;

  /// Title of the question before a remembered portion is deleted from the eat dock; {name} is the portion name.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String eatDockDeletePortionQuestion(String name);

  /// Sentence under the title of the dialog that deletes a remembered portion from the eat dock; the diary entries stay.
  ///
  /// In en, this message translates to:
  /// **'We take the portion off your list. Your diary stays as it is.'**
  String get eatDockDeletePortionConsequence;

  /// Confirm button that deletes a remembered portion from the eat dock.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eatDockDeletePortionAction;

  /// Hint on the eat dock that the stock holds only this amount; no full stop on purpose.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} left'**
  String eatDockOnlyLeft(String amount);

  /// Head line of the eat page for a food: brand, then details such as the package size; {brand} and {details} are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{brand} · {details}'**
  String eatPageHeadLine(String brand, String details);

  /// No description provided for @eatPotWeighTitle.
  ///
  /// In en, this message translates to:
  /// **'Pot on the scale'**
  String get eatPotWeighTitle;

  /// No description provided for @eatPotWeighReminder.
  ///
  /// In en, this message translates to:
  /// **'Water may have evaporated since the last weighing. Weigh the pot again so it is right for everyone.'**
  String get eatPotWeighReminder;

  /// No description provided for @eatPotNetWeight.
  ///
  /// In en, this message translates to:
  /// **'− empty pot {tare} g = {net} g in the pot'**
  String eatPotNetWeight(int tare, int net);

  /// No description provided for @eatPotTakeOutHint.
  ///
  /// In en, this message translates to:
  /// **'Then set the scale to 0 and enter the grams you took.'**
  String get eatPotTakeOutHint;

  /// Hint when the weighed pot is not heavier than the empty pot, so no food is in it.
  ///
  /// In en, this message translates to:
  /// **'Not heavier than the empty pot'**
  String get eatPotTooLight;

  /// No description provided for @eatPageRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get eatPageRest;

  /// No description provided for @eatPageRestHint.
  ///
  /// In en, this message translates to:
  /// **'Rest takes everything in the pot, so the sum is right without a scale.'**
  String get eatPageRestHint;

  /// No description provided for @eatPagePlanReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A plan counts only once every row is filled. Until then it is a reminder without kcal.'**
  String get eatPagePlanReminderHint;

  /// No description provided for @eatPageMealPortionGrams.
  ///
  /// In en, this message translates to:
  /// **'{portions} · {grams} g'**
  String eatPageMealPortionGrams(String portions, int grams);

  /// No description provided for @eatPagePotUnit.
  ///
  /// In en, this message translates to:
  /// **'pot'**
  String get eatPagePotUnit;

  /// No description provided for @eatPagePlanAction.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get eatPagePlanAction;

  /// No description provided for @eatPageNutritionTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get eatPageNutritionTitle;

  /// No description provided for @eatPageItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get eatPageItemTitle;

  /// No description provided for @eatPageMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get eatPageMealTitle;

  /// No description provided for @eatPageIngredientMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing – not taken from stock'**
  String get eatPageIngredientMissing;

  /// No description provided for @eatPageIngredientIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored – not counted'**
  String get eatPageIngredientIgnored;

  /// No description provided for @eatPageIngredientNutritionIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Nutrition values incomplete'**
  String get eatPageIngredientNutritionIncomplete;

  /// No description provided for @eatPageReplaceProduct.
  ///
  /// In en, this message translates to:
  /// **'Replace product'**
  String get eatPageReplaceProduct;

  /// No description provided for @eatPageOnShoppingList.
  ///
  /// In en, this message translates to:
  /// **'On the shopping list'**
  String get eatPageOnShoppingList;

  /// No description provided for @eatPageCombineLink.
  ///
  /// In en, this message translates to:
  /// **'Combine with another food'**
  String get eatPageCombineLink;

  /// No description provided for @eatPageCombineAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add food'**
  String get eatPageCombineAdd;

  /// No description provided for @eatPageCombinePickConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get eatPageCombinePickConfirm;

  /// No description provided for @eatPageCombineNoMoreStock.
  ///
  /// In en, this message translates to:
  /// **'Every fitting food from your stock is already in the meal.'**
  String get eatPageCombineNoMoreStock;

  /// No description provided for @eatPageCombineNeedsNutrition.
  ///
  /// In en, this message translates to:
  /// **'This food has no nutrition values to add up.'**
  String get eatPageCombineNeedsNutrition;

  /// No description provided for @eatPageCombineAddFood.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get eatPageCombineAddFood;

  /// No description provided for @eatPageCombineStore.
  ///
  /// In en, this message translates to:
  /// **'Keep in stock'**
  String get eatPageCombineStore;

  /// No description provided for @eatPageMealTotal.
  ///
  /// In en, this message translates to:
  /// **'total {amount}'**
  String eatPageMealTotal(String amount);

  /// No description provided for @inventoryStockAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add to stock (1 package)} other{Add to stock ({count} packages)}}'**
  String inventoryStockAddConfirm(int count);

  /// No description provided for @eatPagePackages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get eatPagePackages;

  /// No description provided for @eatPageRemovePackage.
  ///
  /// In en, this message translates to:
  /// **'One package less'**
  String get eatPageRemovePackage;

  /// No description provided for @eatPageAddPackage.
  ///
  /// In en, this message translates to:
  /// **'One package more'**
  String get eatPageAddPackage;

  /// Confirm button of the Vorrat add sheet when the amount is counted in pieces. Same wording as inventoryStockAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add to stock (1 piece)} other{Add to stock ({count} pieces)}}'**
  String inventoryStockAddPieceConfirm(int count);

  /// Line in the Vorrat add sheet showing the size of one piece, e.g. L or 150 g.
  ///
  /// In en, this message translates to:
  /// **'Piece: {size}'**
  String inventoryStockAddPieceSize(String size);

  /// Label of the piece row on the eat page, above the piece counter.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get eatPagePieces;

  /// Tooltip or semantics label of the minus button for one piece on the eat page.
  ///
  /// In en, this message translates to:
  /// **'One piece less'**
  String get eatPageRemovePiece;

  /// Tooltip or semantics label of the plus button for one piece on the eat page.
  ///
  /// In en, this message translates to:
  /// **'One piece more'**
  String get eatPageAddPiece;

  /// No description provided for @eatPageMealPortions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get eatPageMealPortions;

  /// No description provided for @eatPageMealPerPortion.
  ///
  /// In en, this message translates to:
  /// **'portion {amount}'**
  String eatPageMealPerPortion(String amount);

  /// No description provided for @eatPageMealUnknownValue.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get eatPageMealUnknownValue;

  /// No description provided for @eatPageCombineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Meal to diary'**
  String get eatPageCombineConfirm;

  /// No description provided for @eatPageCombineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the list'**
  String get eatPageCombineRemove;

  /// No description provided for @eatPageCombineAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get eatPageCombineAmount;

  /// No description provided for @eatPageCombineFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log the meal.'**
  String get eatPageCombineFailed;

  /// No description provided for @eatPageWhen.
  ///
  /// In en, this message translates to:
  /// **'{day} · {meal}'**
  String eatPageWhen(String day, String meal);

  /// Button at the top of the eat page, beside the day and meal the food will be logged to. Opens the choice of another day or meal.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get eatPageChangeWhenAction;

  /// No description provided for @eatPagePickDay.
  ///
  /// In en, this message translates to:
  /// **'Other day…'**
  String get eatPagePickDay;

  /// Title of the calendar that picks the day a food is planned for.
  ///
  /// In en, this message translates to:
  /// **'Plan for'**
  String get eatPagePlanDayTitle;

  /// No description provided for @eatPagePortionNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. slice'**
  String get eatPagePortionNameHint;

  /// No description provided for @eatPageSavePortion.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eatPageSavePortion;

  /// No description provided for @eatPageInStock.
  ///
  /// In en, this message translates to:
  /// **'{amount} in stock'**
  String eatPageInStock(String amount);

  /// No description provided for @eatPageKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String eatPageKcal(int kcal);

  /// No description provided for @eatPageAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eatPageAll;

  /// Name of the portion list row for the amount eaten last time, e.g. Last 80 g.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get eatPageRecentMark;

  /// No description provided for @eatPageMark.
  ///
  /// In en, this message translates to:
  /// **'{label} ({amount})'**
  String eatPageMark(String label, String amount);

  /// No description provided for @eatPageApprox.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}'**
  String eatPageApprox(String amount);

  /// Line at the amount of the product page when a food is put into the Vorrat for a recipe.
  ///
  /// In en, this message translates to:
  /// **'How much of it do you have at home?'**
  String get eatPageStockQuestion;

  /// No description provided for @eatPageStockPerPiece.
  ///
  /// In en, this message translates to:
  /// **'{unit} per piece'**
  String eatPageStockPerPiece(String unit);

  /// No description provided for @eatPageStockPackWeightMissing.
  ///
  /// In en, this message translates to:
  /// **'How heavy is one pack?'**
  String get eatPageStockPackWeightMissing;

  /// Main button of the product page when a food is put into the Vorrat for a recipe.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get eatPageStockApply;

  /// No description provided for @eatPagePortionsUnit.
  ///
  /// In en, this message translates to:
  /// **'port.'**
  String get eatPagePortionsUnit;

  /// No description provided for @inventoryEatSheetPortionsHeader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} portion} other{{amount} portions}}'**
  String inventoryEatSheetPortionsHeader(num count, String amount);

  /// No description provided for @inventoryEatSheetAmountWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String inventoryEatSheetAmountWithUnit(String amount, String unit);

  /// No description provided for @inventoryItemEatSheetInedibleAmountSummary.
  ///
  /// In en, this message translates to:
  /// **'Inedible part: {amount}'**
  String inventoryItemEatSheetInedibleAmountSummary(String amount);

  /// Title of the sheet to split a cooked meal into other portions, and the row that opens it on the eat page.
  ///
  /// In en, this message translates to:
  /// **'Split differently'**
  String get inventorySplitTitle;

  /// Line under the title of the split sheet: how many portions of the meal are still there.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion is still there.} other{{count} portions are still there.}}'**
  String inventorySplitPortionsLeft(int count);

  /// Word under the number of new portions in the split sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{portion} other{portions}}'**
  String inventorySplitPortionWord(int count);

  /// Line under the number in the split sheet, with the weight and kcal of one new portion. grams and kcal are formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{grams} g each · {kcal} kcal'**
  String inventorySplitPerPortion(String grams, String kcal);

  /// Line under the number in the split sheet when the weight of the meal is not known. kcal is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal each'**
  String inventorySplitPerPortionNoWeight(String kcal);

  /// Main button of the split sheet. count is the number of new portions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Split into 1 portion} other{Split into {count} portions}}'**
  String inventorySplitAction(int count);

  /// Error shown inside the split sheet when saving the new portions fails.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t split it. Try again.'**
  String get inventorySplitFailed;

  /// No description provided for @inventoryItemAddToListAction.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get inventoryItemAddToListAction;

  /// No description provided for @inventoryItemAddToShoppingListAction.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get inventoryItemAddToShoppingListAction;

  /// No description provided for @inventoryItemBuyAgainSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Item added to shopping list.'**
  String get inventoryItemBuyAgainSucceeded;

  /// No description provided for @inventoryItemRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inventoryItemRemoveAction;

  /// Title of the question before an inventory item is removed without a reason. name is the item name.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String inventoryItemRemoveQuestion(String name);

  /// Body of the question before an inventory item is removed without a reason.
  ///
  /// In en, this message translates to:
  /// **'We delete the item from the inventory.'**
  String get inventoryItemRemoveConsequence;

  /// No description provided for @inventoryItemThrowAwayAction.
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get inventoryItemThrowAwayAction;

  /// No description provided for @inventoryItemUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Inventory item updated.'**
  String get inventoryItemUpdatedMessage;

  /// No description provided for @inventoryItemEditRequiresFullItem.
  ///
  /// In en, this message translates to:
  /// **'You can edit the item only while it is still fully available.'**
  String get inventoryItemEditRequiresFullItem;

  /// No description provided for @inventoryItemSwapCandidateRequiresFullItem.
  ///
  /// In en, this message translates to:
  /// **'You can swap the candidate only while the item is still fully available.'**
  String get inventoryItemSwapCandidateRequiresFullItem;

  /// No description provided for @inventoryItemActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed. Please try again.'**
  String get inventoryItemActionFailed;

  /// No description provided for @inventoryItemReanalyzeFailed.
  ///
  /// In en, this message translates to:
  /// **'The new estimate could not be applied.'**
  String get inventoryItemReanalyzeFailed;

  /// No description provided for @inventoryItemCannotPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not plan: this amount needs the calorie editor'**
  String get inventoryItemCannotPlan;

  /// No description provided for @inventoryBarcodeScanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Barcode scanning is currently supported on Android and iOS.'**
  String get inventoryBarcodeScanUnsupported;

  /// No description provided for @inventoryManualAddHint.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode. Then you can review the product, save it, or add nutrition values.'**
  String get inventoryManualAddHint;

  /// No description provided for @inventoryManualAddScanBarcodeAction.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get inventoryManualAddScanBarcodeAction;

  /// No description provided for @inventoryManualAddResolving.
  ///
  /// In en, this message translates to:
  /// **'Looking up barcode…'**
  String get inventoryManualAddResolving;

  /// No description provided for @inventoryManualAddCandidateTitle.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get inventoryManualAddCandidateTitle;

  /// No description provided for @inventoryManualAddCandidateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Multiple matching products were found for this barcode.'**
  String get inventoryManualAddCandidateSubtitle;

  /// No description provided for @inventoryManualAddCandidateSourceLearned.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get inventoryManualAddCandidateSourceLearned;

  /// No description provided for @inventoryManualAddCandidateSourceOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get inventoryManualAddCandidateSourceOff;

  /// No description provided for @inventoryManualAddNotFound.
  ///
  /// In en, this message translates to:
  /// **'No matching product was found for this barcode.'**
  String get inventoryManualAddNotFound;

  /// No description provided for @inventoryManualAddLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Barcode lookup failed. Please try again.'**
  String get inventoryManualAddLookupFailed;

  /// No description provided for @inventoryManualAddLookupOffline.
  ///
  /// In en, this message translates to:
  /// **'Without a connection, the barcode cannot be looked up. Try again once you are online.'**
  String get inventoryManualAddLookupOffline;

  /// No description provided for @inventoryManualAddSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The product could not be added to the inventory.'**
  String get inventoryManualAddSaveFailed;

  /// No description provided for @inventoryManualAddPackageSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Package size'**
  String get inventoryManualAddPackageSizeLabel;

  /// No description provided for @inventoryManualAddResultActionInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryManualAddResultActionInventory;

  /// No description provided for @inventoryManualAddResultActionEat.
  ///
  /// In en, this message translates to:
  /// **'Eat'**
  String get inventoryManualAddResultActionEat;

  /// No description provided for @inventoryManualAddNutritionMissing.
  ///
  /// In en, this message translates to:
  /// **'Nutrition missing'**
  String get inventoryManualAddNutritionMissing;

  /// No description provided for @inventoryManualAddNutritionMissingCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories missing'**
  String get inventoryManualAddNutritionMissingCalories;

  /// No description provided for @inventoryManualAddNutritionIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Nutrition incomplete'**
  String get inventoryManualAddNutritionIncomplete;

  /// No description provided for @inventoryManualAddNutritionComplete.
  ///
  /// In en, this message translates to:
  /// **'Nutrition complete'**
  String get inventoryManualAddNutritionComplete;

  /// No description provided for @inventoryManualAddNutritionVerified.
  ///
  /// In en, this message translates to:
  /// **'Nutrition verified'**
  String get inventoryManualAddNutritionVerified;

  /// No description provided for @inventoryManualAddCreateOwnAction.
  ///
  /// In en, this message translates to:
  /// **'Create manually'**
  String get inventoryManualAddCreateOwnAction;

  /// No description provided for @inventoryManualAddEatNowRequiresNutrition.
  ///
  /// In en, this message translates to:
  /// **'Only available when nutrition values are present.'**
  String get inventoryManualAddEatNowRequiresNutrition;

  /// No description provided for @inventoryManualAddMissingBarcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add barcode?'**
  String get inventoryManualAddMissingBarcodeTitle;

  /// No description provided for @inventoryManualAddMissingBarcodeMessage.
  ///
  /// In en, this message translates to:
  /// **'This product has no barcode yet. Enter one now so it can be recognized next time, or save it without a barcode.'**
  String get inventoryManualAddMissingBarcodeMessage;

  /// No description provided for @inventoryManualAddMissingBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get inventoryManualAddMissingBarcodeLabel;

  /// No description provided for @inventoryManualAddMissingBarcodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a barcode or save without one.'**
  String get inventoryManualAddMissingBarcodeRequired;

  /// No description provided for @inventoryManualAddMissingBarcodeSaveWithout.
  ///
  /// In en, this message translates to:
  /// **'Save without barcode'**
  String get inventoryManualAddMissingBarcodeSaveWithout;

  /// No description provided for @inventoryManualAddMissingBarcodeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get inventoryManualAddMissingBarcodeSave;

  /// No description provided for @inventoryManualAddVoiceSearchStartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start voice search'**
  String get inventoryManualAddVoiceSearchStartTooltip;

  /// No description provided for @inventoryManualAddVoiceSearchStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop voice search'**
  String get inventoryManualAddVoiceSearchStopTooltip;

  /// No description provided for @inventoryManualAddVoiceSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice search is not currently supported on this device.'**
  String get inventoryManualAddVoiceSearchUnavailable;

  /// No description provided for @inventoryManualAddVoiceSearchPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Please allow microphone access to use voice search.'**
  String get inventoryManualAddVoiceSearchPermissionDenied;

  /// No description provided for @inventoryManualAddVoiceSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice search could not be started. Please try again.'**
  String get inventoryManualAddVoiceSearchFailed;

  /// No description provided for @inventoryManualAddStoreName.
  ///
  /// In en, this message translates to:
  /// **'Added manually'**
  String get inventoryManualAddStoreName;

  /// No description provided for @inventoryEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No items in your fridge yet. Scan a receipt or add foods manually.'**
  String get inventoryEmptyState;

  /// No description provided for @inventoryFilteredEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No items match your search or active filters.'**
  String get inventoryFilteredEmptyState;

  /// No description provided for @inventoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory items.'**
  String get inventoryLoadFailed;

  /// No description provided for @inventoryRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get inventoryRetryAction;

  /// Body of the question before the prepared meal editor is left with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'The meal stays as it was.'**
  String get preparedMealEditDiscardConsequence;

  /// No description provided for @preparedMealEditLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Portions of this meal are already eaten, so its ingredients and portions stay fixed. You can still change the name and picture.'**
  String get preparedMealEditLockedHint;

  /// No description provided for @preparedMealNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal name'**
  String get preparedMealNameLabel;

  /// No description provided for @preparedMealInvalidPortionsRange.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid portion count within the available range.'**
  String get preparedMealInvalidPortionsRange;

  /// No description provided for @preparedMealImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get preparedMealImageLabel;

  /// No description provided for @preparedMealAddImageAction.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get preparedMealAddImageAction;

  /// No description provided for @preparedMealChangeImageAction.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get preparedMealChangeImageAction;

  /// No description provided for @preparedMealRemoveImageAction.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get preparedMealRemoveImageAction;

  /// No description provided for @preparedMealImageCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get preparedMealImageCameraAction;

  /// No description provided for @preparedMealImagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick the meal image.'**
  String get preparedMealImagePickFailed;

  /// No description provided for @preparedMealImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The selected image is too large.'**
  String get preparedMealImageTooLarge;

  /// No description provided for @preparedMealIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get preparedMealIngredientsTitle;

  /// No description provided for @preparedMealEmptyIngredientsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient before saving.'**
  String get preparedMealEmptyIngredientsMessage;

  /// No description provided for @preparedMealBindAction.
  ///
  /// In en, this message translates to:
  /// **'Combine foods'**
  String get preparedMealBindAction;

  /// Hint above the selection count when only catalog foods are selected; a meal needs one food from the inventory before it can be confirmed.
  ///
  /// In en, this message translates to:
  /// **'Pick a food from the inventory'**
  String get preparedMealSelectionNeedsStockFood;

  /// No description provided for @preparedMealSelectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String preparedMealSelectionCount(int count);

  /// No description provided for @inventorySelectionCatalogSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the catalog'**
  String get inventorySelectionCatalogSearch;

  /// No description provided for @inventorySelectionCatalogSearchQuery.
  ///
  /// In en, this message translates to:
  /// **'Search “{query}” in the catalog'**
  String inventorySelectionCatalogSearchQuery(String query);

  /// No description provided for @inventorySelectionCatalogFoodRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the meal'**
  String get inventorySelectionCatalogFoodRemove;

  /// No description provided for @preparedMealUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Prepared meal updated.'**
  String get preparedMealUpdatedMessage;

  /// No description provided for @preparedMealActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Prepared meal action failed. Please try again.'**
  String get preparedMealActionFailed;

  /// No description provided for @preparedMealIngredientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String preparedMealIngredientsCount(int count);

  /// No description provided for @preparedMealPendingIngredientAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get preparedMealPendingIngredientAddAction;

  /// No description provided for @preparedMealPendingIngredientIgnoreAction.
  ///
  /// In en, this message translates to:
  /// **'Ignore ingredient'**
  String get preparedMealPendingIngredientIgnoreAction;

  /// No description provided for @preparedMealPendingIngredientSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient from stock'**
  String get preparedMealPendingIngredientSelectionTitle;

  /// No description provided for @preparedMealPendingIngredientSelectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No item in stock fits this ingredient.'**
  String get preparedMealPendingIngredientSelectionEmpty;

  /// No description provided for @preparedMealPendingIngredientSelectionUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Only items that supply the amount in its unit.'**
  String get preparedMealPendingIngredientSelectionUnitHint;

  /// No description provided for @preparedMealPendingIngredientFillFailed.
  ///
  /// In en, this message translates to:
  /// **'Ingredient could not be added to the meal.'**
  String get preparedMealPendingIngredientFillFailed;

  /// No description provided for @preparedMealPendingIngredientIgnoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Ingredient could not be ignored.'**
  String get preparedMealPendingIngredientIgnoreFailed;

  /// No description provided for @preparedMealPendingIngredientUnignoreAction.
  ///
  /// In en, this message translates to:
  /// **'Stop ignoring'**
  String get preparedMealPendingIngredientUnignoreAction;

  /// No description provided for @preparedMealPendingIngredientUnignoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Ingredient could not be opened again.'**
  String get preparedMealPendingIngredientUnignoreFailed;

  /// No description provided for @preparedMealUnassignAction.
  ///
  /// In en, this message translates to:
  /// **'Remove assignment'**
  String get preparedMealUnassignAction;

  /// No description provided for @preparedMealUnassignFailed.
  ///
  /// In en, this message translates to:
  /// **'Assignment could not be removed.'**
  String get preparedMealUnassignFailed;

  /// No description provided for @preparedMealEditDeleteRowAction.
  ///
  /// In en, this message translates to:
  /// **'Delete row'**
  String get preparedMealEditDeleteRowAction;

  /// No description provided for @preparedMealPortionsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} portions'**
  String preparedMealPortionsRemaining(String remaining, int total);

  /// Title of the question before a prepared meal is broken up. name is the meal name.
  ///
  /// In en, this message translates to:
  /// **'Break up {name}?'**
  String preparedMealUnbundleQuestion(String name);

  /// Body of the question before a prepared meal is broken up.
  ///
  /// In en, this message translates to:
  /// **'We put the remaining ingredients back into the Vorrat and delete the meal.'**
  String get preparedMealUnbundleConsequence;

  /// No description provided for @preparedMealUnbundleAction.
  ///
  /// In en, this message translates to:
  /// **'Return to inventory'**
  String get preparedMealUnbundleAction;

  /// No description provided for @preparedMealWeightAction.
  ///
  /// In en, this message translates to:
  /// **'Change weight'**
  String get preparedMealWeightAction;

  /// No description provided for @preparedMealWeightWholeHint.
  ///
  /// In en, this message translates to:
  /// **'Weigh the whole dish, ideally once it has cooled. Grams per portion and per 100 g are worked out again from it.'**
  String get preparedMealWeightWholeHint;

  /// Hint of the weight dialog of a cooked meal with portions already eaten
  ///
  /// In en, this message translates to:
  /// **'Weigh what is left: {portions} of {total} portions. Grams per portion and per 100 g are worked out again from it. Diary entries stay as they are.'**
  String preparedMealWeightLeftHint(String portions, int total);

  /// No description provided for @preparedMealWeightFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight of the food'**
  String get preparedMealWeightFoodLabel;

  /// Helper under the weight field: the weight of the food left that the app knows now
  ///
  /// In en, this message translates to:
  /// **'So far {grams} g'**
  String preparedMealWeightCurrent(int grams);

  /// No description provided for @preparedMealWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight in grams.'**
  String get preparedMealWeightInvalid;

  /// No description provided for @preparedMealWeightFailed.
  ///
  /// In en, this message translates to:
  /// **'The weight could not be saved.'**
  String get preparedMealWeightFailed;

  /// No description provided for @preparedMealThrowAwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Throw away portions'**
  String get preparedMealThrowAwayTitle;

  /// Title of the question before a prepared meal is thrown away. name is the meal name.
  ///
  /// In en, this message translates to:
  /// **'Throw away {name}?'**
  String preparedMealThrowAwayQuestion(String name);

  /// Body of the question before a prepared meal is thrown away.
  ///
  /// In en, this message translates to:
  /// **'We delete the meal from the inventory.'**
  String get preparedMealThrowAwayConsequence;

  /// SnackBar after portions of a prepared meal are thrown away. count is the plain number for the plural choice, portions is the ready-formatted count, name is the meal name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion of {name} thrown away.} other{{portions} portions of {name} thrown away.}}'**
  String preparedMealPortionsThrownAwayMessage(
    num count,
    String portions,
    String name,
  );

  /// SnackBar after pieces of a prepared meal are thrown away. count is the plain number for the plural choice, pieces is the ready-formatted count, name is the meal name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece of {name} thrown away.} other{{pieces} pieces of {name} thrown away.}}'**
  String preparedMealPiecesThrownAwayMessage(
    num count,
    String pieces,
    String name,
  );

  /// SnackBar after a whole prepared meal is thrown away. name is the meal name.
  ///
  /// In en, this message translates to:
  /// **'{name} thrown away.'**
  String preparedMealThrownAwayMessage(String name);

  /// Field label of the count of pieces in the prepared meal portions dialog.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get preparedMealPiecesLabel;

  /// No description provided for @preparedMealSaveTemplateAction.
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get preparedMealSaveTemplateAction;

  /// No description provided for @preparedMealTemplateNameSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get preparedMealTemplateNameSave;

  /// No description provided for @preparedMealTemplateNoFoods.
  ///
  /// In en, this message translates to:
  /// **'No food in your stock has an amount left and full nutrition values.'**
  String get preparedMealTemplateNoFoods;

  /// No description provided for @preparedMealTemplateCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the template.'**
  String get preparedMealTemplateCreateFailed;

  /// No description provided for @preparedMealTemplateSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Template saved.'**
  String get preparedMealTemplateSavedMessage;

  /// No description provided for @preparedMealTemplateCreateFromRecipeAction.
  ///
  /// In en, this message translates to:
  /// **'Create from recipe'**
  String get preparedMealTemplateCreateFromRecipeAction;

  /// No description provided for @preparedMealTemplateCreateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Template could not be created.'**
  String get preparedMealTemplateCreateFailedMessage;

  /// No description provided for @preparedMealTemplateRecipeImportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipe data could not be imported.'**
  String get preparedMealTemplateRecipeImportFailedMessage;

  /// No description provided for @preparedMealTemplateRecipeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Create template from recipe'**
  String get preparedMealTemplateRecipeSheetTitle;

  /// No description provided for @preparedMealTemplateRecipeSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe link, for example from Chefkoch.'**
  String get preparedMealTemplateRecipeSheetSubtitle;

  /// No description provided for @preparedMealTemplateRecipeGreetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simply copy the web address of your favorite recipe and we will read all ingredients automatically.'**
  String get preparedMealTemplateRecipeGreetingSubtitle;

  /// Title shown when prompting the user to paste from clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get preparedMealTemplateClipboardTitle;

  /// Helper description explaining that tapping will access the clipboard
  ///
  /// In en, this message translates to:
  /// **'Tap here to check your clipboard for a recipe link.'**
  String get preparedMealTemplateClipboardPasteHelper;

  /// Success message when recipe is pasted
  ///
  /// In en, this message translates to:
  /// **'Pasted recipe from {url}'**
  String preparedMealTemplateClipboardPasteSuccess(String url);

  /// Message shown when clipboard paste was clicked but no valid URL was found
  ///
  /// In en, this message translates to:
  /// **'No valid recipe link found in clipboard.'**
  String get preparedMealTemplateClipboardNoLinkFound;

  /// No description provided for @preparedMealTemplateAdvancedOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'More Options (Optional)'**
  String get preparedMealTemplateAdvancedOptionsTitle;

  /// No description provided for @preparedMealTemplateRecipeUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipe link'**
  String get preparedMealTemplateRecipeUrlLabel;

  /// No description provided for @preparedMealTemplateRecipeUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://www.chefkoch.de/…'**
  String get preparedMealTemplateRecipeUrlHint;

  /// No description provided for @preparedMealTemplateRecipeUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid recipe link.'**
  String get preparedMealTemplateRecipeUrlInvalid;

  /// No description provided for @preparedMealTemplateNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get preparedMealTemplateNameLabel;

  /// No description provided for @preparedMealTemplateNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. If empty, the name is derived from the link.'**
  String get preparedMealTemplateNameHelper;

  /// No description provided for @preparedMealTemplatePortionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get preparedMealTemplatePortionsLabel;

  /// No description provided for @preparedMealTemplatePortionsHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. If empty, the servings from the recipe are used.'**
  String get preparedMealTemplatePortionsHelper;

  /// No description provided for @kitchenUtensilsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Utensils'**
  String get kitchenUtensilsPageTitle;

  /// No description provided for @kitchenUtensilsToolLabel.
  ///
  /// In en, this message translates to:
  /// **'Utensils'**
  String get kitchenUtensilsToolLabel;

  /// No description provided for @kitchenUtensilsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No utensils saved yet.'**
  String get kitchenUtensilsEmptyState;

  /// No description provided for @kitchenUtensilsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load utensils.'**
  String get kitchenUtensilsLoadFailed;

  /// No description provided for @kitchenUtensilEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit utensil'**
  String get kitchenUtensilEditTitle;

  /// No description provided for @kitchenUtensilAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add utensil'**
  String get kitchenUtensilAddTitle;

  /// No description provided for @kitchenUtensilDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete utensil'**
  String get kitchenUtensilDeleteAction;

  /// No description provided for @kitchenUtensilSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Utensil saved.'**
  String get kitchenUtensilSavedMessage;

  /// No description provided for @kitchenUtensilUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Utensil updated.'**
  String get kitchenUtensilUpdatedMessage;

  /// No description provided for @kitchenUtensilDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Utensil deleted.'**
  String get kitchenUtensilDeletedMessage;

  /// No description provided for @kitchenUtensilUnnamedLabel.
  ///
  /// In en, this message translates to:
  /// **'Unnamed utensil'**
  String get kitchenUtensilUnnamedLabel;

  /// No description provided for @kitchenUtensilNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get kitchenUtensilNameLabel;

  /// No description provided for @kitchenUtensilWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight, empty'**
  String get kitchenUtensilWeightLabel;

  /// No description provided for @kitchenUtensilWeightValue.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String kitchenUtensilWeightValue(int grams);

  /// No description provided for @kitchenUtensilRemoveImageAction.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get kitchenUtensilRemoveImageAction;

  /// No description provided for @kitchenUtensilImageCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get kitchenUtensilImageCameraAction;

  /// Button on the utensil photo area that picks a photo from the gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get kitchenUtensilImageGalleryAction;

  /// No description provided for @kitchenUtensilImagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick the utensil photo.'**
  String get kitchenUtensilImagePickFailed;

  /// No description provided for @kitchenUtensilImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Utensil photo could not be uploaded.'**
  String get kitchenUtensilImageUploadFailed;

  /// No description provided for @kitchenUtensilSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Utensil could not be saved.'**
  String get kitchenUtensilSaveFailed;

  /// No description provided for @kitchenUtensilDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Utensil could not be deleted.'**
  String get kitchenUtensilDeleteFailed;

  /// No description provided for @kitchenUtensilInvalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Please enter a weight greater than 0.'**
  String get kitchenUtensilInvalidWeight;

  /// Title of the question before a kitchen utensil is deleted. name is the utensil name.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String kitchenUtensilDeleteQuestion(String name);

  /// Body of the question before a kitchen utensil is deleted.
  ///
  /// In en, this message translates to:
  /// **'Its name, weight and photo will be gone.'**
  String get kitchenUtensilDeleteConsequence;

  /// Title of the question before a new kitchen utensil with unsaved input is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard the utensil?'**
  String get kitchenUtensilDiscardNewQuestion;

  /// Body of the question before a new kitchen utensil is discarded.
  ///
  /// In en, this message translates to:
  /// **'We do not save the utensil.'**
  String get kitchenUtensilDiscardNewConsequence;

  /// Body of the question before a kitchen utensil editor is left with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'The utensil stays as it was.'**
  String get kitchenUtensilDiscardChangesConsequence;

  /// No description provided for @kitchenUtensilIdentityRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a name or photo.'**
  String get kitchenUtensilIdentityRequired;

  /// No description provided for @preparedMealTemplateImportReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review recipe'**
  String get preparedMealTemplateImportReviewTitle;

  /// No description provided for @preparedMealTemplateImportReviewInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Short instructions'**
  String get preparedMealTemplateImportReviewInstructionsTitle;

  /// No description provided for @preparedMealTemplateImportReviewSavingAction.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get preparedMealTemplateImportReviewSavingAction;

  /// No description provided for @preparedMealTemplatePortions.
  ///
  /// In en, this message translates to:
  /// **'{count} portions'**
  String preparedMealTemplatePortions(int count);

  /// Action label on the add-line sheet for importing items.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get shoppingAddLineImportAction;

  /// Primary button of the shopping item sheet that puts the item on the list.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get shoppingSheetAddToListAction;

  /// No description provided for @shoppingAddFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get shoppingAddFavoritesTitle;

  /// App bar title of the page that imports a shopping list.
  ///
  /// In en, this message translates to:
  /// **'Import a list'**
  String get shoppingImportTitle;

  /// Mode switch on the import page: import from pasted text.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get shoppingImportModeText;

  /// Mode switch on the import page: import from a scanned handwritten or printed note.
  ///
  /// In en, this message translates to:
  /// **'Scan a note'**
  String get shoppingImportModeScan;

  /// Heading above the text field in the paste mode of the import page.
  ///
  /// In en, this message translates to:
  /// **'Paste your list'**
  String get shoppingImportTextTitle;

  /// Explains under the paste heading what kind of text can be pasted.
  ///
  /// In en, this message translates to:
  /// **'From a chat, a note or a recipe, just as it is. We pick out the products and amounts.'**
  String get shoppingImportTextHint;

  /// Placeholder of the empty text field, showing example lines of a list.
  ///
  /// In en, this message translates to:
  /// **'Milk\n2 peppers\n500 g minced meat'**
  String get shoppingImportFieldHint;

  /// Counter under the text field: how many non-empty lines were pasted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No lines yet} =1{1 line pasted} other{{count} lines pasted}}'**
  String shoppingImportLineCount(int count);

  /// Button that empties the pasted text in the import text field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get shoppingImportClear;

  /// Button that pastes the clipboard contents into the import text field.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get shoppingImportPaste;

  /// Button that starts reading the pasted text as a shopping list; it names the AI because the text leaves the device.
  ///
  /// In en, this message translates to:
  /// **'Read with AI'**
  String get shoppingImportReadAction;

  /// Heading above the scan area in the scan mode of the import page.
  ///
  /// In en, this message translates to:
  /// **'Scan your note'**
  String get shoppingImportScanTitle;

  /// Explains under the scan heading what the scan can read and that the result is checked afterwards.
  ///
  /// In en, this message translates to:
  /// **'We read handwriting, printed lists and recipe pages. Then you check what we found.'**
  String get shoppingImportScanHint;

  /// Button that takes a photo of the note and starts the scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get shoppingImportScanAction;

  /// Error message shown when the note scan fails.
  ///
  /// In en, this message translates to:
  /// **'The scan did not work.'**
  String get shoppingImportScanFailed;

  /// Progress text while the pasted text or scanned note is being read.
  ///
  /// In en, this message translates to:
  /// **'Reading your list …'**
  String get shoppingImportReading;

  /// Error message when reading the list failed.
  ///
  /// In en, this message translates to:
  /// **'We could not read the list.'**
  String get shoppingImportReadFailed;

  /// Message when reading the list finished without any product.
  ///
  /// In en, this message translates to:
  /// **'We found no products.'**
  String get shoppingImportNothingFound;

  /// Button that retries reading the list after an error.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get shoppingImportRetry;

  /// App bar title of the review step that lists the recognized products.
  ///
  /// In en, this message translates to:
  /// **'Products found'**
  String get shoppingImportReviewTitle;

  /// Count of products recognized in the review step.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product found} other{{count} products found}}'**
  String shoppingImportFoundCount(int count);

  /// Explains in the review step how to change a product name and what unselected products mean.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to change it; unselected products stay off the list.'**
  String get shoppingImportReviewHint;

  /// Note on a review row: the product is already on the shopping list, with the number of entries.
  ///
  /// In en, this message translates to:
  /// **'Already on the list ({count}×)'**
  String shoppingImportAlreadyListed(int count);

  /// Detail line of a review row with only the note the user wrote, no shelf.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String shoppingImportRowNote(String note);

  /// Detail line of a review row: the shelf name and the note the user wrote, separated by a middle dot.
  ///
  /// In en, this message translates to:
  /// **'{place} · Note: {note}'**
  String shoppingImportRowWithNote(String place, String note);

  /// Quantity of a review row, for example 2×.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String shoppingImportQuantity(int count);

  /// Quantity of a review row for a product already on the list: how many more will be added.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String shoppingImportQuantityOnTop(int count);

  /// Heading above the lines that could not be read and were skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line skipped:} other{{count} lines skipped:}}'**
  String shoppingImportSkipped(int count);

  /// Button that adds the selected products to the shopping list; the count is the number of selected products.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing selected} =1{Add 1 product to the list} other{Add {count} products to the list}}'**
  String shoppingImportAddAction(int count);

  /// Title of the dialog that changes the name of a product in the review step.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get shoppingImportRenameTitle;

  /// Title of the sheet to choose an item's icon, also the screen reader name of the item's tappable picture that opens it.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get itemIconChangeTitle;

  /// Line below the item's name in the icon sheet, asking which icon fits the item.
  ///
  /// In en, this message translates to:
  /// **'Which icon fits?'**
  String get itemIconChangeQuestion;

  /// Button in the icon sheet that saves the chosen icon.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get itemIconChangeDone;

  /// Message shown in the icon sheet when saving the chosen icon fails, also when offline. Points to the connection like calorieGoalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the icon. Check your connection and try again.'**
  String get itemIconChangeFailed;

  /// No description provided for @shoppingListScopeHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get shoppingListScopeHousehold;

  /// No description provided for @shoppingListScopePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get shoppingListScopePrivate;

  /// No description provided for @shoppingListScopeBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get shoppingListScopeBoth;

  /// A segment of the list switch: the list's name and how many entries it holds.
  ///
  /// In en, this message translates to:
  /// **'{scope} · {count}'**
  String shoppingListScopeCount(String scope, int count);

  /// No description provided for @shoppingListScopeHouseholdHint.
  ///
  /// In en, this message translates to:
  /// **'Shared with everyone in your household.'**
  String get shoppingListScopeHouseholdHint;

  /// No description provided for @shoppingListScopePrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see this list.'**
  String get shoppingListScopePrivateHint;

  /// No description provided for @shoppingListScopeBothHint.
  ///
  /// In en, this message translates to:
  /// **'Both lists together, for one trip through the shop.'**
  String get shoppingListScopeBothHint;

  /// No description provided for @shoppingListAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shoppingListAddAction;

  /// No description provided for @shoppingListEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the list yet.'**
  String get shoppingListEmptyState;

  /// No description provided for @shoppingListAddFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not add item. Please try again.'**
  String get shoppingListAddFailedError;

  /// No description provided for @shoppingListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load shopping list items.'**
  String get shoppingListLoadFailed;

  /// No description provided for @shoppingListRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get shoppingListRetryAction;

  /// No description provided for @shoppingListIncreaseQuantityAction.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get shoppingListIncreaseQuantityAction;

  /// No description provided for @shoppingListDecreaseQuantityAction.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get shoppingListDecreaseQuantityAction;

  /// Open entries of the picked view, shown under the title of the shopping list.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String shoppingListOpenCount(int count);

  /// Switch state of the shopping list: the open entries as tiles to fill the list at home.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get shoppingListAtHome;

  /// Switch state of the shopping list: the open entries as rows to tick off in the shop.
  ///
  /// In en, this message translates to:
  /// **'In the shop'**
  String get shoppingListInShop;

  /// Recipe filter chip of the shopping list that shows every entry.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get shoppingListAllRecipes;

  /// Quantity of a shopping list tile or row, e.g. 6×.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String shoppingListQuantity(int count);

  /// Quantity and note of a shopping list tile, e.g. 2 × 400 g.
  ///
  /// In en, this message translates to:
  /// **'{count} × {note}'**
  String shoppingListQuantityOfNote(int count, String note);

  /// A name with its quantity in front, e.g. 2× Milch.
  ///
  /// In en, this message translates to:
  /// **'{count}× {name}'**
  String shoppingListQuantityOfName(int count, String name);

  /// Screen reader hint of a shopping list tile on Zuhause: a tap opens its details.
  ///
  /// In en, this message translates to:
  /// **'Change quantity and note'**
  String get shoppingTileEditHint;

  /// Screen reader hint of a tile in the shopping list tray: a tap takes an entry off the list.
  ///
  /// In en, this message translates to:
  /// **'take off the list'**
  String get shoppingTileRemoveHint;

  /// Hint of the input at the foot of the shopping list on Zuhause.
  ///
  /// In en, this message translates to:
  /// **'What is missing? e.g. mince 500 g'**
  String get shoppingTrayInputHint;

  /// Tray word of the shopping list: entries that were ticked off.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get shoppingTrayRecent;

  /// Tray word of the shopping list: plan needs and Vorrat items that run out.
  ///
  /// In en, this message translates to:
  /// **'Running out'**
  String get shoppingTrayRunningOut;

  /// Tray word that unfolds all tiles of the picked tray word, with the total count.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String shoppingTrayShowAll(int count);

  /// Tray word that folds the tiles of the picked tray word back to 40.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get shoppingTrayShowLess;

  /// Text shown under Zuletzt verwendet when nothing was ticked off yet.
  ///
  /// In en, this message translates to:
  /// **'What you tick off lies here afterwards.'**
  String get shoppingTrayRecentEmpty;

  /// Text shown under Favoriten when no favorite exists.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap an item at the top and save it as a favorite.'**
  String get shoppingTrayFavoritesEmpty;

  /// Text shown under Geht aus when no plan need and no Vorrat item runs out.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your inventory is running out right now.'**
  String get shoppingTrayRunningOutEmpty;

  /// Label on a tile of the shopping list tray for a Vorrat item that is used up.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get shoppingTrayUsedUp;

  /// Label on a tile of the shopping list tray for a typed name that no product has.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get shoppingTrayNew;

  /// Line under a plan need tile: the day of the meal, short weekday.
  ///
  /// In en, this message translates to:
  /// **'For {day}'**
  String shoppingTrayNeededOn(String day);

  /// Hint above the tray tiles: what OK puts on the list.
  ///
  /// In en, this message translates to:
  /// **'OK adds to the list: {item}'**
  String shoppingTrayOkAdds(String item);

  /// Screen reader label of the handle of the shopping list tray.
  ///
  /// In en, this message translates to:
  /// **'Expand tray'**
  String get shoppingTrayExpand;

  /// Screen reader label of the handle of the shopping list tray: makes it larger.
  ///
  /// In en, this message translates to:
  /// **'Make tray larger'**
  String get shoppingTrayEnlarge;

  /// Screen reader label of the handle of the shopping list tray: makes it smaller.
  ///
  /// In en, this message translates to:
  /// **'Make tray smaller'**
  String get shoppingTrayShrink;

  /// Foot of the shopping list in the shop: how to use the rows.
  ///
  /// In en, this message translates to:
  /// **'Tap what you have packed.'**
  String get shoppingShopHint;

  /// Foot of the shopping list in the shop: takes back the entry ticked off last.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get shoppingShopTakeBack;

  /// Foot button of the shopping list in the shop: switches to Zuhause to add entries.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get shoppingShopAdd;

  /// Text shown in the shop when the last open entry was ticked off.
  ///
  /// In en, this message translates to:
  /// **'All bought.'**
  String get shoppingShopAllBought;

  /// Label of the note field in the details sheet of a shopping list entry.
  ///
  /// In en, this message translates to:
  /// **'Note, e.g. 500 g'**
  String get shoppingNoteLabel;

  /// Pick in the note field of the shopping list details: sets the note to 250 g.
  ///
  /// In en, this message translates to:
  /// **'250 g'**
  String get shoppingNotePick250g;

  /// Pick in the note field of the shopping list details: sets the note to 500 g.
  ///
  /// In en, this message translates to:
  /// **'500 g'**
  String get shoppingNotePick500g;

  /// Pick in the note field of the shopping list details: sets the note to 1 kg.
  ///
  /// In en, this message translates to:
  /// **'1 kg'**
  String get shoppingNotePick1kg;

  /// Button that closes the details sheet of a shopping list entry.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shoppingSheetDone;

  /// Action in the sheet of a ticked entry under Zuletzt verwendet: deletes it for good.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shoppingRecentDeleteAction;

  /// Title of the confirm dialog before a ticked entry under Zuletzt verwendet is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String shoppingRecentDeleteTitle(String name);

  /// Body of the confirm dialog before a ticked entry under Zuletzt verwendet is deleted.
  ///
  /// In en, this message translates to:
  /// **'We delete the item from “Recently used”.'**
  String get shoppingRecentDeleteMessage;

  /// No description provided for @shoppingListTickOffHint.
  ///
  /// In en, this message translates to:
  /// **'tick off'**
  String get shoppingListTickOffHint;

  /// No description provided for @shoppingListPutBackHint.
  ///
  /// In en, this message translates to:
  /// **'put back on the list'**
  String get shoppingListPutBackHint;

  /// Stands between the details under a product: shelf, brand, reason.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get shoppingDetailSeparator;

  /// Title of the question before an item is taken off the shopping list. name is the item name.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off the list?'**
  String shoppingListRemoveQuestion(String name);

  /// Body of the question before an item is taken off the shopping list.
  ///
  /// In en, this message translates to:
  /// **'We delete the entry from the shopping list.'**
  String get shoppingListRemoveConsequence;

  /// No description provided for @shoppingListRemoveFromListAction.
  ///
  /// In en, this message translates to:
  /// **'Take off the list'**
  String get shoppingListRemoveFromListAction;

  /// Shown on the shopping list when the private list cannot be read; the household list still shows.
  ///
  /// In en, this message translates to:
  /// **'Could not load your private list.'**
  String get shoppingPrivateListLoadFailed;

  /// No description provided for @shoppingListSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the shopping list.'**
  String get shoppingListSaveFailed;

  /// No description provided for @caloriesOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Nutrition label scan failed. Please try again.'**
  String get caloriesOcrFailed;

  /// No description provided for @caloriesOcrAppCheckThrottled.
  ///
  /// In en, this message translates to:
  /// **'Nutrition scan is temporarily blocked. Please try again later.'**
  String get caloriesOcrAppCheckThrottled;

  /// No description provided for @caloriesOcrRetakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Not every mandatory value of the nutrition table was clearly readable. Please take a sharp photo of the whole table without glare.'**
  String get caloriesOcrRetakePhoto;

  /// No description provided for @caloriesOcrRetakePhotoAction.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get caloriesOcrRetakePhotoAction;

  /// No description provided for @caloriesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load calorie entries.'**
  String get caloriesLoadFailed;

  /// No description provided for @caloriesRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get caloriesRetryAction;

  /// No description provided for @caloriesAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to manage calories.'**
  String get caloriesAuthRequired;

  /// No description provided for @caloriesTodayAction.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get caloriesTodayAction;

  /// No description provided for @caloriesShiftGoalStartAction.
  ///
  /// In en, this message translates to:
  /// **'Goal counts from'**
  String get caloriesShiftGoalStartAction;

  /// No description provided for @caloriesCalculatorAction.
  ///
  /// In en, this message translates to:
  /// **'Recalculate goal'**
  String get caloriesCalculatorAction;

  /// No description provided for @caloriesGoalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save calorie goal.'**
  String get caloriesGoalSaveFailed;

  /// No description provided for @caloriesGoalStartDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal counts from'**
  String get caloriesGoalStartDialogTitle;

  /// No description provided for @caloriesGoalStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get caloriesGoalStartDateLabel;

  /// No description provided for @caloriesGoalStartSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the date.'**
  String get caloriesGoalStartSaveFailed;

  /// No description provided for @caloriesCalculatorSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie calculator'**
  String get caloriesCalculatorSheetTitle;

  /// No description provided for @settingsGoalCalculatorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From a few details about you'**
  String get settingsGoalCalculatorSubtitle;

  /// No description provided for @caloriesCalculatorStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String caloriesCalculatorStepProgress(int current, int total);

  /// No description provided for @caloriesCalculatorBackAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get caloriesCalculatorBackAction;

  /// No description provided for @caloriesCalculatorNextAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get caloriesCalculatorNextAction;

  /// No description provided for @caloriesCalculatorSexLabel.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get caloriesCalculatorSexLabel;

  /// No description provided for @caloriesCalculatorSexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get caloriesCalculatorSexMale;

  /// No description provided for @caloriesCalculatorSexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get caloriesCalculatorSexFemale;

  /// No description provided for @caloriesCalculatorWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get caloriesCalculatorWeightLabel;

  /// No description provided for @caloriesCalculatorWeightEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your weight.'**
  String get caloriesCalculatorWeightEmpty;

  /// No description provided for @caloriesCalculatorWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid weight.'**
  String get caloriesCalculatorWeightInvalid;

  /// No description provided for @caloriesCalculatorHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get caloriesCalculatorHeightLabel;

  /// No description provided for @caloriesCalculatorHeightEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your height.'**
  String get caloriesCalculatorHeightEmpty;

  /// No description provided for @caloriesCalculatorHeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid height.'**
  String get caloriesCalculatorHeightInvalid;

  /// No description provided for @caloriesCalculatorAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age (years)'**
  String get caloriesCalculatorAgeLabel;

  /// No description provided for @caloriesCalculatorAgeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your age.'**
  String get caloriesCalculatorAgeEmpty;

  /// No description provided for @caloriesCalculatorAgeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter an age from {minimum} to {maximum}.'**
  String caloriesCalculatorAgeInvalid(int minimum, int maximum);

  /// No description provided for @caloriesCalculatorActivityLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity level (PAL)'**
  String get caloriesCalculatorActivityLevelLabel;

  /// No description provided for @caloriesCalculatorActivityLevelHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose what matches your daily life. Training counts separately through your training days.'**
  String get caloriesCalculatorActivityLevelHelp;

  /// No description provided for @caloriesCalculatorActivityLevelNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get caloriesCalculatorActivityLevelNoneTitle;

  /// No description provided for @caloriesCalculatorActivityLevelNoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Office work, lots of sitting, few steps.'**
  String get caloriesCalculatorActivityLevelNoneDescription;

  /// No description provided for @caloriesCalculatorActivityLevelLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get caloriesCalculatorActivityLevelLowTitle;

  /// No description provided for @caloriesCalculatorActivityLevelLowDescription.
  ///
  /// In en, this message translates to:
  /// **'Mostly sitting, but with some daily movement.'**
  String get caloriesCalculatorActivityLevelLowDescription;

  /// No description provided for @caloriesCalculatorActivityLevelMediumTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get caloriesCalculatorActivityLevelMediumTitle;

  /// No description provided for @caloriesCalculatorActivityLevelMediumDescription.
  ///
  /// In en, this message translates to:
  /// **'On your feet a lot, at work or in daily life.'**
  String get caloriesCalculatorActivityLevelMediumDescription;

  /// No description provided for @caloriesCalculatorActivityLevelHighTitle.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get caloriesCalculatorActivityLevelHighTitle;

  /// No description provided for @caloriesCalculatorActivityLevelHighDescription.
  ///
  /// In en, this message translates to:
  /// **'A physically active job with lots of walking and carrying.'**
  String get caloriesCalculatorActivityLevelHighDescription;

  /// No description provided for @caloriesCalculatorActivityLevelExtremeTitle.
  ///
  /// In en, this message translates to:
  /// **'Extremely active'**
  String get caloriesCalculatorActivityLevelExtremeTitle;

  /// No description provided for @caloriesCalculatorActivityLevelExtremeDescription.
  ///
  /// In en, this message translates to:
  /// **'Heavy physical work all day.'**
  String get caloriesCalculatorActivityLevelExtremeDescription;

  /// No description provided for @caloriesCalculatorGoalModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal mode'**
  String get caloriesCalculatorGoalModeLabel;

  /// No description provided for @caloriesCalculatorGoalModeLose.
  ///
  /// In en, this message translates to:
  /// **'Lose'**
  String get caloriesCalculatorGoalModeLose;

  /// No description provided for @caloriesCalculatorGoalModeMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get caloriesCalculatorGoalModeMaintain;

  /// No description provided for @caloriesCalculatorGoalModeGain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get caloriesCalculatorGoalModeGain;

  /// No description provided for @caloriesCalculatorGoalSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal speed (kg/week)'**
  String get caloriesCalculatorGoalSpeedLabel;

  /// No description provided for @caloriesCalculatorGoalSpeedHint.
  ///
  /// In en, this message translates to:
  /// **'For example 0.25, 0.5 or 0.75'**
  String get caloriesCalculatorGoalSpeedHint;

  /// No description provided for @caloriesCalculatorGoalSpeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a goal speed.'**
  String get caloriesCalculatorGoalSpeedEmpty;

  /// No description provided for @caloriesCalculatorGoalSpeedInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid goal speed.'**
  String get caloriesCalculatorGoalSpeedInvalid;

  /// No description provided for @tdeeWeightStatTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend weight'**
  String get tdeeWeightStatTrend;

  /// No description provided for @caloriesCalculatorTargetWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Target weight (kg)'**
  String get caloriesCalculatorTargetWeightLabel;

  /// No description provided for @caloriesMaintainUntilTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintain weight until'**
  String get caloriesMaintainUntilTitle;

  /// No description provided for @caloriesMaintainUntilUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No end date – until you choose a new goal'**
  String get caloriesMaintainUntilUnlimited;

  /// No description provided for @caloriesMaintainUntilChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose end date'**
  String get caloriesMaintainUntilChoose;

  /// No description provided for @caloriesMaintainUntilClear.
  ///
  /// In en, this message translates to:
  /// **'Remove end date'**
  String get caloriesMaintainUntilClear;

  /// No description provided for @caloriesGoalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get caloriesGoalReachedTitle;

  /// No description provided for @caloriesGoalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your target weight. Would you like to continue the current 7-day run or set a new goal now?'**
  String get caloriesGoalReachedBody;

  /// No description provided for @caloriesGoalReachedContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue run'**
  String get caloriesGoalReachedContinue;

  /// No description provided for @caloriesGoalReachedNewGoal.
  ///
  /// In en, this message translates to:
  /// **'Set new goal'**
  String get caloriesGoalReachedNewGoal;

  /// No description provided for @caloriesNewGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get caloriesNewGoalTitle;

  /// No description provided for @caloriesNewGoalStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Daily target from {date}'**
  String caloriesNewGoalStartsOn(String date);

  /// No description provided for @caloriesNewGoalTdee.
  ///
  /// In en, this message translates to:
  /// **'TDEE {kcal} kcal'**
  String caloriesNewGoalTdee(String kcal);

  /// No description provided for @caloriesNewGoalTargetDetail.
  ///
  /// In en, this message translates to:
  /// **'Current weight: {weight} kg · {mode}'**
  String caloriesNewGoalTargetDetail(String weight, String mode);

  /// No description provided for @caloriesNewGoalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get caloriesNewGoalTargetLabel;

  /// Title of the training days card on the calorie goal page: which days are training days and how the calories are spread over the week.
  ///
  /// In en, this message translates to:
  /// **'Training days and calorie cycling'**
  String get caloriesTrainingDaysTitle;

  /// Hint under the training days card title: each session adds to the energy burn and is placed on its training day.
  ///
  /// In en, this message translates to:
  /// **'Every session counts toward your burn and lands on its training day.'**
  String get caloriesTrainingDaysHint;

  /// Label above the weekday chips where the user picks the training days.
  ///
  /// In en, this message translates to:
  /// **'Choose training days'**
  String get caloriesTrainingDaysPickLabel;

  /// Label above the kcal chips for how many calories one training session adds.
  ///
  /// In en, this message translates to:
  /// **'Calories per session'**
  String get caloriesTrainingDaysKcalLabel;

  /// Chip for a session amount of zero: the session is not counted in the day's calories.
  ///
  /// In en, this message translates to:
  /// **'Don\'t count'**
  String get caloriesTrainingDaysNoOffset;

  /// Result chip of the training days card: how many days are training days.
  ///
  /// In en, this message translates to:
  /// **'Training ({count, plural, =1{1 day} other{{count} days}})'**
  String caloriesTrainingDaysTrainingResult(int count);

  /// Result chip of the training days card: how many days are rest days.
  ///
  /// In en, this message translates to:
  /// **'Rest day ({count, plural, =1{1 day} other{{count} days}})'**
  String caloriesTrainingDaysRestResult(int count);

  /// No description provided for @caloriesCalculatorResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get caloriesCalculatorResultsTitle;

  /// No description provided for @caloriesCalculatorBmrLabel.
  ///
  /// In en, this message translates to:
  /// **'Basal metabolic rate'**
  String get caloriesCalculatorBmrLabel;

  /// No description provided for @caloriesCalculatorTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Maintenance calories'**
  String get caloriesCalculatorTdeeLabel;

  /// No description provided for @caloriesCalculatorDailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily calorie target'**
  String get caloriesCalculatorDailyGoalLabel;

  /// No description provided for @caloriesCalculatorGoalStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal start'**
  String get caloriesCalculatorGoalStartLabel;

  /// No description provided for @caloriesCalculatorGoalStartHint.
  ///
  /// In en, this message translates to:
  /// **'Your calorie target history begins from this day.'**
  String get caloriesCalculatorGoalStartHint;

  /// No description provided for @caloriesCalculatorGoalStartChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get caloriesCalculatorGoalStartChangeAction;

  /// No description provided for @caloriesCalculatorMinimumGoalWarning.
  ///
  /// In en, this message translates to:
  /// **'For weight loss, the daily target cannot go below {minimumKcal} kcal. The result was capped at this minimum.'**
  String caloriesCalculatorMinimumGoalWarning(int minimumKcal);

  /// No description provided for @caloriesCalculatorSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save target'**
  String get caloriesCalculatorSaveAction;

  /// No description provided for @caloriesCalculatorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the calculated calorie target.'**
  String get caloriesCalculatorSaveFailed;

  /// No description provided for @caloriesGoalStartFoodTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you track today\'s food?'**
  String get caloriesGoalStartFoodTrackingTitle;

  /// No description provided for @caloriesGoalStartFoodTrackingBody.
  ///
  /// In en, this message translates to:
  /// **'I found {entryCount} food entries today. Count today as a full tracking day for this new target?'**
  String caloriesGoalStartFoodTrackingBody(int entryCount);

  /// No description provided for @caloriesGoalStartNoFoodTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'No food tracked today'**
  String get caloriesGoalStartNoFoodTrackingTitle;

  /// No description provided for @caloriesGoalStartNoFoodTrackingBody.
  ///
  /// In en, this message translates to:
  /// **'Today will be a starter day. Your new target starts now, but weekly learning starts tomorrow.'**
  String get caloriesGoalStartNoFoodTrackingBody;

  /// No description provided for @caloriesGoalStartFoodTrackingNoAction.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get caloriesGoalStartFoodTrackingNoAction;

  /// No description provided for @caloriesGoalStartFoodTrackingYesAction.
  ///
  /// In en, this message translates to:
  /// **'Count today'**
  String get caloriesGoalStartFoodTrackingYesAction;

  /// No description provided for @caloriesGoalStartFoodTrackingOkAction.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get caloriesGoalStartFoodTrackingOkAction;

  /// No description provided for @caloriesLearnedTdeeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Recalculate from learned TDEE'**
  String get caloriesLearnedTdeeSheetTitle;

  /// No description provided for @caloriesLearnedTdeeSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your last successful weekly check-in instead of an activity estimate.'**
  String get caloriesLearnedTdeeSheetSubtitle;

  /// No description provided for @caloriesLearnedTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Learned TDEE'**
  String get caloriesLearnedTdeeLabel;

  /// No description provided for @caloriesLearnedTdeeResultLabel.
  ///
  /// In en, this message translates to:
  /// **'New daily target'**
  String get caloriesLearnedTdeeResultLabel;

  /// No description provided for @caloriesLearnedTdeeUseProfileResetAction.
  ///
  /// In en, this message translates to:
  /// **'Use profile reset'**
  String get caloriesLearnedTdeeUseProfileResetAction;

  /// No description provided for @caloriesLearnedTdeeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the learned TDEE target.'**
  String get caloriesLearnedTdeeSaveFailed;

  /// No description provided for @caloriesLearnedTdeeRunRestartFailed.
  ///
  /// In en, this message translates to:
  /// **'Goal saved, but the run could not restart.'**
  String get caloriesLearnedTdeeRunRestartFailed;

  /// No description provided for @caloriesWeeklyCheckInDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get caloriesWeeklyCheckInDialogTitle;

  /// No description provided for @caloriesWeeklyCheckInDialogBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'We still need a bit more data before this weekly summary is complete.'**
  String get caloriesWeeklyCheckInDialogBlockedBody;

  /// No description provided for @caloriesWeeklyCheckInDialogLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low confidence: only start and end weights were available.'**
  String get caloriesWeeklyCheckInDialogLowConfidence;

  /// No description provided for @caloriesWeeklyCheckInBlockedUnstableWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight data was too noisy this week for a reliable TDEE update. Add steadier weigh-ins and try again.'**
  String get caloriesWeeklyCheckInBlockedUnstableWeight;

  /// No description provided for @caloriesWeeklyCheckInLaterAction.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get caloriesWeeklyCheckInLaterAction;

  /// No description provided for @caloriesWeeklyCheckInApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not close the weekly check-in.'**
  String get caloriesWeeklyCheckInApplyFailed;

  /// No description provided for @caloriesWeeklyCheckInHintReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in ready'**
  String get caloriesWeeklyCheckInHintReadyTitle;

  /// No description provided for @caloriesWeeklyCheckInHintReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Your last 7 completed days are ready to review.'**
  String get caloriesWeeklyCheckInHintReadyBody;

  /// No description provided for @caloriesWeeklyCheckInHintBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in needs data'**
  String get caloriesWeeklyCheckInHintBlockedTitle;

  /// No description provided for @caloriesWeeklyCheckInHintBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Finish the missing intake or weight data to complete the summary.'**
  String get caloriesWeeklyCheckInHintBlockedBody;

  /// No description provided for @caloriesWeeklyCheckInHintContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get caloriesWeeklyCheckInHintContinueAction;

  /// No description provided for @caloriesWeeklyCheckInHintStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Target getting stale'**
  String get caloriesWeeklyCheckInHintStaleTitle;

  /// No description provided for @caloriesWeeklyCheckInHintStaleBody.
  ///
  /// In en, this message translates to:
  /// **'Use your next weekly check-in to keep your target current.'**
  String get caloriesWeeklyCheckInHintStaleBody;

  /// No description provided for @caloriesWeeklyCheckInHintUrgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Target needs refresh'**
  String get caloriesWeeklyCheckInHintUrgentTitle;

  /// No description provided for @caloriesWeeklyCheckInHintUrgentBody.
  ///
  /// In en, this message translates to:
  /// **'You have been using older target data for a while now.'**
  String get caloriesWeeklyCheckInHintUrgentBody;

  /// No description provided for @caloriesWeeklyCheckInRedoAction.
  ///
  /// In en, this message translates to:
  /// **'Redo check-in'**
  String get caloriesWeeklyCheckInRedoAction;

  /// No description provided for @caloriesWeeklyCheckInShowAgainAction.
  ///
  /// In en, this message translates to:
  /// **'Show weekly check-in'**
  String get caloriesWeeklyCheckInShowAgainAction;

  /// No description provided for @caloriesWeeklyCheckInShowAgainFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reopen the weekly check-in.'**
  String get caloriesWeeklyCheckInShowAgainFailed;

  /// No description provided for @caloriesWeeklyCheckInSkipDayAction.
  ///
  /// In en, this message translates to:
  /// **'Mark day as skipped'**
  String get caloriesWeeklyCheckInSkipDayAction;

  /// No description provided for @caloriesWeeklyCheckInUnskipDayAction.
  ///
  /// In en, this message translates to:
  /// **'Undo skipped day'**
  String get caloriesWeeklyCheckInUnskipDayAction;

  /// No description provided for @caloriesWeeklyCheckInAutoAdjustedHint.
  ///
  /// In en, this message translates to:
  /// **'Target updated from weekly check-in:'**
  String get caloriesWeeklyCheckInAutoAdjustedHint;

  /// No description provided for @caloriesWeeklyCheckInTrackMissingWeightAction.
  ///
  /// In en, this message translates to:
  /// **'Add missing weight'**
  String get caloriesWeeklyCheckInTrackMissingWeightAction;

  /// No description provided for @caloriesWeeklyCheckInBlockedMissingIntake.
  ///
  /// In en, this message translates to:
  /// **'One or more days in this window have no intake yet. Log them or mark 1 or 2 empty days as skipped.'**
  String get caloriesWeeklyCheckInBlockedMissingIntake;

  /// No description provided for @caloriesWeeklyCheckInBlockedTooManyMissingIntake.
  ///
  /// In en, this message translates to:
  /// **'This window has 3 or more missing intake days. We will keep your last learned target until you log more complete days.'**
  String get caloriesWeeklyCheckInBlockedTooManyMissingIntake;

  /// No description provided for @caloriesWeeklyCheckInBlockedSkippedWithoutAverage.
  ///
  /// In en, this message translates to:
  /// **'A skipped day needs earlier logged intake in the same window before we can estimate it.'**
  String get caloriesWeeklyCheckInBlockedSkippedWithoutAverage;

  /// No description provided for @caloriesWeeklyCheckInBlockedMissingStartWeightOn.
  ///
  /// In en, this message translates to:
  /// **'Add a weight for the first day of this window ({date}) to continue.'**
  String caloriesWeeklyCheckInBlockedMissingStartWeightOn(Object date);

  /// No description provided for @caloriesWeeklyCheckInBlockedMissingEndWeightOn.
  ///
  /// In en, this message translates to:
  /// **'Add a weight for the last day of this window ({date}) to continue.'**
  String caloriesWeeklyCheckInBlockedMissingEndWeightOn(Object date);

  /// No description provided for @caloriesWeeklyCheckInBlockedMissingWeightDates.
  ///
  /// In en, this message translates to:
  /// **'Add weights for these dates to continue: {dates}.'**
  String caloriesWeeklyCheckInBlockedMissingWeightDates(Object dates);

  /// No description provided for @caloriesDebugActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Calorie debug actions'**
  String get caloriesDebugActionsTooltip;

  /// No description provided for @caloriesDebugDumpAction.
  ///
  /// In en, this message translates to:
  /// **'Download calorie debug TXT'**
  String get caloriesDebugDumpAction;

  /// No description provided for @caloriesDebugDumpSaveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save calorie debug TXT'**
  String get caloriesDebugDumpSaveDialogTitle;

  /// No description provided for @caloriesDebugDumpPrinted.
  ///
  /// In en, this message translates to:
  /// **'Downloaded calorie debug TXT ({rowCount} rows).'**
  String caloriesDebugDumpPrinted(int rowCount);

  /// No description provided for @caloriesDebugDumpCanceled.
  ///
  /// In en, this message translates to:
  /// **'Calorie debug TXT download canceled.'**
  String get caloriesDebugDumpCanceled;

  /// No description provided for @caloriesDebugDumpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download calorie debug TXT.'**
  String get caloriesDebugDumpFailed;

  /// No description provided for @caloriesSettingsDebugDumpAction.
  ///
  /// In en, this message translates to:
  /// **'Print calorie settings JSON'**
  String get caloriesSettingsDebugDumpAction;

  /// No description provided for @caloriesSettingsDebugDumpPrinted.
  ///
  /// In en, this message translates to:
  /// **'Printed calorie settings debug dump ({entryCount} goal entries).'**
  String caloriesSettingsDebugDumpPrinted(int entryCount);

  /// No description provided for @caloriesSettingsDebugDumpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not print calorie settings debug dump.'**
  String get caloriesSettingsDebugDumpFailed;

  /// No description provided for @caloriesWeeklyCheckInDebugDumpAction.
  ///
  /// In en, this message translates to:
  /// **'Print weekly check-in state'**
  String get caloriesWeeklyCheckInDebugDumpAction;

  /// No description provided for @caloriesWeeklyCheckInDebugDumpPrinted.
  ///
  /// In en, this message translates to:
  /// **'Printed weekly check-in debug dump.'**
  String get caloriesWeeklyCheckInDebugDumpPrinted;

  /// No description provided for @caloriesWeeklyCheckInDebugDumpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not print weekly check-in debug dump.'**
  String get caloriesWeeklyCheckInDebugDumpFailed;

  /// No description provided for @burnWeekPracticeDayBadge.
  ///
  /// In en, this message translates to:
  /// **'Practice day · counts from {date}'**
  String burnWeekPracticeDayBadge(Object date);

  /// No description provided for @caloriesProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get caloriesProteinLabel;

  /// No description provided for @caloriesCarbsLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get caloriesCarbsLabel;

  /// No description provided for @caloriesCarbsShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get caloriesCarbsShortLabel;

  /// No description provided for @caloriesFatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get caloriesFatLabel;

  /// No description provided for @diaryWeightDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set weight for {date}'**
  String diaryWeightDialogTitle(String date);

  /// No description provided for @diaryWeightSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get diaryWeightSaveAction;

  /// No description provided for @diaryWeightSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save weight.'**
  String get diaryWeightSaveFailed;

  /// No description provided for @caloriesRemoveEntryAction.
  ///
  /// In en, this message translates to:
  /// **'Remove entry'**
  String get caloriesRemoveEntryAction;

  /// No description provided for @caloriesRemoveEntryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove entry'**
  String get caloriesRemoveEntryDialogTitle;

  /// No description provided for @caloriesRemoveEntryDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Would you like to return this food to the inventory?'**
  String get caloriesRemoveEntryDialogMessage;

  /// No description provided for @caloriesRemoveEntryPreparedMealMessage.
  ///
  /// In en, this message translates to:
  /// **'Would you like to return this meal to the inventory?'**
  String get caloriesRemoveEntryPreparedMealMessage;

  /// No description provided for @caloriesRemoveEntryOnlyAction.
  ///
  /// In en, this message translates to:
  /// **'Delete from diary only'**
  String get caloriesRemoveEntryOnlyAction;

  /// No description provided for @caloriesRemoveAndRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Return to inventory'**
  String get caloriesRemoveAndRestoreAction;

  /// No description provided for @caloriesReturnPreparedMealFailed.
  ///
  /// In en, this message translates to:
  /// **'The meal could not be returned to inventory.'**
  String get caloriesReturnPreparedMealFailed;

  /// No description provided for @caloriesDeleteRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The food could not be added back to inventory.'**
  String get caloriesDeleteRestoreFailed;

  /// No description provided for @caloriesMissingInventorySourceDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Food no longer in inventory'**
  String get caloriesMissingInventorySourceDialogTitle;

  /// No description provided for @caloriesMissingInventorySourceDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is no longer in inventory, so it cannot be returned. Delete it from the diary only?'**
  String caloriesMissingInventorySourceDialogMessage(String name);

  /// No description provided for @caloriesDeleteDiaryOnlyConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete from diary'**
  String get caloriesDeleteDiaryOnlyConfirmAction;

  /// Title of the question before a diary entry is removed. name is the food name.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String caloriesRemoveEntryQuestion(String name);

  /// Body of the question before a diary entry is removed.
  ///
  /// In en, this message translates to:
  /// **'We delete the entry from the diary.'**
  String get caloriesRemoveEntryConsequence;

  /// No description provided for @caloriesDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete entry.'**
  String get caloriesDeleteFailed;

  /// No description provided for @caloriesAddEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add calorie entry'**
  String get caloriesAddEntryTitle;

  /// No description provided for @caloriesEntryDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie entry details'**
  String get caloriesEntryDetailsTitle;

  /// No description provided for @caloriesEntryUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Entry updated'**
  String get caloriesEntryUpdatedMessage;

  /// No description provided for @caloriesNutritionTableEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get caloriesNutritionTableEnergy;

  /// No description provided for @caloriesUnitKilojoule.
  ///
  /// In en, this message translates to:
  /// **'kJ'**
  String get caloriesUnitKilojoule;

  /// No description provided for @caloriesNutritionTableSaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'of which saturates'**
  String get caloriesNutritionTableSaturatedFat;

  /// No description provided for @caloriesNutritionTablePolyunsaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'of which polyunsaturates'**
  String get caloriesNutritionTablePolyunsaturatedFat;

  /// No description provided for @caloriesNutritionTableSugar.
  ///
  /// In en, this message translates to:
  /// **'of which sugars'**
  String get caloriesNutritionTableSugar;

  /// No description provided for @caloriesNutritionTableFiber.
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get caloriesNutritionTableFiber;

  /// No description provided for @caloriesNutritionTableSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt'**
  String get caloriesNutritionTableSalt;

  /// A nutrition label value that is a minimum: some foods of the meal do not list the nutrient, so the true value can only be higher.
  ///
  /// In en, this message translates to:
  /// **'≥ {value}'**
  String caloriesNutritionTableAtLeast(String value);

  /// No description provided for @caloriesEntryDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Entry removed'**
  String get caloriesEntryDeletedMessage;

  /// No description provided for @caloriesEntryReturnedToInventoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Returned to inventory'**
  String get caloriesEntryReturnedToInventoryMessage;

  /// No description provided for @caloriesEatAgainMissedStockMessage.
  ///
  /// In en, this message translates to:
  /// **'Logged again. Your inventory ran out, so it is empty now.'**
  String get caloriesEatAgainMissedStockMessage;

  /// Body of the question before a diary entry editor is left with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'The entry stays as it was.'**
  String get diaryEntryDiscardConsequence;

  /// Main button on the page of a logged diary entry. Logs the same food a second time.
  ///
  /// In en, this message translates to:
  /// **'Log again'**
  String get diaryEntryAgainAction;

  /// Button at the top of the page of a logged or planned diary entry. Opens the choice of another day or meal for the entry.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get diaryEntryMoveAction;

  /// Title of the calendar that picks the day a diary entry or a plan moves to.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get diaryMoveDayTitle;

  /// Message after a diary entry or a plan moved to another meal, such as dinner.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {meal}'**
  String diaryMovedToMeal(String name, String meal);

  /// Message after a diary entry or a plan moved to another day, such as Dec 10.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {day}'**
  String diaryMovedToDay(String name, String day);

  /// Message after a diary entry or a plan moved to today. name is the food name.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to today'**
  String diaryMovedToToday(String name);

  /// No description provided for @caloriesEntryPer100Label.
  ///
  /// In en, this message translates to:
  /// **'Per 100 {unit}'**
  String caloriesEntryPer100Label(String unit);

  /// No description provided for @caloriesEntryAmountStockExhaustedMessage.
  ///
  /// In en, this message translates to:
  /// **'Amount changed. Your inventory ran out, so it is empty now.'**
  String get caloriesEntryAmountStockExhaustedMessage;

  /// No description provided for @caloriesEntryAmountSourceMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Amount changed. The product is no longer in your inventory.'**
  String get caloriesEntryAmountSourceMissingMessage;

  /// No description provided for @caloriesEntryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found.'**
  String get caloriesEntryNotFound;

  /// No description provided for @caloriesEntryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get caloriesEntryNameLabel;

  /// No description provided for @caloriesEntryBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get caloriesEntryBrandLabel;

  /// No description provided for @caloriesEntryMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get caloriesEntryMealLabel;

  /// No description provided for @caloriesEntryAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Consumed amount'**
  String get caloriesEntryAmountLabel;

  /// No description provided for @caloriesEntryUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get caloriesEntryUnitLabel;

  /// No description provided for @caloriesPer100SectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition per 100'**
  String get caloriesPer100SectionTitle;

  /// No description provided for @caloriesPer100KcalLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy (kcal)'**
  String get caloriesPer100KcalLabel;

  /// No description provided for @caloriesPer100ProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get caloriesPer100ProteinLabel;

  /// No description provided for @caloriesPer100CarbsLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get caloriesPer100CarbsLabel;

  /// No description provided for @caloriesPer100FatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get caloriesPer100FatLabel;

  /// No description provided for @inventoryReceiptReviewManualAddNutritionAction.
  ///
  /// In en, this message translates to:
  /// **'Add more nutrients'**
  String get inventoryReceiptReviewManualAddNutritionAction;

  /// No description provided for @caloriesEntryDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get caloriesEntryDateTimeLabel;

  /// No description provided for @caloriesSaveEntryAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get caloriesSaveEntryAction;

  /// No description provided for @caloriesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save entry.'**
  String get caloriesSaveFailed;

  /// No description provided for @caloriesRequiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get caloriesRequiredField;

  /// No description provided for @caloriesInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid numbers.'**
  String get caloriesInvalidNumber;

  /// No description provided for @caloriesPositiveNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number greater than zero.'**
  String get caloriesPositiveNumberValidation;

  /// No description provided for @caloriesNonNegativeNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number equal to or greater than zero.'**
  String get caloriesNonNegativeNumberValidation;

  /// No description provided for @caloriesMealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get caloriesMealBreakfast;

  /// No description provided for @caloriesMealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get caloriesMealLunch;

  /// No description provided for @caloriesMealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get caloriesMealDinner;

  /// No description provided for @caloriesMealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get caloriesMealSnack;

  /// No description provided for @caloriesUnitKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get caloriesUnitKcal;

  /// No description provided for @caloriesUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get caloriesUnitKg;

  /// No description provided for @caloriesUnitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get caloriesUnitGram;

  /// No description provided for @caloriesUnitMilliliter.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get caloriesUnitMilliliter;

  /// No description provided for @diaryTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get diaryTodayTitle;

  /// Screen reader label of the Today button in the diary top bar, shown while another day is selected.
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get diaryJumpToTodayAction;

  /// No description provided for @diaryYesterdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get diaryYesterdayTitle;

  /// No description provided for @diaryTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get diaryTomorrowTitle;

  /// No description provided for @diaryDayAfterTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'In 2 days'**
  String get diaryDayAfterTomorrowTitle;

  /// Small line above the diary date for a day that is not today, yesterday, tomorrow or the day after tomorrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String diaryDaysAgo(int count);

  /// Small line above the diary date for a day that is not today, yesterday, tomorrow or the day after tomorrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in 1 day} other{in {count} days}}'**
  String diaryInDays(int count);

  /// Date in the diary header: the short weekday and the day with month.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {date}'**
  String diaryDateLine(String weekday, String date);

  /// No description provided for @diaryDayTypeTraining.
  ///
  /// In en, this message translates to:
  /// **'Training day'**
  String get diaryDayTypeTraining;

  /// No description provided for @diaryDayTypeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal day'**
  String get diaryDayTypeNormal;

  /// No description provided for @diaryDayTypePause.
  ///
  /// In en, this message translates to:
  /// **'Pause day'**
  String get diaryDayTypePause;

  /// No description provided for @diaryDayTypeTrainingShort.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get diaryDayTypeTrainingShort;

  /// No description provided for @diaryDayTypeNormalShort.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get diaryDayTypeNormalShort;

  /// No description provided for @diaryDayTypePauseShort.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get diaryDayTypePauseShort;

  /// No description provided for @diaryMealsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Meals could not be loaded'**
  String get diaryMealsLoadFailed;

  /// No description provided for @diaryQuickEatSourceBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get diaryQuickEatSourceBarcode;

  /// No description provided for @diaryQuickEatSourceManualSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get diaryQuickEatSourceManualSearch;

  /// No description provided for @diaryQuickEatSourceAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get diaryQuickEatSourceAi;

  /// No description provided for @diaryQuickEatInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Eat from inventory'**
  String get diaryQuickEatInventoryTitle;

  /// No description provided for @diaryQuickEatInventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No available food in inventory.'**
  String get diaryQuickEatInventoryEmpty;

  /// No description provided for @diaryQuickEatSourceQuickEntry.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get diaryQuickEatSourceQuickEntry;

  /// No description provided for @diaryQuickEntryDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get diaryQuickEntryDefaultName;

  /// No description provided for @diaryQuickEntryKcalLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get diaryQuickEntryKcalLabel;

  /// No description provided for @diaryQuickEntryValuesHeader.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get diaryQuickEntryValuesHeader;

  /// No description provided for @diaryQuickEntryKcalMissing.
  ///
  /// In en, this message translates to:
  /// **'Still missing: calories'**
  String get diaryQuickEntryKcalMissing;

  /// No description provided for @diaryQuickEntryAiHint.
  ///
  /// In en, this message translates to:
  /// **'Missing macros count as 0 g. The AI estimate is more precise.'**
  String get diaryQuickEntryAiHint;

  /// Title of the question before a quick diary entry with unsaved input is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard the quick entry?'**
  String get diaryQuickEntryDiscardQuestion;

  /// Body of the question before a quick diary entry is discarded.
  ///
  /// In en, this message translates to:
  /// **'We do not save the entry.'**
  String get diaryQuickEntryDiscardConsequence;

  /// No description provided for @diaryQuickEntryAiAction.
  ///
  /// In en, this message translates to:
  /// **'Estimate with AI instead'**
  String get diaryQuickEntryAiAction;

  /// No description provided for @diaryPlanSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Planned for {day}'**
  String diaryPlanSavedFor(String day);

  /// No description provided for @diaryPlanSavedToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get diaryPlanSavedToday;

  /// No description provided for @diaryPlanSavedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get diaryPlanSavedTomorrow;

  /// No description provided for @diaryPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Planned for the day'**
  String get diaryPlanSaved;

  /// Message after a planned food was removed from the plan. name is the food name.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from the plan'**
  String diaryPlanDeleted(String name);

  /// No description provided for @diaryPlanDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Plan could not be deleted'**
  String get diaryPlanDeleteFailed;

  /// No description provided for @diaryPlanSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get diaryPlanSaveAction;

  /// No description provided for @diaryPlanChanged.
  ///
  /// In en, this message translates to:
  /// **'Plan changed'**
  String get diaryPlanChanged;

  /// No description provided for @diaryPlanChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Plan could not be changed'**
  String get diaryPlanChangeFailed;

  /// No description provided for @diaryPlanCopyAction.
  ///
  /// In en, this message translates to:
  /// **'Also plan for…'**
  String get diaryPlanCopyAction;

  /// No description provided for @diaryPlanCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Also plan for'**
  String get diaryPlanCopyTitle;

  /// No description provided for @diaryPlanCopyRange.
  ///
  /// In en, this message translates to:
  /// **'{month} · 2 weeks'**
  String diaryPlanCopyRange(String month);

  /// No description provided for @diaryPlanCopyPlannedLegend.
  ///
  /// In en, this message translates to:
  /// **'• already planned'**
  String get diaryPlanCopyPlannedLegend;

  /// No description provided for @diaryPlanCopyConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick days} =1{Plan 1 day} other{Plan {count} days}}'**
  String diaryPlanCopyConfirm(int count);

  /// No description provided for @diaryPlanCopyConfirmKcal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Plan 1 day} other{Plan {count} days}} · {kcal} kcal'**
  String diaryPlanCopyConfirmKcal(int count, int kcal);

  /// No description provided for @diaryPlanCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Planned on 1 more day} other{Planned on {count} more days}}'**
  String diaryPlanCopied(int count);

  /// Last line of an opened meal time in the diary's bars view; opens the same copy sheet as the copy icon of the food list. Short, it is a text line.
  ///
  /// In en, this message translates to:
  /// **'Copy meal'**
  String get diaryMealCopyLine;

  /// No description provided for @diaryMealCopyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy as plan'**
  String get diaryMealCopyAction;

  /// No description provided for @diaryMealCopyPickMeal.
  ///
  /// In en, this message translates to:
  /// **'Pick a meal'**
  String get diaryMealCopyPickMeal;

  /// No description provided for @diaryMealCopyDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'To which days'**
  String get diaryMealCopyDaysLabel;

  /// No description provided for @diaryPlanCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Plans could not be saved'**
  String get diaryPlanCopyFailed;

  /// No description provided for @diaryPlanSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get diaryPlanSemanticsLabel;

  /// No description provided for @diaryPlanAcceptAction.
  ///
  /// In en, this message translates to:
  /// **'Eaten as planned'**
  String get diaryPlanAcceptAction;

  /// No description provided for @diaryPlanAcceptedWithoutStock.
  ///
  /// In en, this message translates to:
  /// **'Logged – no longer in stock'**
  String get diaryPlanAcceptedWithoutStock;

  /// No description provided for @diaryPlanAcceptedRecipe.
  ///
  /// In en, this message translates to:
  /// **'Logged – stock not deducted'**
  String get diaryPlanAcceptedRecipe;

  /// No description provided for @diaryPlanAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Plan could not be logged'**
  String get diaryPlanAcceptFailed;

  /// No description provided for @diaryPlanRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from plan'**
  String get diaryPlanRemoveAction;

  /// No description provided for @diaryOverduePlansHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Open plans from {day}} other{Open plans on {count} days, last {day}}}'**
  String diaryOverduePlansHint(int count, String day);

  /// Hint under the accept-plan option when the plan can only be eaten from a later day. {date} is the already formatted short date, e.g. 26. Dec.
  ///
  /// In en, this message translates to:
  /// **'Possible from {date}'**
  String diaryPlanAcceptFromHint(String date);

  /// No description provided for @diaryPlanAcceptAllAction.
  ///
  /// In en, this message translates to:
  /// **'Eat all as planned'**
  String get diaryPlanAcceptAllAction;

  /// No description provided for @diaryPlansAccepted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan eaten} other{{count} plans eaten}}'**
  String diaryPlansAccepted(int count);

  /// No description provided for @diaryPlansAcceptedPartly.
  ///
  /// In en, this message translates to:
  /// **'{eaten} of {total} plans eaten'**
  String diaryPlansAcceptedPartly(int eaten, int total);

  /// No description provided for @diaryPlansAcceptedWithoutStock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan eaten – not all in stock} other{{count} plans eaten – not all in stock}}'**
  String diaryPlansAcceptedWithoutStock(int count);

  /// No description provided for @diaryPlanAcceptMealInPot.
  ///
  /// In en, this message translates to:
  /// **'Mark the meal as cooked first'**
  String get diaryPlanAcceptMealInPot;

  /// No description provided for @diaryPlanAcceptMealGone.
  ///
  /// In en, this message translates to:
  /// **'The meal is no longer in stock'**
  String get diaryPlanAcceptMealGone;

  /// No description provided for @diaryPlanAcceptNutritionPending.
  ///
  /// In en, this message translates to:
  /// **'Fill the open rows of the meal first'**
  String get diaryPlanAcceptNutritionPending;

  /// No description provided for @diaryPlanAcceptRecipePending.
  ///
  /// In en, this message translates to:
  /// **'The recipe has no nutrition values yet.'**
  String get diaryPlanAcceptRecipePending;

  /// No description provided for @diaryPlanNutritionPending.
  ///
  /// In en, this message translates to:
  /// **'kcal open'**
  String get diaryPlanNutritionPending;

  /// Status of a planned row in the diary: its values are estimated and the recipe is not cooked yet.
  ///
  /// In en, this message translates to:
  /// **'Estimated, not cooked yet'**
  String get diaryPlanRowEstimatedNotCooked;

  /// Status of a planned row in the diary: the meal is cooked and in stock.
  ///
  /// In en, this message translates to:
  /// **'Cooked, in stock'**
  String get diaryPlanRowCookedInStock;

  /// Title of the sheet that asks how much of a planned row was taken.
  ///
  /// In en, this message translates to:
  /// **'How much did you take?'**
  String get diaryPlanTakeAmountTitle;

  /// Button of the sheet that asks how much was taken: logs the planned row in the diary.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get diaryPlanLogAction;

  /// No description provided for @diaryPlanShortTag.
  ///
  /// In en, this message translates to:
  /// **'Not in stock'**
  String get diaryPlanShortTag;

  /// Title of the sheet that asks in which meal a plan without a meal was eaten.
  ///
  /// In en, this message translates to:
  /// **'Which meal?'**
  String get diaryPlanMealQuestion;

  /// Heading of the diary section with the plans that belong to no meal, and the word on a planned row in a meal.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get diaryPlanSectionTitle;

  /// What dropping a plan on a meal does; also an action of a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Plan for {meal}'**
  String diaryPlanForMeal(String meal);

  /// Message after a plan was put into a meal.
  ///
  /// In en, this message translates to:
  /// **'Planned for {meal}'**
  String diaryPlanForMealDone(String meal);

  /// What dropping an eaten entry on a meal does; also an action of a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Move to {meal}'**
  String diaryMoveToMeal(String meal);

  /// Message after an eaten entry was moved to a meal.
  ///
  /// In en, this message translates to:
  /// **'Moved to {meal}'**
  String diaryMoveToMealDone(String meal);

  /// Under a meal while a row is dragged over it: what letting go does.
  ///
  /// In en, this message translates to:
  /// **'Let go: {action}'**
  String diaryDropHint(String action);

  /// Title of the sheet shown once when the diary opens for the first time.
  ///
  /// In en, this message translates to:
  /// **'How your diary works'**
  String get diaryIntroTitle;

  /// No description provided for @diaryIntroPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans are at the top'**
  String get diaryIntroPlannedTitle;

  /// No description provided for @diaryIntroPlannedText.
  ///
  /// In en, this message translates to:
  /// **'What you plan goes to the section “Planned” first.'**
  String get diaryIntroPlannedText;

  /// No description provided for @diaryIntroDragTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag'**
  String get diaryIntroDragTitle;

  /// No description provided for @diaryIntroDragText.
  ///
  /// In en, this message translates to:
  /// **'This puts it into a meal. It works with eaten food too.'**
  String get diaryIntroDragText;

  /// No description provided for @diaryIntroEatenTitle.
  ///
  /// In en, this message translates to:
  /// **'Eaten? Tap the check'**
  String get diaryIntroEatenTitle;

  /// No description provided for @diaryIntroEatenText.
  ///
  /// In en, this message translates to:
  /// **'Only then does it count as eaten.'**
  String get diaryIntroEatenText;

  /// Button that closes the sheet diaryIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get diaryIntroConfirm;

  /// No description provided for @diaryPlanMealPrepTag.
  ///
  /// In en, this message translates to:
  /// **'Pre-cooked'**
  String get diaryPlanMealPrepTag;

  /// No description provided for @diaryDashboardDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get diaryDashboardDone;

  /// No description provided for @diaryDashboardTileKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get diaryDashboardTileKcal;

  /// No description provided for @diaryDashboardKcalModeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get diaryDashboardKcalModeNumber;

  /// No description provided for @diaryDashboardKcalModeBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get diaryDashboardKcalModeBar;

  /// No description provided for @diaryDashboardKcalModeRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get diaryDashboardKcalModeRing;

  /// No description provided for @diaryDashboardTileMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get diaryDashboardTileMacros;

  /// No description provided for @diaryDashboardMacrosModeBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get diaryDashboardMacrosModeBars;

  /// No description provided for @diaryDashboardMacrosModeRings.
  ///
  /// In en, this message translates to:
  /// **'Rings'**
  String get diaryDashboardMacrosModeRings;

  /// No description provided for @diaryDashboardMacrosModeNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get diaryDashboardMacrosModeNumbers;

  /// No description provided for @diaryDashboardMacroProteinShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get diaryDashboardMacroProteinShort;

  /// No description provided for @diaryDashboardMacroCarbsShort.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get diaryDashboardMacroCarbsShort;

  /// No description provided for @diaryDashboardMacroFatShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get diaryDashboardMacroFatShort;

  /// Title of the question before the diary dashboard tile layout is reset.
  ///
  /// In en, this message translates to:
  /// **'Reset the tile layout?'**
  String get diaryDashboardResetQuestion;

  /// Body of the question before the diary dashboard tile layout is reset.
  ///
  /// In en, this message translates to:
  /// **'We delete your layout and show the tiles as at the start.'**
  String get diaryDashboardResetConsequence;

  /// No description provided for @diaryDashboardReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get diaryDashboardReset;

  /// No description provided for @diaryDashboardAddTile.
  ///
  /// In en, this message translates to:
  /// **'Add tile'**
  String get diaryDashboardAddTile;

  /// No description provided for @diaryDashboardTileMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get diaryDashboardTileMeals;

  /// No description provided for @diaryDashboardMealsModeBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get diaryDashboardMealsModeBars;

  /// No description provided for @diaryDashboardMealsModeList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get diaryDashboardMealsModeList;

  /// Name of the diary dashboard tile that shows the day's logged foods grouped by meal (shown in the tile menu and the add sheet).
  ///
  /// In en, this message translates to:
  /// **'Food list'**
  String get diaryDashboardTileEntries;

  /// No description provided for @diaryDashboardTileOverdue.
  ///
  /// In en, this message translates to:
  /// **'Open plans'**
  String get diaryDashboardTileOverdue;

  /// No description provided for @diaryDashboardOverdueModeCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get diaryDashboardOverdueModeCount;

  /// No description provided for @diaryDashboardOverdueModeDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get diaryDashboardOverdueModeDays;

  /// No description provided for @diaryDashboardOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day with open plans} other{days with open plans}}'**
  String diaryDashboardOverdueDays(int count);

  /// No description provided for @diaryDashboardOverdueNone.
  ///
  /// In en, this message translates to:
  /// **'No open plans'**
  String get diaryDashboardOverdueNone;

  /// No description provided for @diaryDashboardSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the tile layout.'**
  String get diaryDashboardSaveFailed;

  /// No description provided for @diaryDashboardTileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this tile.'**
  String get diaryDashboardTileLoadFailed;

  /// No description provided for @diaryDashboardResizeTile.
  ///
  /// In en, this message translates to:
  /// **'Resize'**
  String get diaryDashboardResizeTile;

  /// No description provided for @diaryDashboardTileDayType.
  ///
  /// In en, this message translates to:
  /// **'Day type'**
  String get diaryDashboardTileDayType;

  /// No description provided for @diaryDashboardModeIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get diaryDashboardModeIcon;

  /// No description provided for @diaryDashboardModeToggle.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get diaryDashboardModeToggle;

  /// No description provided for @diaryDayTypeTileSemantics.
  ///
  /// In en, this message translates to:
  /// **'{type}, tap to switch training'**
  String diaryDayTypeTileSemantics(String type);

  /// No description provided for @diaryDashboardHideTile.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get diaryDashboardHideTile;

  /// Label of a switch in a diary dashboard tile's settings sheet. Turning it off removes the tile's card background and border.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get diaryDashboardTileBackground;

  /// Menu action of a selected diary dashboard tile in edit mode. Lays a second tile on top of this one so the user can swipe between them.
  ///
  /// In en, this message translates to:
  /// **'Create stack'**
  String get diaryDashboardStackCreate;

  /// Same menu action as diaryDashboardStackCreate, shown when the tile already is a stack. Adds one more tile to it.
  ///
  /// In en, this message translates to:
  /// **'Add to stack'**
  String get diaryDashboardStackAdd;

  /// No description provided for @diaryDashboardModesLabel.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get diaryDashboardModesLabel;

  /// Greyed, not yet selectable option in the Ansicht picker of the Essensliste tile; the food list with pictures.
  ///
  /// In en, this message translates to:
  /// **'With pictures'**
  String get diaryEntriesViewPictures;

  /// Option in the Ansicht picker of the Essensliste tile; shows the food list as a table. Short, it sits in a narrow chip.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get diaryEntriesViewTable;

  /// No description provided for @diaryDashboardTileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get diaryDashboardTileWeight;

  /// No description provided for @diaryDashboardWeightModeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get diaryDashboardWeightModeNumber;

  /// No description provided for @diaryDashboardWeightModeSparkline.
  ///
  /// In en, this message translates to:
  /// **'Trend line'**
  String get diaryDashboardWeightModeSparkline;

  /// No description provided for @diaryDashboardWeightPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg/week'**
  String diaryDashboardWeightPerWeek(String kg);

  /// No description provided for @diaryDashboardTileTdee.
  ///
  /// In en, this message translates to:
  /// **'Energy use (TDEE)'**
  String get diaryDashboardTileTdee;

  /// No description provided for @diaryDashboardTdeeModeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get diaryDashboardTdeeModeNumber;

  /// No description provided for @diaryDashboardTdeeModeCompare.
  ///
  /// In en, this message translates to:
  /// **'Against the goal'**
  String get diaryDashboardTdeeModeCompare;

  /// No description provided for @diaryDashboardTdeePerDay.
  ///
  /// In en, this message translates to:
  /// **'burned per day'**
  String get diaryDashboardTdeePerDay;

  /// No description provided for @diaryDashboardTdeeDeficit.
  ///
  /// In en, this message translates to:
  /// **'deficit'**
  String get diaryDashboardTdeeDeficit;

  /// No description provided for @diaryDashboardTdeeSurplus.
  ///
  /// In en, this message translates to:
  /// **'surplus'**
  String get diaryDashboardTdeeSurplus;

  /// No description provided for @diaryDashboardTdeeAgainst.
  ///
  /// In en, this message translates to:
  /// **'goal {goal} · TDEE {tdee}'**
  String diaryDashboardTdeeAgainst(String goal, String tdee);

  /// No description provided for @diaryDashboardSizesLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get diaryDashboardSizesLabel;

  /// No description provided for @diaryDashboardSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'{columns}×{rows}'**
  String diaryDashboardSizeLabel(int columns, int rows);

  /// No description provided for @diaryDashboardSizeWide.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get diaryDashboardSizeWide;

  /// Hint line under the edit bar of the diary dashboard's edit mode; it goes away once the user has tapped a tile.
  ///
  /// In en, this message translates to:
  /// **'Tap a tile for options · hold to move'**
  String get diaryDashboardEditHint;

  /// No description provided for @diaryDashboardTileBudget.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get diaryDashboardTileBudget;

  /// Section heading in the diary dashboard's add-tile sheet for the main tiles (daily budget, food list).
  ///
  /// In en, this message translates to:
  /// **'Main tiles'**
  String get diaryDashboardMainTilesLabel;

  /// Section heading in the diary dashboard's add-tile sheet for all other, smaller tiles.
  ///
  /// In en, this message translates to:
  /// **'Extra tiles'**
  String get diaryDashboardExtraTilesLabel;

  /// No description provided for @diaryBalanceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Balance could not be loaded'**
  String get diaryBalanceLoadFailed;

  /// No description provided for @diaryBalanceEatenLabel.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get diaryBalanceEatenLabel;

  /// No description provided for @diaryBalanceLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get diaryBalanceLeftLabel;

  /// No description provided for @diaryBalanceAfterPlanChip.
  ///
  /// In en, this message translates to:
  /// **'After plan'**
  String get diaryBalanceAfterPlanChip;

  /// No description provided for @diaryBalanceLeftAfterPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Left after plan'**
  String get diaryBalanceLeftAfterPlanLabel;

  /// No description provided for @diaryMealsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing eaten yet'**
  String get diaryMealsEmptyTitle;

  /// No description provided for @diaryMealsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap “Eat” below to log food by barcode, from the inventory, search, or AI.'**
  String get diaryMealsEmptyHint;

  /// No description provided for @diaryMealsPlanEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get diaryMealsPlanEmptyTitle;

  /// No description provided for @diaryMealsPlanEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap “Eat” below to add what you want to eat on this day.'**
  String get diaryMealsPlanEmptyHint;

  /// One side of the switch Eaten | Incl. planned above the nutrition table on the meal-time page; also the table's column header. Shows eaten plus planned values.
  ///
  /// In en, this message translates to:
  /// **'Incl. planned'**
  String get diaryMealPageWithPlanned;

  /// Fixed button at the bottom of the meal-time page; adds food to this meal time. Short, it is a button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get diaryMealPageAdd;

  /// Planned kcal on the right end of the kcal line of the meal-time page; shows the planned amount still to eat.
  ///
  /// In en, this message translates to:
  /// **'+{kcal} planned'**
  String diaryMealPageKcalPlanned(String kcal);

  /// Text button in the Geplant heading of the meal-time page; eats all planned food of this meal time. Short, it is a text button.
  ///
  /// In en, this message translates to:
  /// **'Eat all'**
  String get diaryMealPageEatAll;

  /// Muted text on the page of a meal time that has no entries yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get diaryMealPageEmpty;

  /// Stands after the big eaten number on the meal-time page, e.g. / 730 kcal; the target of the meal time.
  ///
  /// In en, this message translates to:
  /// **'/ {kcal} kcal'**
  String diaryMealPageKcalTarget(String kcal);

  /// No description provided for @diaryMacroEatenOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{eaten} / {target} g'**
  String diaryMacroEatenOfTarget(String eaten, String target);

  /// No description provided for @diaryMealEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String diaryMealEntryCount(int count);

  /// No description provided for @progressScopeThisGoal.
  ///
  /// In en, this message translates to:
  /// **'This goal'**
  String get progressScopeThisGoal;

  /// No description provided for @progressScopeEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get progressScopeEarlier;

  /// No description provided for @progressGoalTime.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String progressGoalTime(String start, String end);

  /// No description provided for @progressTileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get progressTileWeight;

  /// No description provided for @progressTileTdee.
  ///
  /// In en, this message translates to:
  /// **'Energy use'**
  String get progressTileTdee;

  /// No description provided for @progressTileWeek.
  ///
  /// In en, this message translates to:
  /// **'This 7-day run'**
  String get progressTileWeek;

  /// No description provided for @progressTilePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get progressTilePhotos;

  /// No description provided for @progressTileTraining.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get progressTileTraining;

  /// No description provided for @progressPace.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg per week'**
  String progressPace(String kg);

  /// No description provided for @progressWayLeft.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg left to {target}'**
  String progressWayLeft(String kg, String target);

  /// No description provided for @progressWayBack.
  ///
  /// In en, this message translates to:
  /// **'To the goal: {kcal} kcal a day'**
  String progressWayBack(String kcal);

  /// No description provided for @progressWayReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get progressWayReached;

  /// No description provided for @progressWayMaintain.
  ///
  /// In en, this message translates to:
  /// **'Keep your weight'**
  String get progressWayMaintain;

  /// No description provided for @progressWayArrival.
  ///
  /// In en, this message translates to:
  /// **'around {date}'**
  String progressWayArrival(String date);

  /// No description provided for @progressWayTarget.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String progressWayTarget(String kg);

  /// No description provided for @progressWayTargetLine.
  ///
  /// In en, this message translates to:
  /// **'Goal {kg} kg'**
  String progressWayTargetLine(String kg);

  /// No description provided for @progressWayFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} kg'**
  String progressWayFromTo(String from, String to);

  /// No description provided for @progressWayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your weight and we draw your way.'**
  String get progressWayEmpty;

  /// No description provided for @progressWayLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight from the start to today and the way to the goal'**
  String get progressWayLabel;

  /// No description provided for @progressTdeeFairlySure.
  ///
  /// In en, this message translates to:
  /// **'fairly certain'**
  String get progressTdeeFairlySure;

  /// No description provided for @progressTdeeGettingSurer.
  ///
  /// In en, this message translates to:
  /// **'getting more certain'**
  String get progressTdeeGettingSurer;

  /// No description provided for @progressTdeeUnsure.
  ///
  /// In en, this message translates to:
  /// **'not certain yet'**
  String get progressTdeeUnsure;

  /// No description provided for @progressTdeeNotWeighed.
  ///
  /// In en, this message translates to:
  /// **'uncertain: not weighed for {days} days'**
  String progressTdeeNotWeighed(String days);

  /// No description provided for @progressTdeeOnDay.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String progressTdeeOnDay(String date);

  /// No description provided for @progressTdeeFirstGoal.
  ///
  /// In en, this message translates to:
  /// **'The value starts with your first goal.'**
  String get progressTdeeFirstGoal;

  /// No description provided for @progressTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy use over time. The narrower the area, the more certain.'**
  String get progressTdeeLabel;

  /// No description provided for @progressWeekPerDay.
  ///
  /// In en, this message translates to:
  /// **'a day, goal {kcal}'**
  String progressWeekPerDay(String kcal);

  /// No description provided for @progressWeekToday.
  ///
  /// In en, this message translates to:
  /// **'today, goal {kcal}'**
  String progressWeekToday(String kcal);

  /// No description provided for @progressWeekNoGoal.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get progressWeekNoGoal;

  /// No description provided for @progressPhotoChange.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg, {weeks, plural, =0{less than 1 week} =1{1 week} other{{weeks} weeks}}'**
  String progressPhotoChange(String kg, int weeks);

  /// No description provided for @progressPhotosNone.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get progressPhotosNone;

  /// No description provided for @progressTrainingAgainst.
  ///
  /// In en, this message translates to:
  /// **'against normal days'**
  String get progressTrainingAgainst;

  /// No description provided for @progressTrainingNoTraining.
  ///
  /// In en, this message translates to:
  /// **'No training days with food in the diary yet.'**
  String get progressTrainingNoTraining;

  /// No description provided for @progressTrainingNoNormal.
  ///
  /// In en, this message translates to:
  /// **'No normal days with food in the diary yet.'**
  String get progressTrainingNoNormal;

  /// No description provided for @progressDetailWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight over time: trend and weigh-ins'**
  String get progressDetailWeightLabel;

  /// No description provided for @progressDetailTrendInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Trend in this period'**
  String get progressDetailTrendInPeriod;

  /// No description provided for @progressDetailTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend {kg} kg'**
  String progressDetailTrend(String kg);

  /// No description provided for @progressDetailNotWeighed.
  ///
  /// In en, this message translates to:
  /// **'Trend, not weighed'**
  String get progressDetailNotWeighed;

  /// No description provided for @progressDetailNoWeights.
  ///
  /// In en, this message translates to:
  /// **'No weights in this period.'**
  String get progressDetailNoWeights;

  /// No description provided for @progressLegendTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get progressLegendTrend;

  /// No description provided for @progressLegendWeighed.
  ///
  /// In en, this message translates to:
  /// **'weighed'**
  String get progressLegendWeighed;

  /// No description provided for @progressLegendTdee.
  ///
  /// In en, this message translates to:
  /// **'Energy use'**
  String get progressLegendTdee;

  /// No description provided for @progressLegendLikely.
  ///
  /// In en, this message translates to:
  /// **'likely'**
  String get progressLegendLikely;

  /// No description provided for @progressLegendEaten.
  ///
  /// In en, this message translates to:
  /// **'eaten per day (weekly average)'**
  String get progressLegendEaten;

  /// No description provided for @progressPeriodThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get progressPeriodThreeMonths;

  /// No description provided for @progressPeriodBack.
  ///
  /// In en, this message translates to:
  /// **'Earlier period'**
  String get progressPeriodBack;

  /// No description provided for @progressPeriodOn.
  ///
  /// In en, this message translates to:
  /// **'Later period'**
  String get progressPeriodOn;

  /// No description provided for @progressDetailToTarget.
  ///
  /// In en, this message translates to:
  /// **'To {kg} kg'**
  String progressDetailToTarget(String kg);

  /// No description provided for @progressDetailLeft.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg left'**
  String progressDetailLeft(String kg);

  /// No description provided for @progressDetailLeftBy.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg left, around {date}'**
  String progressDetailLeftBy(String kg, String date);

  /// No description provided for @progressDetailTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String progressDetailTodayAt(String time);

  /// No description provided for @progressDetailDayAt.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String progressDetailDayAt(String day, String time);

  /// No description provided for @progressDetailToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get progressDetailToday;

  /// No description provided for @progressDetailLikely.
  ///
  /// In en, this message translates to:
  /// **'likely {low} to {high}'**
  String progressDetailLikely(String low, String high);

  /// No description provided for @progressDetailEatenPerDay.
  ///
  /// In en, this message translates to:
  /// **'Eaten per day'**
  String get progressDetailEatenPerDay;

  /// No description provided for @progressDetailEatenOnDay.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get progressDetailEatenOnDay;

  /// No description provided for @progressDetailEatenSoFar.
  ///
  /// In en, this message translates to:
  /// **'Eaten so far'**
  String get progressDetailEatenSoFar;

  /// No description provided for @progressDetailNothingLogged.
  ///
  /// In en, this message translates to:
  /// **'nothing entered'**
  String get progressDetailNothingLogged;

  /// No description provided for @progressDetailWhyArea.
  ///
  /// In en, this message translates to:
  /// **'Why an area?'**
  String get progressDetailWhyArea;

  /// No description provided for @progressDetailWhyAreaBody.
  ///
  /// In en, this message translates to:
  /// **'Nobody can measure your exact energy use. We work it out from your weight and your food. The narrower the area, the more certain the value. Every weigh-in and every full day helps.'**
  String get progressDetailWhyAreaBody;

  /// No description provided for @progressDetailNextReview.
  ///
  /// In en, this message translates to:
  /// **'Next review'**
  String get progressDetailNextReview;

  /// No description provided for @progressWeekLeft.
  ///
  /// In en, this message translates to:
  /// **'kcal left'**
  String get progressWeekLeft;

  /// No description provided for @progressWeekOver.
  ///
  /// In en, this message translates to:
  /// **'kcal over'**
  String get progressWeekOver;

  /// No description provided for @progressWeekEaten.
  ///
  /// In en, this message translates to:
  /// **'kcal eaten'**
  String get progressWeekEaten;

  /// No description provided for @progressWeekDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String progressWeekDay(int day, int total);

  /// No description provided for @progressWeekEatenOf.
  ///
  /// In en, this message translates to:
  /// **'{eaten} of {goal} kcal eaten'**
  String progressWeekEatenOf(String eaten, String goal);

  /// No description provided for @progressWeekDays.
  ///
  /// In en, this message translates to:
  /// **'{start} – {lastDay}'**
  String progressWeekDays(
    String firstDay,
    String lastDay,
    String start,
    String end,
  );

  /// No description provided for @progressWeekGoalGrams.
  ///
  /// In en, this message translates to:
  /// **'Goal {grams} g'**
  String progressWeekGoalGrams(String grams);

  /// No description provided for @progressWeekDayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get progressWeekDayByDay;

  /// No description provided for @progressWeekGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get progressWeekGoal;

  /// No description provided for @progressWeekOf.
  ///
  /// In en, this message translates to:
  /// **'of {goal}'**
  String progressWeekOf(String goal);

  /// No description provided for @progressWeekPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get progressWeekPause;

  /// No description provided for @progressWeekWhyGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal is higher on training days. It also rises or falls with your energy use.'**
  String get progressWeekWhyGoal;

  /// No description provided for @progressWeekAverage.
  ///
  /// In en, this message translates to:
  /// **'On average, {days, plural, =1{1 full day} other{{days} full days}}'**
  String progressWeekAverage(int days);

  /// No description provided for @progressWeekOfKcal.
  ///
  /// In en, this message translates to:
  /// **'of {goal} kcal'**
  String progressWeekOfKcal(String goal);

  /// No description provided for @progressTrainingOnDays.
  ///
  /// In en, this message translates to:
  /// **'on training days'**
  String get progressTrainingOnDays;

  /// No description provided for @progressTrainingKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get progressTrainingKcal;

  /// No description provided for @progressTrainingBar.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get progressTrainingBar;

  /// No description provided for @progressTrainingNormalBar.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get progressTrainingNormalBar;

  /// No description provided for @progressTrainingSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String progressTrainingSince(String date);

  /// No description provided for @progressTrainingFromTo.
  ///
  /// In en, this message translates to:
  /// **'from {start} to {end}'**
  String progressTrainingFromTo(String start, String end);

  /// No description provided for @progressTrainingCount.
  ///
  /// In en, this message translates to:
  /// **'Eaten per day on average, {period}: {training, plural, =1{1 training day} other{{training} training days}} and {rest, plural, =1{1 normal day} other{{rest} normal days}}.'**
  String progressTrainingCount(String period, int training, int rest);

  /// No description provided for @progressScopeGoal.
  ///
  /// In en, this message translates to:
  /// **'Current goal'**
  String get progressScopeGoal;

  /// No description provided for @progressScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get progressScopeAll;

  /// No description provided for @progressGoalMarker.
  ///
  /// In en, this message translates to:
  /// **'Goal {number}'**
  String progressGoalMarker(int number);

  /// No description provided for @progressGoalMenuSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String progressGoalMenuSince(String date);

  /// No description provided for @progressGoalMenuRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String progressGoalMenuRange(String start, String end);

  /// No description provided for @progressGrams.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String progressGrams(String grams);

  /// No description provided for @progressWeightPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg / week'**
  String progressWeightPerWeek(String kg);

  /// No description provided for @progressToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get progressToday;

  /// No description provided for @progressTdeeCheckInOpen.
  ///
  /// In en, this message translates to:
  /// **'Review waits in the diary'**
  String get progressTdeeCheckInOpen;

  /// No description provided for @progressKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String progressKcal(String kcal);

  /// No description provided for @progressLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this section.'**
  String get progressLoadFailed;

  /// No description provided for @diaryBalanceBaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get diaryBalanceBaseLabel;

  /// No description provided for @diaryBalancePlannedLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get diaryBalancePlannedLabel;

  /// No description provided for @diaryPreviousDayCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close {weekday}'**
  String diaryPreviousDayCloseAction(String weekday);

  /// No description provided for @diaryPreviousDayClosed.
  ///
  /// In en, this message translates to:
  /// **'{weekday} closed'**
  String diaryPreviousDayClosed(String weekday);

  /// Snack bar when a day type change (normal, training, pause) from the diary budget card was not saved.
  ///
  /// In en, this message translates to:
  /// **'Could not change the day type.'**
  String get diaryDayTypeSaveFailed;

  /// No description provided for @diaryPreviousDayCloseFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not close {weekday}.'**
  String diaryPreviousDayCloseFailed(String weekday);

  /// No description provided for @diaryPreviousDayReopenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reopen {weekday}.'**
  String diaryPreviousDayReopenFailed(String weekday);

  /// No description provided for @diaryPreviousDayReopenAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen {weekday}'**
  String diaryPreviousDayReopenAction(String weekday);

  /// No description provided for @diaryBalancePauseDayValue.
  ///
  /// In en, this message translates to:
  /// **'Pause day'**
  String get diaryBalancePauseDayValue;

  /// No description provided for @diaryBalancePauseDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ignored for learning'**
  String get diaryBalancePauseDaySubtitle;

  /// No description provided for @diaryBudgetDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily budget details'**
  String get diaryBudgetDetailsTitle;

  /// No description provided for @diaryBudgetDetailsButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get diaryBudgetDetailsButtonLabel;

  /// No description provided for @diaryBudgetDetailsTodaySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Day\'s calculation'**
  String get diaryBudgetDetailsTodaySectionTitle;

  /// No description provided for @diaryBudgetDetailsWeeklyAverageGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Base goal (weekly average)'**
  String get diaryBudgetDetailsWeeklyAverageGoalLabel;

  /// No description provided for @diaryBudgetDetailsTrainingDayAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Training day adjustment'**
  String get diaryBudgetDetailsTrainingDayAdjustmentLabel;

  /// No description provided for @diaryBudgetDetailsRestDayAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Normal day adjustment'**
  String get diaryBudgetDetailsRestDayAdjustmentLabel;

  /// No description provided for @diaryBudgetDetailsBaseGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Base daily goal'**
  String get diaryBudgetDetailsBaseGoalLabel;

  /// No description provided for @diaryBudgetDetailsCarryoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Evened out from previous days'**
  String get diaryBudgetDetailsCarryoverLabel;

  /// No description provided for @diaryBudgetDetailsEffectiveGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Effective daily goal'**
  String get diaryBudgetDetailsEffectiveGoalLabel;

  /// No description provided for @diaryBudgetDetailsEatenLabel.
  ///
  /// In en, this message translates to:
  /// **'Food eaten so far'**
  String get diaryBudgetDetailsEatenLabel;

  /// No description provided for @diaryBudgetDetailsPlannedLabel.
  ///
  /// In en, this message translates to:
  /// **'Open plans'**
  String get diaryBudgetDetailsPlannedLabel;

  /// No description provided for @diaryBudgetDetailsLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get diaryBudgetDetailsLeftLabel;

  /// No description provided for @diaryBudgetDetailsCarryoverSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'How it evens out'**
  String get diaryBudgetDetailsCarryoverSectionTitle;

  /// No description provided for @diaryBudgetDetailsCarryoverExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is the balance of completed days spread across the remaining days in this 7-day run.'**
  String get diaryBudgetDetailsCarryoverExplanation;

  /// No description provided for @diaryBudgetDetailsDaySavedLabel.
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get diaryBudgetDetailsDaySavedLabel;

  /// No description provided for @diaryBudgetDetailsDayOverLabel.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get diaryBudgetDetailsDayOverLabel;

  /// No description provided for @diaryBudgetDetailsDayExactLabel.
  ///
  /// In en, this message translates to:
  /// **'on target'**
  String get diaryBudgetDetailsDayExactLabel;

  /// No description provided for @diaryBudgetDetailsPauseDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause day'**
  String get diaryBudgetDetailsPauseDayLabel;

  /// No description provided for @diaryBudgetDetailsTotalCarryoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Total previous-day balance'**
  String get diaryBudgetDetailsTotalCarryoverLabel;

  /// No description provided for @diaryBudgetDetailsDistributionFormula.
  ///
  /// In en, this message translates to:
  /// **'{total} spread across {days} remaining days = {daily} / day'**
  String diaryBudgetDetailsDistributionFormula(
    String total,
    int days,
    String daily,
  );

  /// No description provided for @diaryBudgetDetailsMacroAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Macro impact: Carbs {carbs} · Fat {fat}'**
  String diaryBudgetDetailsMacroAdjustment(String carbs, String fat);

  /// No description provided for @diaryBudgetDetailsSafetyCapActive.
  ///
  /// In en, this message translates to:
  /// **'Safety limit active: Daily reduction was capped to prevent extreme restriction.'**
  String get diaryBudgetDetailsSafetyCapActive;

  /// No description provided for @diaryBudgetDetailsNoPreviousDays.
  ///
  /// In en, this message translates to:
  /// **'This is the first day of your active run. There is nothing to even out yet.'**
  String get diaryBudgetDetailsNoPreviousDays;

  /// No description provided for @diaryWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get diaryWeightTitle;

  /// No description provided for @diaryWeightMissingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Log your weight for better calculation.'**
  String get diaryWeightMissingPrompt;

  /// No description provided for @diaryWeightTrackNowAction.
  ///
  /// In en, this message translates to:
  /// **'Track now'**
  String get diaryWeightTrackNowAction;

  /// No description provided for @diaryWeightAddAction.
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get diaryWeightAddAction;

  /// No description provided for @diaryOkAction.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get diaryOkAction;

  /// No description provided for @caloriesCombinedFoodCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 food} other{{count} foods}}'**
  String caloriesCombinedFoodCount(int count);

  /// No description provided for @caloriesCombinedEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Combined'**
  String get caloriesCombinedEntryLabel;

  /// Diary amount of an entry eaten in pieces, e.g. 2 Stück (count and name of the piece).
  ///
  /// In en, this message translates to:
  /// **'{count} {name}'**
  String caloriesCountedPieces(String count, String name);

  /// Diary amount of an entry eaten as a named portion, e.g. 2× 40 g Brotscheibe.
  ///
  /// In en, this message translates to:
  /// **'{count}× {amount} {unit} {label}'**
  String caloriesCountedPortion(
    String count,
    String amount,
    String unit,
    String label,
  );

  /// No description provided for @caloriesBundlePortions.
  ///
  /// In en, this message translates to:
  /// **'{consumed} of {total} portions'**
  String caloriesBundlePortions(String consumed, int total);

  /// No description provided for @settingsProfileGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guest mode'**
  String get settingsProfileGuestSubtitle;

  /// No description provided for @settingsProfileSummaryHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get settingsProfileSummaryHeightLabel;

  /// No description provided for @settingsProfileSummaryHeightValue.
  ///
  /// In en, this message translates to:
  /// **'{height} cm'**
  String settingsProfileSummaryHeightValue(String height);

  /// No description provided for @settingsProfileSummaryAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get settingsProfileSummaryAgeLabel;

  /// No description provided for @settingsProfileSummaryAgeValue.
  ///
  /// In en, this message translates to:
  /// **'{age, plural, =1{1 year} other{{age} years}}'**
  String settingsProfileSummaryAgeValue(int age);

  /// No description provided for @settingsProfileSummaryNoProfile.
  ///
  /// In en, this message translates to:
  /// **'No body data yet. The calorie calculator saves it.'**
  String get settingsProfileSummaryNoProfile;

  /// No description provided for @settingsProfileSummaryCaloriesValue.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal/day'**
  String settingsProfileSummaryCaloriesValue(String kcal);

  /// No description provided for @settingsProfileSummaryWeightValue.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String settingsProfileSummaryWeightValue(String weight);

  /// No description provided for @settingsProfileSummaryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile.'**
  String get settingsProfileSummaryLoadFailed;

  /// No description provided for @settingsHealthGoalsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Health and goals'**
  String get settingsHealthGoalsSectionTitle;

  /// No description provided for @settingsMacroGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Macro Goals'**
  String get settingsMacroGoalsTitle;

  /// No description provided for @settingsMacroGoalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fat, carbs and protein'**
  String get settingsMacroGoalsSubtitle;

  /// No description provided for @settingsMacroGoalsSportActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Sport & workouts active'**
  String get settingsMacroGoalsSportActiveLabel;

  /// No description provided for @settingsMacroGoalsSportActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjusts recommendations for training'**
  String get settingsMacroGoalsSportActiveSubtitle;

  /// No description provided for @settingsMacroGoalsProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein per kg of body weight'**
  String get settingsMacroGoalsProteinLabel;

  /// No description provided for @settingsMacroGoalsFatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fat per kg of body weight'**
  String get settingsMacroGoalsFatLabel;

  /// No description provided for @settingsMacroGoalsCarbsAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates fill the remaining calories, up to {percent}%'**
  String settingsMacroGoalsCarbsAutoLabel(int percent);

  /// No description provided for @macroAdjustedWeightNote.
  ///
  /// In en, this message translates to:
  /// **'For protein and fat we use an adjusted body weight of {weight} kg, because fat tissue needs hardly any protein. These are guidelines, not medical advice. With severe overweight or conditions such as diabetes or kidney disease, talk to your doctor about your diet.'**
  String macroAdjustedWeightNote(String weight);

  /// No description provided for @settingsMacroGoalsPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily target preview'**
  String get settingsMacroGoalsPreviewTitle;

  /// No description provided for @settingsMacroGoalsResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset to recommendations'**
  String get settingsMacroGoalsResetButton;

  /// No description provided for @settingsMacroGoalsSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsMacroGoalsSaveButton;

  /// No description provided for @settingsMacroGoalsGramPerKg.
  ///
  /// In en, this message translates to:
  /// **'{value} g/kg'**
  String settingsMacroGoalsGramPerKg(String value);

  /// No description provided for @settingsMacroGoalsWarningBudgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'Protein and fat exceed the daily calorie goal'**
  String get settingsMacroGoalsWarningBudgetExceeded;

  /// Button under the long adjusted-weight note in the macro goals sheet that expands the note.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get settingsMacroGoalsNoticeMore;

  /// Button under the expanded adjusted-weight note in the macro goals sheet that collapses the note again.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get settingsMacroGoalsNoticeLess;

  /// Confirmation shown after the macro distribution in the macro goals sheet was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get settingsMacroGoalsSaved;

  /// Error shown when saving the macro distribution in the macro goals sheet fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save macro goals.'**
  String get settingsMacroGoalsSaveError;

  /// Note in the macro goals sheet: the app lowered the fat goal so that enough carbohydrates remain.
  ///
  /// In en, this message translates to:
  /// **'We lower fat so that enough carbs remain.'**
  String get settingsMacroGoalsFatLowered;

  /// Note in the macro goals sheet: the app raised the fat goal because carbohydrates make up at most the given percent of calories.
  ///
  /// In en, this message translates to:
  /// **'We raise fat because carbs make up at most {percent}%.'**
  String settingsMacroGoalsFatRaised(int percent);

  /// Gram amount shown for a macro goal in the macro goals sheet.
  ///
  /// In en, this message translates to:
  /// **'{value} g'**
  String settingsMacroGoalsGrams(String value);

  /// Percent share of calories for a macro in the macro goals sheet.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String settingsMacroGoalsPercent(int percent);

  /// Basis line under the daily target preview in the macro goals sheet: calorie target and the body weight it is based on.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal · {weight} kg'**
  String settingsMacroGoalsPreviewBasis(String kcal, String weight);

  /// No description provided for @settingsAppearanceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSectionTitle;

  /// No description provided for @settingsAppSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsAppSectionTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get settingsLanguageGerman;

  /// No description provided for @settingsThemeModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeModeTitle;

  /// No description provided for @settingsThemeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeModeSystem;

  /// No description provided for @settingsThemeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeModeLight;

  /// No description provided for @settingsThemeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeModeDark;

  /// No description provided for @settingsAccentTitle.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get settingsAccentTitle;

  /// No description provided for @settingsAccentLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get settingsAccentLime;

  /// No description provided for @settingsAccentPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get settingsAccentPink;

  /// No description provided for @settingsAccentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get settingsAccentViolet;

  /// No description provided for @settingsAccentCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get settingsAccentCyan;

  /// No description provided for @settingsAccentEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get settingsAccentEmerald;

  /// No description provided for @settingsDesignCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsDesignCustom;

  /// No description provided for @settingsCustomBaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from which design?'**
  String get settingsCustomBaseTitle;

  /// No description provided for @settingsCustomBaseMessage.
  ///
  /// In en, this message translates to:
  /// **'Custom starts as a copy. Then you can change every color.'**
  String get settingsCustomBaseMessage;

  /// No description provided for @settingsCustomColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit colors'**
  String get settingsCustomColorsTitle;

  /// No description provided for @settingsCustomColorsBasedOnLight.
  ///
  /// In en, this message translates to:
  /// **'Based on Light'**
  String get settingsCustomColorsBasedOnLight;

  /// No description provided for @settingsCustomColorsBasedOnDark.
  ///
  /// In en, this message translates to:
  /// **'Based on Dark'**
  String get settingsCustomColorsBasedOnDark;

  /// No description provided for @settingsCustomColorsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset colors'**
  String get settingsCustomColorsReset;

  /// No description provided for @settingsCustomColorsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last change'**
  String get settingsCustomColorsUndo;

  /// No description provided for @settingsCustomColorApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get settingsCustomColorApply;

  /// No description provided for @settingsCustomColorRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get settingsCustomColorRecent;

  /// No description provided for @settingsCustomColorRecentSwatch.
  ///
  /// In en, this message translates to:
  /// **'Recently used: {hex}'**
  String settingsCustomColorRecentSwatch(String hex);

  /// No description provided for @settingsCustomColorPaper.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get settingsCustomColorPaper;

  /// No description provided for @settingsCustomColorCard.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get settingsCustomColorCard;

  /// No description provided for @settingsCustomColorInk.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get settingsCustomColorInk;

  /// No description provided for @settingsCustomColorMuted.
  ///
  /// In en, this message translates to:
  /// **'Secondary text'**
  String get settingsCustomColorMuted;

  /// No description provided for @settingsCustomColorLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get settingsCustomColorLines;

  /// No description provided for @settingsCustomColorAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get settingsCustomColorAccent;

  /// No description provided for @settingsCustomColorPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get settingsCustomColorPlan;

  /// No description provided for @settingsCustomColorSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get settingsCustomColorSignal;

  /// No description provided for @settingsCustomPreviewCurry.
  ///
  /// In en, this message translates to:
  /// **'Lentil curry'**
  String get settingsCustomPreviewCurry;

  /// No description provided for @settingsCustomPreviewBar.
  ///
  /// In en, this message translates to:
  /// **'Protein bar'**
  String get settingsCustomPreviewBar;

  /// No description provided for @settingsCustomPreviewScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get settingsCustomPreviewScan;

  /// No description provided for @colorPickerHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorPickerHue;

  /// No description provided for @colorPickerSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get colorPickerSaturation;

  /// No description provided for @colorPickerBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get colorPickerBrightness;

  /// No description provided for @colorPickerPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String colorPickerPercent(int value);

  /// No description provided for @colorPickerDegrees.
  ///
  /// In en, this message translates to:
  /// **'{value}°'**
  String colorPickerDegrees(int value);

  /// No description provided for @settingsDiaryGoalSetGoalFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a goal first'**
  String get settingsDiaryGoalSetGoalFirst;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which data we store and what for'**
  String get settingsPrivacySubtitle;

  /// Address of the app's privacy text in this language, opened in the browser. It is not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'https://yamt.de/datenschutz-app/en/'**
  String get settingsPrivacyUrl;

  /// No description provided for @settingsHouseholdTitle.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get settingsHouseholdTitle;

  /// No description provided for @settingsHouseholdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite members and share'**
  String get settingsHouseholdSubtitle;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountTitle;

  /// No description provided for @settingsHealthConnectPlatformTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get settingsHealthConnectPlatformTitle;

  /// No description provided for @settingsHealthConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow us to read and save your weight in Health Connect.'**
  String get settingsHealthConnectSubtitle;

  /// No description provided for @settingsAppleHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get settingsAppleHealthTitle;

  /// No description provided for @settingsAppleHealthConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow us to read and save your weight in Apple Health.'**
  String get settingsAppleHealthConnectSubtitle;

  /// No description provided for @settingsHealthHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow older Health Connect history so earlier weigh-ins can load.'**
  String get settingsHealthHistorySubtitle;

  /// No description provided for @settingsHealthInstallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Install Health Connect before you can connect health data here.'**
  String get settingsHealthInstallSubtitle;

  /// No description provided for @settingsHealthConnectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We read and save your weight there.'**
  String get settingsHealthConnectedSubtitle;

  /// Second line of the connected Health row in the settings while the steps show in the diary.
  ///
  /// In en, this message translates to:
  /// **'We read your weight and steps there and save your weight.'**
  String get settingsHealthConnectedStepsSubtitle;

  /// No description provided for @settingsHealthConnectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get settingsHealthConnectedLabel;

  /// No description provided for @settingsHealthDisconnectDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect health access?'**
  String get settingsHealthDisconnectDialogTitle;

  /// No description provided for @settingsHealthDisconnectDialogBody.
  ///
  /// In en, this message translates to:
  /// **'We will no longer read or save your weight there until you connect Health Connect again.'**
  String get settingsHealthDisconnectDialogBody;

  /// No description provided for @settingsAppleHealthDisconnectDialogBody.
  ///
  /// In en, this message translates to:
  /// **'We will stop using your Apple Health data until you connect it again. The permissions on your iPhone stay unchanged.'**
  String get settingsAppleHealthDisconnectDialogBody;

  /// Last sentence of the question whether to disconnect Health, while the steps show in the diary. {switchTitle} is settingsStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'This also turns off “{switchTitle}”.'**
  String settingsHealthDisconnectStepsNote(String switchTitle);

  /// No description provided for @settingsHealthDisconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get settingsHealthDisconnectAction;

  /// No description provided for @settingsHealthDisconnectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Health access disconnected. Restart the app before reconnecting Health Connect.'**
  String get settingsHealthDisconnectSuccess;

  /// No description provided for @settingsAppleHealthDisconnectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Apple Health disconnected. You can reconnect it anytime in Settings.'**
  String get settingsAppleHealthDisconnectSuccess;

  /// No description provided for @settingsHealthDisconnectOpenedSettings.
  ///
  /// In en, this message translates to:
  /// **'Opened Settings so you can manage Apple Health access.'**
  String get settingsHealthDisconnectOpenedSettings;

  /// No description provided for @settingsHealthDisconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Health access could not be disconnected.'**
  String get settingsHealthDisconnectFailed;

  /// No description provided for @settingsHealthConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Health access could not be connected.'**
  String get settingsHealthConnectFailed;

  /// No description provided for @accountPageNoSession.
  ///
  /// In en, this message translates to:
  /// **'No active account session.'**
  String get accountPageNoSession;

  /// No description provided for @accountPageGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get accountPageGuestTitle;

  /// No description provided for @accountPageGuestDescription.
  ///
  /// In en, this message translates to:
  /// **'Link your guest account with Google to keep access across devices.'**
  String get accountPageGuestDescription;

  /// No description provided for @accountPageLinkGoogle.
  ///
  /// In en, this message translates to:
  /// **'Link with Google'**
  String get accountPageLinkGoogle;

  /// No description provided for @accountPageLinkEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Link with email & password'**
  String get accountPageLinkEmailPassword;

  /// No description provided for @accountPageLinkEmailPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Link guest account'**
  String get accountPageLinkEmailPasswordTitle;

  /// No description provided for @accountPageLinkEmailPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Create email sign-in credentials for this guest account.'**
  String get accountPageLinkEmailPasswordDescription;

  /// No description provided for @accountPageLinkEmailPasswordConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Link account'**
  String get accountPageLinkEmailPasswordConfirmAction;

  /// No description provided for @healthUnsupportedHint.
  ///
  /// In en, this message translates to:
  /// **'Health Connect or Apple Health is not available on this device.'**
  String get healthUnsupportedHint;

  /// No description provided for @accountPageLinkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account linked successfully.'**
  String get accountPageLinkSuccess;

  /// No description provided for @accountPageLinkNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Account linking was not completed. Please try again.'**
  String get accountPageLinkNotCompleted;

  /// No description provided for @accountPageLinkConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Account already in use'**
  String get accountPageLinkConflictTitle;

  /// No description provided for @accountPageLinkConflictDescription.
  ///
  /// In en, this message translates to:
  /// **'This sign-in credential is already linked to another profile. Choose how to continue.'**
  String get accountPageLinkConflictDescription;

  /// No description provided for @accountPageLinkConflictOverwriteAction.
  ///
  /// In en, this message translates to:
  /// **'Overwrite with this guest'**
  String get accountPageLinkConflictOverwriteAction;

  /// No description provided for @accountPageLinkConflictOverwriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this guest account and replace the old linked account.'**
  String get accountPageLinkConflictOverwriteSubtitle;

  /// No description provided for @accountPageLinkConflictDeleteGuestAction.
  ///
  /// In en, this message translates to:
  /// **'Delete guest and sign in'**
  String get accountPageLinkConflictDeleteGuestAction;

  /// No description provided for @accountPageLinkConflictDeleteGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this guest account and continue with the existing account.'**
  String get accountPageLinkConflictDeleteGuestSubtitle;

  /// No description provided for @accountPageLinkConflictOverwriteDone.
  ///
  /// In en, this message translates to:
  /// **'Credential moved to this guest account.'**
  String get accountPageLinkConflictOverwriteDone;

  /// No description provided for @accountPageLinkConflictDeleteGuestDone.
  ///
  /// In en, this message translates to:
  /// **'Guest account deleted. Signed in with existing account.'**
  String get accountPageLinkConflictDeleteGuestDone;

  /// No description provided for @accountPageGuestSessionRequired.
  ///
  /// In en, this message translates to:
  /// **'This action is only available for guest accounts.'**
  String get accountPageGuestSessionRequired;

  /// No description provided for @accountPageSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountPageSignOut;

  /// No description provided for @accountPageDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountPageDeleteAction;

  /// No description provided for @accountPageDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountPageDeleteDialogTitle;

  /// No description provided for @accountPageDeleteDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and cannot be undone.'**
  String get accountPageDeleteDialogMessage;

  /// No description provided for @accountPageDeleteDialogConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountPageDeleteDialogConfirmAction;

  /// No description provided for @accountPageDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get accountPageDeleteSuccess;

  /// No description provided for @accountPageDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get accountPageDisplayName;

  /// No description provided for @accountPageEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountPageEmail;

  /// No description provided for @accountPageUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get accountPageUserId;

  /// No description provided for @accountPageNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get accountPageNotSet;

  /// No description provided for @householdTitle.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get householdTitle;

  /// No description provided for @householdJoinLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get householdJoinLinkLabel;

  /// No description provided for @householdJoinLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste link or scan QR code'**
  String get householdJoinLinkHint;

  /// No description provided for @householdJoinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get householdJoinAction;

  /// No description provided for @householdJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Household joined.'**
  String get householdJoinSuccess;

  /// No description provided for @householdJoinInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid invite.'**
  String get householdJoinInvalidCode;

  /// No description provided for @householdJoinExpiredCode.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired.'**
  String get householdJoinExpiredCode;

  /// No description provided for @householdJoinOwnCode.
  ///
  /// In en, this message translates to:
  /// **'You are already in this household.'**
  String get householdJoinOwnCode;

  /// No description provided for @householdJoinNameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get householdJoinNameDialogTitle;

  /// No description provided for @householdJoinNameDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name so other household members can recognize you.'**
  String get householdJoinNameDialogMessage;

  /// No description provided for @householdJoinNameDialogFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get householdJoinNameDialogFieldLabel;

  /// No description provided for @householdJoinNameDialogRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get householdJoinNameDialogRequiredError;

  /// No description provided for @householdJoinNameDialogAction.
  ///
  /// In en, this message translates to:
  /// **'Save & Join'**
  String get householdJoinNameDialogAction;

  /// No description provided for @householdInviteCreate.
  ///
  /// In en, this message translates to:
  /// **'Invite members'**
  String get householdInviteCreate;

  /// No description provided for @householdInviteValidFor.
  ///
  /// In en, this message translates to:
  /// **'For one person, valid for 24 hours'**
  String get householdInviteValidFor;

  /// No description provided for @householdInviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get householdInviteCopyLink;

  /// No description provided for @householdInviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get householdInviteLinkCopied;

  /// No description provided for @householdInviteRefresh.
  ///
  /// In en, this message translates to:
  /// **'Create new invite'**
  String get householdInviteRefresh;

  /// No description provided for @householdInviteVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify your account with Google or email before you invite people.'**
  String get householdInviteVerificationRequired;

  /// No description provided for @householdJoinScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get householdJoinScanQr;

  /// No description provided for @householdKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your key is still loading. Please try again in a moment.'**
  String get householdKeyUnavailable;

  /// No description provided for @householdKeyRestoreMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} started fresh and can no longer read the shared pantry. Create an unlock code and give it to them.'**
  String householdKeyRestoreMemberMessage(Object name);

  /// No description provided for @householdKeyRestoreCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlock code'**
  String get householdKeyRestoreCodeLabel;

  /// No description provided for @householdKeyRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock pantry'**
  String get householdKeyRestoreAction;

  /// No description provided for @householdKeyRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pantry unlocked.'**
  String get householdKeyRestoreSuccess;

  /// No description provided for @householdKeyRestoreInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'This unlock code does not work.'**
  String get householdKeyRestoreInvalidCode;

  /// No description provided for @householdKeyRestoreCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create unlock code'**
  String get householdKeyRestoreCreateAction;

  /// No description provided for @householdKeyRestoreCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Give this code to {name}. It works until it is used or you create a new one.'**
  String householdKeyRestoreCodeHint(Object name);

  /// No description provided for @householdKeyRestoreCopyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get householdKeyRestoreCopyAction;

  /// No description provided for @householdKeyRestoreCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get householdKeyRestoreCopied;

  /// No description provided for @householdHostVerificationHint.
  ///
  /// In en, this message translates to:
  /// **'To invite other people into your household, link your guest account with Google or email & password.'**
  String get householdHostVerificationHint;

  /// No description provided for @householdRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get householdRemoveMemberTitle;

  /// No description provided for @householdRemoveMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this household? The shared items stay here.'**
  String householdRemoveMemberMessage(Object name);

  /// No description provided for @householdRemoveMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get householdRemoveMemberAction;

  /// No description provided for @householdRemoveMemberSuccess.
  ///
  /// In en, this message translates to:
  /// **'Member removed.'**
  String get householdRemoveMemberSuccess;

  /// No description provided for @householdLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave household?'**
  String get householdLeaveTitle;

  /// No description provided for @householdLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You go back to your own household. The shared items stay here.'**
  String get householdLeaveMessage;

  /// No description provided for @householdLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave household'**
  String get householdLeaveAction;

  /// No description provided for @householdLeaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Household left.'**
  String get householdLeaveSuccess;

  /// No description provided for @householdActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Household action failed. Please try again.'**
  String get householdActionFailed;

  /// No description provided for @householdLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the household.'**
  String get householdLoadFailed;

  /// No description provided for @householdKeyRestoreSelfMessage.
  ///
  /// In en, this message translates to:
  /// **'You started fresh, so the pantry of this household is locked. Ask another member for an unlock code and enter it here.'**
  String get householdKeyRestoreSelfMessage;

  /// No description provided for @householdAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get householdAdminBadge;

  /// No description provided for @householdMemberSelf.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String householdMemberSelf(Object name);

  /// No description provided for @householdMemberNoName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get householdMemberNoName;

  /// No description provided for @householdMemberActions.
  ///
  /// In en, this message translates to:
  /// **'Member actions'**
  String get householdMemberActions;

  /// No description provided for @householdMakeAdminAction.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get householdMakeAdminAction;

  /// No description provided for @householdMakeAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Make {name} admin?'**
  String householdMakeAdminTitle(Object name);

  /// No description provided for @householdMakeAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will invite and remove members. You stay in the household as a member.'**
  String householdMakeAdminMessage(Object name);

  /// No description provided for @householdMakeAdminSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} is now the admin.'**
  String householdMakeAdminSuccess(Object name);

  /// No description provided for @householdMemberNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer in the household.'**
  String get householdMemberNotFound;

  /// No description provided for @householdChanged.
  ///
  /// In en, this message translates to:
  /// **'The household changed in the meantime. Check it and try again.'**
  String get householdChanged;

  /// No description provided for @householdAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the admin can do that.'**
  String get householdAdminOnly;

  /// No description provided for @householdJoinLeaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Leave your shared household before you join another one.'**
  String get householdJoinLeaveFirst;

  /// No description provided for @householdLeaveOwnMessage.
  ///
  /// In en, this message translates to:
  /// **'You get a new, empty household. The others keep everything here.'**
  String get householdLeaveOwnMessage;

  /// No description provided for @householdLeaveSuccessorLabel.
  ///
  /// In en, this message translates to:
  /// **'Who leads the household after you?'**
  String get householdLeaveSuccessorLabel;

  /// No description provided for @householdDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete household?'**
  String get householdDeleteTitle;

  /// No description provided for @householdDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'You are the last member. Leaving deletes this household with all its items.'**
  String get householdDeleteMessage;

  /// No description provided for @householdDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Leave and delete'**
  String get householdDeleteAction;

  /// Title of the dialog HouseholdAccessLostListener shows when the server confirms the user lost access to the shared household.
  ///
  /// In en, this message translates to:
  /// **'No longer in the household'**
  String get householdAccessLostTitle;

  /// Body of the dialog HouseholdAccessLostListener shows when the server confirms the user lost access to the shared household; the app then shows the user's own household again.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to the shared household. We are showing your own household again.'**
  String get householdAccessLostBody;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// Title of the page Quellen in Settings. Also the label of the row Quellen directly above the row About the app.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get settingsSourcesTitle;

  /// Second line of the row Sources in Settings, below the title.
  ///
  /// In en, this message translates to:
  /// **'Where our product data comes from'**
  String get settingsSourcesSubtitle;

  /// Sentence on the Sources page saying what the app uses Open Food Facts for. Names no app.
  ///
  /// In en, this message translates to:
  /// **'Many product details and product photos come from Open Food Facts, a free database that anyone can contribute to.'**
  String get settingsSourcesUse;

  /// Required ODbL notice on the Sources page, shown below the sentence about Open Food Facts.
  ///
  /// In en, this message translates to:
  /// **'Contains information from Open Food Facts, which is made available here under the Open Database License (ODbL).'**
  String get settingsSourcesNotice;

  /// Row title on the Sources page. Tapping it opens openfoodfacts.org in the browser. Proper name.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts'**
  String get settingsSourcesOpenFoodFacts;

  /// Label of the database licence row on the Sources page. Tapping it opens the ODbL page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Database license'**
  String get settingsSourcesDatabase;

  /// Licence name shown in the database row on the Sources page. Proper name.
  ///
  /// In en, this message translates to:
  /// **'Open Database License (ODbL) 1.0'**
  String get settingsSourcesDatabaseLicense;

  /// Label of the contents licence row on the Sources page. Tapping it opens the DbCL page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Contents license'**
  String get settingsSourcesContents;

  /// Licence name shown in the contents row on the Sources page. Proper name.
  ///
  /// In en, this message translates to:
  /// **'Database Contents License (DbCL) 1.0'**
  String get settingsSourcesContentsLicense;

  /// Label of the photo licence row on the Sources page. Tapping it opens the CC BY-SA 3.0 page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Photo license'**
  String get settingsSourcesPhotos;

  /// Licence name shown in the photo row on the Sources page. Proper name.
  ///
  /// In en, this message translates to:
  /// **'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)'**
  String get settingsSourcesPhotosLicense;

  /// Error message on the Sources page when a row's link cannot be opened. The page stays open.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get settingsSourcesLinkFailed;

  /// Screen reader label of the icon at the end of each row on the Sources page. It is not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Opens in the browser'**
  String get settingsSourcesOpensInBrowser;

  /// Sentence on the Sources page below the last product source row, saying where the values of foods without a brand come from. Names no app.
  ///
  /// In en, this message translates to:
  /// **'The nutrition values of foods without a brand come from the Bundeslebensmittelschlüssel, the portion sizes from a Norwegian and a Dutch table.'**
  String get settingsSourcesPlainFoodsUse;

  /// Notice on the Sources page below the sentence about plain foods, saying which calorie values we recalculated and after whose correction. Plain text, no link.
  ///
  /// In en, this message translates to:
  /// **'For some foods we recalculated the calories following the correction by the Max Rubner-Institut of August 2026.'**
  String get settingsSourcesPlainFoodsNotice;

  /// Row title on the Sources page for the German food table with the nutrition values (BLS), in plain words. Its credit line below names it. Tapping it opens blsdb.de in the browser.
  ///
  /// In en, this message translates to:
  /// **'German nutrition table'**
  String get settingsSourcesBls;

  /// Second line of the BLS row on the Sources page: the exact credit of the table. Shown in full, never cut or translated.
  ///
  /// In en, this message translates to:
  /// **'Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI: 10.25826/Data20251217-134202-0'**
  String get settingsSourcesBlsCredit;

  /// Row title on the Sources page for the Norwegian table of portion sizes (Matvaretabellen), in plain words. Its credit line below names it. Tapping it opens matvaretabellen.no in the browser.
  ///
  /// In en, this message translates to:
  /// **'Norwegian portion sizes'**
  String get settingsSourcesMatvaretabellen;

  /// Second line of the Matvaretabellen row on the Sources page: the exact credit of the table. Shown in full, never cut or translated.
  ///
  /// In en, this message translates to:
  /// **'Matvaretabellen, Mattilsynet, www.matvaretabellen.no'**
  String get settingsSourcesMatvaretabellenCredit;

  /// Row title on the Sources page for the Dutch table of portion sizes (Portie-online), in plain words. Its credit line below names it. Tapping it opens portie-online.rivm.nl in the browser.
  ///
  /// In en, this message translates to:
  /// **'Dutch portion sizes'**
  String get settingsSourcesPortieOnline;

  /// Second line of the Portie-online row on the Sources page: the exact credit of the table. Shown in full, never cut or translated.
  ///
  /// In en, this message translates to:
  /// **'Voedingseenheden en matenbestand, Portie-online versie 2026/2.1, Rijksinstituut voor Volksgezondheid en Milieu'**
  String get settingsSourcesPortieOnlineCredit;

  /// Row title on the Sources page for the licence of the three food tables. Tapping it opens the CC BY 4.0 page in the browser.
  ///
  /// In en, this message translates to:
  /// **'License of the three tables'**
  String get settingsSourcesTables;

  /// Second line of the licence row for the three food tables on the Sources page: the full licence name. Shown in full, never shortened.
  ///
  /// In en, this message translates to:
  /// **'Creative Commons Attribution 4.0 International (CC BY 4.0)'**
  String get settingsSourcesTablesLicense;

  /// No description provided for @settingsHomeWidgetVerboseModeTitle.
  ///
  /// In en, this message translates to:
  /// **'More on the home screen'**
  String get settingsHomeWidgetVerboseModeTitle;

  /// No description provided for @settingsHomeWidgetVerboseModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show meals and macros too'**
  String get settingsHomeWidgetVerboseModeSubtitle;

  /// No description provided for @settingsPlanShortageReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me of missing ingredients'**
  String get settingsPlanShortageReminderTitle;

  /// No description provided for @settingsPlanShortageReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The day before, when planned food lacks something'**
  String get settingsPlanShortageReminderSubtitle;

  /// Subtitle of the reminder switch when it is on but the system blocks the app's notifications; a tap opens the system settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Tap to allow them.'**
  String get settingsPlanShortageReminderBlocked;

  /// No description provided for @settingsPlanShortageReminderTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsPlanShortageReminderTimeTitle;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get commonOr;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Login with Google'**
  String get loginWithGoogle;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'yamt'**
  String get authBrandTitle;

  /// No description provided for @authBrandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track what you eat and cook what you have.'**
  String get authBrandSubtitle;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get authContinueAsGuest;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot?'**
  String get authForgotPassword;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Safe button of the app-wide confirm dialog when the user keeps the data (for example a saved draft or an existing item) instead of deleting or discarding it.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get confirmKeep;

  /// Safe button of the app-wide confirm dialog when the user stays in the current edit instead of leaving it and losing changes.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get confirmKeepEditing;

  /// Safe button of the app-wide confirm dialog when the user declines the suggested action for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get confirmNotNow;

  /// No description provided for @validationPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsDoNotMatch;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authFailed;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is not valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This user account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for this email.'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is incorrect.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'The login credentials are invalid.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email.'**
  String get authErrorEmailAlreadyInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not enabled.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetworkRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get authErrorNetworkRequestFailed;

  /// No description provided for @authErrorRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to continue.'**
  String get authErrorRequiresRecentLogin;

  /// No description provided for @authErrorAccountExistsWithDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with a different sign-in method.'**
  String get authErrorAccountExistsWithDifferentCredential;

  /// No description provided for @authErrorCredentialAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This credential is already used by another account.'**
  String get authErrorCredentialAlreadyInUse;

  /// No description provided for @authErrorProviderAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This sign-in provider is already linked to your account.'**
  String get authErrorProviderAlreadyLinked;

  /// No description provided for @authErrorGoogleSignInCanceled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authErrorGoogleSignInCanceled;

  /// No description provided for @authErrorGoogleIdTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not return a valid token.'**
  String get authErrorGoogleIdTokenMissing;

  /// First line of the snack bar after a food or meal was logged in the diary.
  ///
  /// In en, this message translates to:
  /// **'{name} logged'**
  String loggedEntryMessage(String name);

  /// Second line of that snack bar; {amount} is the logged amount with its unit, such as 120 g.
  ///
  /// In en, this message translates to:
  /// **'{amount} · just now'**
  String loggedEntryDetail(String amount);

  /// No description provided for @commonUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndoAction;

  /// Button that discards unsaved input in a discard question. Shared by all features.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscardAction;

  /// Title of the question before leaving an editor with unsaved changes. Shared by all features.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get commonDiscardChangesQuestion;

  /// No description provided for @commonUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo.'**
  String get commonUndoFailed;

  /// No description provided for @commonNotImplementedYet.
  ///
  /// In en, this message translates to:
  /// **'Not implemented yet'**
  String get commonNotImplementedYet;

  /// What the kcal in the bar at a food picture hold for: one portion of a meal or recipe.
  ///
  /// In en, this message translates to:
  /// **'per serving'**
  String get commonPerPortion;

  /// What the kcal in the bar at a food picture hold for: one piece of a meal kept in pieces.
  ///
  /// In en, this message translates to:
  /// **'per piece'**
  String get commonPerPiece;

  /// What a screen reader says in place of the sign '≈' before an estimated value.
  ///
  /// In en, this message translates to:
  /// **'about'**
  String get commonApproximately;

  /// An energy value with its unit, in the locale's number format (macro line, calorie goal chips).
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String commonKcalValue(int kcal);

  /// No description provided for @onboardingNextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNextAction;

  /// No description provided for @onboardingFinishOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Your answers are kept, so try again once you are online.'**
  String get onboardingFinishOffline;

  /// No description provided for @onboardingGoalWeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set your goal weight.'**
  String get onboardingGoalWeightSubtitle;

  /// No description provided for @onboardingGoalWeightTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal weight (kg)'**
  String get onboardingGoalWeightTargetLabel;

  /// No description provided for @onboardingGoalWeightLoseFeedback.
  ///
  /// In en, this message translates to:
  /// **'You want to lose weight.'**
  String get onboardingGoalWeightLoseFeedback;

  /// No description provided for @onboardingGoalWeightGainFeedback.
  ///
  /// In en, this message translates to:
  /// **'You want to gain weight.'**
  String get onboardingGoalWeightGainFeedback;

  /// No description provided for @onboardingGoalWeightMaintainFeedback.
  ///
  /// In en, this message translates to:
  /// **'You want to maintain your weight.'**
  String get onboardingGoalWeightMaintainFeedback;

  /// No description provided for @onboardingPaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Pace'**
  String get onboardingPaceTitle;

  /// No description provided for @onboardingPaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How fast do you want to reach your goal?'**
  String get onboardingPaceSubtitle;

  /// No description provided for @onboardingPaceMaintainMessage.
  ///
  /// In en, this message translates to:
  /// **'Since you want to maintain your weight, we will simply calculate your maintenance calories. You don\'t need to set a pace.'**
  String get onboardingPaceMaintainMessage;

  /// No description provided for @onboardingPaceWarningLoseMessage.
  ///
  /// In en, this message translates to:
  /// **'Losing more than 0.5 kg per week is quite high. Make sure you still get enough nutrients!'**
  String get onboardingPaceWarningLoseMessage;

  /// No description provided for @onboardingPaceWarningGainMessage.
  ///
  /// In en, this message translates to:
  /// **'Gaining more than 0.5 kg per week is quite high. A more moderate pace helps build muscle without adding too much fat.'**
  String get onboardingPaceWarningGainMessage;

  /// Legend of the week depot chart: the training days and their count.
  ///
  /// In en, this message translates to:
  /// **'Training ({days, plural, =1{1 day} other{{days} days}})'**
  String trainingWeekDepotTrainingDays(int days);

  /// Legend of the week depot chart: the normal days and their count.
  ///
  /// In en, this message translates to:
  /// **'Normal day ({days, plural, =1{1 day} other{{days} days}})'**
  String trainingWeekDepotRestDays(int days);

  /// No description provided for @onboardingTrainingDaysTrainingResult.
  ///
  /// In en, this message translates to:
  /// **'🏋️ Training ({days} days)'**
  String onboardingTrainingDaysTrainingResult(int days);

  /// No description provided for @onboardingTrainingDaysRestResult.
  ///
  /// In en, this message translates to:
  /// **'🛋️ Normal day ({days} days)'**
  String onboardingTrainingDaysRestResult(int days);

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'All set!'**
  String get onboardingReadyTitle;

  /// No description provided for @introWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to YAMT'**
  String get introWelcomeTitle;

  /// No description provided for @introWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Track what you eat, learn what your body really burns, and keep your kitchen in order.'**
  String get introWelcomeBody;

  /// No description provided for @introStartAction.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introStartAction;

  /// No description provided for @introLoginAction.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get introLoginAction;

  /// No description provided for @introCalorieModelTitle.
  ///
  /// In en, this message translates to:
  /// **'It all starts with what you put in.'**
  String get introCalorieModelTitle;

  /// No description provided for @introCalorieModelBody.
  ///
  /// In en, this message translates to:
  /// **'Your weight follows a simple equation: the energy you eat against the energy your body burns. Eat more than you burn and you gain. Eat less and you lose.'**
  String get introCalorieModelBody;

  /// No description provided for @introInputQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your body is a furnace that never sleeps.'**
  String get introInputQualityTitle;

  /// No description provided for @introInputQualityBody.
  ///
  /// In en, this message translates to:
  /// **'Around the clock you burn energy: for your heartbeat, your brain, your breathing and steady warmth. On top comes every small motion of the day — stairs, fidgeting, shivering, walking.'**
  String get introInputQualityBody;

  /// No description provided for @introFollowTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your scale corrects the estimate.'**
  String get introFollowTargetTitle;

  /// No description provided for @introFollowTargetBody.
  ///
  /// In en, this message translates to:
  /// **'After the first seven days we compare that starting value with how your weight actually moved, and correct it. Then again week after week.'**
  String get introFollowTargetBody;

  /// No description provided for @introGoalDirectionBody.
  ///
  /// In en, this message translates to:
  /// **'To lose weight we subtract calories from your burn, to gain weight we add some. To maintain, your target simply matches it.'**
  String get introGoalDirectionBody;

  /// No description provided for @introGoalDirectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your goal bends the number.'**
  String get introGoalDirectionTitle;

  /// No description provided for @introTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'One weigh-in says nothing. The week says everything.'**
  String get introTrendTitle;

  /// No description provided for @introTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Water, salt and a late dinner move the scale by a kilo overnight. That is noise, not fat.'**
  String get introTrendBody;

  /// No description provided for @introExtrasTitle.
  ///
  /// In en, this message translates to:
  /// **'And the rest of your kitchen comes along.'**
  String get introExtrasTitle;

  /// No description provided for @introExtrasBody.
  ///
  /// In en, this message translates to:
  /// **'Save recipes and plan with a shopping list, scan barcodes to see what is in stock, take food off a receipt, or describe it and let the AI fill in the details.'**
  String get introExtrasBody;

  /// No description provided for @introIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'First we need a rough picture of you.'**
  String get introIdentityTitle;

  /// No description provided for @introIdentitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Before the app learns your real numbers, we need a scientific starting point for your basal metabolism.'**
  String get introIdentitySubtitle;

  /// No description provided for @introBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get introBirthDateLabel;

  /// No description provided for @introBirthDateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please pick your birthday.'**
  String get introBirthDateEmpty;

  /// No description provided for @introCalorieModelHighlight.
  ///
  /// In en, this message translates to:
  /// **'what you put in'**
  String get introCalorieModelHighlight;

  /// No description provided for @introCalorieModelNote.
  ///
  /// In en, this message translates to:
  /// **'The food half of the equation is tangible: what you eat can be weighed, seen and logged almost to the gram.'**
  String get introCalorieModelNote;

  /// No description provided for @introInputQualityHighlight.
  ///
  /// In en, this message translates to:
  /// **'never sleeps'**
  String get introInputQualityHighlight;

  /// No description provided for @introInputQualityNote.
  ///
  /// In en, this message translates to:
  /// **'The catch: nobody can measure that burn directly. So we begin with a starting value, estimated from your details.'**
  String get introInputQualityNote;

  /// No description provided for @introFollowTargetHighlight.
  ///
  /// In en, this message translates to:
  /// **'corrects the estimate'**
  String get introFollowTargetHighlight;

  /// No description provided for @introFollowTargetNote.
  ///
  /// In en, this message translates to:
  /// **'So the first week is a measurement, not a verdict. Do not read too much into it.'**
  String get introFollowTargetNote;

  /// No description provided for @introGoalDirectionHighlight.
  ///
  /// In en, this message translates to:
  /// **'bends the number'**
  String get introGoalDirectionHighlight;

  /// No description provided for @introGoalDirectionNote.
  ///
  /// In en, this message translates to:
  /// **'You pick the pace. We do the arithmetic every single day.'**
  String get introGoalDirectionNote;

  /// No description provided for @introTrendHighlight.
  ///
  /// In en, this message translates to:
  /// **'The week says everything'**
  String get introTrendHighlight;

  /// No description provided for @introTrendNote.
  ///
  /// In en, this message translates to:
  /// **'That is why the correction reads the trend across the whole week, so a bad morning never rewrites your plan.'**
  String get introTrendNote;

  /// No description provided for @introExtrasHighlight.
  ///
  /// In en, this message translates to:
  /// **'the rest of your kitchen'**
  String get introExtrasHighlight;

  /// No description provided for @introExtrasNote.
  ///
  /// In en, this message translates to:
  /// **'Logging stops being homework when the food is already in the app.'**
  String get introExtrasNote;

  /// No description provided for @introSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is your estimated starting value. From your start day YAMT compares your food with your weight for seven days and corrects the number, then again every week.'**
  String get introSummarySubtitle;

  /// No description provided for @introBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'What are your current numbers?'**
  String get introBodyTitle;

  /// No description provided for @introBodySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Body weight and height decide how many cells have to be supplied with oxygen and glucose at rest.'**
  String get introBodySubtitle;

  /// No description provided for @introWeightKgUnit.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get introWeightKgUnit;

  /// No description provided for @introSportTitle.
  ///
  /// In en, this message translates to:
  /// **'On which days do you train?'**
  String get introSportTitle;

  /// No description provided for @introSportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every session counts toward your energy use. Training days get it, normal days a little less.'**
  String get introSportSubtitle;

  /// No description provided for @introWeekDepotTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories per day across the week'**
  String get introWeekDepotTitle;

  /// No description provided for @introIdentityPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your details are used for the energy calculation only.'**
  String get introIdentityPrivacyNote;

  /// No description provided for @introBodyWeighInNote.
  ///
  /// In en, this message translates to:
  /// **'Weigh yourself in the morning after getting up. That keeps your values comparable.'**
  String get introBodyWeighInNote;

  /// No description provided for @introSummaryDepotHint.
  ///
  /// In en, this message translates to:
  /// **'Your sessions are part of the weekly budget. A training day gets one session more than a normal day.'**
  String get introSummaryDepotHint;

  /// No description provided for @introStartDayTitle.
  ///
  /// In en, this message translates to:
  /// **'When does your first week start?'**
  String get introStartDayTitle;

  /// No description provided for @introStartDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get introStartDayToday;

  /// No description provided for @introStartDayTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Also log what you have already eaten today.'**
  String get introStartDayTodayHint;

  /// No description provided for @introStartDayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get introStartDayTomorrow;

  /// No description provided for @introStartDayTomorrowHint.
  ///
  /// In en, this message translates to:
  /// **'Try the app today. It does not count yet.'**
  String get introStartDayTomorrowHint;

  /// No description provided for @introStartDayOther.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get introStartDayOther;

  /// No description provided for @introStartDayOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Until then you practice and nothing counts.'**
  String get introStartDayOtherHint;

  /// No description provided for @introStartTodayAction.
  ///
  /// In en, this message translates to:
  /// **'Start today'**
  String get introStartTodayAction;

  /// No description provided for @introStartTomorrowAction.
  ///
  /// In en, this message translates to:
  /// **'Start tomorrow'**
  String get introStartTomorrowAction;

  /// No description provided for @introStartOnDateAction.
  ///
  /// In en, this message translates to:
  /// **'Start on {date}'**
  String introStartOnDateAction(String date);

  /// No description provided for @introCategoryHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How YAMT calculates'**
  String get introCategoryHowItWorks;

  /// No description provided for @introCategoryYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get introCategoryYourProfile;

  /// No description provided for @introCategoryYourStart.
  ///
  /// In en, this message translates to:
  /// **'Your start'**
  String get introCategoryYourStart;

  /// No description provided for @introCategoryBeyondCalories.
  ///
  /// In en, this message translates to:
  /// **'Beyond calories'**
  String get introCategoryBeyondCalories;

  /// No description provided for @introChapterEnergyBalance.
  ///
  /// In en, this message translates to:
  /// **'Energy balance'**
  String get introChapterEnergyBalance;

  /// No description provided for @introChapterStartValue.
  ///
  /// In en, this message translates to:
  /// **'The starting value'**
  String get introChapterStartValue;

  /// No description provided for @introChapterCorrection.
  ///
  /// In en, this message translates to:
  /// **'The correction'**
  String get introChapterCorrection;

  /// No description provided for @introChapterGoalDirection.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get introChapterGoalDirection;

  /// No description provided for @introChapterTrend.
  ///
  /// In en, this message translates to:
  /// **'The trend'**
  String get introChapterTrend;

  /// No description provided for @introChapterKitchen.
  ///
  /// In en, this message translates to:
  /// **'Your kitchen'**
  String get introChapterKitchen;

  /// No description provided for @introChapterProfile.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get introChapterProfile;

  /// No description provided for @introChapterBody.
  ///
  /// In en, this message translates to:
  /// **'Body measurements'**
  String get introChapterBody;

  /// No description provided for @introChapterTargetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get introChapterTargetWeight;

  /// No description provided for @introChapterActivity.
  ///
  /// In en, this message translates to:
  /// **'Everyday activity'**
  String get introChapterActivity;

  /// No description provided for @introChapterTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get introChapterTraining;

  /// No description provided for @introChapterPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get introChapterPace;

  /// No description provided for @introChapterResult.
  ///
  /// In en, this message translates to:
  /// **'Your starting value'**
  String get introChapterResult;

  /// No description provided for @introChapterKicker.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} · {name}'**
  String introChapterKicker(int number, String name);

  /// No description provided for @introNextChapterAction.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String introNextChapterAction(String name);

  /// No description provided for @introChapterCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String introChapterCounter(String current, String total);

  /// No description provided for @introTargetWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Turn the wheel, or leave it to maintain your weight.'**
  String get introTargetWeightHint;

  /// No description provided for @introTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to go?'**
  String get introTargetTitle;

  /// No description provided for @introBirthDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get introBirthDayLabel;

  /// No description provided for @introBirthMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get introBirthMonthLabel;

  /// No description provided for @introBirthYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get introBirthYearLabel;

  /// No description provided for @introHeightCmUnit.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get introHeightCmUnit;

  /// No description provided for @introCurrentWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get introCurrentWeightLabel;

  /// No description provided for @introPaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get introPaceLabel;

  /// No description provided for @introPacePerWeekUnit.
  ///
  /// In en, this message translates to:
  /// **'kg / week'**
  String get introPacePerWeekUnit;

  /// No description provided for @introActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'How active is your typical week?'**
  String get introActivityTitle;

  /// No description provided for @introActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only your daily life: job and getting around. We ask about your training next.'**
  String get introActivitySubtitle;

  /// No description provided for @introActivitySittingTitle.
  ///
  /// In en, this message translates to:
  /// **'Barely active'**
  String get introActivitySittingTitle;

  /// No description provided for @introActivitySittingBody.
  ///
  /// In en, this message translates to:
  /// **'Desk, car, sofa, few steps'**
  String get introActivitySittingBody;

  /// No description provided for @introActivityLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get introActivityLightTitle;

  /// No description provided for @introActivityLightBody.
  ///
  /// In en, this message translates to:
  /// **'Mostly sitting, some walking every day'**
  String get introActivityLightBody;

  /// No description provided for @introActivityOnFeetTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get introActivityOnFeetTitle;

  /// No description provided for @introActivityOnFeetBody.
  ///
  /// In en, this message translates to:
  /// **'On your feet a lot, e.g. retail or care work'**
  String get introActivityOnFeetBody;

  /// No description provided for @introActivityHardLabourTitle.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get introActivityHardLabourTitle;

  /// No description provided for @introActivityHardLabourBody.
  ///
  /// In en, this message translates to:
  /// **'Hard physical work, e.g. construction or warehouse'**
  String get introActivityHardLabourBody;

  /// No description provided for @introSummaryExpenditureLabel.
  ///
  /// In en, this message translates to:
  /// **'Your calculated expenditure'**
  String get introSummaryExpenditureLabel;

  /// No description provided for @introSummaryExpenditureHint.
  ///
  /// In en, this message translates to:
  /// **'What your body burns on a normal day.'**
  String get introSummaryExpenditureHint;

  /// No description provided for @introSummaryTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Your daily target'**
  String get introSummaryTargetLabel;

  /// No description provided for @introSummaryTargetMaintainHint.
  ///
  /// In en, this message translates to:
  /// **'Matches your expenditure, so your weight stays where it is.'**
  String get introSummaryTargetMaintainHint;

  /// No description provided for @introSummaryKcalValue.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String introSummaryKcalValue(int kcal);

  /// No description provided for @introSummaryTargetDeficitHint.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal below your expenditure, so you lose weight.'**
  String introSummaryTargetDeficitHint(int kcal);

  /// No description provided for @introSummaryTargetSurplusHint.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal above your expenditure, so you gain weight.'**
  String introSummaryTargetSurplusHint(int kcal);

  /// No description provided for @introBirthDateValue.
  ///
  /// In en, this message translates to:
  /// **'{date} ({age} years)'**
  String introBirthDateValue(String date, String age);

  /// No description provided for @introTargetDateEstimate.
  ///
  /// In en, this message translates to:
  /// **'At this pace you reach your goal around {date}.'**
  String introTargetDateEstimate(String date);

  /// No description provided for @caloriesProteinShortLetter.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get caloriesProteinShortLetter;

  /// No description provided for @caloriesCarbsShortLetter.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get caloriesCarbsShortLetter;

  /// No description provided for @caloriesFatShortLetter.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get caloriesFatShortLetter;

  /// No description provided for @shoppingListPlanNeedMissing.
  ///
  /// In en, this message translates to:
  /// **'{amount} missing'**
  String shoppingListPlanNeedMissing(String amount);

  /// No description provided for @shoppingListPlanNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String shoppingListPlanNeedAmount(String amount, String unit);

  /// Reason on a suggestion and detail on a list entry: the planned day (short weekday, or the date outside the coming week) and meal that need it.
  ///
  /// In en, this message translates to:
  /// **'For {day} · {meal}'**
  String shoppingListPlannedFor(String day, String meal);

  /// No description provided for @shoppingListPlanNeedBrand.
  ///
  /// In en, this message translates to:
  /// **'{brand} · {amount}'**
  String shoppingListPlanNeedBrand(String brand, String amount);

  /// No description provided for @shoppingListLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get shoppingListLowStock;

  /// No description provided for @shoppingListSchedule.
  ///
  /// In en, this message translates to:
  /// **'Recurring item'**
  String get shoppingListSchedule;

  /// No description provided for @shoppingListStopSchedule.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating'**
  String get shoppingListStopSchedule;

  /// No description provided for @shoppingListSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shoppingListSaveSettings;

  /// No description provided for @shoppingListRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get shoppingListRemoveFavorite;

  /// No description provided for @shoppingListAddFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save as favorite'**
  String get shoppingListAddFavorite;

  /// Amount of a standing order in the row "Buy regularly" of the details sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String shoppingListSchedulePieces(int count);

  /// No description provided for @shoppingListScheduleSummary.
  ///
  /// In en, this message translates to:
  /// **'{schedule} · {next}'**
  String shoppingListScheduleSummary(String schedule, String next);

  /// Sentence under the title of the 'Regelmäßig kaufen' window of a list entry.
  ///
  /// In en, this message translates to:
  /// **'{name} will come back onto the list by itself.'**
  String shoppingListScheduleComesBack(String name);

  /// Question above the interval picks of the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get shoppingListScheduleHowOften;

  /// Interval pick for 7 days in the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get shoppingListScheduleEveryWeek;

  /// Interval pick for 14 days in the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get shoppingListScheduleEveryTwoWeeks;

  /// Interval pick for 28 days in the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'Every 4 weeks'**
  String get shoppingListScheduleEveryFourWeeks;

  /// Interval pick for any other number of days in the 'Regelmäßig kaufen' window; it shows the day stepper.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shoppingListScheduleOther;

  /// Word before the day stepper in the row 'Every − 10 + days' of the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get shoppingListScheduleEvery;

  /// Unit after the day stepper in the row 'Every − 10 + days' of the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String shoppingListScheduleDaysUnit(int count);

  /// Question above the amount stepper of the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get shoppingListScheduleHowMany;

  /// Label of the date row of the 'Regelmäßig kaufen' window for the first due date.
  ///
  /// In en, this message translates to:
  /// **'First time'**
  String get shoppingListScheduleFirstTime;

  /// Interval of a list entry's standing order in the details sheet row 'Regelmäßig kaufen'; preset day, week, twoWeeks or fourWeeks for 1, 7, 14 or 28 days, otherwise other with days; short enough for one line.
  ///
  /// In en, this message translates to:
  /// **'{preset, select, day{every day} week{every week} twoWeeks{every 2 weeks} fourWeeks{every 4 weeks} other{every {days} days}}'**
  String shoppingListScheduleInterval(String preset, int days);

  /// Screen reader label of the minus button of the day stepper in the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get shoppingListScheduleDayLess;

  /// Screen reader label of the plus button of the day stepper in the 'Regelmäßig kaufen' window.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get shoppingListScheduleDayMore;

  /// Screen reader label of the day number field of the 'Regelmäßig kaufen' window, which can be typed.
  ///
  /// In en, this message translates to:
  /// **'Number of days'**
  String get shoppingListScheduleNumberOfDays;

  /// No description provided for @shoppingListNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due: {date}'**
  String shoppingListNextDue(String date);

  /// No description provided for @receiptReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review receipt'**
  String get receiptReviewTitle;

  /// No description provided for @receiptReviewAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get receiptReviewAddItem;

  /// No description provided for @receiptReviewSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Add to inventory'**
  String get receiptReviewSaveAction;

  /// No description provided for @receiptReviewStoreEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit store'**
  String get receiptReviewStoreEdit;

  /// No description provided for @receiptReviewStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get receiptReviewStoreLabel;

  /// No description provided for @receiptReviewProcessingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not process the receipt.'**
  String get receiptReviewProcessingFailed;

  /// No description provided for @receiptCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera for the receipt.'**
  String get receiptCameraFailed;

  /// No description provided for @receiptReviewNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date detected'**
  String get receiptReviewNoDate;

  /// No description provided for @receiptReviewUnknownStore.
  ///
  /// In en, this message translates to:
  /// **'Unknown store'**
  String get receiptReviewUnknownStore;

  /// No description provided for @receiptReviewPrintedTotal.
  ///
  /// In en, this message translates to:
  /// **'Receipt total'**
  String get receiptReviewPrintedTotal;

  /// No description provided for @receiptReviewCalculatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Calculated total'**
  String get receiptReviewCalculatedTotal;

  /// No description provided for @receiptReviewDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference: {difference}'**
  String receiptReviewDifference(String difference);

  /// No description provided for @receiptReviewSumMatches.
  ///
  /// In en, this message translates to:
  /// **'Total matches'**
  String get receiptReviewSumMatches;

  /// No description provided for @receiptReviewDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount: -{amount}'**
  String receiptReviewDiscount(String amount);

  /// No description provided for @receiptReviewDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit: {amount}'**
  String receiptReviewDeposit(String amount);

  /// No description provided for @receiptReviewOpenItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} still pending'**
  String receiptReviewOpenItemsCount(int count);

  /// No description provided for @receiptReviewReceiptPrefix.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptReviewReceiptPrefix;

  /// No description provided for @receiptReviewDepositBadge.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get receiptReviewDepositBadge;

  /// No description provided for @receiptReviewConfirmSuggestionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Accept suggestion'**
  String get receiptReviewConfirmSuggestionTooltip;

  /// Action text on the right of the suggestion tile under a receipt line on the receipt review page.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get receiptReviewAcceptSuggestionAction;

  /// No description provided for @receiptReviewOriginalReceiptText.
  ///
  /// In en, this message translates to:
  /// **'Original text from receipt'**
  String get receiptReviewOriginalReceiptText;

  /// No description provided for @receiptReviewQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity:'**
  String get receiptReviewQuantityLabel;

  /// No description provided for @receiptReviewScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get receiptReviewScanBarcode;

  /// No description provided for @receiptReviewSearchProduct.
  ///
  /// In en, this message translates to:
  /// **'Search product'**
  String get receiptReviewSearchProduct;

  /// No description provided for @receiptReviewIncludeItem.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get receiptReviewIncludeItem;

  /// No description provided for @receiptReviewIgnoreItem.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get receiptReviewIgnoreItem;

  /// No description provided for @receiptReviewDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get receiptReviewDeleteItem;

  /// No description provided for @receiptReviewSuggestedAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Suggested alternatives:'**
  String get receiptReviewSuggestedAlternatives;

  /// No description provided for @receiptReviewSelectCandidateAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get receiptReviewSelectCandidateAction;

  /// No description provided for @receiptReviewNoProductAssigned.
  ///
  /// In en, this message translates to:
  /// **'No product assigned'**
  String get receiptReviewNoProductAssigned;

  /// Hint on a receipt line whose suggestion sources failed to load.
  ///
  /// In en, this message translates to:
  /// **'Suggestions could not be loaded.'**
  String get receiptReviewSuggestionsUnavailable;

  /// No description provided for @receiptReviewClearProductMatchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear assignment'**
  String get receiptReviewClearProductMatchTooltip;

  /// No description provided for @receiptReviewSwitchProductAction.
  ///
  /// In en, this message translates to:
  /// **'Switch product'**
  String get receiptReviewSwitchProductAction;

  /// No description provided for @receiptReviewSearchProductAction.
  ///
  /// In en, this message translates to:
  /// **'Search product'**
  String get receiptReviewSearchProductAction;

  /// No description provided for @receiptReviewItemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get receiptReviewItemNameLabel;

  /// No description provided for @receiptReviewItemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Oat Milk Barista'**
  String get receiptReviewItemNameHint;

  /// No description provided for @receiptReviewItemQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get receiptReviewItemQuantityLabel;

  /// No description provided for @receiptReviewPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get receiptReviewPriceLabel;

  /// No description provided for @receiptReviewIsDepositLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit item'**
  String get receiptReviewIsDepositLabel;

  /// No description provided for @receiptReviewAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get receiptReviewAddAction;

  /// No description provided for @receiptReviewPriceEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit price'**
  String get receiptReviewPriceEditTitle;

  /// No description provided for @receiptReviewNutritionPer100g.
  ///
  /// In en, this message translates to:
  /// **'Nutrition per 100 g/ml'**
  String get receiptReviewNutritionPer100g;

  /// No description provided for @receiptReviewPackageSize.
  ///
  /// In en, this message translates to:
  /// **'Package: {size}'**
  String receiptReviewPackageSize(String size);

  /// No description provided for @receiptReviewNutritionFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get receiptReviewNutritionFat;

  /// No description provided for @receiptReviewNutritionCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get receiptReviewNutritionCarbs;

  /// No description provided for @receiptReviewNutritionProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get receiptReviewNutritionProtein;

  /// Resume list row for a saved receipt draft that is not finished. Shown on the Vorrat page and in the draft list sheet.
  ///
  /// In en, this message translates to:
  /// **'Receipt from {store}, {date} not finished yet'**
  String receiptDraftUnfinished(String store, DateTime date);

  /// Resume list row for a receipt draft whose photos were not analyzed yet. Store name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Receipt from {date}, {time} not analyzed yet'**
  String receiptDraftNotAnalyzed(DateTime date, DateTime time);

  /// Resume list row for a receipt draft whose photos can no longer be read. Not yet used in code.
  ///
  /// In en, this message translates to:
  /// **'We can no longer read the receipt from {date}, {time}'**
  String receiptDraftUnreadable(DateTime date, DateTime time);

  /// Hint on the Vorrat page when two or more receipt drafts are unfinished. Only shown for 2 or more.
  ///
  /// In en, this message translates to:
  /// **'{count} receipts not finished yet'**
  String receiptDraftCount(int count);

  /// Action in a receipt draft row that reopens the draft.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get receiptDraftResume;

  /// Action in a receipt draft row that runs the analysis of the photos again.
  ///
  /// In en, this message translates to:
  /// **'Analyze again'**
  String get receiptDraftReanalyze;

  /// Action that discards a receipt draft. Used in the row menu and as the confirm button of the discard dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get receiptDraftDiscard;

  /// Title of the confirm dialog before a receipt draft is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard receipt?'**
  String get receiptDraftDiscardTitle;

  /// Body of the discard dialog when no item of the receipt was saved to the stock yet.
  ///
  /// In en, this message translates to:
  /// **'We delete the receipt and its photos from this phone.'**
  String get receiptDraftDiscardMessage;

  /// Body of the discard dialog when some items of the receipt were already saved to the stock. Asks whether those items stay.
  ///
  /// In en, this message translates to:
  /// **'We already put {count, plural, =1{1 item} other{{count} items}} into your stock. Should they stay there?'**
  String receiptDraftDiscardSavedMessage(int count);

  /// Discard dialog action that keeps the already saved stock items.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get receiptDraftKeepSaved;

  /// Discard dialog action that also removes the already saved stock items.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get receiptDraftRemoveSaved;

  /// Snackbar when discarding a receipt draft failed.
  ///
  /// In en, this message translates to:
  /// **'We could not discard the receipt.'**
  String get receiptDraftDiscardFailed;

  /// Inline banner when saving a receipt review failed. The local changes stay.
  ///
  /// In en, this message translates to:
  /// **'We could not save the receipt. Your changes are kept.'**
  String get receiptSaveFailed;

  /// Message when the list of unfinished receipt drafts cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'We could not load your unfinished receipts.'**
  String get receiptDraftsLoadFailed;

  /// Message shown when a receipt review is finished while items are still open. Asks the user to confirm or ignore each one.
  ///
  /// In en, this message translates to:
  /// **'Please confirm or ignore all open items.'**
  String get receiptReviewResolveOpenItems;

  /// Hint in the bar while the photos of a receipt draft are analyzed in the background, without a blocking dialog. Store name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Receipt from {date}, {time} is being analyzed…'**
  String receiptDraftAnalyzing(DateTime date, DateTime time);

  /// Title of the bar after a receipt analysis finished successfully.
  ///
  /// In en, this message translates to:
  /// **'Analysis finished'**
  String get receiptAnalysisDone;

  /// Title of the bar after a receipt analysis failed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get receiptAnalysisFailed;

  /// Button in the bar after a receipt analysis that opens the receipt review.
  ///
  /// In en, this message translates to:
  /// **'Open receipt'**
  String get receiptAnalysisOpen;

  /// Button in the bar after a receipt analysis that hides the bar and keeps the receipt draft.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get receiptAnalysisLater;

  /// No description provided for @recoveryKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get recoveryKeyTitle;

  /// No description provided for @recoveryKeyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your diary, weight, and body data are encrypted before they leave this phone. A new phone with the same Google or Apple account usually gets the key automatically. You need this recovery key only when you switch between Android and iPhone or lose your phone. Nobody can recover it for you, not even us.'**
  String get recoveryKeyExplanation;

  /// No description provided for @recoveryKeySaveToPasswordManagerAction.
  ///
  /// In en, this message translates to:
  /// **'Save in password manager'**
  String get recoveryKeySaveToPasswordManagerAction;

  /// No description provided for @recoveryKeySaved.
  ///
  /// In en, this message translates to:
  /// **'Recovery key saved'**
  String get recoveryKeySaved;

  /// No description provided for @recoveryKeySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the recovery key.'**
  String get recoveryKeySaveFailed;

  /// No description provided for @recoveryKeyNotSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get recoveryKeyNotSavedHint;

  /// No description provided for @recoveryKeyCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy recovery key'**
  String get recoveryKeyCopyTooltip;

  /// No description provided for @recoveryKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Recovery key copied'**
  String get recoveryKeyCopied;

  /// No description provided for @recoveryKeyConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'I saved it'**
  String get recoveryKeyConfirmAction;

  /// No description provided for @recoveryKeyConfirmFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your confirmation.'**
  String get recoveryKeyConfirmFailed;

  /// No description provided for @recoveryKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Guests have no recovery key. Link an account to get one.'**
  String get recoveryKeyUnavailable;

  /// No description provided for @dataKeyRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore your data'**
  String get dataKeyRestoreTitle;

  /// No description provided for @dataKeyRestoreExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted. Enter the recovery key that you saved when you created your account.'**
  String get dataKeyRestoreExplanation;

  /// No description provided for @dataKeyRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get dataKeyRestoreAction;

  /// No description provided for @dataKeyRestoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'This recovery key is not correct.'**
  String get dataKeyRestoreInvalid;

  /// No description provided for @dataKeyRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore your data.'**
  String get dataKeyRestoreFailed;

  /// No description provided for @dataKeyStartFreshAction.
  ///
  /// In en, this message translates to:
  /// **'Start fresh without old data'**
  String get dataKeyStartFreshAction;

  /// No description provided for @dataKeyStartFreshDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete old data?'**
  String get dataKeyStartFreshDialogTitle;

  /// No description provided for @dataKeyStartFreshDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Without the recovery key, your diary, weight, and goals cannot be read. They will be deleted. Your pantry is deleted too, unless other members share your household: then a member can unlock it for you again.'**
  String get dataKeyStartFreshDialogMessage;

  /// No description provided for @dataKeyStartFreshConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete and start fresh'**
  String get dataKeyStartFreshConfirmAction;

  /// No description provided for @dataKeyStartFreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start fresh.'**
  String get dataKeyStartFreshFailed;

  /// No description provided for @dataKeyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your data key. Check your connection.'**
  String get dataKeyLoadFailed;

  /// No description provided for @dataKeyRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dataKeyRetryAction;

  /// No description provided for @calorieGoalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your goal. Check your connection.'**
  String get calorieGoalLoadFailed;

  /// No description provided for @calorieGoalLoadRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get calorieGoalLoadRetryAction;

  /// No description provided for @calorieGoalLoadFailedSignOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get calorieGoalLoadFailedSignOutAction;

  /// No description provided for @calorieGoalLoadFailedSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Check your connection.'**
  String get calorieGoalLoadFailedSignOutFailed;

  /// No description provided for @dataKeyPickFromPasswordManagerAction.
  ///
  /// In en, this message translates to:
  /// **'Paste from password manager'**
  String get dataKeyPickFromPasswordManagerAction;

  /// No description provided for @dataKeyPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the password manager.'**
  String get dataKeyPickFailed;

  /// No description provided for @foodEstimateHeadline.
  ///
  /// In en, this message translates to:
  /// **'What are you eating?'**
  String get foodEstimateHeadline;

  /// No description provided for @foodEstimateHint.
  ///
  /// In en, this message translates to:
  /// **'Photo, text, or both. One is enough.'**
  String get foodEstimateHint;

  /// No description provided for @foodEstimateDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. no onions, extra sauce, large plate'**
  String get foodEstimateDescriptionHint;

  /// No description provided for @foodEstimateChipLargePortion.
  ///
  /// In en, this message translates to:
  /// **'large portion'**
  String get foodEstimateChipLargePortion;

  /// No description provided for @foodEstimateChipRestaurant.
  ///
  /// In en, this message translates to:
  /// **'restaurant'**
  String get foodEstimateChipRestaurant;

  /// No description provided for @foodEstimateChipHomemade.
  ///
  /// In en, this message translates to:
  /// **'homemade'**
  String get foodEstimateChipHomemade;

  /// No description provided for @foodEstimateChipHalfEaten.
  ///
  /// In en, this message translates to:
  /// **'half eaten'**
  String get foodEstimateChipHalfEaten;

  /// No description provided for @foodEstimateAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get foodEstimateAnalyze;

  /// No description provided for @foodEstimateAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing …'**
  String get foodEstimateAnalyzing;

  /// No description provided for @foodEstimateNotFood.
  ///
  /// In en, this message translates to:
  /// **'The photos show no food.'**
  String get foodEstimateNotFood;

  /// No description provided for @foodEstimateUnclear.
  ///
  /// In en, this message translates to:
  /// **'The food cannot be recognized. Take a brighter photo or describe it.'**
  String get foodEstimateUnclear;

  /// No description provided for @foodEstimateFailed.
  ///
  /// In en, this message translates to:
  /// **'The estimate did not work. Please try again.'**
  String get foodEstimateFailed;

  /// No description provided for @foodEstimateOverline.
  ///
  /// In en, this message translates to:
  /// **'AI estimate'**
  String get foodEstimateOverline;

  /// No description provided for @foodEstimateReanalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze again'**
  String get foodEstimateReanalyze;

  /// No description provided for @foodEstimateAddToStock.
  ///
  /// In en, this message translates to:
  /// **'Add to stock'**
  String get foodEstimateAddToStock;

  /// No description provided for @foodEstimateApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get foodEstimateApply;

  /// No description provided for @foodEstimateLevelLean.
  ///
  /// In en, this message translates to:
  /// **'lean'**
  String get foodEstimateLevelLean;

  /// No description provided for @foodEstimateLevelNormal.
  ///
  /// In en, this message translates to:
  /// **'normal'**
  String get foodEstimateLevelNormal;

  /// No description provided for @foodEstimateLevelRich.
  ///
  /// In en, this message translates to:
  /// **'rich'**
  String get foodEstimateLevelRich;

  /// No description provided for @foodEstimateTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get foodEstimateTakePhoto;

  /// No description provided for @foodEstimateTakePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Plate, package or menu'**
  String get foodEstimateTakePhotoHint;

  /// No description provided for @foodEstimateFromGallery.
  ///
  /// In en, this message translates to:
  /// **'or pick from gallery'**
  String get foodEstimateFromGallery;

  /// No description provided for @foodEstimateAnotherPhoto.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get foodEstimateAnotherPhoto;

  /// No description provided for @foodEstimatePhotoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be saved. The food is saved without an image.'**
  String get foodEstimatePhotoNotSaved;

  /// Title of the question before the AI food search with its photos and description is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard the AI search?'**
  String get foodEstimateDiscardQuestion;

  /// Body of the question before the AI food search is discarded.
  ///
  /// In en, this message translates to:
  /// **'We do not save your photos and your description.'**
  String get foodEstimateDiscardConsequence;

  /// No description provided for @foodEstimateRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo {index}'**
  String foodEstimateRemovePhoto(int index);

  /// No description provided for @homeMenuClose.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get homeMenuClose;

  /// No description provided for @homeMenuSectionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get homeMenuSectionYou;

  /// No description provided for @homeMenuSectionKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get homeMenuSectionKitchen;

  /// No description provided for @homeMenuSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get homeMenuSectionApp;

  /// No description provided for @homeMenuLinkAccount.
  ///
  /// In en, this message translates to:
  /// **'Link account'**
  String get homeMenuLinkAccount;

  /// No description provided for @homeMenuGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest mode'**
  String get homeMenuGuest;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'YAMT'**
  String get appName;

  /// No description provided for @profileNoValue.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get profileNoValue;

  /// No description provided for @profileWeightChartDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String profileWeightChartDays(int days);

  /// No description provided for @profileWeightMeasuredLabel.
  ///
  /// In en, this message translates to:
  /// **'Measured'**
  String get profileWeightMeasuredLabel;

  /// No description provided for @profileWeighInDay.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{yesterday} other{{days} days ago}}'**
  String profileWeighInDay(int days);

  /// No description provided for @profileWeightStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get profileWeightStartLabel;

  /// No description provided for @profileWeightStartNote.
  ///
  /// In en, this message translates to:
  /// **'at goal start'**
  String get profileWeightStartNote;

  /// No description provided for @profileWeightTrendLabel.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get profileWeightTrendLabel;

  /// No description provided for @profileWeightPerWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get profileWeightPerWeek;

  /// No description provided for @profileBodySection.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get profileBodySection;

  /// No description provided for @profileTrainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get profileTrainingLabel;

  /// No description provided for @profileTrainingNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get profileTrainingNone;

  /// No description provided for @profileTrainingOffset.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per session'**
  String profileTrainingOffset(String kcal);

  /// No description provided for @profileMacroWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Macro weight'**
  String get profileMacroWeightLabel;

  /// No description provided for @profileMacroWeightSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String profileMacroWeightSince(String date);

  /// No description provided for @profileTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenditure'**
  String get profileTdeeLabel;

  /// No description provided for @profileTdeeLearned.
  ///
  /// In en, this message translates to:
  /// **'learned'**
  String get profileTdeeLearned;

  /// No description provided for @profileTdeeEstimated.
  ///
  /// In en, this message translates to:
  /// **'estimated'**
  String get profileTdeeEstimated;

  /// No description provided for @progressGoalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose weight to {weight} kg'**
  String progressGoalLose(String weight);

  /// No description provided for @progressGoalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain weight to {weight} kg'**
  String progressGoalGain(String weight);

  /// No description provided for @progressGoalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain weight'**
  String get progressGoalMaintain;

  /// No description provided for @profileHeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get profileHeightTitle;

  /// No description provided for @profileBirthDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get profileBirthDateTitle;

  /// No description provided for @profileSexTitle.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get profileSexTitle;

  /// No description provided for @profileStartWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Start weight'**
  String get profileStartWeightTitle;

  /// No description provided for @profileWeightSection.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get profileWeightSection;

  /// No description provided for @profileUnitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get profileUnitCm;

  /// No description provided for @profileUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get profileUnitKg;

  /// No description provided for @profileHeightRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max} cm'**
  String profileHeightRange(String min, String max);

  /// No description provided for @profileStartWeightRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max} kg'**
  String profileStartWeightRange(String min, String max);

  /// No description provided for @profileEditCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileEditCancel;

  /// No description provided for @profileEditApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get profileEditApply;

  /// No description provided for @profileEditSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change.'**
  String get profileEditSaveFailed;

  /// No description provided for @profileEditEffectToday.
  ///
  /// In en, this message translates to:
  /// **'What changes from today'**
  String get profileEditEffectToday;

  /// No description provided for @profileEditEffectFromGoalStart.
  ///
  /// In en, this message translates to:
  /// **'What changes from the goal start on {date}'**
  String profileEditEffectFromGoalStart(String date);

  /// No description provided for @profileEditKcalLabel.
  ///
  /// In en, this message translates to:
  /// **'Calorie goal'**
  String get profileEditKcalLabel;

  /// No description provided for @profileEditKcalStays.
  ///
  /// In en, this message translates to:
  /// **'stays {kcal} kcal'**
  String profileEditKcalStays(String kcal);

  /// No description provided for @profileEditKcalChange.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after} kcal'**
  String profileEditKcalChange(String before, String after);

  /// No description provided for @profileEditGramsChange.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after} g'**
  String profileEditGramsChange(String before, String after);

  /// No description provided for @profileEditMacrosLabel.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get profileEditMacrosLabel;

  /// No description provided for @profileEditMacrosStay.
  ///
  /// In en, this message translates to:
  /// **'stay the same'**
  String get profileEditMacrosStay;

  /// No description provided for @profileEditNoteLearned.
  ///
  /// In en, this message translates to:
  /// **'Your expenditure is learned. So only the macro split changes.'**
  String get profileEditNoteLearned;

  /// No description provided for @profileEditNoteManual.
  ///
  /// In en, this message translates to:
  /// **'You set your calorie goal by hand. So only the macro split changes.'**
  String get profileEditNoteManual;

  /// No description provided for @profileEditNoteCorrection.
  ///
  /// In en, this message translates to:
  /// **'No expenditure is learned yet. So the app works out your calorie goal again from the goal start.'**
  String get profileEditNoteCorrection;

  /// No description provided for @profileEditNoteNoGoal.
  ///
  /// In en, this message translates to:
  /// **'You have no goal right now. The change counts from your next goal.'**
  String get profileEditNoteNoGoal;

  /// No description provided for @profileTrainingRunRange.
  ///
  /// In en, this message translates to:
  /// **'Run {start} – {end}'**
  String profileTrainingRunRange(String start, String end);

  /// No description provided for @profileTrainingRunNote.
  ///
  /// In en, this message translates to:
  /// **'this run until {date}'**
  String profileTrainingRunNote(String date);

  /// No description provided for @profileTrainingEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'What changes in this run'**
  String get profileTrainingEffectTitle;

  /// No description provided for @profileTrainingBecomesTraining.
  ///
  /// In en, this message translates to:
  /// **'{date} becomes a training day'**
  String profileTrainingBecomesTraining(String date);

  /// No description provided for @profileTrainingBecomesRest.
  ///
  /// In en, this message translates to:
  /// **'{date} becomes a normal day'**
  String profileTrainingBecomesRest(String date);

  /// No description provided for @profileTrainingRunSum.
  ///
  /// In en, this message translates to:
  /// **'Run total'**
  String get profileTrainingRunSum;

  /// No description provided for @profileTrainingNote.
  ///
  /// In en, this message translates to:
  /// **'Counts for this run only, like a day type in the diary. The run total stays. With evening out turned on, we spread over the days left how far past days ran over or under.'**
  String get profileTrainingNote;

  /// No description provided for @profileTrainingPauseDay.
  ///
  /// In en, this message translates to:
  /// **'Pause day'**
  String get profileTrainingPauseDay;

  /// No description provided for @profileTrainingOtherRestDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Other normal day} other{{count} other normal days}}'**
  String profileTrainingOtherRestDays(int count);

  /// No description provided for @profileTrainingOtherTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Other training day} other{{count} other training days}}'**
  String profileTrainingOtherTrainingDays(int count);

  /// No description provided for @caloriesGoalBodyStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Your body data'**
  String get caloriesGoalBodyStepTitle;

  /// No description provided for @caloriesGoalBodyEditInProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit in profile'**
  String get caloriesGoalBodyEditInProfile;

  /// No description provided for @caloriesGoalBodyHeightValue.
  ///
  /// In en, this message translates to:
  /// **'{height} cm'**
  String caloriesGoalBodyHeightValue(String height);

  /// No description provided for @caloriesGoalBodyAgeValue.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String caloriesGoalBodyAgeValue(int age);

  /// No description provided for @caloriesGoalBodyAgeWithBirthday.
  ///
  /// In en, this message translates to:
  /// **'{age} years · {birthday}'**
  String caloriesGoalBodyAgeWithBirthday(int age, String birthday);

  /// No description provided for @homeActionEat.
  ///
  /// In en, this message translates to:
  /// **'Eat'**
  String get homeActionEat;

  /// No description provided for @inventoryAddBarcodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan a package and put it into stock'**
  String get inventoryAddBarcodeDescription;

  /// No description provided for @diaryQuickEatBarcodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan a package and log what you ate'**
  String get diaryQuickEatBarcodeDescription;

  /// No description provided for @diaryQuickEatInventoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Eat something from your stock'**
  String get diaryQuickEatInventoryDescription;

  /// No description provided for @diaryQuickEatQuickEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter calories and macros by hand'**
  String get diaryQuickEatQuickEntryDescription;

  /// No description provided for @diaryQuickEatAiDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe a meal, the AI estimates it'**
  String get diaryQuickEatAiDescription;

  /// No description provided for @diaryQuickEatSearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Find a food by name or brand'**
  String get diaryQuickEatSearchDescription;

  /// No description provided for @diaryCheckInRunKicker.
  ///
  /// In en, this message translates to:
  /// **'Run {run} · {range}'**
  String diaryCheckInRunKicker(int run, String range);

  /// No description provided for @diaryCheckInRangeKicker.
  ///
  /// In en, this message translates to:
  /// **'{range}'**
  String diaryCheckInRangeKicker(String range);

  /// No description provided for @diaryCheckInReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Week done'**
  String get diaryCheckInReviewTitle;

  /// No description provided for @diaryCheckInBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in needs data'**
  String get diaryCheckInBlockedTitle;

  /// No description provided for @diaryCheckInGoalSince.
  ///
  /// In en, this message translates to:
  /// **'Goal {weight} kg · since {date}'**
  String diaryCheckInGoalSince(String weight, String date);

  /// No description provided for @diaryCheckInSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String diaryCheckInSince(String date);

  /// No description provided for @diaryCheckInTrendFact.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get diaryCheckInTrendFact;

  /// No description provided for @diaryCheckInTrendChange.
  ///
  /// In en, this message translates to:
  /// **'{change} kg since start'**
  String diaryCheckInTrendChange(String change);

  /// No description provided for @diaryCheckInEatenFact.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get diaryCheckInEatenFact;

  /// No description provided for @diaryCheckInPerDay.
  ///
  /// In en, this message translates to:
  /// **'kcal / day'**
  String get diaryCheckInPerDay;

  /// No description provided for @diaryCheckInTrainingFact.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get diaryCheckInTrainingFact;

  /// No description provided for @diaryCheckInTrainingDaysCaption.
  ///
  /// In en, this message translates to:
  /// **'days in the run'**
  String get diaryCheckInTrainingDaysCaption;

  /// No description provided for @diaryCheckInWeightChart.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get diaryCheckInWeightChart;

  /// No description provided for @diaryCheckInTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get diaryCheckInTrend;

  /// No description provided for @diaryCheckInTdeeChart.
  ///
  /// In en, this message translates to:
  /// **'Expenditure (TDEE) per run'**
  String get diaryCheckInTdeeChart;

  /// No description provided for @diaryCheckInMeasuredTdee.
  ///
  /// In en, this message translates to:
  /// **'Measured TDEE'**
  String get diaryCheckInMeasuredTdee;

  /// No description provided for @diaryCheckInMeasuredTdeeDetail.
  ///
  /// In en, this message translates to:
  /// **'TDEE {kcal} from this run'**
  String diaryCheckInMeasuredTdeeDetail(String kcal);

  /// No description provided for @diaryCheckInGoalKcalCaption.
  ///
  /// In en, this message translates to:
  /// **'kcal goal'**
  String get diaryCheckInGoalKcalCaption;

  /// No description provided for @diaryCheckInChangeGoal.
  ///
  /// In en, this message translates to:
  /// **'Change goal'**
  String get diaryCheckInChangeGoal;

  /// No description provided for @diaryCheckInChangeGoalDetail.
  ///
  /// In en, this message translates to:
  /// **'Set a new goal weight or pace'**
  String get diaryCheckInChangeGoalDetail;

  /// No description provided for @diaryCheckInNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get diaryCheckInNext;

  /// No description provided for @diaryCheckInBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get diaryCheckInBack;

  /// No description provided for @diaryCheckInTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'When do you train?'**
  String get diaryCheckInTrainingTitle;

  /// No description provided for @diaryCheckInTrainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the days you train'**
  String get diaryCheckInTrainingSubtitle;

  /// No description provided for @diaryCheckInSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get diaryCheckInSessions;

  /// No description provided for @diaryCheckInSameAsLastRun.
  ///
  /// In en, this message translates to:
  /// **'Like last run'**
  String get diaryCheckInSameAsLastRun;

  /// No description provided for @diaryCheckInNoSession.
  ///
  /// In en, this message translates to:
  /// **'No session'**
  String get diaryCheckInNoSession;

  /// No description provided for @diaryCheckInAverageGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal on average'**
  String get diaryCheckInAverageGoal;

  /// No description provided for @diaryCheckInMeasuredSource.
  ///
  /// In en, this message translates to:
  /// **'measured'**
  String get diaryCheckInMeasuredSource;

  /// No description provided for @diaryCheckInPreviousSource.
  ///
  /// In en, this message translates to:
  /// **'previous'**
  String get diaryCheckInPreviousSource;

  /// No description provided for @diaryCheckInGoalChange.
  ///
  /// In en, this message translates to:
  /// **'{change} to last week'**
  String diaryCheckInGoalChange(String change);

  /// No description provided for @diaryCheckInDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String diaryCheckInDayCount(int count);

  /// No description provided for @diaryCheckInMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get diaryCheckInMacros;

  /// No description provided for @diaryCheckInMacrosPrevious.
  ///
  /// In en, this message translates to:
  /// **'before'**
  String get diaryCheckInMacrosPrevious;

  /// No description provided for @diaryCheckInMacrosNew.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get diaryCheckInMacrosNew;

  /// No description provided for @diaryCheckInGramsValue.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String diaryCheckInGramsValue(int grams);

  /// No description provided for @diaryCheckInMacroWeightDetail.
  ///
  /// In en, this message translates to:
  /// **'Protein and fat count against {weight} kg.'**
  String diaryCheckInMacroWeightDetail(String weight);

  /// No description provided for @diaryCheckInStartWeek.
  ///
  /// In en, this message translates to:
  /// **'Start the week'**
  String get diaryCheckInStartWeek;

  /// No description provided for @diaryCheckInGoalReachedKicker.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get diaryCheckInGoalReachedKicker;

  /// No description provided for @diaryCheckInGoalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your goal weight in {weeks, plural, =1{1 week} other{{weeks} weeks}}.'**
  String diaryCheckInGoalReachedBody(int weeks);

  /// No description provided for @diaryCheckInStartFact.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get diaryCheckInStartFact;

  /// No description provided for @diaryCheckInTodayFact.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get diaryCheckInTodayFact;

  /// No description provided for @diaryCheckInDoneFact.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get diaryCheckInDoneFact;

  /// No description provided for @diaryCheckInPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{change} kg / week'**
  String diaryCheckInPerWeek(String change);

  /// No description provided for @diaryCheckInStartNewGoal.
  ///
  /// In en, this message translates to:
  /// **'Start a new goal'**
  String get diaryCheckInStartNewGoal;

  /// No description provided for @diaryCheckInClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get diaryCheckInClose;

  /// No description provided for @diaryCheckInLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the check-in.'**
  String get diaryCheckInLoadFailed;

  /// No description provided for @diaryHoloPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview holo budget card'**
  String get diaryHoloPreviewAction;

  /// No description provided for @diaryCheckInPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview weekly check-in'**
  String get diaryCheckInPreviewAction;

  /// No description provided for @diaryCheckInGoalReachedPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview goal reached'**
  String get diaryCheckInGoalReachedPreviewAction;

  /// No description provided for @diaryCheckInPreviewResult.
  ///
  /// In en, this message translates to:
  /// **'Preview: {action}, {days} training days, nothing saved'**
  String diaryCheckInPreviewResult(String action, int days);

  /// No description provided for @diaryCheckInMissingDataPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview missing data'**
  String get diaryCheckInMissingDataPreviewAction;

  /// No description provided for @homeMenuDebugSection.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get homeMenuDebugSection;

  /// No description provided for @diaryCheckInFixedDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Past days and pause days keep their type.'**
  String get diaryCheckInFixedDaysHint;

  /// No description provided for @cookbookOpenMealRows.
  ///
  /// In en, this message translates to:
  /// **'In stock · {count, plural, =1{1 row open} other{{count} rows open}}'**
  String cookbookOpenMealRows(int count);

  /// No description provided for @cookbookContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cookbookContinueAction;

  /// No description provided for @cookbookInPotOpenRows.
  ///
  /// In en, this message translates to:
  /// **'In the pot since {time} · {count, plural, =1{1 row open} other{{count} rows open}}'**
  String cookbookInPotOpenRows(int count, String time);

  /// No description provided for @cookbookNewTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get cookbookNewTemplateTitle;

  /// No description provided for @cookbookRecipesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet. Take a photo of one, paste it, type it, or use a link.'**
  String get cookbookRecipesEmpty;

  /// Top bar button of the recipe page that opens the plan sheet for this recipe; the icon is a calendar.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get cookbookRecipePlanAction;

  /// Tooltip and screen reader label of the ⋮ menu button in the top bar of the recipe page.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get cookbookRecipeMoreTooltip;

  /// Snackbar when marking or unmarking a favourite fails, on the recipe page or in a row of the Kochbuch. Names the action: saving the favourite.
  ///
  /// In en, this message translates to:
  /// **'Could not save the favourite. Please try again.'**
  String get cookbookPinFailed;

  /// Heading above the list of all recipes on the Kochbuch page, with the sort button at its right end.
  ///
  /// In en, this message translates to:
  /// **'All recipes'**
  String get cookbookAllRecipesTitle;

  /// Switch button on the Kochbuch page that shows the favourite recipes as a row of cards.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get cookbookSwitchFavorites;

  /// Switch button on the Kochbuch page that shows the Vorlagen as a row of cards, starting with the tile New template.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get cookbookSwitchTemplates;

  /// Screen reader name of the heart on a recipe row and on the recipe page; the state (on or off) is read with it.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get cookbookFavoriteLabel;

  /// Quiet line in the row of the Kochbuch page when the switch Last cooked is chosen and nothing was cooked yet. Not a button.
  ///
  /// In en, this message translates to:
  /// **'We show what you cook here.'**
  String get cookbookEmptyLastCookedLine;

  /// Quiet line in the row of the Kochbuch page when the switch Favorites is chosen and no recipe is a favourite. Not a button.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a recipe and we show it here.'**
  String get cookbookEmptyFavoritesLine;

  /// Sort menu entry and sort button label of the Kochbuch recipe list, and the switch button that shows the recipes cooked last; the default order, by the last cooking.
  ///
  /// In en, this message translates to:
  /// **'Last cooked'**
  String get cookbookSortLastCooked;

  /// Sort menu entry of the Kochbuch recipe list; newest recipe in the Kochbuch first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get cookbookSortNewestFirst;

  /// Sort menu entry and sort button label of the Kochbuch recipe list; recipe names alphabetically.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get cookbookSortAlphabetical;

  /// Sort menu entry of the Kochbuch recipe list; the recipe with the fewest kcal per portion first.
  ///
  /// In en, this message translates to:
  /// **'Fewest kcal first'**
  String get cookbookSortFewestKcal;

  /// No description provided for @cookbookLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the cookbook.'**
  String get cookbookLoadFailed;

  /// Removes a recipe or Vorlage from the cookbook.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cookbookRemoveAction;

  /// No description provided for @cookbookEntryMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Show actions'**
  String get cookbookEntryMenuHint;

  /// No description provided for @cookbookRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String cookbookRemovedMessage(String name);

  /// Title of the question before a recipe or template is removed from the cookbook. name is its name.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String cookbookRemoveQuestion(String name);

  /// Body of the question before a recipe is removed from the cookbook.
  ///
  /// In en, this message translates to:
  /// **'We delete the recipe from the cookbook.'**
  String get cookbookRemoveRecipeConsequence;

  /// Body of the question before a template is removed from the cookbook.
  ///
  /// In en, this message translates to:
  /// **'We delete the template from the cookbook.'**
  String get cookbookRemoveTemplateConsequence;

  /// No description provided for @cookbookRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove {name}.'**
  String cookbookRemoveFailed(String name);

  /// No description provided for @homeActionWeigh.
  ///
  /// In en, this message translates to:
  /// **'Weigh in'**
  String get homeActionWeigh;

  /// Fortschritt bar button that opens the weigh-in and photo actions.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get homeActionProgress;

  /// No description provided for @cookbookFreeCookingAction.
  ///
  /// In en, this message translates to:
  /// **'Cook freely'**
  String get cookbookFreeCookingAction;

  /// Beside the heading of the ingredients of a recipe: the portions their amounts and values are for
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{for 1 serving} other{for {count} servings}}'**
  String recipeIngredientsPortions(int count);

  /// No description provided for @cookingIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get cookingIngredientsTitle;

  /// No description provided for @cookingAmountWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String cookingAmountWithUnit(int amount, String unit);

  /// No description provided for @cookingPieces.
  ///
  /// In en, this message translates to:
  /// **'{count} pcs'**
  String cookingPieces(int count);

  /// No description provided for @cookingTypeAction.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get cookingTypeAction;

  /// No description provided for @cookingTypeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 200 g rice'**
  String get cookingTypeHint;

  /// No description provided for @cookingAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cookingAddAction;

  /// No description provided for @cookingCookAction.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get cookingCookAction;

  /// No description provided for @cookingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the meal.'**
  String get cookingSaveFailed;

  /// No description provided for @cookingDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the meal?'**
  String get cookingDiscardTitle;

  /// No description provided for @cookingDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get cookingDiscardAction;

  /// No description provided for @cookingVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input does not work on this device.'**
  String get cookingVoiceUnavailable;

  /// No description provided for @cookingVoicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to say ingredients.'**
  String get cookingVoicePermissionDenied;

  /// No description provided for @cookingVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice input could not start.'**
  String get cookingVoiceFailed;

  /// No description provided for @preparedMealFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill row'**
  String get preparedMealFillTitle;

  /// No description provided for @preparedMealFillStockMatch.
  ///
  /// In en, this message translates to:
  /// **'Found in stock'**
  String get preparedMealFillStockMatch;

  /// No description provided for @preparedMealFillTake.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get preparedMealFillTake;

  /// No description provided for @preparedMealFillStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get preparedMealFillStock;

  /// No description provided for @preparedMealFillStockDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick another food'**
  String get preparedMealFillStockDescription;

  /// No description provided for @preparedMealFillSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get preparedMealFillSearch;

  /// No description provided for @preparedMealFillSearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Find a product in the catalog'**
  String get preparedMealFillSearchDescription;

  /// No description provided for @preparedMealFillBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get preparedMealFillBarcode;

  /// No description provided for @preparedMealFillBarcodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan the package'**
  String get preparedMealFillBarcodeDescription;

  /// No description provided for @preparedMealFillAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get preparedMealFillAi;

  /// No description provided for @preparedMealFillAiDescription.
  ///
  /// In en, this message translates to:
  /// **'Estimate from a photo or text'**
  String get preparedMealFillAiDescription;

  /// No description provided for @preparedMealFillShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get preparedMealFillShoppingList;

  /// No description provided for @preparedMealFillShoppingListFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not put the row on the shopping list.'**
  String get preparedMealFillShoppingListFailed;

  /// No description provided for @preparedMealFillShoppingListDescription.
  ///
  /// In en, this message translates to:
  /// **'The row stays as it is'**
  String get preparedMealFillShoppingListDescription;

  /// No description provided for @preparedMealFillIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore row'**
  String get preparedMealFillIgnore;

  /// No description provided for @preparedMealFillStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String preparedMealFillStockLeft(String amount);

  /// Button above the iOS number keyboard that closes the keyboard.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get keyboardDoneAction;

  /// No description provided for @cookedKicker.
  ///
  /// In en, this message translates to:
  /// **'Cooked'**
  String get cookedKicker;

  /// No description provided for @cookedOpenRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row open} other{{count} rows open}}'**
  String cookedOpenRows(int count);

  /// No description provided for @cookedFillRows.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get cookedFillRows;

  /// No description provided for @cookedPotTitle.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get cookedPotTitle;

  /// No description provided for @cookedPortions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get cookedPortions;

  /// No description provided for @cookedPortionsLess.
  ///
  /// In en, this message translates to:
  /// **'One portion less'**
  String get cookedPortionsLess;

  /// No description provided for @cookedPortionsMore.
  ///
  /// In en, this message translates to:
  /// **'One portion more'**
  String get cookedPortionsMore;

  /// No description provided for @cookedUtensil.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get cookedUtensil;

  /// No description provided for @cookedPickUtensil.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get cookedPickUtensil;

  /// No description provided for @cookedUtensilOption.
  ///
  /// In en, this message translates to:
  /// **'{name} · {grams} g'**
  String cookedUtensilOption(String name, int grams);

  /// No description provided for @cookedUtensilWeight.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String cookedUtensilWeight(int grams);

  /// No description provided for @cookedGrossWeight.
  ///
  /// In en, this message translates to:
  /// **'On the scale'**
  String get cookedGrossWeight;

  /// No description provided for @cookedWeighTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: weigh once the food has cooled.'**
  String get cookedWeighTip;

  /// No description provided for @cookedNetWeight.
  ///
  /// In en, this message translates to:
  /// **'{grams} g food'**
  String cookedNetWeight(int grams);

  /// No description provided for @cookedTooLight.
  ///
  /// In en, this message translates to:
  /// **'Not heavier than the empty container'**
  String get cookedTooLight;

  /// No description provided for @cookedPerPortionWeighed.
  ///
  /// In en, this message translates to:
  /// **'Portion {grams} g · {kcal} kcal'**
  String cookedPerPortionWeighed(int grams, int kcal);

  /// No description provided for @cookedPerPortion.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per portion'**
  String cookedPerPortion(int kcal);

  /// No description provided for @cookedPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get cookedPieces;

  /// No description provided for @cookedPiecesLess.
  ///
  /// In en, this message translates to:
  /// **'One piece less'**
  String get cookedPiecesLess;

  /// No description provided for @cookedPiecesMore.
  ///
  /// In en, this message translates to:
  /// **'One piece more'**
  String get cookedPiecesMore;

  /// No description provided for @cookedPiecesHint.
  ///
  /// In en, this message translates to:
  /// **'Pieces need no weight. Each piece is 1/{count} of the nutrients.'**
  String cookedPiecesHint(int count);

  /// No description provided for @cookedPerPiece.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per piece'**
  String cookedPerPiece(int kcal);

  /// No description provided for @inventoryRowMealFromRecipePieces.
  ///
  /// In en, this message translates to:
  /// **'From recipe · {left} of {total} pieces'**
  String inventoryRowMealFromRecipePieces(String left, int total);

  /// No description provided for @inventoryEatSheetPiecesHeader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} piece} other{{amount} pieces}}'**
  String inventoryEatSheetPiecesHeader(num count, String amount);

  /// No description provided for @preparedMealPiecesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining}/{total} pieces'**
  String preparedMealPiecesRemaining(String remaining, int total);

  /// No description provided for @cookedCombinedKicker.
  ///
  /// In en, this message translates to:
  /// **'Combined'**
  String get cookedCombinedKicker;

  /// No description provided for @cookedWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get cookedWeight;

  /// No description provided for @cookedIngredientsWeight.
  ///
  /// In en, this message translates to:
  /// **'{grams} g from the ingredients'**
  String cookedIngredientsWeight(int grams);

  /// No description provided for @cookedWeighInstead.
  ///
  /// In en, this message translates to:
  /// **'Weight wrong? Weigh with a container'**
  String get cookedWeighInstead;

  /// No description provided for @cookedDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The ingredients go back to the stock.'**
  String get cookedDiscardBody;

  /// No description provided for @cookedDiscardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not discard the meal. Its foods are not back in the stock yet.'**
  String get cookedDiscardFailed;

  /// No description provided for @cookedSave.
  ///
  /// In en, this message translates to:
  /// **'To stock'**
  String get cookedSave;

  /// No description provided for @cookedNeedsUtensil.
  ///
  /// In en, this message translates to:
  /// **'Pick the container first'**
  String get cookedNeedsUtensil;

  /// No description provided for @cookedSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is in stock'**
  String cookedSaved(String name);

  /// No description provided for @cookedToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Add to cookbook'**
  String get cookedToCookbook;

  /// No description provided for @cookedToCookbookNote.
  ///
  /// In en, this message translates to:
  /// **'Today’s ingredients and amounts'**
  String get cookedToCookbookNote;

  /// No description provided for @cookedSavedWithCookbook.
  ///
  /// In en, this message translates to:
  /// **'{name} is in stock and in the cookbook'**
  String cookedSavedWithCookbook(String name);

  /// No description provided for @cookedCookbookFailed.
  ///
  /// In en, this message translates to:
  /// **'The meal is in stock, but could not be added to the cookbook.'**
  String get cookedCookbookFailed;

  /// No description provided for @recipeOriginalPortions.
  ///
  /// In en, this message translates to:
  /// **'Original for {count}'**
  String recipeOriginalPortions(int count);

  /// Difference line of a Fassung: one food replaces the Original's food; parts are joined by ' · ' in code.
  ///
  /// In en, this message translates to:
  /// **'{food} instead of {originalFood}'**
  String recipeVersionDiffSwap(String food, String originalFood);

  /// Difference line of a Fassung: a food with its amount replaces the Original's food with its amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} {food} instead of {originalAmount} {originalFood}'**
  String recipeVersionDiffSwapAmount(
    String amount,
    String food,
    String originalAmount,
    String originalFood,
  );

  /// Difference line of a Fassung: a food with its amount replaces the Original's food, which has no amount in the recipe (e.g. '1 Prise Salz statt Salz').
  ///
  /// In en, this message translates to:
  /// **'{amount} {food} instead of {originalFood}'**
  String recipeVersionDiffSwapNewAmount(
    String amount,
    String food,
    String originalFood,
  );

  /// Difference line of a Fassung: a food without amount replaces the Original's food with its amount.
  ///
  /// In en, this message translates to:
  /// **'{food} instead of {originalAmount} {originalFood}'**
  String recipeVersionDiffSwapOriginalAmount(
    String food,
    String originalAmount,
    String originalFood,
  );

  /// Difference line of a Fassung: the same food with another amount; the unit is the same for both amounts.
  ///
  /// In en, this message translates to:
  /// **'{food} {amount} instead of {originalAmount} {unit}'**
  String recipeVersionDiffAmount(
    String food,
    String amount,
    String originalAmount,
    String unit,
  );

  /// Difference line of a Fassung: the same food with another amount, where each amount brings its own unit (e.g. 'Spitzkohl 1,2 kg statt 750 g').
  ///
  /// In en, this message translates to:
  /// **'{food} {amount} instead of {originalAmount}'**
  String recipeVersionDiffAmountFull(
    String food,
    String amount,
    String originalAmount,
  );

  /// Difference line of a Fassung: a food of the Original is left out.
  ///
  /// In en, this message translates to:
  /// **'without {food}'**
  String recipeVersionDiffWithout(String food);

  /// Difference line of a Fassung: a food is added that the Original does not have.
  ///
  /// In en, this message translates to:
  /// **'+ {food}'**
  String recipeVersionDiffAdded(String food);

  /// Difference line of a Fassung: the portions it is made for, when they differ from the Original.
  ///
  /// In en, this message translates to:
  /// **'For {count}'**
  String recipeVersionDiffFor(int count);

  /// Difference line of a Fassung whose steps differ from the Original's steps.
  ///
  /// In en, this message translates to:
  /// **'Steps changed'**
  String get recipeVersionDiffStepsChanged;

  /// Difference line of a Fassung that differs from the Original in nothing.
  ///
  /// In en, this message translates to:
  /// **'Same as the original'**
  String get recipeVersionDiffSameAsOriginal;

  /// Name of the Original version of a recipe, on the version button and in the version menu.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get recipeVersionOriginal;

  /// Title of the sheet that lists the versions of a recipe.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get recipeVersionTitle;

  /// Name of the version made by the last cooking; date is already formatted, with the year when it is another year.
  ///
  /// In en, this message translates to:
  /// **'Like last time · {date}'**
  String recipeVersionLastTime(String date);

  /// Button in the version menu that deletes an own version of a recipe.
  ///
  /// In en, this message translates to:
  /// **'Delete version'**
  String get recipeVersionDelete;

  /// Ingredient row of a 'like last time' version whose food was left out in that cooking; it is shown struck through.
  ///
  /// In en, this message translates to:
  /// **'{food} (left out last time)'**
  String recipeVersionLastTimeOmitted(String food);

  /// Name of the version made from the last cooking, shown without a date.
  ///
  /// In en, this message translates to:
  /// **'Like last time'**
  String get recipeVersionLastTimeName;

  /// Button in the question about an amount of the last cooking: takes back the Original's amount.
  ///
  /// In en, this message translates to:
  /// **'Original: {amount}'**
  String recipeVersionOriginalAmount(String amount);

  /// Question when a 'like last time' version has an amount that differs from the Original, for the portions now shown.
  ///
  /// In en, this message translates to:
  /// **'Last time {amount} for {portions, plural, =1{1 portion} other{{portions} portions}}. Keep it?'**
  String recipeVersionKeepAmountQuestion(String amount, int portions);

  /// Button that keeps the amount of the last cooking in the question about it.
  ///
  /// In en, this message translates to:
  /// **'Keep {amount}'**
  String recipeVersionKeepAmount(String amount);

  /// Label of the name field in the save sheet of a version.
  ///
  /// In en, this message translates to:
  /// **'Name of the version'**
  String get recipeVersionNameLabel;

  /// Default name of a new own version; number is the smallest free number.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String recipeVersionNameDefault(int number);

  /// Error under the name field when another version of the recipe has the same name.
  ///
  /// In en, this message translates to:
  /// **'A version already has this name.'**
  String get recipeVersionNameTaken;

  /// Title of the sheet that saves the changes of the recipe as a version.
  ///
  /// In en, this message translates to:
  /// **'Save version'**
  String get recipeVersionSaveTitle;

  /// Button that saves the changes as a new own version.
  ///
  /// In en, this message translates to:
  /// **'As new version'**
  String get recipeVersionSaveAsNew;

  /// Button beside the version button on the recipe page: keeps the cooking's changes as a new own version.
  ///
  /// In en, this message translates to:
  /// **'Keep as version'**
  String get recipeVersionKeepAsVersion;

  /// Button that saves the changes into the own version that is shown.
  ///
  /// In en, this message translates to:
  /// **'Change “{name}”'**
  String recipeVersionSaveChanges(String name);

  /// Message after saving a new own version.
  ///
  /// In en, this message translates to:
  /// **'“{name}” saved. The original stays.'**
  String recipeVersionSaved(String name);

  /// Message after saving changes into an own version.
  ///
  /// In en, this message translates to:
  /// **'“{name}” saved'**
  String recipeVersionChangedSaved(String name);

  /// Sentence in the save sheet and the card: the Original is not changed.
  ///
  /// In en, this message translates to:
  /// **'The original stays as it is.'**
  String get recipeVersionOriginalStays;

  /// Error in the save sheet when a version could not be saved; the sheet stays open.
  ///
  /// In en, this message translates to:
  /// **'We could not save the version.'**
  String get recipeVersionSaveFailed;

  /// Title of the confirm dialog before deleting an own version.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String recipeVersionDeleteQuestion(String name);

  /// Sentence in the confirm dialog before deleting an own version.
  ///
  /// In en, this message translates to:
  /// **'We delete this version. The original stays.'**
  String get recipeVersionDeleteConsequence;

  /// Message after deleting an own version; it comes with an undo action.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String recipeVersionDeleted(String name);

  /// Title of the page to change portions and amounts for the running cooking only.
  ///
  /// In en, this message translates to:
  /// **'Change for this cooking'**
  String get recipeCookingEditTitle;

  /// Button that applies the changes to the running cooking only.
  ///
  /// In en, this message translates to:
  /// **'Apply to this cooking'**
  String get recipeCookingEditSave;

  /// Whole box on the cooking edit page: the Original stays unchanged, and after cooking the cooking can be kept as a version.
  ///
  /// In en, this message translates to:
  /// **'The original stays as it is. After cooking you can keep this as a version.'**
  String get recipeCookingEditNote;

  /// Line on the recipe page under the version button while a cooking runs: the changes made for this cooking only.
  ///
  /// In en, this message translates to:
  /// **'Changed for this cooking: {changes}'**
  String recipeChangedForCooking(String changes);

  /// Hint above the steps of the recipe page when the portions differ from the portions the step texts are written for; count is the portions of the steps, portions the portions being cooked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Amounts in the text are for 1 portion. You\'re cooking {portions}.} other{Amounts in the text are for {count} portions. You\'re cooking {portions}.}}'**
  String recipePortionsHint(int count, int portions);

  /// State word of an ingredient row on the recipe page while a cooking runs and the cook chose an item for the line.
  ///
  /// In en, this message translates to:
  /// **'ready'**
  String get recipeRowReady;

  /// Under the food of an ingredient row whose food the cook swapped for this cooking.
  ///
  /// In en, this message translates to:
  /// **'instead of {food}'**
  String recipeRowSwapped(String food);

  /// Under the amount of an ingredient row whose amount differs in this cooking; amount is the recipe's amount, formatted in code.
  ///
  /// In en, this message translates to:
  /// **'In the recipe {amount}'**
  String recipeRowInRecipe(String amount);

  /// Message on the recipe page when the version shown was deleted by someone else in the household.
  ///
  /// In en, this message translates to:
  /// **'“{name}” no longer exists.'**
  String recipeVersionGone(String name);

  /// No description provided for @recipeStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get recipeStepsTitle;

  /// No description provided for @recipeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This recipe is gone.'**
  String get recipeNotFound;

  /// No description provided for @recipeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the recipe or the stock.'**
  String get recipeLoadFailed;

  /// Notice shown after a recipe was saved when the AI that assigns symbols and steps to the ingredients gave no answer.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sort the ingredients right now. We\'ll do it later.'**
  String get recipeAssignmentNoAnswer;

  /// No description provided for @cookedDoneElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This meal is already cooked and in your stock.'**
  String get cookedDoneElsewhere;

  /// No description provided for @cookedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the meal.'**
  String get cookedLoadFailed;

  /// No description provided for @preparedMealGone.
  ///
  /// In en, this message translates to:
  /// **'Meal is no longer in stock'**
  String get preparedMealGone;

  /// No description provided for @cookbookInPotSince.
  ///
  /// In en, this message translates to:
  /// **'In the pot since {time}'**
  String cookbookInPotSince(String time);

  /// Kochbuch: title of the section with running cook runs and old open meals (replaces 'Offen').
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get cookbookRunningTitle;

  /// Kochbuch 'Läuft' card: title and initial letter of a free cooking run (no recipe).
  ///
  /// In en, this message translates to:
  /// **'Free cooking'**
  String get cookbookRunFreeName;

  /// Kochbuch 'Läuft' row status: the cook run is on the pots step.
  ///
  /// In en, this message translates to:
  /// **'Choose utensils'**
  String get cookbookRunStatusPots;

  /// Kochbuch 'Läuft' row status (attention color): the cook run waits for the shopping; count of items to buy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Paused until shopped} =1{Paused until shopped · 1 to buy} other{Paused until shopped · {count} to buy}}'**
  String cookbookRunStatusPausedShopping(int count);

  /// Kochbuch 'Läuft' row status: the cook run is cooking and has no timer.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get cookbookRunStatusCook;

  /// Kochbuch 'Läuft' row status: the cook run is cooking; time (or date) when its first timer rings.
  ///
  /// In en, this message translates to:
  /// **'Cooking · timer until {time}'**
  String cookbookRunStatusCookTimer(String time);

  /// Kochbuch 'Läuft' row status: the cook run is cooking; number of the current step.
  ///
  /// In en, this message translates to:
  /// **'Cooking · step {step}'**
  String cookbookRunStatusCookStep(int step);

  /// Kochbuch 'Läuft' row status: the cook run is on the portion step.
  ///
  /// In en, this message translates to:
  /// **'Portioning'**
  String get cookbookRunStatusPortion;

  /// Kochbuch 'Läuft' row: who started the cook run and since when (time of day today, else the date).
  ///
  /// In en, this message translates to:
  /// **'{who} · since {since}'**
  String cookbookRunStartedBy(String who, String since);

  /// Kochbuch 'Läuft' row: 'who' when the signed-in member started the cook run.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get cookbookRunStartedByYou;

  /// Kochbuch 'Läuft' row: 'who' when the member who started the cook run has no stored name.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get cookbookRunStartedBySomeone;

  /// Title of the page that blocks an app older than the minimum version.
  ///
  /// In en, this message translates to:
  /// **'Update yamt'**
  String get appUpdateRequiredTitle;

  /// Body of the page that blocks an app older than the minimum version.
  ///
  /// In en, this message translates to:
  /// **'This version of yamt is too old for your data. Update the app to go on.'**
  String get appUpdateRequiredBody;

  /// Button and snackbar action that opens Google Play or TestFlight.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateAction;

  /// Snackbar shown once per newer app version.
  ///
  /// In en, this message translates to:
  /// **'yamt {version} is available'**
  String appUpdateAvailable(String version);

  /// Snackbar when neither the store nor TestFlight opens.
  ///
  /// In en, this message translates to:
  /// **'The store could not be opened.'**
  String get appUpdateStoreOpenFailed;

  /// Notice shown once after an update, with the first new point.
  ///
  /// In en, this message translates to:
  /// **'New in {version}: {point}'**
  String whatsNewNotice(String version, String point);

  /// Notice action that opens all release notes.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get whatsNewShowAll;

  /// Title of the release notes sheet.
  ///
  /// In en, this message translates to:
  /// **'New in {version}'**
  String whatsNewTitle(String version);

  /// Release notes section with new features.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get whatsNewAdded;

  /// Release notes section with improvements.
  ///
  /// In en, this message translates to:
  /// **'Improved'**
  String get whatsNewImproved;

  /// Release notes section with fixes.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get whatsNewFixed;

  /// One line of the release notes.
  ///
  /// In en, this message translates to:
  /// **'• {point}'**
  String whatsNewPoint(String point);

  /// Strip under the status bar while the device has no network connection.
  ///
  /// In en, this message translates to:
  /// **'Offline – no connection'**
  String get connectivityOfflineBanner;

  /// Snack bar when the connection returns after an offline phase.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get connectivityBackOnline;

  /// No description provided for @progressPhotoCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get progressPhotoCaptureTitle;

  /// No description provided for @progressPhotoPoseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pose'**
  String get progressPhotoPoseLabel;

  /// No description provided for @progressPhotoPoseFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get progressPhotoPoseFront;

  /// No description provided for @progressPhotoPoseSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get progressPhotoPoseSide;

  /// No description provided for @progressPhotoPoseBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get progressPhotoPoseBack;

  /// No description provided for @progressPhotoDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get progressPhotoDayLabel;

  /// No description provided for @progressPhotoWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight in kg (optional)'**
  String get progressPhotoWeightLabel;

  /// No description provided for @progressPhotoWeightHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty: weight of the day'**
  String get progressPhotoWeightHelper;

  /// No description provided for @progressPhotoWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight between {min} and {max} kg.'**
  String progressPhotoWeightInvalid(String min, String max);

  /// No description provided for @progressPhotoReplaceHint.
  ///
  /// In en, this message translates to:
  /// **'This day and pose already have a photo. A new one replaces it.'**
  String get progressPhotoReplaceHint;

  /// No description provided for @progressPhotoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo.'**
  String get progressPhotoSaveFailed;

  /// No description provided for @progressPhotoFromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get progressPhotoFromGallery;

  /// No description provided for @progressPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get progressPhotoCamera;

  /// No description provided for @progressPhotoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Encrypted. Only you see your photos.'**
  String get progressPhotoPrivacy;

  /// No description provided for @progressPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get progressPhotoSaved;

  /// Day and weight under a progress photo.
  ///
  /// In en, this message translates to:
  /// **'{day} · {kg} kg'**
  String progressPhotoCaption(String day, String kg);

  /// No description provided for @progressPhotosLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photos could not be loaded.'**
  String get progressPhotosLoadFailed;

  /// No description provided for @progressPhotoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be loaded.'**
  String get progressPhotoLoadFailed;

  /// No description provided for @progressPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress photo'**
  String get progressPhotoLabel;

  /// No description provided for @progressActionWeighDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter today\'s weight'**
  String get progressActionWeighDescription;

  /// No description provided for @progressActionPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get progressActionPhoto;

  /// No description provided for @progressActionPhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'Take a progress photo or pick one from the gallery'**
  String get progressActionPhotoDescription;

  /// No description provided for @diaryCheckInPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your way so far'**
  String get diaryCheckInPhotoTitle;

  /// No description provided for @diaryCheckInPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Same pose and light as last time.'**
  String get diaryCheckInPhotoSubtitle;

  /// No description provided for @diaryCheckInPhotoFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get diaryCheckInPhotoFirst;

  /// No description provided for @diaryCheckInPhotoMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get diaryCheckInPhotoMiddle;

  /// No description provided for @diaryCheckInPhotoNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get diaryCheckInPhotoNew;

  /// No description provided for @diaryCheckInPhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get diaryCheckInPhotoAdd;

  /// No description provided for @progressPhotosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet. Add one, or take it at the next check-in.'**
  String get progressPhotosEmpty;

  /// Empty state of the photo list when a past goal is selected.
  ///
  /// In en, this message translates to:
  /// **'No photos from this goal.'**
  String get progressPhotosEmptyPastGoal;

  /// Hint in the Before or After photo frame of the progress photo section when the chosen pose has no photo for it.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get progressPhotoEmptyHint;

  /// No description provided for @progressPhotosAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get progressPhotosAdd;

  /// No description provided for @progressPhotosAll.
  ///
  /// In en, this message translates to:
  /// **'All photos'**
  String get progressPhotosAll;

  /// No description provided for @progressPhotosCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get progressPhotosCompare;

  /// No description provided for @progressPhotosBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get progressPhotosBefore;

  /// No description provided for @progressPhotosAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get progressPhotosAfter;

  /// No description provided for @progressPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get progressPhotosTitle;

  /// No description provided for @progressPhotosGoalGroup.
  ///
  /// In en, this message translates to:
  /// **'Goal {number} · since {date}'**
  String progressPhotosGoalGroup(int number, String date);

  /// No description provided for @progressPhotosBeforeGoals.
  ///
  /// In en, this message translates to:
  /// **'Before the first goal'**
  String get progressPhotosBeforeGoals;

  /// No description provided for @progressPhotosWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =0{in less than 1 week} =1{in 1 week} other{in {weeks} weeks}}'**
  String progressPhotosWeeks(int weeks);

  /// No description provided for @progressPhotoDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete photo?'**
  String get progressPhotoDeleteTitle;

  /// No description provided for @progressPhotoDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The photo is deleted for good.'**
  String get progressPhotoDeleteBody;

  /// No description provided for @progressPhotoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get progressPhotoDelete;

  /// No description provided for @progressPhotoDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the photo.'**
  String get progressPhotoDeleteFailed;

  /// No description provided for @progressPhotoReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get progressPhotoReplace;

  /// No description provided for @progressPhotoMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get progressPhotoMove;

  /// No description provided for @progressPhotoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get progressPhotoOpen;

  /// No description provided for @progressPhotoMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move photo'**
  String get progressPhotoMoveTitle;

  /// No description provided for @progressPhotoMoveReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace photo?'**
  String get progressPhotoMoveReplaceTitle;

  /// No description provided for @progressPhotoMoveReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'There is already a photo of this pose on this day. It will be deleted.'**
  String get progressPhotoMoveReplaceBody;

  /// No description provided for @progressPhotoMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not move the photo.'**
  String get progressPhotoMoveFailed;

  /// No description provided for @progressPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'This photo no longer exists.'**
  String get progressPhotoMissing;

  /// No description provided for @progressPhotoViewerCaption.
  ///
  /// In en, this message translates to:
  /// **'{pose} · {caption}'**
  String progressPhotoViewerCaption(String pose, String caption);

  /// No description provided for @progressPhotoCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get progressPhotoCompareTitle;

  /// No description provided for @progressPhotoCompareSlider.
  ///
  /// In en, this message translates to:
  /// **'Compare before and after'**
  String get progressPhotoCompareSlider;

  /// No description provided for @progressWeightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get progressWeightsTitle;

  /// No description provided for @progressWeightsAll.
  ///
  /// In en, this message translates to:
  /// **'All weights'**
  String get progressWeightsAll;

  /// No description provided for @progressWeightsRangeGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get progressWeightsRangeGoal;

  /// No description provided for @progressWeightsRangeFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get progressWeightsRangeFourWeeks;

  /// No description provided for @progressWeightsRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get progressWeightsRangeAll;

  /// No description provided for @progressWeightsSinceGoal.
  ///
  /// In en, this message translates to:
  /// **'Since goal start {date}'**
  String progressWeightsSinceGoal(String date);

  /// No description provided for @progressWeightsSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String progressWeightsSince(String date);

  /// No description provided for @progressWeightsTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend {kg} kg'**
  String progressWeightsTrend(String kg);

  /// No description provided for @progressWeightsToTarget.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg to goal'**
  String progressWeightsToTarget(String kg);

  /// No description provided for @progressWeightsTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal {kg} kg'**
  String progressWeightsTarget(String kg);

  /// No description provided for @progressWeightsRun.
  ///
  /// In en, this message translates to:
  /// **'Run {number} · since {date}'**
  String progressWeightsRun(int number, String date);

  /// No description provided for @progressWeightsRunTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend {trend} kg · {change} kg'**
  String progressWeightsRunTrend(String trend, String change);

  /// No description provided for @progressWeightsSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get progressWeightsSourceManual;

  /// No description provided for @progressWeightsSourceScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get progressWeightsSourceScale;

  /// No description provided for @progressWeightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weights in this period yet.'**
  String get progressWeightsEmpty;

  /// No description provided for @progressWeightsHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Take weights from your scale'**
  String get progressWeightsHealthTitle;

  /// No description provided for @progressWeightsHealthBody.
  ///
  /// In en, this message translates to:
  /// **'Connect Health and the weights of your scale arrive on their own.'**
  String get progressWeightsHealthBody;

  /// No description provided for @progressWeightsHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Health'**
  String get progressWeightsHealthConnect;

  /// No description provided for @progressWeightsHealthDismiss.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get progressWeightsHealthDismiss;

  /// Title of the missing-ingredients question opened from the day-before reminder; {count} is the number of ingredients the Vorrat lacks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient missing} other{{count} ingredients missing}}'**
  String shoppingPlanNeedsDialogTitle(int count);

  /// No description provided for @shoppingPlanNeedsDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Put them on the shopping list?'**
  String get shoppingPlanNeedsDialogMessage;

  /// No description provided for @shoppingPlanNeedsDialogSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get shoppingPlanNeedsDialogSkip;

  /// No description provided for @shoppingPlanNeedsDialogAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get shoppingPlanNeedsDialogAdd;

  /// Button in the missing-ingredients question opened from the day-before reminder; turns the reminder off.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get shoppingPlanNeedsDialogNeverAsk;

  /// Android notification channel of the day-before reminder for missing plan ingredients.
  ///
  /// In en, this message translates to:
  /// **'Missing ingredients'**
  String get planShortageReminderChannelName;

  /// Title of the day-before notification when planned food lacks ingredients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient missing for tomorrow} other{{count} ingredients missing for tomorrow}}'**
  String planShortageReminderTitle(int count);

  /// No description provided for @planShortageReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Put them on the shopping list?'**
  String get planShortageReminderBody;

  /// Snackbar after tapping the day-before reminder when the plans or the stock could not be read.
  ///
  /// In en, this message translates to:
  /// **'Could not check the missing ingredients.'**
  String get planShortageReminderCheckFailed;

  /// Snackbar after tapping the blocked day-before reminder in Settings when the system notification settings did not open.
  ///
  /// In en, this message translates to:
  /// **'Could not open the notification settings.'**
  String get planShortageReminderSettingsFailed;

  /// Snackbar after tapping the day-before reminder when nothing is missing any more.
  ///
  /// In en, this message translates to:
  /// **'Everything for the plan is there.'**
  String get planShortageReminderAllThere;

  /// Edit weight shown in the weights list.
  ///
  /// In en, this message translates to:
  /// **'Edit weight'**
  String get progressWeighingEditTitle;

  /// Label for the day field in the weight edit sheet.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get progressWeighingDayLabel;

  /// Label for the time field in the weight edit sheet.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get progressWeighingTimeLabel;

  /// Button to delete a weight entry.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get progressWeighingDelete;

  /// Button to ignore a weight so it no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get progressWeighingIgnore;

  /// Button to count a previously ignored weight again.
  ///
  /// In en, this message translates to:
  /// **'Count again'**
  String get progressWeighingCount;

  /// Button to open the weight entry in the Health app.
  ///
  /// In en, this message translates to:
  /// **'Open in Health'**
  String get progressWeighingOpenHealth;

  /// Note shown when a weight was saved to Health by another device and can only be changed there.
  ///
  /// In en, this message translates to:
  /// **'Saved to Health on another device. You can change it only there.'**
  String get progressWeighingOtherDevice;

  /// Title of the question before a weight entry is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete the weight?'**
  String get progressWeighingDeleteQuestion;

  /// Body of the question before a weight entry is deleted.
  ///
  /// In en, this message translates to:
  /// **'We delete this weight.'**
  String get progressWeighingDeleteConsequence;

  /// Body of the question before the weight edit sheet is left with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'The weight stays as it was.'**
  String get progressWeighingDiscardConsequence;

  /// Error shown when deleting a weight fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the weight.'**
  String get progressWeighingDeleteFailed;

  /// Error shown when ignoring or counting a weight fails.
  ///
  /// In en, this message translates to:
  /// **'Could not change the weight.'**
  String get progressWeighingIgnoreFailed;

  /// Error shown when the Health app cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open Health.'**
  String get progressWeighingOpenHealthFailed;

  /// Error shown when weights cannot be read from Health.
  ///
  /// In en, this message translates to:
  /// **'Could not read Health.'**
  String get progressWeighingHealthReadFailed;

  /// No description provided for @diaryBudgetKcalLeft.
  ///
  /// In en, this message translates to:
  /// **'kcal left'**
  String get diaryBudgetKcalLeft;

  /// No description provided for @diaryBudgetKcalLeftAfterPlan.
  ///
  /// In en, this message translates to:
  /// **'kcal left after plan'**
  String get diaryBudgetKcalLeftAfterPlan;

  /// No description provided for @diaryBudgetKcalOver.
  ///
  /// In en, this message translates to:
  /// **'kcal over'**
  String get diaryBudgetKcalOver;

  /// No description provided for @diaryBudgetOverValue.
  ///
  /// In en, this message translates to:
  /// **'+{kcal}'**
  String diaryBudgetOverValue(String kcal);

  /// No description provided for @diaryBudgetPauseEaten.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal eaten'**
  String diaryBudgetPauseEaten(String kcal);

  /// No description provided for @diaryBudgetPausePlanned.
  ///
  /// In en, this message translates to:
  /// **'+ {kcal} planned'**
  String diaryBudgetPausePlanned(String kcal);

  /// No description provided for @diaryBudgetMacroLeft.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String diaryBudgetMacroLeft(String grams);

  /// No description provided for @diaryBudgetMacroOver.
  ///
  /// In en, this message translates to:
  /// **'+{grams} g'**
  String diaryBudgetMacroOver(String grams);

  /// Diary budget card: carbohydrates label next to the grams, short enough for the macro column.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get diaryBudgetCarbsLabel;

  /// Diary budget card: switch segment that makes the numbers show what is left of the day's budget.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get diaryBudgetViewLeft;

  /// Diary budget card: switch segment that makes the numbers show what was eaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get diaryBudgetViewEaten;

  /// Diary budget card, eaten view: words under the big kcal number, with the day's target on its own line.
  ///
  /// In en, this message translates to:
  /// **'kcal eaten\nof {target}'**
  String diaryBudgetKcalEatenOf(String target);

  /// Diary budget card, eaten view: words under the big kcal number when planned food is counted in, with the day's target on its own line.
  ///
  /// In en, this message translates to:
  /// **'kcal with plan\nof {target}'**
  String diaryBudgetKcalWithPlanOf(String target);

  /// Details of the diary budget card: kcal eaten (and counted as planned) of the day's target.
  ///
  /// In en, this message translates to:
  /// **'{eaten} / {target} kcal'**
  String diaryBudgetKcalEatenOfTarget(String eaten, String target);

  /// No description provided for @diaryBudgetMacroEaten.
  ///
  /// In en, this message translates to:
  /// **'{grams} g eaten'**
  String diaryBudgetMacroEaten(String grams);

  /// No description provided for @diaryBudgetMacroPlanned.
  ///
  /// In en, this message translates to:
  /// **'{grams} planned'**
  String diaryBudgetMacroPlanned(String grams);

  /// No description provided for @diaryBudgetBufferRow.
  ///
  /// In en, this message translates to:
  /// **'Buffer adjustment'**
  String get diaryBudgetBufferRow;

  /// No description provided for @diaryBudgetCarryoverRow.
  ///
  /// In en, this message translates to:
  /// **'Evened out over the week'**
  String get diaryBudgetCarryoverRow;

  /// Heading of the week balance menu and the settings tile.
  ///
  /// In en, this message translates to:
  /// **'Weekly budget'**
  String get weekBalanceTitle;

  /// Mode option: no week balance.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get weekBalanceOff;

  /// Line under the Off option.
  ///
  /// In en, this message translates to:
  /// **'Every day stands on its own.'**
  String get weekBalanceOffHint;

  /// Mode option: show the week card.
  ///
  /// In en, this message translates to:
  /// **'Show only'**
  String get weekBalanceShow;

  /// Line under the Show option.
  ///
  /// In en, this message translates to:
  /// **'Shows the week. Your daily budget stays the same.'**
  String get weekBalanceShowHint;

  /// Mode option: the week evens out; the budget of the days left moves.
  ///
  /// In en, this message translates to:
  /// **'Even out'**
  String get weekBalanceCarryover;

  /// Line under the carryover option; kcal is the daily limit (20 % of the goal, at most 350).
  ///
  /// In en, this message translates to:
  /// **'Evens out the week, at most {kcal} kcal per day.'**
  String weekBalanceCarryoverHint(String kcal);

  /// Hint below the mode options in the week card menu.
  ///
  /// In en, this message translates to:
  /// **'Change later: in the settings.'**
  String get weekBalanceChangeLater;

  /// Error snack bar when saving the week balance mode (Off, Show only, Even out) fails.
  ///
  /// In en, this message translates to:
  /// **'Could not change the weekly budget.'**
  String get weekBalanceSaveFailed;

  /// Semantics label of the week card: opens the mode menu.
  ///
  /// In en, this message translates to:
  /// **'Open weekly budget'**
  String get diaryWeekCardMenuOpen;

  /// Field name of today in the week strip.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get diaryWeekToday;

  /// Label under a pause day in the week strip.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get diaryWeekDayPause;

  /// Label under a finished day without entries in the week strip.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get diaryWeekDayEmpty;

  /// Number under a day in the week strip that went over the goal: plus sign and the formatted kcal.
  ///
  /// In en, this message translates to:
  /// **'+{kcal}'**
  String diaryWeekDayOver(String kcal);

  /// Number under a day in the week strip that stayed under the goal: minus sign (U+2212) and the formatted kcal.
  ///
  /// In en, this message translates to:
  /// **'−{kcal}'**
  String diaryWeekDayUnder(String kcal);

  /// No description provided for @diaryBudgetPlannedCountedRow.
  ///
  /// In en, this message translates to:
  /// **'Planned · counted'**
  String get diaryBudgetPlannedCountedRow;

  /// No description provided for @diaryBudgetOverRow.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get diaryBudgetOverRow;

  /// No description provided for @diaryBudgetAllDays.
  ///
  /// In en, this message translates to:
  /// **'All days'**
  String get diaryBudgetAllDays;

  /// No description provided for @diaryBudgetWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Day types in the run'**
  String get diaryBudgetWeekTitle;

  /// No description provided for @diaryBudgetRunEndedNotice.
  ///
  /// In en, this message translates to:
  /// **'Run ended · new run counts from {date}'**
  String diaryBudgetRunEndedNotice(String date);

  /// No description provided for @diaryBudgetWeekDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}: {type}, tap to change'**
  String diaryBudgetWeekDaySemantics(String day, String type);

  /// No description provided for @diaryBudgetWeekPauseDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}: {type}, set with the pause button'**
  String diaryBudgetWeekPauseDaySemantics(String day, String type);

  /// No description provided for @diaryBudgetTrainingDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 training day} other{{count} training days}}'**
  String diaryBudgetTrainingDayCount(int count);

  /// Meal heading in the diary while the pace marker is on: the meal's counted kcal against its part of the day's kcal target.
  ///
  /// In en, this message translates to:
  /// **'{eaten} / {target} kcal'**
  String diaryMealKcalOfTarget(String eaten, String target);

  /// Label in the budget card menu above the split of the day's kcal over the meals and the times the meals are eaten by.
  ///
  /// In en, this message translates to:
  /// **'Parts of the day'**
  String get diaryMealSharesTitle;

  /// A meal's share of the day and its kcal in the split of the budget card menu.
  ///
  /// In en, this message translates to:
  /// **'{percent} % · {kcal} kcal'**
  String diaryMealSharesPart(String percent, String kcal);

  /// Title of the question before the meal shares and times of the diary are reset.
  ///
  /// In en, this message translates to:
  /// **'Reset the meals?'**
  String get diaryMealSharesResetQuestion;

  /// Body of the question before the meal shares and times are reset to the standard.
  ///
  /// In en, this message translates to:
  /// **'We set the shares and times of all meals back to the standard.'**
  String get diaryMealSharesResetConsequence;

  /// Button in the budget card menu that goes back to the standard split of the day over the meals and the standard meal times.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get diaryMealSharesReset;

  /// A meal's share of the day in the split of the budget card menu, on a day without a kcal target.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String diaryMealSharesPercent(String percent);

  /// Screen reader label of a draggable border between two meals in the split of the budget card menu.
  ///
  /// In en, this message translates to:
  /// **'Border between {before} and {after}'**
  String diaryMealSharesBorder(String before, String after);

  /// Screen reader value of a border in the split of the budget card menu: the shares of the meal before and after it.
  ///
  /// In en, this message translates to:
  /// **'{before} % / {after} %'**
  String diaryMealSharesBorderValue(String before, String after);

  /// In the budget card menu: the meal has no part of the day.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get diaryMealSharesOff;

  /// Row in the budget card menu with the time the day starts, from which the pace marker on the kcal line moves.
  ///
  /// In en, this message translates to:
  /// **'Day starts'**
  String get diaryMealTimesDayStart;

  /// Button in the budget card menu with the time the day starts; a tap opens a time picker.
  ///
  /// In en, this message translates to:
  /// **'from {time}'**
  String diaryMealTimesFrom(String time);

  /// Button in a meal's row of the budget card menu with the time the meal is eaten by; a tap opens a time picker.
  ///
  /// In en, this message translates to:
  /// **'by {time}'**
  String diaryMealTimesBy(String time);

  /// Word over the marker of the kcal bar that shows how much fits by now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get diaryBudgetNowWord;

  /// Word over the mark of the daily target on the kcal bar.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get diaryBudgetGoalWord;

  /// Screen reader action of the daily budget card that opens its menu, which a long press opens too.
  ///
  /// In en, this message translates to:
  /// **'Open the daily budget menu'**
  String get diaryBudgetMenuOpen;

  /// Heading of the menu that a long press on the daily budget card opens.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get diaryBudgetMenuTitle;

  /// Switch in the budget card menu that marks on today's kcal line how many kcal the day should be at by now, from the parts of the day and the meal times, and shows each meal heading's kcal against its part of the day's target.
  ///
  /// In en, this message translates to:
  /// **'Pace marker'**
  String get diaryBudgetMenuPace;

  /// Hint below the pace marker switch in the budget card menu.
  ///
  /// In en, this message translates to:
  /// **'Marks on today\'s kcal line where you should be by now and shows each meal\'s target'**
  String get diaryBudgetMenuPaceHint;

  /// Always shown under the switch Soll-Strich (pace marker) in the daily budget menu; says what the off state does: the food list shows the list instead of the bars.
  ///
  /// In en, this message translates to:
  /// **'Off: the food list shows the list instead of the bars.'**
  String get diaryBudgetMenuPaceOffNote;

  /// Switch in the budget card menu, shown while the pace marker is on: a notification comes at the start of each part of the day when kcal are free.
  ///
  /// In en, this message translates to:
  /// **'Notify on free kcal'**
  String get diaryBudgetMenuPaceNotice;

  /// Hint below the free kcal notification switch in the budget card menu.
  ///
  /// In en, this message translates to:
  /// **'At the start of each part of the day, when you have kcal free'**
  String get diaryBudgetMenuPaceNoticeHint;

  /// Hint below the free kcal notification switch while the system blocks the app's notifications or their channel.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in the system settings'**
  String get diaryBudgetMenuPaceNoticeBlocked;

  /// Debug-build-only button in the budget card menu that shows the free kcal notification a few seconds later.
  ///
  /// In en, this message translates to:
  /// **'Test notification in 5 s (debug)'**
  String get diaryBudgetMenuPaceNoticeDebug;

  /// Word after the number of steps of the day on the diary's steps card, e.g. 8,432 steps.
  ///
  /// In en, this message translates to:
  /// **'steps'**
  String get diaryStepsLabel;

  /// Shown in place of the number of steps when Health could not be read.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get diaryStepsUnknown;

  /// Screen reader label of the diary's steps card when Health could not be read.
  ///
  /// In en, this message translates to:
  /// **'Steps could not be read'**
  String get diaryStepsLoadFailed;

  /// Screen reader label of the diary's steps card.
  ///
  /// In en, this message translates to:
  /// **'{steps, plural, =1{1 step} other{{steps} steps}}'**
  String diaryStepsSemantics(int steps);

  /// The steps of the day on the diary's steps card, e.g. 8,432 steps. count is the formatted number, which the card shows larger; steps picks the plural.
  ///
  /// In en, this message translates to:
  /// **'{count} {steps, plural, =1{step} other{steps}}'**
  String diaryStepsValue(String count, int steps);

  /// The steps of the day and the steps goal on the diary's steps card, e.g. 8,432 of 10,000 steps. steps is the formatted number, which the card shows larger. Keep it short; it stands beside the bars of the week, in one line at the normal text size.
  ///
  /// In en, this message translates to:
  /// **'{steps} of {goal} steps'**
  String diaryStepsOfGoal(String steps, String goal);

  /// Screen reader label of the diary's steps card with a steps goal.
  ///
  /// In en, this message translates to:
  /// **'{steps} of {goal} steps'**
  String diaryStepsGoalSemantics(int steps, int goal);

  /// Heading of the menu that a tap on the diary's steps card opens.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get diaryStepsMenuTitle;

  /// Small heading over the steps goal in the steps card menu.
  ///
  /// In en, this message translates to:
  /// **'Steps goal'**
  String get diaryStepsMenuGoal;

  /// Shown in place of the goal number, and on the chip that removes the goal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get diaryStepsMenuGoalNone;

  /// Under the big goal number in the steps card menu.
  ///
  /// In en, this message translates to:
  /// **'steps a day'**
  String get diaryStepsMenuPerDay;

  /// Tooltip of the minus button that lowers the steps goal.
  ///
  /// In en, this message translates to:
  /// **'{steps} fewer'**
  String diaryStepsMenuLess(String steps);

  /// Tooltip of the plus button that raises the steps goal.
  ///
  /// In en, this message translates to:
  /// **'{steps} more'**
  String diaryStepsMenuMore(String steps);

  /// Title of the switch in the steps card menu that takes the steps out of the diary.
  ///
  /// In en, this message translates to:
  /// **'Show in the diary'**
  String get diaryStepsMenuShow;

  /// Snackbar when saving the steps goal failed.
  ///
  /// In en, this message translates to:
  /// **'The steps goal could not be saved'**
  String get diaryStepsMenuGoalFailed;

  /// Subtitle of the switch in the steps card menu that takes the steps out of the diary.
  ///
  /// In en, this message translates to:
  /// **'Turn them on again in the settings under Health'**
  String get diaryStepsMenuShowHint;

  /// Question on the steps card after a week that met the steps goal on average. The placeholder is the number of steps a day the goal would go up by, e.g. 100.
  ///
  /// In en, this message translates to:
  /// **'In your last 7-day run you met your steps goal on average. Do you take the challenge of {steps} more steps a day?'**
  String diaryStepsRaiseText(String steps);

  /// Button that raises the steps goal.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get diaryStepsRaiseYes;

  /// Button that keeps the steps goal as it is.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get diaryStepsRaiseNo;

  /// Title of the settings switch that shows the user's steps from Health in the diary.
  ///
  /// In en, this message translates to:
  /// **'Steps in the diary'**
  String get settingsStepsTitle;

  /// Subtitle of the settings switch for steps in the diary.
  ///
  /// In en, this message translates to:
  /// **'Below the daily budget'**
  String get settingsStepsSubtitle;

  /// Snackbar when the user turned steps on but did not grant the steps permission.
  ///
  /// In en, this message translates to:
  /// **'No access to your steps. Allow it in Health and try again.'**
  String get settingsStepsDenied;

  /// Snackbar when turning steps on or off failed with an error.
  ///
  /// In en, this message translates to:
  /// **'Steps could not be changed'**
  String get settingsStepsFailed;

  /// Android notification channel of the free kcal notification.
  ///
  /// In en, this message translates to:
  /// **'Free kcal'**
  String get diaryPaceNoticeChannelName;

  /// Title of the notification at the start of a part of the day when kcal are free again. kcal is what is due by the end of that part of the day minus what was eaten today.
  ///
  /// In en, this message translates to:
  /// **'Hey, you have {kcal} kcal free again'**
  String diaryPaceNoticeTitle(int kcal);

  /// Body of the free kcal notification: the macro with the largest share of its target left.
  ///
  /// In en, this message translates to:
  /// **'Try to eat more {macro, select, protein{protein} carbs{carbs} other{fat}}.'**
  String diaryPaceNoticeMacro(String macro);

  /// Title of the data export page and its menu entry in Fortschritt.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get dataExportTitle;

  /// One-line description of the export entry in menus.
  ///
  /// In en, this message translates to:
  /// **'Share food, weight, and goals with an AI, an advisor, or yourself'**
  String get dataExportActionDescription;

  /// Settings tile that opens the data export page.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsDataExportTitle;

  /// Header above the export purposes.
  ///
  /// In en, this message translates to:
  /// **'For whom'**
  String get dataExportPurposeHeader;

  /// Export purpose: the user's own AI.
  ///
  /// In en, this message translates to:
  /// **'My AI'**
  String get dataExportPurposeAi;

  /// Line under the AI export purpose.
  ///
  /// In en, this message translates to:
  /// **'Text with a question and explained fields · .txt'**
  String get dataExportPurposeAiDescription;

  /// Export purpose: a nutrition advisor.
  ///
  /// In en, this message translates to:
  /// **'Nutrition advisor'**
  String get dataExportPurposeAdvisor;

  /// Line under the advisor export purpose.
  ///
  /// In en, this message translates to:
  /// **'Report and table · .pdf + .xlsx'**
  String get dataExportPurposeAdvisorDescription;

  /// Export purpose: the user.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get dataExportPurposeSelf;

  /// Line under the self export purpose.
  ///
  /// In en, this message translates to:
  /// **'Report with charts · .pdf'**
  String get dataExportPurposeSelfDescription;

  /// Header above the export period chips.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get dataExportRangeHeader;

  /// Export period chip: the last 7 days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get dataExportRangeSevenDays;

  /// Export period chip: the last 4 weeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get dataExportRangeFourWeeks;

  /// Export period chip: the last 3 months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get dataExportRangeThreeMonths;

  /// Export period chip that opens a date range picker.
  ///
  /// In en, this message translates to:
  /// **'Custom …'**
  String get dataExportRangeCustom;

  /// What the export holds.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} · days: {days} · entries: {entries} · weighings: {weighings}'**
  String dataExportSummary(
    String from,
    String to,
    int days,
    int entries,
    int weighings,
  );

  /// Privacy note above the share button.
  ///
  /// In en, this message translates to:
  /// **'The file is not encrypted. Whoever gets it sees your health data.'**
  String get dataExportPrivacyNote;

  /// Button that creates the export and opens the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get dataExportShare;

  /// Error when the export files could not be written or shared.
  ///
  /// In en, this message translates to:
  /// **'Could not create the export.'**
  String get dataExportShareFailed;

  /// Error when the export data could not be read.
  ///
  /// In en, this message translates to:
  /// **'Could not load the data.'**
  String get dataExportLoadFailed;

  /// Title of the exported report.
  ///
  /// In en, this message translates to:
  /// **'Nutrition report'**
  String get dataExportReportTitle;

  /// Period line of the exported report.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} · {days, plural, =1{1 day} other{{days} days}}'**
  String dataExportReportPeriod(String from, String to, int days);

  /// Question for the AI at the top of the text export.
  ///
  /// In en, this message translates to:
  /// **'I track my food with the app yamt. Below is my data for this period. Please rate my eating: what do I do well, what do I do wrong, and what should I change to reach my goal? Take training and pause days into account.'**
  String get dataExportAiPrompt;

  /// Header of the field explanations in the text export.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get dataExportFieldsHeader;

  /// Field explanations in the text export, one Markdown list item per line.
  ///
  /// In en, this message translates to:
  /// **'- kcal: kilocalories. P, C, F: protein, carbohydrates, fat in grams.\n- Goal: kcal and macro goal of the day. Training days have a higher kcal goal, rest days a lower one, so the week stays on target.\n- Pause day: a day without a goal, for example when ill or on holiday.\n- TDEE: estimated daily energy use, learned from weight and food, as in Progress. Training is already part of it; training days only move the day\'s goal.\n- Daily value: the TDEE that the smoothed food and the weight trend of the day imply, before the TDEE\'s daily cap; it swings a lot, and the TDEE follows it slowly.\n- Weight: weighing of the day; trend: smoothed weight.\n- Parts of the day: how the day\'s kcal goal splits over the meals.'**
  String get dataExportFieldsText;

  /// Header of the goals in the export.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get dataExportGoalsHeader;

  /// One goal in the export.
  ///
  /// In en, this message translates to:
  /// **'Goal {number}: {mode}, {start} – {end}, start weight {startWeight} kg, target weight {targetWeight} kg, {speed} kg per week, {kcal} kcal per day before training and rest day cycling'**
  String dataExportGoalLine(
    int number,
    String mode,
    String start,
    String end,
    String startWeight,
    String targetWeight,
    String speed,
    String kcal,
  );

  /// End of a goal that still runs.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get dataExportGoalRunning;

  /// Shown when no goal overlaps the export period.
  ///
  /// In en, this message translates to:
  /// **'No goal in this period.'**
  String get dataExportNoGoal;

  /// How the kcal goal splits over the meals; shares is a list like 'Breakfast 25 %, Lunch 35 %'.
  ///
  /// In en, this message translates to:
  /// **'Parts of the day: {shares}'**
  String dataExportMealShares(String shares);

  /// One meal share in the parts of the day list.
  ///
  /// In en, this message translates to:
  /// **'{meal} {percent} %'**
  String dataExportMealShare(String meal, int percent);

  /// Header of the overview in the export.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get dataExportOverviewHeader;

  /// Averages in the export overview.
  ///
  /// In en, this message translates to:
  /// **'Average per logged day: {kcal} kcal, protein {protein} g, carbohydrates {carbs} g, fat {fat} g. TDEE {tdee} kcal (as in Progress), average daily value {dayValue} kcal (from smoothed food and the weight trend, not smoothed further).'**
  String dataExportOverviewLine(
    String kcal,
    String protein,
    String carbs,
    String fat,
    String tdee,
    String dayValue,
  );

  /// Weight change in the export overview.
  ///
  /// In en, this message translates to:
  /// **'Weight: {first} kg → {last} kg ({change} kg)'**
  String dataExportWeightLine(String first, String last, String change);

  /// Day type counts in the export overview.
  ///
  /// In en, this message translates to:
  /// **'Days: {training} training, {normal} normal, {pause} pause'**
  String dataExportDayTypesLine(int training, int normal, int pause);

  /// Header of the day list in the export.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get dataExportDaysHeader;

  /// Head line of one day in the text export: eaten against goal.
  ///
  /// In en, this message translates to:
  /// **'{date} · {type} · {kcal} / {goal} kcal · P {protein}/{proteinGoal} g · C {carbs}/{carbsGoal} g · F {fat}/{fatGoal} g'**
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
  );

  /// Weight of a day in the text export.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight} kg, trend {trend} kg'**
  String dataExportDayWeight(String weight, String trend);

  /// TDEE of a day in the text export.
  ///
  /// In en, this message translates to:
  /// **'TDEE {tdee} kcal'**
  String dataExportDayTdee(String tdee);

  /// TDEE daily value of a day (from smoothed food and the weight trend, not smoothed further) in the export.
  ///
  /// In en, this message translates to:
  /// **'Daily value {dayValue} kcal'**
  String dataExportDayTdeeDayValue(String dayValue);

  /// A day without entries in the export.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get dataExportNoEntries;

  /// Head of one meal in the text export.
  ///
  /// In en, this message translates to:
  /// **'{meal} · {kcal} kcal'**
  String dataExportMealLine(String meal, String kcal);

  /// One eaten food in the text export.
  ///
  /// In en, this message translates to:
  /// **'{name} · {amount} · {kcal} kcal · P {protein} g · C {carbs} g · F {fat} g'**
  String dataExportFoodLine(
    String name,
    String amount,
    String kcal,
    String protein,
    String carbs,
    String fat,
  );

  /// Report tile: average kcal eaten.
  ///
  /// In en, this message translates to:
  /// **'Average eaten'**
  String get dataExportKpiEaten;

  /// Report tile: average TDEE.
  ///
  /// In en, this message translates to:
  /// **'Average TDEE'**
  String get dataExportKpiTdee;

  /// Report tile line under the average TDEE: unit, then the average TDEE daily value in kcal.
  ///
  /// In en, this message translates to:
  /// **'kcal · daily value avg {dayValue}'**
  String dataExportKpiTdeeDayValue(String dayValue);

  /// Report tile: weight change.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get dataExportKpiWeight;

  /// Report tile: number of training and pause days.
  ///
  /// In en, this message translates to:
  /// **'Training / pause'**
  String get dataExportKpiDays;

  /// Report tile line under the average eaten kcal.
  ///
  /// In en, this message translates to:
  /// **'kcal · goal {kcal}'**
  String dataExportKpiGoal(String kcal);

  /// Report chart title.
  ///
  /// In en, this message translates to:
  /// **'Food, weight, and TDEE together'**
  String get dataExportChartCombined;

  /// Report chart title.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get dataExportChartWeight;

  /// Report chart title.
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get dataExportChartTdee;

  /// Report chart title.
  ///
  /// In en, this message translates to:
  /// **'kcal eaten vs. goal'**
  String get dataExportChartKcal;

  /// Report chart title.
  ///
  /// In en, this message translates to:
  /// **'Macros on average vs. goal'**
  String get dataExportChartMacros;

  /// Report chart legend: kcal eaten.
  ///
  /// In en, this message translates to:
  /// **'eaten'**
  String get dataExportLegendEaten;

  /// Report chart legend: kcal goal.
  ///
  /// In en, this message translates to:
  /// **'goal'**
  String get dataExportLegendGoal;

  /// Report chart legend: weight.
  ///
  /// In en, this message translates to:
  /// **'weight'**
  String get dataExportLegendWeight;

  /// Report chart legend: TDEE.
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get dataExportLegendTdee;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dataExportColumnDate;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Day type'**
  String get dataExportColumnDayType;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Goal kcal'**
  String get dataExportColumnGoal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get dataExportColumnKcal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Protein g'**
  String get dataExportColumnProtein;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Protein goal g'**
  String get dataExportColumnProteinGoal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Carbs g'**
  String get dataExportColumnCarbs;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Carbs goal g'**
  String get dataExportColumnCarbsGoal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Fat g'**
  String get dataExportColumnFat;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Fat goal g'**
  String get dataExportColumnFatGoal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Weight kg'**
  String get dataExportColumnWeight;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Trend kg'**
  String get dataExportColumnTrend;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'TDEE kcal'**
  String get dataExportColumnTdee;

  /// Table column: TDEE from the day's smoothed food and the weight trend, not smoothed further.
  ///
  /// In en, this message translates to:
  /// **'TDEE daily value kcal'**
  String get dataExportColumnTdeeDayValue;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get dataExportColumnMeal;

  /// Table column: the meal's share of the day's kcal goal.
  ///
  /// In en, this message translates to:
  /// **'Part of the day kcal'**
  String get dataExportColumnMealGoal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get dataExportColumnFood;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get dataExportColumnBrand;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get dataExportColumnAmount;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get dataExportColumnUnit;

  /// Table column: goal number.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get dataExportColumnNumber;

  /// Table column: goal mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get dataExportColumnMode;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get dataExportColumnStart;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get dataExportColumnEnd;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Start weight kg'**
  String get dataExportColumnStartWeight;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Target weight kg'**
  String get dataExportColumnTargetWeight;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'kg per week'**
  String get dataExportColumnSpeed;

  /// Table column: daily kcal goal before cycling.
  ///
  /// In en, this message translates to:
  /// **'Base kcal'**
  String get dataExportColumnBaseKcal;

  /// Table column: meal share in percent.
  ///
  /// In en, this message translates to:
  /// **'Share %'**
  String get dataExportColumnShare;

  /// Spreadsheet sheet name.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get dataExportSheetDays;

  /// Spreadsheet sheet name.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get dataExportSheetMeals;

  /// Spreadsheet sheet name.
  ///
  /// In en, this message translates to:
  /// **'Foods'**
  String get dataExportSheetFoods;

  /// Spreadsheet sheet name.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get dataExportSheetGoals;

  /// Footer of the exported report.
  ///
  /// In en, this message translates to:
  /// **'Made with yamt'**
  String get dataExportFooter;

  /// A macro in the report: eaten average against goal in grams.
  ///
  /// In en, this message translates to:
  /// **'{name} {value} / {goal} g'**
  String dataExportMacroBar(String name, String value, String goal);

  /// Report tile line under the weight change.
  ///
  /// In en, this message translates to:
  /// **'{first} → {last} kg'**
  String dataExportKpiWeightRange(String first, String last);

  /// Button that copies the AI export text to the clipboard, for AI apps that take no files.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get dataExportCopy;

  /// Snack bar after the AI export text was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into your AI chat.'**
  String get dataExportCopied;

  /// Button that creates the report and saves it on the device, for the purpose For me.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dataExportSave;

  /// Snack bar after the report was saved on the device.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get dataExportSaved;

  /// Export period chip: every day from the start of the first goal to today.
  ///
  /// In en, this message translates to:
  /// **'All data'**
  String get dataExportRangeAll;

  /// Export period chip that opens a menu to pick one or more goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get dataExportRangeGoals;

  /// Export period chip label when goals first to last are picked.
  ///
  /// In en, this message translates to:
  /// **'Goals {first}–{last}'**
  String dataExportRangeGoalSpan(int first, int last);

  /// Food name in the export whose nutrition is not known yet, so its 0 kcal are not eaten food.
  ///
  /// In en, this message translates to:
  /// **'{name} · nutrition still open'**
  String dataExportFoodPending(String name);

  /// Food name in the export whose kcal and macros are the AI's rough estimate of a recipe, not counted values.
  ///
  /// In en, this message translates to:
  /// **'{name} · estimated nutrition'**
  String dataExportFoodEstimated(String name);

  /// Separator between items of a list in the export, for example the parts of the day.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get dataExportListSeparator;

  /// Separator between the facts of a day in the PDF day table: day type, weight, TDEE.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get dataExportPartsSeparator;

  /// A weight in the export.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String dataExportWeightValue(String weight);

  /// An eaten value and its goal in the PDF day table.
  ///
  /// In en, this message translates to:
  /// **'{value} / {goal}'**
  String dataExportValueOfGoal(String value, String goal);

  /// Number of training days and pause days in the PDF key numbers.
  ///
  /// In en, this message translates to:
  /// **'{training} / {pause}'**
  String dataExportTrainingPauseCount(int training, int pause);

  /// Unit under the average TDEE in the PDF key numbers.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get dataExportKcalUnit;

  /// Third step of cooking: the pot question.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get cookStepCooking;

  /// Portion count of the recipe being cooked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion} other{{count} portions}}'**
  String cookPortionsLabel(int count);

  /// Tooltip of the minus button of a counter.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get cookFewer;

  /// Tooltip of the plus button of a counter.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get cookMore;

  /// Section title of the ingredient lines of a recipe.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get cookIngredients;

  /// Button that picks stock items for a line.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get cookAssign;

  /// Title of the portioning step.
  ///
  /// In en, this message translates to:
  /// **'Done cooking'**
  String get cookPortionTitle;

  /// Label of the field with the name of the cooked meal.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cookMealName;

  /// The food weight: full pot minus the empty pot.
  ///
  /// In en, this message translates to:
  /// **'Food: {grams} g'**
  String cookNetWeight(int grams);

  /// Error when the full pot weighs no more than the empty one.
  ///
  /// In en, this message translates to:
  /// **'Heavier than the empty pot ({grams} g)'**
  String cookWeightTooLow(int grams);

  /// Toggle: the meal is counted in portions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get cookCountPortions;

  /// Toggle: the meal is counted in pieces, such as wraps.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get cookCountPieces;

  /// Main button that puts the cooked meal into the stock and takes its ingredients.
  ///
  /// In en, this message translates to:
  /// **'Put into the stock'**
  String get cookToStock;

  /// Button that assigns the picked items to the line.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cookPickerApply;

  /// Confirmation line under the ingredient card after a new pack went into the stock: pack size, what the recipe takes and what stays.
  ///
  /// In en, this message translates to:
  /// **'{pack} added. We use {need} of it, {rest} is left.'**
  String kochmodusEnteredPack(String pack, String need, String rest);

  /// Confirmation line when the recipe takes the whole new pack.
  ///
  /// In en, this message translates to:
  /// **'{pack} added. We use all of it.'**
  String kochmodusEnteredPackAll(String pack);

  /// Confirmation line for a food whose values the app estimated ('Egal, irgendeins').
  ///
  /// In en, this message translates to:
  /// **'Values estimated. We use {need}.'**
  String kochmodusEnteredEstimated(String need);

  /// Confirmation line when the app took a food from the stock without asking.
  ///
  /// In en, this message translates to:
  /// **'From your stock. {amount} there.'**
  String kochmodusEnteredFromStock(String amount);

  /// Text button of the confirmation line; opens the amount page or puts the line back on the card.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kochmodusEnteredChange;

  /// Fat of a portion in grams, with its label, in the fixed fat colour. grams is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{grams} g fat'**
  String macroFatGrams(String grams);

  /// Carbohydrates of a portion in grams, with the short label, in the fixed carbs colour. grams is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{grams} g carbs'**
  String macroCarbsGrams(String grams);

  /// Like macroCarbsGrams with the word written out, where the line has room for it. grams is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{grams} g carbs'**
  String macroCarbsGramsLong(String grams);

  /// Protein of a portion in grams, with its label, in the fixed protein colour. grams is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{grams} g protein'**
  String macroProteinGrams(String grams);

  /// What a screen reader says for the macros of a food or meal, wherever fat, carbohydrates and protein stand beside the kcal.
  ///
  /// In en, this message translates to:
  /// **'Fat {fat} grams, carbohydrates {carbs} grams, protein {protein} grams'**
  String macroGramsSemanticLabel(int fat, int carbs, int protein);

  /// Short label for carbohydrates in the one-line macro display, between P for protein and F for fat.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get macroGramsCarbsShort;

  /// State of a line answered "Nicht wiegen": it counts with its estimated value, no weight.
  ///
  /// In en, this message translates to:
  /// **'not weighed'**
  String get recipeLineNotCounted;

  /// Right side of a row in the food picker of a cooking line when nothing of that food is left for the line because other lines take it.
  ///
  /// In en, this message translates to:
  /// **'planned'**
  String get kochmodusPickerHeld;

  /// Right side of a row in the food picker of a cooking line when another cooking, named here, takes all of that food.
  ///
  /// In en, this message translates to:
  /// **'planned for {name}'**
  String kochmodusPickerHeldFor(String name);

  /// Shown under the button that lets the app pick typical values for a recipe line, while the lookup runs. The values come from a list of plain foods or, for foods not in it, from the AI.
  ///
  /// In en, this message translates to:
  /// **'Looking up typical values …'**
  String get recipeFoodGuessWorking;

  /// Shown in the recipe idea sheet when no recipe idea came back, above the button to try again.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t put a recipe together just now.'**
  String get aiChefIdeaFailed;

  /// Second line under a food the cook just entered for a recipe line when the line cannot take an amount from it yet, beside the button that opens the amount page.
  ///
  /// In en, this message translates to:
  /// **'Added. We still need the amount.'**
  String get kochmodusEnteredNothing;

  /// Head of the table of values per ingredient: the portions its numbers are for.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{For 1 portion} other{For {count} portions}}'**
  String recipeLineNutritionPortions(int count);

  /// Weight of a line that is estimated (from a piece size or a spoon), with its unit, such as "≈ 20 ml estimated": the weight part of a cooking list subline.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} estimated'**
  String kochmodusWeightEstimated(String amount);

  /// Header of the value column of the food-label nutrition table of a recipe whose values are an estimate for one portion.
  ///
  /// In en, this message translates to:
  /// **'1 portion · estimated'**
  String get recipeNutritionPortionEstimated;

  /// Header of the value column of the nutrition table for a version whose values are those of its last cooking; date is formatted in code.
  ///
  /// In en, this message translates to:
  /// **'1 portion · last cooked on {date}'**
  String recipeNutritionPortionCooked(String date);

  /// Header of the value column of the nutrition table while a cooking runs.
  ///
  /// In en, this message translates to:
  /// **'1 portion · this cooking'**
  String get recipeNutritionPortionCooking;

  /// Shown in place of the values line on the recipe page while a just saved version's nutrition is still being estimated.
  ///
  /// In en, this message translates to:
  /// **'Nutrition is being estimated …'**
  String get recipeNutritionEstimating;

  /// Shown in place of the values line on the recipe page when the nutrition estimate failed or is not there yet.
  ///
  /// In en, this message translates to:
  /// **'We could not estimate the nutrition yet.'**
  String get recipeNutritionFailed;

  /// Main button on the page after cooking while a pot is not weighed yet; it opens the weighing of the first pot that waits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weigh the pot} other{Weigh the pots}}'**
  String kochmodusWeighPotsAction(int count);

  /// Main button of the sheet that adds a pot or pan; short so it stays on one line.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get kitchenUtensilAddShort;

  /// Title of the question after the cook picked a food from the stock that holds more than the recipe line needs.
  ///
  /// In en, this message translates to:
  /// **'How much do you take?'**
  String get kochmodusTakeAskTitle;

  /// Answer to 'How much do you take?': the amount the recipe line asks for.
  ///
  /// In en, this message translates to:
  /// **'{amount} · as in the recipe'**
  String kochmodusTakeAskRecipe(String amount);

  /// Answer "all of it" on the sheet "Wie viel nimmst du?": the amount comes first.
  ///
  /// In en, this message translates to:
  /// **'{amount} · all of it'**
  String kochmodusTakeAskAmountAll(String amount);

  /// Picked food on the sheet "Wie viel nimmst du?": the amount comes first, then the food and "da".
  ///
  /// In en, this message translates to:
  /// **'{amount} {food} here'**
  String kochmodusTakeAskAmountFood(String amount, String food);

  /// Answer to 'How much do you take?': opens the amount sheet.
  ///
  /// In en, this message translates to:
  /// **'Another amount'**
  String get kochmodusTakeAskOther;

  /// Answer to 'How much do you take?': the cook weighs the amount later while cooking instead of now.
  ///
  /// In en, this message translates to:
  /// **'Weigh while cooking'**
  String get kochmodusTakeAskLater;

  /// Confirmation under the card after the cook picked a food from the stock: how much the line takes of what the food holds.
  ///
  /// In en, this message translates to:
  /// **'From your stock. We take {take} of {there}.'**
  String kochmodusEnteredFromStockTake(String take, String there);

  /// Confirmation under the card after the cook picked a food kept by weight for a line in pieces or without an amount: the weight is asked while cooking.
  ///
  /// In en, this message translates to:
  /// **'From your stock. {amount} there. You weigh it while cooking.'**
  String kochmodusEnteredFromStockWeigh(String amount);

  /// Title above the stock foods whose name resembles the recipe line, in the picker where the cook chooses the food.
  ///
  /// In en, this message translates to:
  /// **'Might fit'**
  String get kochmodusPickerSuggested;

  /// Heading of the typical values of a Vorrat food with a plain food on the pick sheet, shown above its macros.
  ///
  /// In en, this message translates to:
  /// **'typical values'**
  String get kochmodusPickerTypical;

  /// Sort choice of "Alles im Vorrat": the food that came into the Vorrat last first.
  ///
  /// In en, this message translates to:
  /// **'Newly added'**
  String get kochmodusPickerNewest;

  /// Sort choice of "Alles im Vorrat": by the name, as the Vorrat page sorts A–Z.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get kochmodusPickerSortAZ;

  /// Line on the pick sheet naming the recipe line the pick is for; the amount comes first.
  ///
  /// In en, this message translates to:
  /// **'For {amount} {name}'**
  String kochmodusPickerFor(String amount, String name);

  /// Message on the pick sheet when the chosen Vorrat item was deleted meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer in the Vorrat.'**
  String get kochmodusPickerItemGone;

  /// Message when the line of the running cooking was removed by another device.
  ///
  /// In en, this message translates to:
  /// **'This ingredient is no longer in this cooking.'**
  String get kochmodusLineGone;

  /// Title above the other stock foods in the picker where the cook chooses the food.
  ///
  /// In en, this message translates to:
  /// **'Everything in stock'**
  String get kochmodusPickerAll;

  /// Header of the value column of the food label under 'Alles bereit' while the weight of at least one ingredient is only estimated.
  ///
  /// In en, this message translates to:
  /// **'Portion · estimated'**
  String get kochmodusNutritionPortionEstimated;

  /// Warning on the card of an assigned ingredient whose weight is not known and must be weighed while cooking before the meal can go into the stock.
  ///
  /// In en, this message translates to:
  /// **'No weight yet: weigh it while cooking'**
  String get kochmodusCardWeighWhileCooking;

  /// Title above the ingredients added while cooking, in the guide, once none of them is open any more.
  ///
  /// In en, this message translates to:
  /// **'Just added'**
  String get kochmodusGuideAddedSettled;

  /// Reason on the page after cooking why the meal cannot go into the stock when the cook counts pieces without a pot and no line takes a food.
  ///
  /// In en, this message translates to:
  /// **'No ingredient from your stock yet'**
  String get kochmodusBlockNoFood;

  /// Note in the sheet that lists the estimated ingredients when at least one of them has no weight at all and blocks finishing.
  ///
  /// In en, this message translates to:
  /// **'Lines without a weight must be weighed. For the others weighing is optional.'**
  String get kochmodusEstimatesMustWeigh;

  /// Confirmation under the card after a new food went into the stock for a line whose weight is asked while cooking.
  ///
  /// In en, this message translates to:
  /// **'{pack} entered. You weigh it while cooking.'**
  String kochmodusEnteredPackWeigh(String pack);

  /// Label of the pot weight field on the page after cooking when the meal is served in pieces, so the pot's weight is not needed.
  ///
  /// In en, this message translates to:
  /// **'{pot} with food (g) · optional'**
  String kochmodusPotGrossOptional(String pot);

  /// Note under 'Noch zu wiegen' in the sheet 'Ansehen' on the page after cooking, when every listed ingredient lacks a weight.
  ///
  /// In en, this message translates to:
  /// **'You still need to weigh these ingredients.'**
  String get kochmodusToWeighNote;

  /// Shown in the place of a recipe idea's picture while the picture is being made.
  ///
  /// In en, this message translates to:
  /// **'Generating the picture …'**
  String get recipeIdeaPictureComing;

  /// Feedback line above the voice buttons: what the cook typed with "Schreiben".
  ///
  /// In en, this message translates to:
  /// **'Typed: {text}'**
  String kochmodusVoiceTyped(String text);

  /// Under the count of a cooked meal on the Portion step: how much food goes into each container or portion, from the weighed pot.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, other{Per portion}}: {grams} g'**
  String kochmodusMealPerCount(String kind, int grams);

  /// Under the count of a meal cooked without a pot: roughly how much food goes into each container or portion, from the weights of its ingredients.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, other{Per portion}}: ≈ {grams} g'**
  String kochmodusMealPerCountEstimated(String kind, int grams);

  /// Android notification channel name of the silent notification that counts down a running cooking timer.
  ///
  /// In en, this message translates to:
  /// **'Running cooking timers'**
  String get kochmodusTimerCountdownChannelName;

  /// Recipe page header: energy of one portion from the Vorrat foods the cook planned for every ingredient; real values, not an estimate.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per portion'**
  String recipePlannedKcal(int kcal);

  /// Title of the silent notification that counts down a running cooking timer; label is the timer's name, e.g. 'Schritt 3'.
  ///
  /// In en, this message translates to:
  /// **'{label} is running'**
  String kochmodusTimerCountdownTitle(String label);

  /// An amount in grams in the cooking flow, such as "150 g".
  ///
  /// In en, this message translates to:
  /// **'{amount} g'**
  String cookAmountGrams(String amount);

  /// An amount in milliliters in the cooking flow.
  ///
  /// In en, this message translates to:
  /// **'{amount} ml'**
  String cookAmountMilliliters(String amount);

  /// A count of pieces in the cooking flow, such as "2 pcs".
  ///
  /// In en, this message translates to:
  /// **'{amount} pcs'**
  String cookAmountPieces(String amount);

  /// An amount followed by its food in the cooking flow, such as "150 g Barilla" or "1 mittlere Zwiebel".
  ///
  /// In en, this message translates to:
  /// **'{amount} {food}'**
  String cookAmountOf(String amount, String food);

  /// Cooking mode amount sheet: small uppercase kicker above the line name
  ///
  /// In en, this message translates to:
  /// **'Amount for this cooking'**
  String get kochmodusAmountKicker;

  /// Cooking mode amount sheet: the recipe's amount for its portions, e.g. 'Rezept: 200 g für 2'
  ///
  /// In en, this message translates to:
  /// **'Recipe: {amount} for {portions}'**
  String kochmodusAmountRecipe(String amount, int portions);

  /// Cooking mode amount sheet: note under the amount stepper
  ///
  /// In en, this message translates to:
  /// **'Applies to this cooking. The recipe stays as it is.'**
  String get kochmodusAmountNote;

  /// Cooking mode amount sheet: preset chip for what the line's assigned Vorrat items still have free, e.g. 'Vorhandenes · 170 g'
  ///
  /// In en, this message translates to:
  /// **'Available · {amount}'**
  String kochmodusAmountPresetAvailable(String amount);

  /// Cooking mode amount sheet: preset chip for the recipe amount for these portions, e.g. 'Rezept · 250 g'
  ///
  /// In en, this message translates to:
  /// **'Recipe · {amount}'**
  String kochmodusAmountPresetRecipe(String amount);

  /// Cooking mode weigh sheet: kicker when changing an estimated weight
  ///
  /// In en, this message translates to:
  /// **'Change estimate'**
  String get kochmodusEstimateKicker;

  /// Cooking mode weigh sheet: kicker when weighing on the scale. Also the button on a cooking list line with an estimated or missing weight that opens the keypad.
  ///
  /// In en, this message translates to:
  /// **'Weigh'**
  String get kochmodusWeigh;

  /// Cooking mode weigh sheet: confirm button with the typed grams
  ///
  /// In en, this message translates to:
  /// **'Weighed: {grams} g'**
  String kochmodusWeighConfirm(int grams);

  /// Cooking mode weigh sheet: confirm button when changing an estimate
  ///
  /// In en, this message translates to:
  /// **'Use: {grams} g'**
  String kochmodusEstimateConfirm(int grams);

  /// Cooking mode: error snack bar when an action could not be saved
  ///
  /// In en, this message translates to:
  /// **'We could not save the cooking.'**
  String get kochmodusSaveFailed;

  /// Cooking mode: error snack bar when Verwerfen failed
  ///
  /// In en, this message translates to:
  /// **'We could not discard the cooking.'**
  String get kochmodusDiscardFailed;

  /// Error snack bar on the Kochmodus step 'Portion' when 'In Vorrat' fails (replaces the old cookFinishFailed there).
  ///
  /// In en, this message translates to:
  /// **'We could not put the meal into the stock. Check the lines and try again.'**
  String get kochmodusFinishFailed;

  /// Title of the question before a cooking run in cooking mode is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard this cooking?'**
  String get kochmodusDiscardQuestion;

  /// Body of the question before a cooking run is discarded. Also deletes foods that were put into the stock only for it.
  ///
  /// In en, this message translates to:
  /// **'We delete this cooking; whatever you put into the Vorrat only for it, we delete too.'**
  String get kochmodusDiscardConsequence;

  /// Cooking mode: snack bar with undo after Verwerfen
  ///
  /// In en, this message translates to:
  /// **'Cooking discarded'**
  String get kochmodusDiscarded;

  /// Cooking mode page: error view with retry
  ///
  /// In en, this message translates to:
  /// **'We could not load the cooking.'**
  String get kochmodusLoadFailed;

  /// Cooking mode page: shown when the run or recipe was finished, discarded elsewhere, or never existed
  ///
  /// In en, this message translates to:
  /// **'This cooking is gone.'**
  String get kochmodusGone;

  /// Cooking mode: button back to the cookbook on the gone view (and for the done view)
  ///
  /// In en, this message translates to:
  /// **'To the cookbook'**
  String get kochmodusBackToCookbook;

  /// Kicker above a cooking step title and above the cooking list title (shown in capitals): recipe name and portions. Shared by Töpfe, Zuweisen, Kochen and Resümee.
  ///
  /// In en, this message translates to:
  /// **'{name} · {portions, plural, =1{1 serving} other{{portions} servings}}'**
  String kochmodusRunKicker(String name, int portions);

  /// Title of the Töpfe step of the cooking page.
  ///
  /// In en, this message translates to:
  /// **'What are you cooking in?'**
  String get kochmodusPotsTitle;

  /// Tile on the pots step that adds a kitchen utensil.
  ///
  /// In en, this message translates to:
  /// **'Add a pot or pan'**
  String get kochmodusPotsAdd;

  /// Word between two rules, between the pot tiles and the 'No pot' row on Töpfe.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get kochmodusPotsOr;

  /// Title of the radio row on Töpfe for counting finished pieces instead of weighing pots.
  ///
  /// In en, this message translates to:
  /// **'No pot'**
  String get kochmodusPotsCountedTitle;

  /// Subtitle of the 'No pot' radio row on Töpfe.
  ///
  /// In en, this message translates to:
  /// **'We count the finished pieces, such as pancakes or meatballs'**
  String get kochmodusPotsCountedHint;

  /// Label of the info line on Töpfe; the result of the choice follows in bold.
  ///
  /// In en, this message translates to:
  /// **'Makes:'**
  String get kochmodusPotsResultLabel;

  /// Result on Töpfe when 'No pot' is picked.
  ///
  /// In en, this message translates to:
  /// **'finished pieces, counted'**
  String get kochmodusPotsResultCounted;

  /// Result on Töpfe with one pot picked, no containers; pot = utensil name.
  ///
  /// In en, this message translates to:
  /// **'all together in {pot}'**
  String kochmodusPotsResultTogether(String pot);

  /// Result on Töpfe with two or more pots picked, no containers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pot, separate} other{{count} pots, separate}}'**
  String kochmodusPotsResultSeparate(int count);

  /// Main button on Töpfe for free cooking; opens Kochen.
  ///
  /// In en, this message translates to:
  /// **'Next · Cook'**
  String get kochmodusPotsNextCook;

  /// Button under the pot tiles on the page What are you cooking in? that shows all pots.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get kochmodusPotsShowAll;

  /// Line above the turned-off Next button while no pot is chosen.
  ///
  /// In en, this message translates to:
  /// **'Pick a pot or “No pot”'**
  String get kochmodusPotsChooseHint;

  /// Head title of the assigning page while an ingredient is open; also the title of the answer sheet of an open line.
  ///
  /// In en, this message translates to:
  /// **'What do you have?'**
  String get kochmodusAssignTitle;

  /// Head title of the assigning page once every ingredient is settled.
  ///
  /// In en, this message translates to:
  /// **'All set'**
  String get kochmodusAssignSettledTitle;

  /// No description provided for @kochmodusAssignToBuy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One ingredient goes on the shopping list.} other{{count} ingredients go on the shopping list.}}'**
  String kochmodusAssignToBuy(int count);

  /// No description provided for @kochmodusAssignAlmostTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost everything here'**
  String get kochmodusAssignAlmostTitle;

  /// No description provided for @kochmodusAssignAll.
  ///
  /// In en, this message translates to:
  /// **'All ingredients'**
  String get kochmodusAssignAll;

  /// No description provided for @kochmodusAssignReadyText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One portion. You can start.} other{{count} portions. You can start.}}'**
  String kochmodusAssignReadyText(int count);

  /// No description provided for @kochmodusCardAsk.
  ///
  /// In en, this message translates to:
  /// **'Do you have this?'**
  String get kochmodusCardAsk;

  /// No description provided for @kochmodusCardReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kochmodusCardReady;

  /// No description provided for @kochmodusCardChangeAmount.
  ///
  /// In en, this message translates to:
  /// **'Change amount'**
  String get kochmodusCardChangeAmount;

  /// Action in the card's sheet: picks another food for the line (the field of a swap).
  ///
  /// In en, this message translates to:
  /// **'Take something else'**
  String get kochmodusCardOtherFood;

  /// Action in the card's sheet: the line becomes open again.
  ///
  /// In en, this message translates to:
  /// **'Undo choice'**
  String get kochmodusCardUnpick;

  /// Note after undoing the choice of a line.
  ///
  /// In en, this message translates to:
  /// **'The ingredient is open again'**
  String get kochmodusCardUnpicked;

  /// Second line of a row answered "Nicht wiegen": the line goes into the pot and counts with its estimated amount.
  ///
  /// In en, this message translates to:
  /// **'Goes in, we estimate the amount'**
  String get kochmodusCardNotWeighedNote;

  /// Second line of a row that is left out ('Weglassen').
  ///
  /// In en, this message translates to:
  /// **'Does not go in'**
  String get kochmodusCardIgnoredNote;

  /// Action hint in the sheet, only when the amount was changed for this cooking.
  ///
  /// In en, this message translates to:
  /// **'Going back to {amount} works here too'**
  String kochmodusCardBackToRecipe(String amount);

  /// Second line of a row whose amount was changed for this cooking; both amounts are written with their units.
  ///
  /// In en, this message translates to:
  /// **'In recipe {recipeAmount}, changed to {amount}'**
  String kochmodusRecipeAmountChanged(String recipeAmount, String amount);

  /// Title of the card on the end screen that offers to keep this cooking as an own version.
  ///
  /// In en, this message translates to:
  /// **'Keep as version?'**
  String get kochmodusKeepVersionTitle;

  /// Button on the keep card: opens the save sheet for a new own version.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get kochmodusKeepSaveAction;

  /// Button on the keep card: nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'Only this time'**
  String get kochmodusKeepOnlyThisTime;

  /// Second line of a row: the free stock of the picked food, in the unit of the line.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String kochmodusStockOf(String total);

  /// Second line of a row when the line counts pieces and the stock is kept by weight: the weight of one piece, approximately.
  ///
  /// In en, this message translates to:
  /// **'about {amount} of {total}'**
  String kochmodusStockApprox(String amount, String total);

  /// No description provided for @kochmodusRowShopping.
  ///
  /// In en, this message translates to:
  /// **'on the list'**
  String get kochmodusRowShopping;

  /// No description provided for @kochmodusRowIgnored.
  ///
  /// In en, this message translates to:
  /// **'left out'**
  String get kochmodusRowIgnored;

  /// Row state of a line answered "Nicht wiegen": it counts with its estimated value, no weight.
  ///
  /// In en, this message translates to:
  /// **'not weighed'**
  String get kochmodusRowNotCounted;

  /// No description provided for @kochmodusRowOpen.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get kochmodusRowOpen;

  /// No description provided for @kochmodusRowShort.
  ///
  /// In en, this message translates to:
  /// **'not enough'**
  String get kochmodusRowShort;

  /// No description provided for @kochmodusRowUnclear.
  ///
  /// In en, this message translates to:
  /// **'amount unclear'**
  String get kochmodusRowUnclear;

  /// Hint in the Zuweisen head after opening a paused run brought its shopping lines back to open.
  ///
  /// In en, this message translates to:
  /// **'Back from shopping: what was on the shopping list is open again.'**
  String get kochmodusAssignReopenedHint;

  /// Choice button on an open line: put it on the shopping list.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get kochmodusAssignShop;

  /// Answer on an open ingredient, and in the change sheet: leave it out of this cooking.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get kochmodusAssignIgnore;

  /// Answer on an open ingredient, and in the change sheet: it is at home; opens the Vorrat picker or the product search.
  ///
  /// In en, this message translates to:
  /// **'Have it'**
  String get kochmodusAssignHave;

  /// Sub line of an open line while the Einkaufen choice waits 1.2 s.
  ///
  /// In en, this message translates to:
  /// **'Goes on the shopping list'**
  String get kochmodusAssignPendingShopping;

  /// Button that opens a change flow: on a line of the Prüfen sheet (keypad), on a settled line in Zuweisen (assign flow again), on a weighed line of the cooking list (keypad again).
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kochmodusChange;

  /// Title of the sheet behind 'Ändern' of a settled ingredient.
  ///
  /// In en, this message translates to:
  /// **'Change ingredient'**
  String get kochmodusChangeTitle;

  /// Line under 'Hab ich' in the change sheet of an ingredient.
  ///
  /// In en, this message translates to:
  /// **'From your stock or add it new'**
  String get kochmodusChangeHaveSub;

  /// Line under 'Weglassen' in the change sheet of an ingredient.
  ///
  /// In en, this message translates to:
  /// **'We cook without this ingredient'**
  String get kochmodusChangeIgnoreSub;

  /// Button of an ingredient whose text names no amount and that has no rough weight; opens the amount sheet.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get kochmodusAssignSetAmount;

  /// Sub line of an assigned line: the first Vorrat item it takes and how many more items.
  ///
  /// In en, this message translates to:
  /// **'{name}{more, plural, =0{} other{ + {more} more}}'**
  String kochmodusAssignItems(String name, int more);

  /// Sub line of an assigned ingredient: its foods and what they have for it; amount has its unit.
  ///
  /// In en, this message translates to:
  /// **'{items} · {amount} at home'**
  String kochmodusAssignItemThere(String items, String amount);

  /// Note of an assigned line whose Vorrat items hold less than the recipe's amount; amount has its unit.
  ///
  /// In en, this message translates to:
  /// **'{amount} missing'**
  String kochmodusAmountMissing(String amount);

  /// Chip of an ingredient with too little: take what is there and put the rest on the shopping list; amount has its unit.
  ///
  /// In en, this message translates to:
  /// **'Buy {amount}'**
  String kochmodusAmountBuyRest(String amount);

  /// Chip of an ingredient with too little: pick another Vorrat item that fills the rest.
  ///
  /// In en, this message translates to:
  /// **'Second pack'**
  String get kochmodusAmountSecondPack;

  /// Chip of a line whose items hold too little: the line takes only what is there; amount has its unit.
  ///
  /// In en, this message translates to:
  /// **'Take only {amount}'**
  String kochmodusAmountTakeOnly(String amount);

  /// Calm note of a ready ingredient that takes less than the recipe says; amount has its unit.
  ///
  /// In en, this message translates to:
  /// **'Only {amount}'**
  String kochmodusReadyOnly(String amount);

  /// Calm note of a ready ingredient whose missing rest waits on the shopping list.
  ///
  /// In en, this message translates to:
  /// **'The rest goes on the shopping list'**
  String get kochmodusReadyRestOnList;

  /// Second line of the 'Alles bereit' card: the values per portion, with the portion count.
  ///
  /// In en, this message translates to:
  /// **'per portion · {count, plural, =1{1 portion} other{{count} portions}}'**
  String kochmodusReadyPerPortion(int count);

  /// Problem label of a line in Zuweisen whose item holds less than the line takes (amount with unit, such as '200 g'). Also the sub line of an ingredient on the Portion step that takes more than its stock item holds.
  ///
  /// In en, this message translates to:
  /// **'only {amount} left'**
  String kochmodusOnlyAvailable(String amount);

  /// Problem label of a line in Zuweisen whose Vorrat item is gone. Also the sub line of an ingredient on the Portion step whose stock item is no longer in the stock.
  ///
  /// In en, this message translates to:
  /// **'Entry missing'**
  String get kochmodusEntryMissing;

  /// Problem label of a line in Zuweisen whose item lacks energy or a macro. Also the sub line of an ingredient on the Portion step whose stock item lacks energy or a macro.
  ///
  /// In en, this message translates to:
  /// **'Nutrition missing'**
  String get kochmodusNutritionMissing;

  /// Label above the chips of assigned lines that still need a weight, in the guide step and on the cooking list on Kochen. A chip opens the weigh sheet.
  ///
  /// In en, this message translates to:
  /// **'Still to weigh'**
  String get kochmodusToWeigh;

  /// A line without a known weight: problem label in Zuweisen, subline on the cooking list, and the Portion step ingredient list and Prüfen sheet.
  ///
  /// In en, this message translates to:
  /// **'Weight missing'**
  String get kochmodusWeightMissing;

  /// Switch in the Zuweisen foot: cook with the guide; only when the recipe has steps.
  ///
  /// In en, this message translates to:
  /// **'With instructions'**
  String get kochmodusAssignWithGuide;

  /// Sub line of the switch 'Mit Anleitung' at the foot of the assigning page.
  ///
  /// In en, this message translates to:
  /// **'Step by step through the method'**
  String get kochmodusAssignWithGuideSub;

  /// Kochmodus assign step: confirmation after pausing for later; the stock stays reserved.
  ///
  /// In en, this message translates to:
  /// **'Paused. The stock stays reserved.'**
  String get kochmodusAssignLaterDone;

  /// Button at the top of the Vorbereiten page: does what 'Später' did.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get kochmodusTopPauseAction;

  /// Text after the pause button when no other line text is shown.
  ///
  /// In en, this message translates to:
  /// **'Paused.'**
  String get kochmodusPausedState;

  /// Main button in the Zuweisen foot: start cooking (disabled while lines are open).
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get kochmodusAssignCook;

  /// Main button at the foot of the assigning page when everything is settled and some ingredients wait for the shopping; pauses and goes back to the recipe page.
  ///
  /// In en, this message translates to:
  /// **'Shop first'**
  String get kochmodusAssignPause;

  /// Snackbar after pausing for the shopping; the page has closed.
  ///
  /// In en, this message translates to:
  /// **'It\'s on the shopping list. After shopping: Continue.'**
  String get kochmodusPausedForShopping;

  /// Action of the snack bar after pausing for the shopping; opens the shopping list.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get kochmodusShoppingListAction;

  /// Error snackbar when pausing for the shopping fails.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t put the ingredients on the shopping list.'**
  String get kochmodusPauseFailed;

  /// Error snack bar in cooking mode when a food found by search, barcode or AI for an ingredient line could not be saved to the stock (Vorrat).
  ///
  /// In en, this message translates to:
  /// **'We could not add the food to the stock.'**
  String get kochmodusFoodAddFailed;

  /// Main button at the foot of the cooking list and on the last guide step; goes on to portioning.
  ///
  /// In en, this message translates to:
  /// **'Done · Portion'**
  String get kochmodusToPortion;

  /// Automatic name of a timer started from the cooking list (timer sheet title, timer bar, notification).
  ///
  /// In en, this message translates to:
  /// **'Timer {number}'**
  String kochmodusTimerName(int number);

  /// Tooltip of the icon button on the cooking list that switches to the step-by-step guide.
  ///
  /// In en, this message translates to:
  /// **'Cook with the instructions'**
  String get kochmodusShowGuide;

  /// Button on the cooking list that opens the timer sheet; also the kicker of the timer sheet.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get kochmodusTimerAction;

  /// Count line under the title of the cooking list: lines that count (not ignored).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String kochmodusCookCount(int count);

  /// Count line on the cooking list when lines came in while cooking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}} · {added} just added'**
  String kochmodusCookCountAdded(int count, int added);

  /// Empty state of the cooking list (free cooking without lines).
  ///
  /// In en, this message translates to:
  /// **'Nothing in the pot yet'**
  String get kochmodusCookEmptyTitle;

  /// Hint under the empty state of the cooking list.
  ///
  /// In en, this message translates to:
  /// **'Just say what goes in: “200 g rice”.'**
  String get kochmodusCookEmptyHint;

  /// Subline of a line added while cooking that is not assigned yet.
  ///
  /// In en, this message translates to:
  /// **'New · sorted out when portioning'**
  String get kochmodusCookNewOpen;

  /// Weight part of a line's subline on the cooking list when the cook weighed it.
  ///
  /// In en, this message translates to:
  /// **'{grams} g weighed'**
  String kochmodusWeightWeighed(int grams);

  /// Subline of a line on the cooking list: Vorrat item name and its weight text.
  ///
  /// In en, this message translates to:
  /// **'{food} · {weight}'**
  String kochmodusCookLineSub(String food, String weight);

  /// First row of the ingredients view of a cooking step; opens the typing sheet to add an ingredient.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get kochmodusAddLine;

  /// State under an ingredient tile whose weight is still an estimate.
  ///
  /// In en, this message translates to:
  /// **'weigh'**
  String get kochmodusTileWeighState;

  /// State under an ingredient tile when a said amount replaced the recipe amount.
  ///
  /// In en, this message translates to:
  /// **'instead of {amount}'**
  String kochmodusTileReplacedState(String amount);

  /// Estimated weight shown on an ingredient tile, e.g. 80 g.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}'**
  String kochmodusTileEstimate(String amount);

  /// Tooltip of the remove button of a line added while cooking (list row and guide chip).
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get kochmodusRemoveLine;

  /// Label of the options menu button on an ingredient line in Mise en place and on the steps.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get kochmodusLineOptions;

  /// Line under an ingredient in the options sheet: the amount the recipe asks for. amount is formatted with its unit.
  ///
  /// In en, this message translates to:
  /// **'In the recipe {amount}'**
  String kochmodusLineInRecipe(String amount);

  /// Note under the Menge ändern option: the amount can be weighed or typed in.
  ///
  /// In en, this message translates to:
  /// **'Weigh it or type it in'**
  String get kochmodusLineChangeAmountNote;

  /// Note under the Nicht wiegen option: the ingredient is not weighed; we estimate its weight.
  ///
  /// In en, this message translates to:
  /// **'We estimate the weight'**
  String get kochmodusLineNotWeighNote;

  /// Button in the menu of an ingredient that was not weighed: starts weighing it again.
  ///
  /// In en, this message translates to:
  /// **'Weigh after all'**
  String get kochmodusLineWeighAgain;

  /// Note under the Doch wiegen option: the ingredient returns to its state before Nicht wiegen.
  ///
  /// In en, this message translates to:
  /// **'Back to how it was'**
  String get kochmodusLineWeighAgainNote;

  /// Note under the Weglassen option: the ingredient is left out of this cooking.
  ///
  /// In en, this message translates to:
  /// **'Doesn’t go in'**
  String get kochmodusLineLeaveOutNote;

  /// Note under the Doch dazugeben option: the left-out ingredient goes back into the cooking.
  ///
  /// In en, this message translates to:
  /// **'Goes back in'**
  String get kochmodusLineAddBackNote;

  /// Screen reader label of an ingredient line that is ready. line is the ingredient line text.
  ///
  /// In en, this message translates to:
  /// **'{line}, ready'**
  String kochmodusLineReadySemantics(String line);

  /// Screen reader label of an ingredient line that is not ready yet. line is the ingredient line text.
  ///
  /// In en, this message translates to:
  /// **'{line}, not ready'**
  String kochmodusLineNotReadySemantics(String line);

  /// Screen reader label of the options menu button of an ingredient line. line is the ingredient line text.
  ///
  /// In en, this message translates to:
  /// **'{line}, options'**
  String kochmodusLineOptionsSemantics(String line);

  /// SnackBar after a line is removed on the Portion step; it offers Rückgängig to bring the line back.
  ///
  /// In en, this message translates to:
  /// **'{line} removed'**
  String kochmodusLineRemoved(String line);

  /// Automatic name of a timer started in the guide (time button or voice).
  ///
  /// In en, this message translates to:
  /// **'Step {step}'**
  String kochmodusGuideTimerLabel(int step);

  /// Kochmodus guide step: label of a timer chip with the step number and the timer number.
  ///
  /// In en, this message translates to:
  /// **'Step {step} · {number}'**
  String kochmodusGuideTimerLabelNumbered(int step, int number);

  /// Uppercase kicker at the top of a guide page.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String kochmodusGuideProgress(int step, int count);

  /// Header of the chips of lines added while cooking, on a guide page.
  ///
  /// In en, this message translates to:
  /// **'Just added · sorted out when portioning'**
  String get kochmodusGuideAdded;

  /// Button at the foot of the guide: previous step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get kochmodusGuideBack;

  /// Main button at the foot of the guide: next step.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get kochmodusGuideNext;

  /// Note on a guide page when the cooked portions differ from the recipe's: the amounts in the step text belong to the recipe's servings.
  ///
  /// In en, this message translates to:
  /// **'{portions, plural, =1{Amounts in the text are for 1 serving.} other{Amounts in the text are for {portions} servings.}}'**
  String kochmodusGuidePortions(int portions);

  /// Note on a guide page when the cooked portions differ from the recipe's: the amounts of the ingredients are shown on the tiles below the step.
  ///
  /// In en, this message translates to:
  /// **'Your amounts are on the tiles.'**
  String get kochmodusGuideTilesHaveAmounts;

  /// Rest time of a running timer; seconds come zero-padded to two digits.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String kochmodusTimerLeft(int minutes, String seconds);

  /// Button in the timer bar that lets a timer ring a minute later.
  ///
  /// In en, this message translates to:
  /// **'+1 min'**
  String get kochmodusTimerExtend;

  /// Button in the timer bar that stops a timer.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get kochmodusTimerStop;

  /// A timer duration on a button of the timer sheet or a guide time button.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String kochmodusTimerMinutes(int minutes);

  /// Timer duration that is not whole minutes, on the timer sheet buttons and the guide step's timer button, e.g. '1 min 30 s'.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String kochmodusTimerMinutesSeconds(int minutes, int seconds);

  /// A timer duration below one minute on a button.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String kochmodusTimerSeconds(int seconds);

  /// Guide time button for a span such as 8–10 minutes.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} min'**
  String kochmodusTimerMinuteRange(int from, int to);

  /// Hint under the duration buttons of the timer sheet.
  ///
  /// In en, this message translates to:
  /// **'One tap starts it.'**
  String get kochmodusTimerSheetHint;

  /// Button in the timer sheet that opens the number pad to type a duration in minutes.
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get kochmodusTimerOtherTime;

  /// Title of the sheet that opens from Schreiben while cooking, to type new lines.
  ///
  /// In en, this message translates to:
  /// **'What goes in?'**
  String get kochmodusTypeTitle;

  /// Feedback line above the voice buttons: what speech recognition (or typing) understood.
  ///
  /// In en, this message translates to:
  /// **'Heard: {text}'**
  String kochmodusVoiceHeard(String text);

  /// Button at the foot of Kochen that starts voice input.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get kochmodusVoiceSpeak;

  /// Hint under the voice buttons on the cooking list.
  ///
  /// In en, this message translates to:
  /// **'“200 g rice” · “no” takes the last line back'**
  String get kochmodusVoiceHintList;

  /// Default meal name on the Kochmodus Portion step for a recipe cooked in two pots or more: recipe name and pot name.
  ///
  /// In en, this message translates to:
  /// **'{recipe} · {pot}'**
  String kochmodusMealNameInPot(String recipe, String pot);

  /// Default meal name for free cooking from the foods of the first two lines (Portion step name field).
  ///
  /// In en, this message translates to:
  /// **'{first} with {second}'**
  String kochmodusMealNameWith(String first, String second);

  /// Default meal name for free cooking without lines (Portion step name field).
  ///
  /// In en, this message translates to:
  /// **'Cooked freely'**
  String get kochmodusMealNameFree;

  /// Name of a chosen pot without its own name, by its place; Portion step weight field, pot chip and weigh sheet title.
  ///
  /// In en, this message translates to:
  /// **'Pot {number}'**
  String kochmodusPotNumbered(int number);

  /// Label of the mandatory pot weight field on the Portion step (pot with food on the scale).
  ///
  /// In en, this message translates to:
  /// **'{pot} with food (g) · required'**
  String kochmodusPotGross(String pot);

  /// Value of the empty pot weight field on the Portion step before weighing.
  ///
  /// In en, this message translates to:
  /// **'Tap to weigh'**
  String get kochmodusPotWeighHint;

  /// Sub line of the weigh keypad sheet when weighing a pot on the Portion step; grams = empty weight of the pot.
  ///
  /// In en, this message translates to:
  /// **'Empty {grams} g · put the pot with the food on the scale'**
  String kochmodusPotWeighSub(int grams);

  /// Question beside the count of a cooked meal.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, piece{How many pieces are there?} other{How many portions are there?}}'**
  String kochmodusMealCountQuestion(String kind);

  /// Header of the ingredient list on the Portion step with two pots or more; tapping a line's pot chip moves it to the next pot.
  ///
  /// In en, this message translates to:
  /// **'Ingredients · tap a pot to switch'**
  String get kochmodusPortionLinesSwitch;

  /// Title of the box on the Portion step with lines added while cooking that are not assigned yet (button Übernehmen below).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new line} other{{count} new lines}}'**
  String kochmodusNewLines(int count);

  /// Sub line of an ingredient on the Portion step that is not assigned from the stock yet.
  ///
  /// In en, this message translates to:
  /// **'not assigned yet'**
  String get kochmodusLineNotAssigned;

  /// Button next to the estimated-lines hint at the foot of the Portion step; opens the list of estimated lines.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get kochmodusReview;

  /// How many ingredients carry only an estimated weight or none: foot of the done-cooking step and title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{We estimated the weight of one ingredient} other{We estimated the weight of {count} ingredients}}'**
  String kochmodusEstimatedIngredients(int count);

  /// Note below the title of the Prüfen sheet (estimated lines).
  ///
  /// In en, this message translates to:
  /// **'Weighing is optional. The nutrition uses what is taken from the stock.'**
  String get kochmodusEstimatesNote;

  /// Sub line of an estimated line in the Prüfen sheet: "not weighed", then the estimated weight with "≈". {amount} is the finished weight text with its unit. The "≈", the amount and its unit never break apart; only the "·" may break.
  ///
  /// In en, this message translates to:
  /// **'not weighed · ≈ {amount}'**
  String kochmodusEstimateRow(String amount);

  /// Sub line of the weigh keypad when changing an estimate from the Prüfen sheet.
  ///
  /// In en, this message translates to:
  /// **'Already cooked · only roughly'**
  String get kochmodusEstimateSub;

  /// Main button that closes the Prüfen sheet.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get kochmodusEstimatesDone;

  /// Subtitle of the switch Ins Kochbuch on the Portion step of free cooking.
  ///
  /// In en, this message translates to:
  /// **'keep as a recipe'**
  String get kochmodusToCookbookNote;

  /// Disabled In Vorrat button on the Portion step: a line takes more than its stock item holds.
  ///
  /// In en, this message translates to:
  /// **'{line}: only {amount} left'**
  String kochmodusBlockShort(String line, String amount);

  /// Disabled In Vorrat button: a stock item of the line is gone.
  ///
  /// In en, this message translates to:
  /// **'{line}: entry missing'**
  String kochmodusBlockEntryMissing(String line);

  /// Disabled In Vorrat button: a stock item of the line lacks energy or a macro.
  ///
  /// In en, this message translates to:
  /// **'{line}: nutrition missing'**
  String kochmodusBlockNutritionMissing(String line);

  /// Disabled In Vorrat button: pots without a weight above their empty weight.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weigh the pot first} other{Weigh the pots first}}'**
  String kochmodusBlockWeighPots(int count);

  /// Disabled In Vorrat button: a pot or the counted meal holds no line that takes something from the stock.
  ///
  /// In en, this message translates to:
  /// **'Pot without ingredients'**
  String get kochmodusBlockPotEmpty;

  /// Cooking mode, button on Portion: a line names an amount but takes nothing from the Vorrat, so it must be weighed or removed first
  ///
  /// In en, this message translates to:
  /// **'{line}: weigh or remove it first'**
  String kochmodusBlockWithoutTake(String line);

  /// Disabled In Vorrat button on the Portion step: a line without a weight that is not a g or ml item, so it takes nothing; the user must pick another food or remove the line.
  ///
  /// In en, this message translates to:
  /// **'{line}: pick another food or remove it first'**
  String kochmodusBlockOtherFood(String line);

  /// Disabled In Vorrat button on the Portion step with several pots: the named pot holds no line that takes something from the stock.
  ///
  /// In en, this message translates to:
  /// **'{pot}: no ingredients'**
  String kochmodusBlockPotEmptyNamed(String pot);

  /// Cooking mode, line on Portion: it was weighed but its item cannot give the amount, so nothing is taken
  ///
  /// In en, this message translates to:
  /// **'We can\'t tell how much of it goes into the pot.'**
  String get kochmodusTakesNothing;

  /// No description provided for @kochmodusTakeOther.
  ///
  /// In en, this message translates to:
  /// **'Take something else'**
  String get kochmodusTakeOther;

  /// No description provided for @kochmodusUncounted.
  ///
  /// In en, this message translates to:
  /// **'{food} doesn\'t count yet: its weight is missing'**
  String kochmodusUncounted(String food);

  /// Disabled In Vorrat button: lines are neither assigned nor ignored yet.
  ///
  /// In en, this message translates to:
  /// **'Settle the new lines first'**
  String get kochmodusBlockLinesOpen;

  /// Header of the eaten column of the nutrition table on the Portion step without a pot weight; kind is piece, can or portion.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, piece{Piece} other{Portion}}'**
  String kochmodusNutritionPer(String kind);

  /// Header of the eaten column of the nutrition table on the Portion step with the weight of one portion, can or piece.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, piece{Piece} other{Portion}} · {grams} g'**
  String kochmodusNutritionPerWeight(String kind, int grams);

  /// What a cooked meal put into the stock, in portions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One portion of {name} is in the stock now.} other{{count} portions of {name} are in the stock now.}}'**
  String kochmodusDonePortions(int count, String name);

  /// What a cooked meal put into the stock, in pieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One piece of {name} is in the stock now.} other{{count} pieces of {name} are in the stock now.}}'**
  String kochmodusDonePieces(int count, String name);

  /// Main button after cooking: opens the cooked meal's page in the stock.
  ///
  /// In en, this message translates to:
  /// **'Eat now'**
  String get kochmodusDoneEat;

  /// Fertig view summary part when free cooking also became a Kochbuch recipe.
  ///
  /// In en, this message translates to:
  /// **'The recipe is in the cookbook now too.'**
  String get kochmodusDoneInCookbook;

  /// Kochmodus timer sheet: hint shown when exact alarms are not allowed; the timer may ring a few minutes late.
  ///
  /// In en, this message translates to:
  /// **'Without permission for exact alarms, the timer may ring a few minutes late.'**
  String get kochmodusTimerInexactHint;

  /// Kochmodus timer sheet: button next to the hint about exact alarms (asks for the permission) or about notifications that are off (opens the notification settings).
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get kochmodusTimerAllowExact;

  /// Hint on the Kochmodus timer sheet when this device was asked for the notification permission and notifications are off or the cook timer channel is muted; shown next to the button 'Erlauben' (kochmodusTimerAllowExact), which opens the system notification settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off: the timer does not ring.'**
  String get kochmodusTimerNotificationsOffHint;

  /// Name of the Android notification channel for cooking timers (system notification settings).
  ///
  /// In en, this message translates to:
  /// **'Cooking timers'**
  String get kochmodusTimerChannelName;

  /// Title of the notification when a cooking timer ends; label is the timer name, e.g. 'Timer 1'.
  ///
  /// In en, this message translates to:
  /// **'{label} is up'**
  String kochmodusTimerAlarmTitle(String label);

  /// Text of the cooking timer notification; runName is the recipe or dish being cooked.
  ///
  /// In en, this message translates to:
  /// **'{runName} · Tap to keep cooking'**
  String kochmodusTimerAlarmBody(String runName);

  /// Text of the cooking timer notification when free cooking has no name yet.
  ///
  /// In en, this message translates to:
  /// **'Free cooking · Tap to keep cooking'**
  String get kochmodusTimerAlarmBodyFree;

  /// First place of the cooking bar: the pots and containers.
  ///
  /// In en, this message translates to:
  /// **'Utensils'**
  String get kochmodusBarUtensils;

  /// Place in the cooking bar before the steps: the Mise en place page.
  ///
  /// In en, this message translates to:
  /// **'Get ready'**
  String get kochmodusBarGetReady;

  /// Switch on a cooking step: shows the step view, left of the ingredients view.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get kochmodusViewStep;

  /// Title of the Mise en place page, shown before the cooking starts on the steps.
  ///
  /// In en, this message translates to:
  /// **'Mise en place'**
  String get kochmodusPrepTitle;

  /// Sentence under the title of the Mise en place page.
  ///
  /// In en, this message translates to:
  /// **'Work like the pros: set everything out and read through what comes.'**
  String get kochmodusPrepLead;

  /// Heading above the numbered steps on the Mise en place page.
  ///
  /// In en, this message translates to:
  /// **'Here’s how'**
  String get kochmodusPrepSteps;

  /// Main button on the Mise en place page; leads to choosing the pot.
  ///
  /// In en, this message translates to:
  /// **'Everything is ready'**
  String get kochmodusPrepReady;

  /// Sentence under the question Worin kochst du? about the empty weight of a pot.
  ///
  /// In en, this message translates to:
  /// **'We subtract the empty weight later, so your portions come out right.'**
  String get kochmodusPotsLeadEmpty;

  /// Line above the buttons on a cooking step, showing the sentence of the next step. text is that sentence as in the recipe.
  ///
  /// In en, this message translates to:
  /// **'Then: {text}'**
  String kochmodusStepThen(String text);

  /// Line above the buttons on the last step when a pot was chosen.
  ///
  /// In en, this message translates to:
  /// **'Then: weigh the food and divide it into portions.'**
  String get kochmodusStepThenWeighPortion;

  /// Line above the buttons on the last step when no pot was chosen.
  ///
  /// In en, this message translates to:
  /// **'Then: divide it into portions.'**
  String get kochmodusStepThenPortion;

  /// Button that starts a timer for a cooking step. time is the duration, for example 2 min.
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String kochmodusTimerStart(String time);

  /// Tag on an ingredient line that names the steps which use it. steps is a list of step numbers, for example 2, 5.
  ///
  /// In en, this message translates to:
  /// **'Step {steps}'**
  String kochmodusLineSteps(String steps);

  /// Text in the timer row once the timer has rung.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get kochmodusTimerRungTitle;

  /// Button on a rung timer; stops the alarm and removes the timer row.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get kochmodusTimerDoneAction;

  /// Button shown while the voice input listens on a cooking step.
  ///
  /// In en, this message translates to:
  /// **'We’re listening'**
  String get kochmodusVoiceListenAction;

  /// Examples shown under the button Speak after it was tapped on a cooking step.
  ///
  /// In en, this message translates to:
  /// **'Say for example “next”, “timer 5 minutes” or “200 g rice”.'**
  String get kochmodusVoiceSpeakExamples;

  /// Examples shown when typing on a cooking step has been opened.
  ///
  /// In en, this message translates to:
  /// **'Type for example “200 g rice” or “3 tbsp oil”.'**
  String get kochmodusTypeExamples;

  /// Second line of the Wiegen sheet for an ingredient with an estimate. amount is the estimate with its unit, for example ≈ 80 g.
  ///
  /// In en, this message translates to:
  /// **'Weighing is optional. Otherwise we use {amount}.'**
  String kochmodusWeighEstimateHint(String amount);

  /// Second line of the Wiegen sheet for an ingredient whose weight is known.
  ///
  /// In en, this message translates to:
  /// **'Did you take more or less?'**
  String get kochmodusWeighAskMoreOrLess;

  /// Second line of the Wiegen sheet for an ingredient without any amount to compare with.
  ///
  /// In en, this message translates to:
  /// **'How much did you take?'**
  String get kochmodusWeighAskAmount;

  /// Main button of the Wiegen sheet once a weight is typed. grams is the typed weight.
  ///
  /// In en, this message translates to:
  /// **'Use {grams} g'**
  String kochmodusWeighTakeAction(String grams);

  /// Answer in the Wiegen sheet: the ingredient is used but is never weighed and does not count.
  ///
  /// In en, this message translates to:
  /// **'Don’t weigh'**
  String get kochmodusWeighNotWeighAction;

  /// Answer in the Wiegen sheet for a left-out ingredient: brings it back as it was.
  ///
  /// In en, this message translates to:
  /// **'Add it after all'**
  String get kochmodusWeighAddBackAction;

  /// Heading on the end screen of a cooking with several portions and a known weight.
  ///
  /// In en, this message translates to:
  /// **'Goes into each portion'**
  String get kochmodusDoneInEachPortion;

  /// Heading on the end screen of a cooking with one portion and a known weight.
  ///
  /// In en, this message translates to:
  /// **'Goes into the portion'**
  String get kochmodusDoneInOnePortion;

  /// Line on the end screen with the number of portions and the kcal per portion. kcal is formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion · {kcal} kcal} other{{count} portions · {kcal} kcal each}}'**
  String kochmodusDonePortionsKcal(int count, String kcal);

  /// Line on the end screen for a meal served in pieces: the number of pieces and the kcal per piece.
  ///
  /// In en, this message translates to:
  /// **'{count} pieces · {kcal} kcal each'**
  String kochmodusDonePiecesKcal(int count, String kcal);

  /// End screen sentence for one meal that went into the stock. name is the recipe or meal name.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the stock now.'**
  String kochmodusDoneMealInStock(String name);

  /// Label on a diary entry whose nutrition values were estimated by the AI, not measured.
  ///
  /// In en, this message translates to:
  /// **'≈ Estimated values'**
  String get diaryEntryNutritionEstimated;

  /// Title of the new recipe menu sheet.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get cookbookNewRecipeTitle;

  /// Menu entry title: scan a cookbook page or note.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get cookbookNewRecipeScan;

  /// Menu entry title: paste a recipe list from the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste a list'**
  String get cookbookNewRecipePaste;

  /// Menu entry title: start an empty recipe.
  ///
  /// In en, this message translates to:
  /// **'Type it yourself'**
  String get cookbookNewRecipeType;

  /// Menu entry title: import a recipe from a web link.
  ///
  /// In en, this message translates to:
  /// **'From a link'**
  String get cookbookNewRecipeLink;

  /// Label of the bottom-right button on the Kochbuch page that opens the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get cookbookNewRecipeFab;

  /// Line under the "Scannen" entry of the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'Cookbook or paper page'**
  String get cookbookNewRecipeScanLine;

  /// Line under the "Liste einfügen" entry of the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'Paste copied text'**
  String get cookbookNewRecipePasteLine;

  /// Line under the "Selbst tippen" entry of the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'We guide you through'**
  String get cookbookNewRecipeTypeLine;

  /// Line under the "Aus Link" entry of the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'Recipe from a website'**
  String get cookbookNewRecipeLinkLine;

  /// Line under the "Rezeptidee" entry of the new-recipe menu.
  ///
  /// In en, this message translates to:
  /// **'We suggest one to you'**
  String get cookbookNewRecipeIdeaLine;

  /// Header of the first page of the guided new recipe.
  ///
  /// In en, this message translates to:
  /// **'New recipe · 1 of 3'**
  String get cookbookGuidedStep1Title;

  /// Header of the second page of the guided new recipe; name is the typed recipe name.
  ///
  /// In en, this message translates to:
  /// **'{name} · 2 of 3'**
  String cookbookGuidedStep2Title(String name);

  /// Header of the optional third page of the guided new recipe; name is the recipe name.
  ///
  /// In en, this message translates to:
  /// **'{name} · 3 of 3 · optional'**
  String cookbookGuidedStep3Title(String name);

  /// Close button in the header of the guided new recipe.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get cookbookGuidedClose;

  /// Back button on the second and third page of the guided new recipe.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get cookbookGuidedBack;

  /// Question above the name field on guided page 1 and on the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'What is your dish called?'**
  String get cookbookGuidedNameQuestion;

  /// Hint in the name field of guided page 1.
  ///
  /// In en, this message translates to:
  /// **'e.g. pasta salad'**
  String get cookbookGuidedNameHint;

  /// Question above the portions stepper on guided page 1 and on the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'For how many servings?'**
  String get cookbookGuidedPortionsQuestion;

  /// Button on guided page 1 to add a photo to the recipe.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get cookbookGuidedPhotoAction;

  /// Note shown after the photo button on guided page 1; it continues that button's label.
  ///
  /// In en, this message translates to:
  /// **'· can also come later'**
  String get cookbookGuidedPhotoLaterNote;

  /// Main button of guided page 1.
  ///
  /// In en, this message translates to:
  /// **'Next: ingredients'**
  String get cookbookGuidedToIngredients;

  /// Question above the ingredient list on guided page 2 and on the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'What goes in?'**
  String get cookbookGuidedIngredientsQuestion;

  /// Instruction under the ingredients question on guided page 2.
  ///
  /// In en, this message translates to:
  /// **'Type an ingredient with its amount and tap the plus.'**
  String get cookbookGuidedIngredientsLead;

  /// Hint in the ingredient field of guided page 2.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1 onion'**
  String get cookbookGuidedIngredientHint;

  /// Plus button that adds the typed ingredient; guided page 2 and the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get cookbookGuidedAddIngredient;

  /// Counter under the ingredient list on guided page 2.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient. Several at once? Separate them with a comma.} other{{count} ingredients. Several at once? Separate them with a comma.}}'**
  String cookbookGuidedIngredientCount(int count);

  /// Button on guided page 2 to photograph an ingredient list.
  ///
  /// In en, this message translates to:
  /// **'Photograph a list'**
  String get cookbookGuidedPhotoList;

  /// Main button of guided page 2.
  ///
  /// In en, this message translates to:
  /// **'Next: preparation'**
  String get cookbookGuidedToSteps;

  /// Question above the step list on guided page 3 and on the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'How do you make it?'**
  String get cookbookGuidedStepsQuestion;

  /// Explanation under the steps question on guided page 3.
  ///
  /// In en, this message translates to:
  /// **'Optional. Later, while cooking, we guide you through the recipe step by step.'**
  String get cookbookGuidedStepsLead;

  /// Hint in the step field of guided page 3.
  ///
  /// In en, this message translates to:
  /// **'First step, e.g. boil the pasta'**
  String get cookbookGuidedStepHint;

  /// Plus button that adds the typed step; guided page 3 and the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get cookbookGuidedAddStep;

  /// Note on guided page 3 that the nutrition estimate follows saving.
  ///
  /// In en, this message translates to:
  /// **'After saving we estimate the nutrition per serving.'**
  String get cookbookGuidedNutritionNote;

  /// Main button of guided page 3 while no step is entered.
  ///
  /// In en, this message translates to:
  /// **'Save without instructions'**
  String get cookbookGuidedSaveWithoutSteps;

  /// Note shown after one typed line was split into several ingredients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{From your line we made 1 ingredient.} other{From your line we made {count} ingredients.}}'**
  String cookbookSplitNote(int count);

  /// Button that joins the split ingredients back into one line; guided page 2 and the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'As one line'**
  String get cookbookSplitMerge;

  /// Hint in the ingredient field of the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'Next ingredient, e.g. 1 onion'**
  String get cookbookEditIngredientHint;

  /// Hint in the step field of guided page 3 once the recipe has at least one step (criterion E4 in lib/features/cookbook_new/CRITERIA.md).
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get cookbookStepHintNext;

  /// Hint next to the steps question on the recipe edit page; steps are optional there.
  ///
  /// In en, this message translates to:
  /// **'if you like'**
  String get cookbookEditStepsOptional;

  /// Label of the recipe photo control in the editor header.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get recipeEditorPhoto;

  /// Tooltip of the button in the recipe page header that opens the recipe editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get recipeEditorEdit;

  /// Label of the name field on the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recipeEditNameLabel;

  /// Note under the name and photo on the recipe edit page: changing them never makes a new version.
  ///
  /// In en, this message translates to:
  /// **'Name and photo apply to all versions.'**
  String get recipeEditNameShared;

  /// Label of the portions row on the recipe page and the recipe edit page.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get recipePortionsLabel;

  /// Line above the turned-off save button of the recipe editor that names what is missing.
  ///
  /// In en, this message translates to:
  /// **'{missing, select, both{Still needed: a name and an ingredient} name{Still needed: a name} other{Still needed: an ingredient}}'**
  String recipeEditorMissing(String missing);

  /// Action that pastes a recipe list from the clipboard into the editor.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get recipeEditorPaste;

  /// Message shown when pasting finds no text on the clipboard.
  ///
  /// In en, this message translates to:
  /// **'The clipboard holds no text.'**
  String get recipeEditorPasteEmpty;

  /// Message shown when a pasted or shared text is too long to be read as a recipe; nothing was read.
  ///
  /// In en, this message translates to:
  /// **'This text is too long. Paste just the recipe.'**
  String get recipeEditorPasteTooLong;

  /// Title of the dialog that asks before closing the recipe editor with unsaved input.
  ///
  /// In en, this message translates to:
  /// **'Discard the recipe?'**
  String get recipeEditorDiscardTitle;

  /// Text of the dialog that asks before closing the recipe editor with unsaved input.
  ///
  /// In en, this message translates to:
  /// **'Your changes will not be saved.'**
  String get recipeEditorDiscardBody;

  /// Title shown when a recipe link's page could not be read; the user can paste, scan or type the recipe instead.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read anything from this page'**
  String get recipeLinkFailedTitle;

  /// Hint under the failed recipe link title, explaining how to add the recipe by hand.
  ///
  /// In en, this message translates to:
  /// **'Some pages hide their recipe. Copy the text from the page and paste it – or scan or type it.'**
  String get recipeLinkFailedHint;

  /// Button that retries reading a recipe link after it failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get recipeLinkRetry;

  /// Status shown while the page of a recipe link is being read.
  ///
  /// In en, this message translates to:
  /// **'Reading the recipe …'**
  String get recipeLinkReading;

  /// Closed row on the recipe page that opens the full nutrition table.
  ///
  /// In en, this message translates to:
  /// **'Nutrition in detail'**
  String get recipeNutritionDetails;

  /// Calorie estimate of a recipe per serving, shown on the recipe page; the AI estimated it.
  ///
  /// In en, this message translates to:
  /// **'≈ {kcal} kcal per serving · estimated'**
  String recipeEstimateKcal(int kcal);

  /// Calories on the recipe page under the title, per serving; '≈' is shown while the values are estimated.
  ///
  /// In en, this message translates to:
  /// **'≈ {kcal} kcal'**
  String recipeValuesKcal(int kcal);

  /// Note under the values line of a version that was never cooked and whose values are estimated.
  ///
  /// In en, this message translates to:
  /// **'per serving · estimated, never cooked'**
  String get recipeValuesNoteEstimated;

  /// Note under the values line of a version whose values are those of its last cooking; date is formatted in code.
  ///
  /// In en, this message translates to:
  /// **'per serving · last cooked on {date}'**
  String recipeValuesNoteCooked(String date);

  /// Note under the values line while a cooking runs and some ingredient lines are still open; the values are estimated for them.
  ///
  /// In en, this message translates to:
  /// **'per serving · this cooking, {count} still open'**
  String recipeValuesNoteCookingOpen(int count);

  /// Note under the values line while a cooking runs and every ingredient line is answered.
  ///
  /// In en, this message translates to:
  /// **'per serving · this cooking'**
  String get recipeValuesNoteCooking;

  /// Small label above a recipe that was shared into the app from another app.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get recipeEditorSharedKicker;

  /// Message after another app shared something into the app that it cannot read, such as a text file.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read that.'**
  String get recipeShareUnreadable;

  /// Message after an ingredient line was removed in the recipe editor, with an undo action.
  ///
  /// In en, this message translates to:
  /// **'Line removed'**
  String get recipeEditorLineRemoved;

  /// Message after a preparation step was removed in the recipe editor, with an undo action.
  ///
  /// In en, this message translates to:
  /// **'Step removed'**
  String get recipeEditorStepRemoved;

  /// Title of the recipe page card while ingredients still wait for an answer.
  ///
  /// In en, this message translates to:
  /// **'{count} still open'**
  String recipeLinesOpenTitle(int count);

  /// Title of the recipe page card when every ingredient is ready or left out.
  ///
  /// In en, this message translates to:
  /// **'All ready'**
  String get recipeLinesReadyTitle;

  /// Count of ingredients on the shopping list: recipe page card title and counts.
  ///
  /// In en, this message translates to:
  /// **'{count} on the shopping list'**
  String recipeLinesShopping(int count);

  /// Chip on a recipe ingredient line that is neither assigned nor ignored yet.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get recipeLineOpen;

  /// State of a recipe ingredient that waits on the shopping list.
  ///
  /// In en, this message translates to:
  /// **'on the shopping list'**
  String get recipeLineShopping;

  /// No description provided for @recipeLineStockAndRest.
  ///
  /// In en, this message translates to:
  /// **'{stock} in stock · {rest} on the shopping list'**
  String recipeLineStockAndRest(String stock, String rest);

  /// Chip on a recipe ingredient line the user chose to ignore.
  ///
  /// In en, this message translates to:
  /// **'left out'**
  String get recipeLineIgnored;

  /// Action on an ingredient row (recipe edit page and cooking card): opens a field to type another food for this line.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get recipeLineSwapAction;

  /// Visible label under the scan tool icon on the recipe-from-list page, next to the save button. Scans pages of an ingredient list with the camera.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get recipeFromListScan;

  /// Shown while the scanned ingredient list is read.
  ///
  /// In en, this message translates to:
  /// **'Reading the list …'**
  String get recipeFromListScanning;

  /// Snackbar when reading a scanned ingredient list fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the list.'**
  String get recipeFromListScanFailed;

  /// Button that saves the recipe.
  ///
  /// In en, this message translates to:
  /// **'Save recipe'**
  String get recipeFromListSave;

  /// Snackbar when saving the recipe fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the recipe.'**
  String get recipeFromListSaveFailed;

  /// Rough kcal of one portion of a recipe, estimated by the AI, shown in the kcal bar at the recipe picture in the Kochbuch.
  ///
  /// In en, this message translates to:
  /// **'≈ {kcal} kcal'**
  String commonKcalEstimated(int kcal);

  /// Button on a recipe page that starts a cook run: the cook gathers the ingredients from the Vorrat or puts them on the shopping list before cooking.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get recipePrepareAction;

  /// Main button of the recipe page while a cooking runs in its preparation or is paused.
  ///
  /// In en, this message translates to:
  /// **'Continue preparing'**
  String get recipeContinuePreparing;

  /// Main button of the recipe page while a cooking runs in its steps; it continues the cooking where it stands.
  ///
  /// In en, this message translates to:
  /// **'Keep cooking'**
  String get recipeContinueCooking;

  /// Main button of the recipe page while a cooking runs in its steps, with the step it continues at.
  ///
  /// In en, this message translates to:
  /// **'Keep cooking · Step {step}'**
  String recipeContinueCookingStep(int step);

  /// Small kicker above the title of the product search page for a recipe line in the cook flow; the ingredient is the recipe line text and is shown uppercased.
  ///
  /// In en, this message translates to:
  /// **'For {ingredient}'**
  String recipeFoodFor(String ingredient);

  /// Title of the product search page for a recipe line in the cook flow; food is the ingredient's food name. Must work for any gender and plural, so no article.
  ///
  /// In en, this message translates to:
  /// **'What kind of {food} do you have?'**
  String recipeFoodTitle(String food);

  /// Title of the product search page for a recipe line in the cook flow, used when the food name is unknown.
  ///
  /// In en, this message translates to:
  /// **'What do you use for this?'**
  String get recipeFoodTitleFallback;

  /// Large button on the product search page for a recipe line in the cook flow; scans a package barcode.
  ///
  /// In en, this message translates to:
  /// **'Scan package'**
  String get recipeFoodScanTitle;

  /// Line under the scan button on the product search page for a recipe line in the cook flow; says a food already in stock is taken from stock.
  ///
  /// In en, this message translates to:
  /// **'Hold the barcode in front of the camera. If it is already in stock, we take it from there.'**
  String get recipeFoodScanLine;

  /// Divider text between the scan button and the search field on the product search page for a recipe line in the cook flow.
  ///
  /// In en, this message translates to:
  /// **'or pick one'**
  String get recipeFoodOrPick;

  /// First row of the list on the product search page for a recipe line in the cook flow; opens the whole stock.
  ///
  /// In en, this message translates to:
  /// **'Take from stock'**
  String get recipeFoodFromStock;

  /// Grey line under the 'Take from stock' row on the product search page for a recipe line in the cook flow.
  ///
  /// In en, this message translates to:
  /// **'Something else you already have'**
  String get recipeFoodFromStockLine;

  /// Grey line of a food already in stock, in the list on the product search page for a recipe line in the cook flow; amount like '750 g'.
  ///
  /// In en, this message translates to:
  /// **'{amount} in stock'**
  String recipeFoodInStock(String amount);

  /// Grey line of a food in the list on the product search page for a recipe line in the cook flow: brand and pack size, e.g. 'House brand · 1 kg'.
  ///
  /// In en, this message translates to:
  /// **'{brand} · {size}'**
  String recipeFoodBrandAndSize(String brand, String size);

  /// Quiet last row of the product search page for a recipe line in the cook flow; opens the manual product editor.
  ///
  /// In en, this message translates to:
  /// **'Enter it yourself'**
  String get recipeFoodOwnEntry;

  /// Button at the foot of the 'Was für Mehl hast du?' food pick for a recipe line in the cook flow; the app estimates the food by its name and takes exactly the amount the line needs.
  ///
  /// In en, this message translates to:
  /// **'Any will do'**
  String get recipeFoodGuess;

  /// Small line under the recipeFoodGuess button on the food pick for a recipe line; tells the user the app uses typical values. The values come from a list of plain foods or, for foods not in it, from the AI.
  ///
  /// In en, this message translates to:
  /// **'We\'ll use typical values for you.'**
  String get recipeFoodGuessLine;

  /// Title of the sheet that lists the whole stock for a recipe line in the cook flow.
  ///
  /// In en, this message translates to:
  /// **'What do you take from stock?'**
  String get recipeFoodStockSheetTitle;

  /// Shown in the stock sheet for a recipe line in the cook flow when the stock is empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is in stock right now.'**
  String get recipeFoodStockEmpty;

  /// Shown in the stock sheet for a recipe line in the cook flow when the stock failed to load.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your stock.'**
  String get recipeFoodStockLoadFailed;

  /// Question on the recipe photo card after a recipe is saved, offering a photo for it.
  ///
  /// In en, this message translates to:
  /// **'Would you like to add a photo to this recipe?'**
  String get recipePhotoPrompt;

  /// Question on the recipe photo card after cooking when the meal goes to the diary: asks for a photo of the recipe, then says it can also be added later when the meal is logged in the diary. Two lines.
  ///
  /// In en, this message translates to:
  /// **'Would you like to add a photo to this recipe?\nYou can also do this later, when you log the meal in your diary.'**
  String get recipePhotoPromptAfterCooking;

  /// Button on the recipe photo card that starts adding a photo to the recipe.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get recipePhotoYes;

  /// Button on the recipe photo card that skips the photo for now.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get recipePhotoLater;

  /// Status shown on the recipe photo card while the photo is being saved.
  ///
  /// In en, this message translates to:
  /// **'Saving photo …'**
  String get recipePhotoSaving;

  /// Error shown on the recipe photo card when saving the photo failed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be saved.'**
  String get recipePhotoSaveFailed;

  /// Title of the sheet where the user picks the days to plan a food on, from the eat page or a recipe of the Kochbuch.
  ///
  /// In en, this message translates to:
  /// **'Which days?'**
  String get eatPlanDaysTitle;

  /// Header above the day chips in the plan-days sheet, showing how many upcoming days can be picked.
  ///
  /// In en, this message translates to:
  /// **'Next {count} days'**
  String eatPlanDaysRange(int count);

  /// Confirm button of the plan-days sheet. Plans the food on the selected number of days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick days} =1{Plan 1 day} other{Plan {count} days}}'**
  String eatPlanDaysConfirm(int count);

  /// Tooltip of the arrow next to the plan button on the eat page. Opens the plan-days sheet.
  ///
  /// In en, this message translates to:
  /// **'Plan several days'**
  String get eatPlanDaysTooltip;

  /// Snack bar shown after the food was planned on one day. The day is 'today', 'tomorrow' or a date.
  ///
  /// In en, this message translates to:
  /// **'{name} planned for {day}'**
  String eatPlanDaySaved(String name, String day);

  /// Snack bar shown after the food was planned on two or more days.
  ///
  /// In en, this message translates to:
  /// **'{name} planned for {count} days'**
  String eatPlanDaysSaved(String name, int count);

  /// Subtitle under the switch inventoryRestToStockDontAskAgain ("Don't ask again") in the question 'Put the rest into stock?'; says the switch applies to all foods, not only this one.
  ///
  /// In en, this message translates to:
  /// **'Applies to all foods'**
  String get inventoryRestToStockDontAskAgainAllFoods;

  /// Settings switch row in section Questions and reminders (settingsQuestionsRemindersSection); on means the app asks whether the rest of a package goes into stock after eating less than the package.
  ///
  /// In en, this message translates to:
  /// **'Ask about leftovers'**
  String get settingsRestToStockQuestionTitle;

  /// Title of the settings switch row in section Appearance (settingsAppearanceSectionTitle); on means items without a picture get an icon requested for them.
  ///
  /// In en, this message translates to:
  /// **'Icons for items without a picture'**
  String get settingsItemIconRequestsTitle;

  /// Title of the question dialog after eating less than a package; asks whether the rest goes into stock. {amount} is a formatted amount like '300 g', {food} is the food name.
  ///
  /// In en, this message translates to:
  /// **'{amount} {food} left – put it into stock?'**
  String inventoryRestToStockTitle(String amount, String food);

  /// Switch label in the rest-to-stock question dialog; on means the question never shows again.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get inventoryRestToStockDontAskAgain;

  /// Section header in the settings above the question about the rest after eating and the reminder for missing ingredients.
  ///
  /// In en, this message translates to:
  /// **'Questions and reminders'**
  String get settingsQuestionsRemindersSection;

  /// Subtitle of the settings switch row about the rest question; explains that the app asks after eating whether the rest of a package goes into stock.
  ///
  /// In en, this message translates to:
  /// **'Whether the rest of a package goes into stock'**
  String get settingsRestToStockQuestionSubtitle;

  /// Subtitle of the settings switch row about icons for items without a picture; says that the item's name is sent to the app's own server and to an AI service to get the icon.
  ///
  /// In en, this message translates to:
  /// **'The item\'s name goes to our server and an AI service for this'**
  String get settingsItemIconRequestsSubtitle;

  /// Menu entry and button that open the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSendAction;

  /// Title of the question after the phone was shaken.
  ///
  /// In en, this message translates to:
  /// **'Something stuck?'**
  String get feedbackShakeTitle;

  /// Text of the question after the phone was shaken.
  ///
  /// In en, this message translates to:
  /// **'You shook the phone. Do you want to write to us?'**
  String get feedbackShakeMessage;

  /// Button that closes the question after shaking.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get feedbackShakeDecline;

  /// Label of the text field in the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'What happened, or what would you like?'**
  String get feedbackTextLabel;

  /// Line at the text field in the feedback sheet while a picture is attached but the text is empty.
  ///
  /// In en, this message translates to:
  /// **'Add a few words about what this is.'**
  String get feedbackTextMissing;

  /// Line above the picture buttons in the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'Attach a picture if you like'**
  String get feedbackAttachHint;

  /// Button that attaches a screenshot of the page behind the sheet.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get feedbackAttachPage;

  /// Button that attaches a picture from the gallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get feedbackAttachGallery;

  /// Hint below the attached pictures.
  ///
  /// In en, this message translates to:
  /// **'Tap a picture to mark something or black it out.'**
  String get feedbackMarkHint;

  /// Screen reader label of an attached picture.
  ///
  /// In en, this message translates to:
  /// **'Edit picture {number}'**
  String feedbackPictureOpen(int number);

  /// Label of the x on an attached picture.
  ///
  /// In en, this message translates to:
  /// **'Remove picture {number}'**
  String feedbackPictureRemove(int number);

  /// What is sent with the feedback, on a page with a name.
  ///
  /// In en, this message translates to:
  /// **'Sent along: version {version} · {platform} · {page} · {language}'**
  String feedbackContext(
    String version,
    String platform,
    String page,
    String language,
  );

  /// Name of the app language in the line about what is sent along.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get feedbackLanguage;

  /// Privacy note in the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'We can read text and pictures. Your diary stays encrypted and is not sent.'**
  String get feedbackPrivacyNote;

  /// Button that sends the feedback.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSubmit;

  /// Error in the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'We could not send your feedback. Check the connection and try again.'**
  String get feedbackSendFailed;

  /// Error in the feedback sheet when a picture cannot be read.
  ///
  /// In en, this message translates to:
  /// **'We could not attach the picture.'**
  String get feedbackPictureFailed;

  /// Title after the feedback was sent.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get feedbackThanksTitle;

  /// Text after the feedback was sent.
  ///
  /// In en, this message translates to:
  /// **'We read every message. You find our answer in “History”.'**
  String get feedbackThanksMessage;

  /// Button that closes the thanks, and the one that ends marking a picture.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get feedbackDone;

  /// Button after sending that opens the list of own messages.
  ///
  /// In en, this message translates to:
  /// **'Show history'**
  String get feedbackShowReports;

  /// Title of the list of own messages and the link to it.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get feedbackReportsTitle;

  /// Shown when the list of own messages is empty.
  ///
  /// In en, this message translates to:
  /// **'You have not written to us yet.'**
  String get feedbackReportsEmpty;

  /// Error on the list of own messages.
  ///
  /// In en, this message translates to:
  /// **'We could not load your messages.'**
  String get feedbackReportsLoadFailed;

  /// Screen reader label of the point that shows news about own messages.
  ///
  /// In en, this message translates to:
  /// **'New answer'**
  String get feedbackNews;

  /// State of a message we have not opened.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get feedbackStatusSent;

  /// State of a message we have opened.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get feedbackStatusRead;

  /// State of a message we have fixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed in {version}'**
  String feedbackStatusFixed(String version);

  /// Our answer below a message.
  ///
  /// In en, this message translates to:
  /// **'Us: {answer}'**
  String feedbackAnswer(String answer);

  /// Question when the sheet closes with unsent content.
  ///
  /// In en, this message translates to:
  /// **'Discard feedback?'**
  String get feedbackDiscardTitle;

  /// Consequence in that question.
  ///
  /// In en, this message translates to:
  /// **'Your text and pictures will be lost.'**
  String get feedbackDiscardConsequence;

  /// Tool that draws a line on a picture.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get feedbackMarkTool;

  /// Tool that covers an area of a picture with a black bar.
  ///
  /// In en, this message translates to:
  /// **'Black out'**
  String get feedbackRedactTool;

  /// Title of the page where a picture is marked.
  ///
  /// In en, this message translates to:
  /// **'Edit picture'**
  String get feedbackMarkTitle;

  /// Settings switch row.
  ///
  /// In en, this message translates to:
  /// **'Shake for feedback'**
  String get settingsShakeFeedbackTitle;

  /// Subtitle of that row.
  ///
  /// In en, this message translates to:
  /// **'Shake the phone to write to us'**
  String get settingsShakeFeedbackSubtitle;

  /// Button that tries again on the feedback pages.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get feedbackRetryAction;

  /// Stands for a page without a name in the line about what is sent along.
  ///
  /// In en, this message translates to:
  /// **'this page'**
  String get feedbackThisPage;

  /// Name of the system in the line about what is sent along.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get feedbackPlatformAndroid;

  /// Name of the system in the line about what is sent along.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get feedbackPlatformIos;

  /// Error when the switch for shaking could not be saved.
  ///
  /// In en, this message translates to:
  /// **'We could not save the switch.'**
  String get feedbackShakeSaveFailed;

  /// Large line of the diary calendar: how many of the month's counted days are on target. {hits} is set large and must stand before {count}.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{hits} of 1 day} other{{hits} of {count} days}}'**
  String diaryCalendarHitDays(String hits, int count);

  /// Beside a gold disc in the diary calendar: the day's kcal hit its budget. Also read by the screen reader on such a day.
  ///
  /// In en, this message translates to:
  /// **'on target'**
  String get diaryCalendarOnTarget;

  /// Large line of the diary calendar for a month in which no day counts yet.
  ///
  /// In en, this message translates to:
  /// **'No day counted yet'**
  String get diaryCalendarNoCountedDays;

  /// In place of the large line of the diary calendar when the month cannot load.
  ///
  /// In en, this message translates to:
  /// **'We could not load the days.'**
  String get diaryCalendarLoadFailed;

  /// Below the diary calendar: the last day of the running 7-day section. {date} is a short date with weekday.
  ///
  /// In en, this message translates to:
  /// **'Run until {date}'**
  String diaryCalendarSectionEnd(String date);

  /// Legend of the dashed ring in the diary calendar: the day has plans. Also read by the screen reader.
  ///
  /// In en, this message translates to:
  /// **'planned'**
  String get diaryCalendarPlanned;

  /// Legend of the red dashed ring in the diary calendar: a plan of a past day that was never eaten.
  ///
  /// In en, this message translates to:
  /// **'Plan open'**
  String get diaryCalendarPlanMissed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
