// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get homeInventory => 'Vorrat';

  @override
  String get homeShopping => 'Einkauf';

  @override
  String get homeCalories => 'Tagebuch';

  @override
  String get homeCookbook => 'Kochbuch';

  @override
  String get homeSettings => 'Einstellungen';

  @override
  String get homeProfile => 'Profil';

  @override
  String get homeProgress => 'Fortschritt';

  @override
  String get homeMenuTool => 'Menü';

  @override
  String get aiChefIdeaTitle => 'Rezeptidee';

  @override
  String get aiChefUseInventoryTitle => 'Vorrat zuerst';

  @override
  String get aiChefUseInventorySubtitle =>
      'Wir nehmen zuerst, was du zuhause hast.';

  @override
  String get aiChefWishesLabel => 'Wünsche';

  @override
  String get aiChefWishesHint => 'z. B. Lachs, schnell';

  @override
  String get aiChefExclusionsLabel => 'Bloß nicht';

  @override
  String get aiChefExclusionsAddAction => 'Zutat';

  @override
  String get aiChefExclusionsInputHint => 'z. B. Koriander';

  @override
  String aiChefExclusionsRemoveTooltip(String ingredient) {
    return '$ingredient entfernen';
  }

  @override
  String get aiChefExclusionsSaveError =>
      'Wir konnten deine Liste nicht speichern.';

  @override
  String get aiChefExclusionsLoadError =>
      'Wir konnten deine Liste nicht laden.';

  @override
  String get aiChefWishesAddAction => 'Wunsch';

  @override
  String get aiChefMustUseLabel => 'Unbedingt rein';

  @override
  String get aiChefMustUseSearchHint => 'Im Vorrat suchen';

  @override
  String get aiChefMustUseOldestFirst => 'Am längsten da';

  @override
  String aiChefMustUseDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
      zero: 'heute',
    );
    return '$_temp0';
  }

  @override
  String aiChefMustUseApply(int count) {
    return 'Übernehmen ($count)';
  }

  @override
  String get aiChefMustUseEmpty => 'Dein Vorrat ist leer.';

  @override
  String get aiChefMustUseLoadError => 'Wir konnten deinen Vorrat nicht laden.';

  @override
  String get aiChefGenerateAction => 'Rezept vorschlagen';

  @override
  String get aiChefGeneratingTitle => 'Wir stellen ein Rezept zusammen …';

  @override
  String get aiChefSaveAction => 'Im Kochbuch speichern';

  @override
  String get aiChefSaveSuccess => 'Im Kochbuch gespeichert.';

  @override
  String get aiChefSaveError => 'Rezept konnte nicht gespeichert werden.';

  @override
  String get productSearchHubAiAction => 'Mit KI schätzen';

  @override
  String get productSearchHubCreateOwnAction => 'Erstellen';

  @override
  String get productSearchHubSearchHint => 'Name, Marke…';

  @override
  String get productSearchHubClearSearchAction => 'Suche leeren';

  @override
  String get productSearchHubSearchLoading => 'Produkte werden gesucht';

  @override
  String get productSearchHubSearchLoadFailed => 'Produktsuche fehlgeschlagen.';

  @override
  String get productSearchHubSearchRetryAction => 'Erneut versuchen';

  @override
  String get productSearchHubSearchEmptyState =>
      'Keine passenden Produkte gefunden.';

  @override
  String get productSearchHubSearchOfflineState =>
      'Ohne Verbindung keine Suche. Sobald du online bist, wird erneut gesucht.';

  @override
  String get eatPageAmountUnknown => '–';

  @override
  String get productSearchHubMissingNutritionHint =>
      'Pflichtwerte fehlen noch. Jedes EU-Nährwertetikett nennt sie.';

  @override
  String get productEditorPhotosHint =>
      'Zwei Fotos füllen das Produkt aus. Du prüfst nur noch.';

  @override
  String get productEditorFrontPhoto => 'Vorderseite';

  @override
  String get productEditorCreateAction => 'Erstellen';

  @override
  String get productEditorSaveAction => 'Speichern';

  @override
  String get productEditorSaveChangesAction => 'Änderungen speichern';

  @override
  String get productEditorDiscardNewQuestion => 'Produkt verwerfen?';

  @override
  String get productEditorDiscardNewConsequence =>
      'Wir speichern das Produkt nicht.';

  @override
  String get productEditorDiscardChangesConsequence =>
      'Das Produkt bleibt, wie es war.';

  @override
  String get productEditorDoneAction => 'Fertig';

  @override
  String get productEditorFrontPhotoHint => 'Name, Marke, Packung';

  @override
  String get productEditorNutritionTablePhoto => 'Nährwerttabelle';

  @override
  String get productEditorNutritionTablePhotoHint => 'Nährwerte';

  @override
  String get productEditorPhotoReading => 'Liest …';

  @override
  String productEditorMissing(String fields) {
    return 'Noch offen: $fields';
  }

  @override
  String productEditorMissingValues(int count) {
    return '$count Nährwerte';
  }

  @override
  String get productEditorMissingBarcode =>
      'Barcode – scannen oder „Hat keinen“';

  @override
  String productMissingValuesHint(String values) {
    return 'Fehlt: $values – ergänzen';
  }

  @override
  String get productPieceWeightLabel => 'Gramm pro Stück';

  @override
  String get productServingChoiceLabel => 'Portion';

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
      other: '$count Werte',
      one: '1 Wert',
    );
    return '$_temp0';
  }

  @override
  String get productEditorPhotoRead => 'Erkannt';

  @override
  String get productEditorPhotoRetake => 'Nochmal';

  @override
  String get productEditorScanBarcode => 'Scannen';

  @override
  String get productEditorNoBarcode => 'Hat keinen';

  @override
  String get productEditorBarcodeFromPhoto => 'Vom Foto erkannt';

  @override
  String get productEditorBarcodeFromAi => 'Von der KI gelesen, bitte prüfen';

  @override
  String get productEditorBarcodeMissing => 'Kein Barcode auf den Fotos';

  @override
  String get productEditorCameraFailed =>
      'Das Foto konnte nicht aufgenommen werden.';

  @override
  String get productEditorCameraUnsupported =>
      'Auf diesem Gerät gehen keine Fotos.';

  @override
  String get productEditorPhotosNotSaved =>
      'Die Fotos konnten nicht gespeichert werden. Das Produkt wird ohne sie gespeichert.';

  @override
  String get productEditorPhotoLost =>
      'Das Foto ist nicht bei uns angekommen. Mach es bitte noch einmal.';

  @override
  String get photoUploadQueued => 'Fotos werden später hochgeladen.';

  @override
  String get productEditorTakeNutritionTablePhoto =>
      'Nährwerttabelle fotografieren';

  @override
  String productSearchHubStoredInVorrat(String name) {
    return '$name ist im Vorrat';
  }

  @override
  String get inventoryRestToStockNo => 'Nein';

  @override
  String get inventoryRestToStockYes => 'In den Vorrat';

  @override
  String get inventoryLowStockQuestion => 'Auf die Einkaufsliste setzen?';

  @override
  String get inventoryLowStockRunningLow => 'Vorrat ist bald leer';

  @override
  String get inventoryLowStockEmpty => 'Vorrat ist leer';

  @override
  String get inventoryLowStockAddAction => 'Auf die Liste';

  @override
  String get inventoryLowStockSkipAction => 'Nicht jetzt';

  @override
  String get inventoryPackChoiceTitle => 'Vom Vorrat abziehen?';

  @override
  String get inventoryPackChoiceSkip => 'Nicht abziehen';

  @override
  String get productSearchHubRecentlySelectedLoading =>
      'Letzte Produkte werden geladen';

  @override
  String get productSearchHubRecentlySelectedLoadFailed =>
      'Zuletzt ausgewählte Produkte konnten nicht geladen werden.';

  @override
  String get productSearchHubRecentlySelectedRetryAction => 'Erneut versuchen';

  @override
  String get productSearchHubRecentlySelectedEmptyState =>
      'Hier erscheinen später deine letzten Lebensmittel.';

  @override
  String get productSearchHintEat => 'Essen suchen';

  @override
  String get productSearchHintInventory => 'Vorrat auffüllen';

  @override
  String get productSearchHintCombine => 'Was kommt dazu?';

  @override
  String productSearchHintReceiptLine(String line) {
    return 'Was ist $line?';
  }

  @override
  String get productSearchHintRecipe => 'Lebensmittel suchen';

  @override
  String get productSearchHintReplace => 'Womit ersetzen?';

  @override
  String get productSearchReplaceAction => 'Ersetzen';

  @override
  String get productSearchReplaceCancel => 'Abbrechen';

  @override
  String productSearchReplaceQuestion(String oldName, String newName) {
    return '$oldName durch $newName ersetzen?';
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
      'one': 'steht',
      'other': 'stehen',
    });
    return 'Danach $_temp0 $amount $food im Vorrat, $kcal kcal je 100 $unit.';
  }

  @override
  String productSearchReplaceKcalOnly(String food, String kcal, String unit) {
    return '$food hat $kcal kcal je 100 $unit.';
  }

  @override
  String get productSearchHintMore => 'Noch etwas?';

  @override
  String get productSearchHintListening => 'Wir hören zu …';

  @override
  String get productSearchCloseCamera => 'Kamera schließen';

  @override
  String receiptLineQuantity(num quantity) {
    final intl.NumberFormat quantityNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantityString = quantityNumberFormat.format(quantity);

    return '${quantityString}x';
  }

  @override
  String get productSearchFromReceipt => 'Vom Bon';

  @override
  String get barcodeCameraHint => 'Barcode ins Bild halten';

  @override
  String get barcodeLampOn => 'Taschenlampe einschalten';

  @override
  String get barcodeLampOff => 'Taschenlampe ausschalten';

  @override
  String get barcodeCameraNeeded => 'Zum Scannen brauchen wir die Kamera.';

  @override
  String get barcodeCameraAllow => 'Kamera erlauben';

  @override
  String get barcodeCameraFailed =>
      'Die Kamera geht gerade nicht. Schließ sie und versuch es noch einmal.';

  @override
  String get productSearchScanAction => 'Scannen';

  @override
  String get productSearchRecent => 'Zuletzt';

  @override
  String get commonPer100g => 'je 100 g';

  @override
  String get commonPer100ml => 'je 100 ml';

  @override
  String get productSearchBrandHeading => 'Bestimmte Marke';

  @override
  String get productSearchNoBrand => 'Ohne Marke';

  @override
  String productSearchMacroFat(String value) {
    return 'F $value';
  }

  @override
  String productSearchMacroCarbs(String value) {
    return 'KH $value';
  }

  @override
  String productSearchMacroProtein(String value) {
    return 'E $value';
  }

  @override
  String get productSearchNoValue => '–';

  @override
  String productSearchKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String productSearchForAmount(String amount) {
    return 'für $amount';
  }

  @override
  String productSearchStock(String amount) {
    return '$amount da';
  }

  @override
  String get productSearchStockLoadFailed =>
      'Den Vorrat konnten wir nicht laden.';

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
    return 'zusammen $kcal kcal';
  }

  @override
  String get productSearchSaveDiary => 'Ins Tagebuch';

  @override
  String get productSearchSaveStock => 'In den Vorrat';

  @override
  String productSearchBarPackage(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Packungen, $size',
      one: '1 Packung, $size',
    );
    return '$_temp0';
  }

  @override
  String productSearchBarPieces(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stück, $size',
      one: '1 Stück, $size',
    );
    return '$_temp0';
  }

  @override
  String productSearchListSaveDiaryKcal(String kcal) {
    return 'Ins Tagebuch $kcal kcal';
  }

  @override
  String get productSearchMoreRow => 'Noch etwas';

  @override
  String productSearchListPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Packungen',
      one: '1 Packung',
    );
    return '$_temp0';
  }

  @override
  String productSearchListPerAmount(String amount) {
    return 'je $amount';
  }

  @override
  String productSearchListPieces(int count) {
    return '$count Stück';
  }

  @override
  String productSearchOnlyLeft(String amount) {
    return 'Nur noch $amount da';
  }

  @override
  String productSearchAmountTitle(String food) {
    return 'Wie viel $food?';
  }

  @override
  String get productSearchCollectAddAction => 'Hinzufügen';

  @override
  String get productSearchApplyAction => 'Übernehmen';

  @override
  String get productSearchUnitPieces => 'Stück';

  @override
  String get productSearchUnitGrams => 'Gramm';

  @override
  String productSearchSheetTotal(String amount) {
    return 'zusammen $amount';
  }

  @override
  String productSearchSheetApprox(int count) {
    return 'etwa $count Stück';
  }

  @override
  String get productSearchDiscardTitle => 'Gesammeltes verwerfen?';

  @override
  String get productSearchDiscardKeepAction => 'Weiter sammeln';

  @override
  String productSearchDiscardDiary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wir tragen die $count Lebensmittel nicht ein.',
      one: 'Wir tragen das Lebensmittel nicht ein.',
    );
    return '$_temp0';
  }

  @override
  String productSearchDiscardStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wir legen die $count Lebensmittel nicht in den Vorrat.',
      one: 'Wir legen das Lebensmittel nicht in den Vorrat.',
    );
    return '$_temp0';
  }

  @override
  String get productSearchSaveDiaryFailed =>
      'Wir konnten die Lebensmittel nicht ins Tagebuch eintragen. Was noch fehlt, bleibt gesammelt.';

  @override
  String get productSearchSaveStockFailed =>
      'Wir konnten die Lebensmittel nicht in den Vorrat legen. Was noch fehlt, bleibt gesammelt.';

  @override
  String get productSearchNutritionMissing => 'Nährwerte fehlen';

  @override
  String productSearchLabelFillIn(String food) {
    return '$food ergänzen';
  }

  @override
  String productSearchPlanDaysTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lebensmittel',
      one: '1 Lebensmittel',
    );
    return 'Planen · $_temp0';
  }

  @override
  String productSearchPlanDaysTitleFood(String food) {
    return 'Planen · $food';
  }

  @override
  String get productSearchPlanFailed =>
      'Wir konnten die Lebensmittel nicht einplanen. Was noch fehlt, bleibt gesammelt.';

  @override
  String productSearchPlanDaySaved(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lebensmittel für $day geplant',
      one: '1 Lebensmittel für $day geplant',
    );
    return '$_temp0';
  }

  @override
  String productSearchPlanDaysSaved(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lebensmittel für $days Tage geplant',
      one: '1 Lebensmittel für $days Tage geplant',
    );
    return '$_temp0';
  }

  @override
  String productSearchLabelAdd(String food) {
    return '$food dazunehmen';
  }

  @override
  String productSearchLabelInCollection(String food) {
    return '$food ist dabei';
  }

  @override
  String productSearchLabelOpenList(int count) {
    return 'Liste öffnen, $count gesammelt';
  }

  @override
  String productSearchLabelChangeAmount(String food) {
    return 'Menge $food ändern';
  }

  @override
  String productSearchLabelChangeCount(String food) {
    return 'Anzahl $food ändern';
  }

  @override
  String productSearchLabelRemove(String food) {
    return '$food entfernen';
  }

  @override
  String get productSearchLabelBackToSearch => 'Zurück zur Suche';

  @override
  String get productSearchLabelBack => 'Zurück';

  @override
  String productSearchLabelMacro(String label, String grams) {
    return '$label $grams';
  }

  @override
  String get inventoryPageTitle => 'Vorrat';

  @override
  String get inventorySortAction => 'Sortieren';

  @override
  String get inventoryQuickFilterAll => 'Alle';

  @override
  String get inventoryQuickFilterPlanned => 'Verplant';

  @override
  String get inventoryQuickFilterOpen => 'Offen';

  @override
  String get inventoryQuickFilterMeals => 'Mahlzeiten';

  @override
  String get inventoryQuickFilterLow => 'Fast leer';

  @override
  String inventoryRowOfAmount(String amount) {
    return 'von $amount';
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
  String get stockAmountCountQuestion => 'Wie viele hast du?';

  @override
  String stockAmountPack(String size) {
    return 'Packung $size';
  }

  @override
  String stockAmountNeedRest(String need, String rest) {
    return 'Das Rezept braucht $need. Der Rest, $rest, bleibt im Vorrat.';
  }

  @override
  String stockAmountNeedAll(String need) {
    return 'Das Rezept braucht alles: $need.';
  }

  @override
  String stockAmountMissing(String need, String missing) {
    return 'Das Rezept braucht $need. Es fehlen $missing.';
  }

  @override
  String stockAmountNutrition(String kcal, String unit) {
    return 'Nährwerte · $kcal kcal je 100 $unit';
  }

  @override
  String get stockAmountEnterValue => 'Gib ein, wie viel du hast.';

  @override
  String get stockAmountLess => 'Eins weniger';

  @override
  String get stockAmountMore => 'Eins mehr';

  @override
  String get stockAmountPieceWeightHint => 'Gewicht, falls du es weißt';

  @override
  String inventoryRowPlanMissing(String amount) {
    return '$amount fehlen';
  }

  @override
  String inventoryRowPlanned(String amount) {
    return '$amount verplant';
  }

  @override
  String get inventoryRowLow => 'fast leer';

  @override
  String inventoryRowMealFromRecipe(String left, int total) {
    return 'Aus Rezept · $left von $total Portionen';
  }

  @override
  String inventoryRowMealCooked(String left, int total) {
    return 'Gekocht · $left von $total Portionen';
  }

  @override
  String inventoryRowMealCookedPieces(String left, int total) {
    return 'Gekocht · $left von $total Stück';
  }

  @override
  String inventoryRowMealCombined(String left, int total) {
    return 'Kombiniert · $left von $total Portionen';
  }

  @override
  String get inventoryMealInPot => 'Im Topf';

  @override
  String inventoryRowMealMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten fehlen',
      one: '1 Zutat fehlt',
    );
    return '$_temp0';
  }

  @override
  String get inventorySortNewestFirst => 'Neueste zuerst';

  @override
  String get inventorySortOldestFirst => 'Älteste zuerst';

  @override
  String get inventorySortLeastFirst => 'Wenig zuerst';

  @override
  String get inventorySortMostFirst => 'Viel zuerst';

  @override
  String get inventoryActionManualSearch => 'Suche';

  @override
  String get inventoryActionAiSuggestion => 'KI-Vorschlag';

  @override
  String get inventoryActionUploadImagePdf => 'Bild/PDF hochladen';

  @override
  String get inventoryDockAddAction => 'Hinzufügen';

  @override
  String get inventoryDockReceiptTool => 'Bon';

  @override
  String get inventoryAddManualSearchDescription =>
      'Lebensmittel nach Name oder Marke finden';

  @override
  String get inventoryAddAiDescription =>
      'Beschreib ein Lebensmittel, die KI schätzt die Nährwerte';

  @override
  String get inventoryAddCreateDescription =>
      'Eigenes Produkt anlegen, per Foto oder von Hand';

  @override
  String get inventoryAddUploadDescription =>
      'Einen Bon als Bild oder PDF einlesen';

  @override
  String get inventoryReceiptPhotoAction => 'Bon fotografieren';

  @override
  String get inventoryReceiptPhotoDescription =>
      'Den Kassenbon mit der Kamera aufnehmen';

  @override
  String get inventorySharedReceiptConfirmTitle => 'Geteilten Beleg scannen?';

  @override
  String get inventorySharedReceiptConfirmSingleMessage =>
      'Möchtest du diese geteilte Datei als Beleg scannen?';

  @override
  String inventorySharedReceiptConfirmMultipleMessage(int count) {
    return 'Möchtest du $count geteilte Dateien als Belege scannen?';
  }

  @override
  String get inventorySharedReceiptConfirmAction => 'Scannen';

  @override
  String get inventoryReceiptReviewEditAction => 'Bearbeiten';

  @override
  String get inventoryReceiptReviewFieldName => 'Name';

  @override
  String get inventoryReceiptReviewFieldQuantity => 'Menge';

  @override
  String get inventoryReceiptReviewFieldWeightUnit => 'Einheit';

  @override
  String get inventoryReceiptReviewWeightUnitPiece => 'Stück';

  @override
  String get inventoryUnitGram => 'g';

  @override
  String get inventoryUnitMilliliter => 'ml';

  @override
  String get inventoryUnitPiece => 'Stk';

  @override
  String get inventoryReceiptReviewFieldBrand => 'Marke';

  @override
  String get inventoryReceiptReviewInvalidNumber =>
      'Bitte gültige Zahlen eingeben.';

  @override
  String get inventoryReceiptReviewManualDataSaveAction => 'Übernehmen';

  @override
  String get inventoryReceiptReviewManualDataRequired =>
      'Bitte Produkt wählen, Barcode scannen oder Nährwerte angeben.';

  @override
  String get inventoryReceiptReviewCancelAction => 'Abbrechen';

  @override
  String get inventoryReceiptReviewSaveAction => 'Speichern';

  @override
  String get inventoryListModeByReceipt => 'Nach Beleg';

  @override
  String get inventoryViewStock => 'Vorrat';

  @override
  String get inventoryViewHistory => 'Verlauf';

  @override
  String get inventoryActivityLoading => 'Historie wird geladen…';

  @override
  String get inventoryActivityLoadFailed =>
      'Historie konnte nicht geladen werden.';

  @override
  String get inventoryActivityEmptyTitle => 'Noch keine Vorratshistorie';

  @override
  String get inventoryActivityActorFallback => 'Haushaltsmitglied';

  @override
  String inventoryActivityPieceAmount(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount Artikel',
      one: '1 Artikel',
    );
    return '$_temp0';
  }

  @override
  String inventoryActivityItemAdded(String actor, String item, String amount) {
    return '$actor hat $amount $item hinzugefügt.';
  }

  @override
  String inventoryActivityItemConsumed(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item gegessen.';
  }

  @override
  String inventoryActivityItemDiscarded(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item aussortiert.';
  }

  @override
  String inventoryActivityItemDeleted(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item gelöscht.';
  }

  @override
  String inventoryActivityItemRestored(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item wiederhergestellt.';
  }

  @override
  String inventoryActivityItemUsedInPreparedMeal(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item für eine vorbereitete Mahlzeit verwendet.';
  }

  @override
  String inventoryActivityItemReturnedFromPreparedMeal(
    String actor,
    String item,
    String amount,
  ) {
    return '$actor hat $amount $item aus einer vorbereiteten Mahlzeit zurückgelegt.';
  }

  @override
  String get inventorySearchHint => 'Suchen';

  @override
  String get inventorySearchClearAction => 'Suche leeren';

  @override
  String get inventoryViewListAction => 'Liste';

  @override
  String get inventoryViewTilesAction => 'Kacheln';

  @override
  String get inventorySortAdded => 'Hinzugefügt';

  @override
  String get inventorySortEaten => 'Gegessen';

  @override
  String get inventorySortAlphabetical => 'Alphabetisch';

  @override
  String get inventorySortQuantity => 'Menge';

  @override
  String get inventorySortDirectionAlphaAscending => 'A bis Z';

  @override
  String get inventorySortDirectionAlphaDescending => 'Z bis A';

  @override
  String get inventoryHideConsumedFilterTitle => 'Verbrauchte ausblenden';

  @override
  String get inventoryReceiptGroupTitle => 'Beleg';

  @override
  String get inventoryReceiptGroupNoReceipt => 'Ohne Beleg';

  @override
  String get inventoryReceiptGroupItems => 'Artikel';

  @override
  String inventoryItemRemovedMessage(String name) {
    return '$name aussortiert.';
  }

  @override
  String inventoryPartRemovedMessage(String amount, String name) {
    return '$amount $name aussortiert.';
  }

  @override
  String inventoryAmountAboveStockMessage(String amount) {
    return 'Nur noch $amount da.';
  }

  @override
  String get inventoryAmountInvalidMessage =>
      'Bitte eine Menge über 0 eingeben.';

  @override
  String get inventoryAmountInvalidWholeMessage =>
      'Bitte eine ganze Zahl über 0 eingeben.';

  @override
  String get inventoryAmountDialogAllRemainingAction => 'Alles/Rest';

  @override
  String get inventoryItemEatSheetDecreasePortionCountAction =>
      'Portionen verringern';

  @override
  String get inventoryItemEatSheetIncreasePortionCountAction =>
      'Portionen erhöhen';

  @override
  String get inventoryItemEatSheetDefaultPortionLabel => 'Portion';

  @override
  String get inventoryItemEatSheetUnitPiece => 'Stück';

  @override
  String get inventoryItemEatSheetInedibleAmountLabel =>
      'Nicht essbaren Anteil abziehen';

  @override
  String get inventoryItemEatSheetInedibleAmountFieldLabel =>
      'Nicht essbarer Anteil';

  @override
  String get inventoryItemEatSheetInedibleAmountError =>
      'Der Abzug muss kleiner als die verzehrte Menge sein.';

  @override
  String get inventoryItemEatSheetConfirmAction => 'Ins Tagebuch';

  @override
  String get eatPagePlanIconTooltip => 'Planen';

  @override
  String get eatPageStoreIconTooltip => 'In den Vorrat';

  @override
  String get eatDockGrams => 'Gramm';

  @override
  String get eatDockMilliliters => 'Milliliter';

  @override
  String get eatDockPackage => 'Packung';

  @override
  String get eatDockHalfPackage => '½ Packung';

  @override
  String get eatDockQuarterPackage => '¼ Packung';

  @override
  String eatDockPickedPortion(String name, String amount) {
    return '$name ($amount)';
  }

  @override
  String get eatDockNewPortionRow => '+ Neue Portion';

  @override
  String get eatDockNewPortionTitle => 'Neue Portion';

  @override
  String get eatDockPortionName => 'Name';

  @override
  String get eatDockSaveFailed => 'Wir konnten die Portion nicht speichern.';

  @override
  String get eatDockDeleteFailed => 'Portion konnte nicht gelöscht werden';

  @override
  String eatDockDeletePortionQuestion(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get eatDockDeletePortionConsequence =>
      'Wir nehmen die Portion aus deiner Liste. Dein Tagebuch bleibt, wie es ist.';

  @override
  String get eatDockDeletePortionAction => 'Löschen';

  @override
  String eatDockOnlyLeft(String amount) {
    return 'Nur noch $amount da';
  }

  @override
  String eatPageHeadLine(String brand, String details) {
    return '$brand · $details';
  }

  @override
  String get eatPotWeighTitle => 'Topf auf der Waage';

  @override
  String get eatPotWeighReminder =>
      'Seit dem letzten Wiegen kann Wasser verdunstet sein. Wieg den Topf nochmal, dann stimmt es für alle.';

  @override
  String eatPotNetWeight(int tare, int net) {
    return '− leerer Topf $tare g = $net g im Topf';
  }

  @override
  String get eatPotTakeOutHint =>
      'Dann die Waage auf 0 stellen und die genommenen Gramm eintragen.';

  @override
  String get eatPotTooLight => 'Nicht schwerer als der leere Topf';

  @override
  String get eatPageRest => 'Rest';

  @override
  String get eatPageRestHint =>
      'Rest nimmt alles, was im Topf ist. So stimmt die Summe auch ohne Waage.';

  @override
  String get eatPagePlanReminderHint =>
      'Ein Plan zählt erst, wenn alle Zeilen gefüllt sind. Bis dahin ist er eine Erinnerung ohne kcal.';

  @override
  String eatPageMealPortionGrams(String portions, int grams) {
    return '$portions · $grams g';
  }

  @override
  String get eatPagePotUnit => 'Topf';

  @override
  String get eatPagePlanAction => 'Einplanen';

  @override
  String get eatPageNutritionTitle => 'Nährwerte';

  @override
  String get eatPageItemTitle => 'Artikel';

  @override
  String get eatPageMealTitle => 'Mahlzeit';

  @override
  String get eatPageIngredientMissing => 'Fehlt – keinem Vorrat zugeordnet';

  @override
  String get eatPageIngredientIgnored => 'Ignoriert – zählt nicht mit';

  @override
  String get eatPageIngredientNutritionIncomplete => 'Nährwerte unvollständig';

  @override
  String get eatPageReplaceProduct => 'Produkt ersetzen';

  @override
  String get eatPageOnShoppingList => 'Steht auf der Einkaufsliste';

  @override
  String get eatPageCombineLink => 'Mit anderem Lebensmittel kombinieren';

  @override
  String get eatPageCombineAdd => '+ Lebensmittel hinzufügen';

  @override
  String get eatPageCombinePickConfirm => 'Übernehmen';

  @override
  String get eatPageCombineNoMoreStock =>
      'Alle passenden Lebensmittel aus deinem Vorrat sind schon in der Mahlzeit.';

  @override
  String get eatPageCombineNeedsNutrition =>
      'Dieses Lebensmittel hat keine Nährwerte zum Zusammenrechnen.';

  @override
  String get eatPageCombineAddFood => 'Hinzufügen';

  @override
  String get eatPageCombineStore => 'In Vorrat';

  @override
  String eatPageMealTotal(String amount) {
    return 'gesamt $amount';
  }

  @override
  String inventoryStockAddConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In Vorrat ($count Packungen)',
      one: 'In Vorrat (1 Packung)',
    );
    return '$_temp0';
  }

  @override
  String get eatPagePackages => 'Packungen';

  @override
  String get eatPageRemovePackage => 'Eine Packung weniger';

  @override
  String get eatPageAddPackage => 'Eine Packung mehr';

  @override
  String inventoryStockAddPieceConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In Vorrat ($count Stück)',
      one: 'In Vorrat (1 Stück)',
    );
    return '$_temp0';
  }

  @override
  String inventoryStockAddPieceSize(String size) {
    return 'Stück: $size';
  }

  @override
  String get eatPagePieces => 'Stück';

  @override
  String get eatPageRemovePiece => 'Ein Stück weniger';

  @override
  String get eatPageAddPiece => 'Ein Stück mehr';

  @override
  String get eatPageMealPortions => 'Portionen';

  @override
  String eatPageMealPerPortion(String amount) {
    return 'Portion $amount';
  }

  @override
  String get eatPageMealUnknownValue => '–';

  @override
  String get eatPageCombineConfirm => 'Mahlzeit ins Tagebuch';

  @override
  String get eatPageCombineRemove => 'Aus der Liste nehmen';

  @override
  String get eatPageCombineAmount => 'Menge';

  @override
  String get eatPageCombineFailed =>
      'Mahlzeit konnte nicht eingetragen werden.';

  @override
  String eatPageWhen(String day, String meal) {
    return '$day · $meal';
  }

  @override
  String get eatPageChangeWhenAction => 'Ändern';

  @override
  String get eatPagePickDay => 'Anderer Tag…';

  @override
  String get eatPagePlanDayTitle => 'Planen für';

  @override
  String get eatPagePortionNameHint => 'z. B. Scheibe';

  @override
  String get eatPageSavePortion => 'Speichern';

  @override
  String eatPageInStock(String amount) {
    return '$amount im Vorrat';
  }

  @override
  String eatPageKcal(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get eatPageAll => 'Alles';

  @override
  String get eatPageRecentMark => 'Zuletzt';

  @override
  String eatPageMark(String label, String amount) {
    return '$label ($amount)';
  }

  @override
  String eatPageApprox(String amount) {
    return '≈ $amount';
  }

  @override
  String get eatPageStockQuestion => 'Wie viel hast du davon zu Hause?';

  @override
  String eatPageStockPerPiece(String unit) {
    return '$unit pro Stück';
  }

  @override
  String get eatPageStockPackWeightMissing => 'Wie schwer ist eine Packung?';

  @override
  String get eatPageStockApply => 'Übernehmen';

  @override
  String get eatPagePortionsUnit => 'Port.';

  @override
  String inventoryEatSheetPortionsHeader(num count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount Portionen',
      one: '$amount Portion',
    );
    return '$_temp0';
  }

  @override
  String inventoryEatSheetAmountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String inventoryItemEatSheetInedibleAmountSummary(String amount) {
    return 'Nicht essbar: $amount';
  }

  @override
  String get inventorySplitTitle => 'Anders teilen';

  @override
  String inventorySplitPortionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen sind noch da.',
      one: '1 Portion ist noch da.',
    );
    return '$_temp0';
  }

  @override
  String inventorySplitPortionWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Portionen',
      one: 'Portion',
    );
    return '$_temp0';
  }

  @override
  String inventorySplitPerPortion(String grams, String kcal) {
    return 'je $grams g · $kcal kcal';
  }

  @override
  String inventorySplitPerPortionNoWeight(String kcal) {
    return 'je $kcal kcal';
  }

  @override
  String inventorySplitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Portionen teilen',
      one: 'In 1 Portion teilen',
    );
    return '$_temp0';
  }

  @override
  String get inventorySplitFailed =>
      'Wir konnten das nicht teilen. Versuch es noch einmal.';

  @override
  String get inventoryItemAddToListAction => 'Auf Liste';

  @override
  String get inventoryItemAddToShoppingListAction =>
      'Zur Einkaufsliste hinzufügen';

  @override
  String get inventoryItemBuyAgainSucceeded =>
      'Artikel zur Einkaufsliste hinzugefügt.';

  @override
  String get inventoryItemRemoveAction => 'Aussortieren';

  @override
  String inventoryItemRemoveQuestion(String name) {
    return '$name aussortieren?';
  }

  @override
  String get inventoryItemRemoveConsequence =>
      'Wir löschen den Artikel aus dem Vorrat.';

  @override
  String get inventoryItemThrowAwayAction => 'Wegwerfen';

  @override
  String get inventoryItemUpdatedMessage =>
      'Vorratsartikel wurde aktualisiert.';

  @override
  String get inventoryItemEditRequiresFullItem =>
      'Du kannst den Artikel nur bearbeiten, solange er noch vollständig vorhanden ist.';

  @override
  String get inventoryItemSwapCandidateRequiresFullItem =>
      'Du kannst den Kandidaten nur tauschen, solange der Artikel noch vollständig vorhanden ist.';

  @override
  String get inventoryItemActionFailed =>
      'Aktion fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get inventoryItemReanalyzeFailed =>
      'Neue Schätzung konnte nicht übernommen werden.';

  @override
  String get inventoryItemCannotPlan =>
      'Konnte nicht geplant werden: diese Menge braucht den Kalorien-Editor';

  @override
  String get inventoryBarcodeScanUnsupported =>
      'Barcode-Scan wird aktuell auf Android und iOS unterstützt.';

  @override
  String get inventoryManualAddHint =>
      'Scanne einen Barcode. Danach kannst du das Produkt prüfen, speichern oder Nährwerte ergänzen.';

  @override
  String get inventoryManualAddScanBarcodeAction => 'Barcode scannen';

  @override
  String get inventoryManualAddResolving => 'Barcode wird gesucht…';

  @override
  String get inventoryManualAddCandidateTitle => 'Produkt auswählen';

  @override
  String get inventoryManualAddCandidateSubtitle =>
      'Zu diesem Barcode wurden mehrere passende Produkte gefunden.';

  @override
  String get inventoryManualAddCandidateSourceLearned => 'Community';

  @override
  String get inventoryManualAddCandidateSourceOff => 'OFF';

  @override
  String get inventoryManualAddNotFound =>
      'Zu diesem Barcode wurde kein passendes Produkt gefunden.';

  @override
  String get inventoryManualAddLookupFailed =>
      'Barcode-Abfrage fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get inventoryManualAddLookupOffline =>
      'Ohne Verbindung kann der Barcode nicht gesucht werden. Versuche es erneut, sobald du online bist.';

  @override
  String get inventoryManualAddSaveFailed =>
      'Das Produkt konnte nicht zum Inventar hinzugefügt werden.';

  @override
  String get inventoryManualAddPackageSizeLabel => 'Packungsgröße';

  @override
  String get inventoryManualAddResultActionInventory => 'Vorrat';

  @override
  String get inventoryManualAddResultActionEat => 'Essen';

  @override
  String get inventoryManualAddNutritionMissing => 'Nährwerte fehlen';

  @override
  String get inventoryManualAddNutritionMissingCalories => 'Kalorien fehlen';

  @override
  String get inventoryManualAddNutritionIncomplete => 'Nährwerte unvollständig';

  @override
  String get inventoryManualAddNutritionComplete => 'Nährwerte vollständig';

  @override
  String get inventoryManualAddNutritionVerified => 'Nährwerte verifiziert';

  @override
  String get inventoryManualAddCreateOwnAction => 'Manuell erstellen';

  @override
  String get inventoryManualAddEatNowRequiresNutrition =>
      'Nur verfügbar, wenn Nährwerte vorhanden sind.';

  @override
  String get inventoryManualAddMissingBarcodeTitle => 'Barcode eintragen?';

  @override
  String get inventoryManualAddMissingBarcodeMessage =>
      'Dieses Produkt hat noch keinen Barcode. Trage ihn jetzt ein, damit es später wiedererkannt wird, oder speichere es ohne Barcode.';

  @override
  String get inventoryManualAddMissingBarcodeLabel => 'Barcode';

  @override
  String get inventoryManualAddMissingBarcodeRequired =>
      'Trage einen Barcode ein oder speichere ohne Barcode.';

  @override
  String get inventoryManualAddMissingBarcodeSaveWithout =>
      'Ohne Barcode speichern';

  @override
  String get inventoryManualAddMissingBarcodeSave => 'Speichern';

  @override
  String get inventoryManualAddVoiceSearchStartTooltip => 'Sprachsuche starten';

  @override
  String get inventoryManualAddVoiceSearchStopTooltip => 'Sprachsuche beenden';

  @override
  String get inventoryManualAddVoiceSearchUnavailable =>
      'Sprachsuche wird auf diesem Gerät aktuell nicht unterstützt.';

  @override
  String get inventoryManualAddVoiceSearchPermissionDenied =>
      'Bitte erlaube Mikrofonzugriff, um die Sprachsuche zu verwenden.';

  @override
  String get inventoryManualAddVoiceSearchFailed =>
      'Sprachsuche konnte nicht gestartet werden. Bitte versuche es erneut.';

  @override
  String get inventoryManualAddStoreName => 'Manuell hinzugefügt';

  @override
  String get inventoryEmptyState =>
      'Noch keine Vorratsartikel vorhanden. Scanne einen Beleg oder füge Lebensmittel manuell hinzu.';

  @override
  String get inventoryFilteredEmptyState =>
      'Keine Artikel passen zu deiner Suche oder den aktiven Filtern.';

  @override
  String get inventoryLoadFailed =>
      'Vorratsartikel konnten nicht geladen werden.';

  @override
  String get inventoryRetryAction => 'Erneut versuchen';

  @override
  String get preparedMealEditDiscardConsequence =>
      'Die Mahlzeit bleibt, wie sie war.';

  @override
  String get preparedMealEditLockedHint =>
      'Von dieser Mahlzeit wurde schon gegessen. Zutaten und Portionen bleiben daher fest; Name und Bild kannst du ändern.';

  @override
  String get preparedMealNameLabel => 'Mahlzeitname';

  @override
  String get preparedMealInvalidPortionsRange =>
      'Bitte gib eine gültige Portionsanzahl im verfügbaren Bereich ein.';

  @override
  String get preparedMealImageLabel => 'Titelbild';

  @override
  String get preparedMealAddImageAction => 'Bild hinzufügen';

  @override
  String get preparedMealChangeImageAction => 'Bild ändern';

  @override
  String get preparedMealRemoveImageAction => 'Bild entfernen';

  @override
  String get preparedMealImageCameraAction => 'Foto aufnehmen';

  @override
  String get preparedMealImagePickFailed =>
      'Das Mahlzeitenbild konnte nicht ausgewählt werden.';

  @override
  String get preparedMealImageTooLarge => 'Das ausgewählte Bild ist zu groß.';

  @override
  String get preparedMealIngredientsTitle => 'Zutaten';

  @override
  String get preparedMealEmptyIngredientsMessage =>
      'Füge vor dem Speichern mindestens eine Zutat hinzu.';

  @override
  String get preparedMealBindAction => 'Lebensmittel kombinieren';

  @override
  String get preparedMealSelectionNeedsStockFood =>
      'Wähle ein Lebensmittel aus dem Vorrat';

  @override
  String preparedMealSelectionCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get inventorySelectionCatalogSearch => 'Im Katalog suchen';

  @override
  String inventorySelectionCatalogSearchQuery(String query) {
    return '„$query“ im Katalog suchen';
  }

  @override
  String get inventorySelectionCatalogFoodRemove =>
      'Aus der Mahlzeit entfernen';

  @override
  String get preparedMealUpdatedMessage => 'Mahlzeit wurde aktualisiert.';

  @override
  String get preparedMealActionFailed =>
      'Mahlzeit-Aktion fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String preparedMealIngredientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten',
      one: '1 Zutat',
    );
    return '$_temp0';
  }

  @override
  String get preparedMealPendingIngredientAddAction => 'Zutat ergänzen';

  @override
  String get preparedMealPendingIngredientIgnoreAction => 'Zutat ignorieren';

  @override
  String get preparedMealPendingIngredientSelectionTitle =>
      'Zutat aus dem Vorrat ergänzen';

  @override
  String get preparedMealPendingIngredientSelectionEmpty =>
      'Kein Artikel im Vorrat passt zu dieser Zutat.';

  @override
  String get preparedMealPendingIngredientSelectionUnitHint =>
      'Nur Artikel, die die Menge in ihrer Einheit liefern.';

  @override
  String get preparedMealPendingIngredientFillFailed =>
      'Zutat konnte nicht zur Mahlzeit hinzugefügt werden.';

  @override
  String get preparedMealPendingIngredientIgnoreFailed =>
      'Zutat konnte nicht ignoriert werden.';

  @override
  String get preparedMealPendingIngredientUnignoreAction =>
      'Nicht mehr ignorieren';

  @override
  String get preparedMealPendingIngredientUnignoreFailed =>
      'Zutat konnte nicht wieder geöffnet werden.';

  @override
  String get preparedMealUnassignAction => 'Zuordnung entfernen';

  @override
  String get preparedMealUnassignFailed =>
      'Zuordnung konnte nicht entfernt werden.';

  @override
  String get preparedMealEditDeleteRowAction => 'Zeile löschen';

  @override
  String preparedMealPortionsRemaining(String remaining, int total) {
    return '$remaining von $total Portionen';
  }

  @override
  String preparedMealUnbundleQuestion(String name) {
    return '$name auflösen?';
  }

  @override
  String get preparedMealUnbundleConsequence =>
      'Wir legen die übrigen Zutaten zurück in den Vorrat und löschen die Mahlzeit.';

  @override
  String get preparedMealUnbundleAction => 'Auflösen';

  @override
  String get preparedMealWeightAction => 'Gewicht ändern';

  @override
  String get preparedMealWeightWholeHint =>
      'Wieg das ganze Gericht, am besten abgekühlt. Gramm pro Portion und je 100 g rechnen sich daraus neu.';

  @override
  String preparedMealWeightLeftHint(String portions, int total) {
    return 'Wieg, was noch da ist: $portions von $total Portionen. Gramm pro Portion und je 100 g rechnen sich daraus neu. Einträge im Tagebuch bleiben, wie sie sind.';
  }

  @override
  String get preparedMealWeightFoodLabel => 'Gewicht des Essens';

  @override
  String preparedMealWeightCurrent(int grams) {
    return 'Bisher $grams g';
  }

  @override
  String get preparedMealWeightInvalid =>
      'Bitte ein Gewicht in Gramm eingeben.';

  @override
  String get preparedMealWeightFailed =>
      'Das Gewicht konnte nicht gespeichert werden.';

  @override
  String get preparedMealThrowAwayTitle => 'Portionen wegwerfen';

  @override
  String preparedMealThrowAwayQuestion(String name) {
    return '$name wegwerfen?';
  }

  @override
  String get preparedMealThrowAwayConsequence =>
      'Wir löschen die Mahlzeit aus dem Vorrat.';

  @override
  String preparedMealPortionsThrownAwayMessage(
    num count,
    String portions,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$portions Portionen $name weggeworfen.',
      one: '1 Portion $name weggeworfen.',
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
      other: '$pieces Stück $name weggeworfen.',
      one: '1 Stück $name weggeworfen.',
    );
    return '$_temp0';
  }

  @override
  String preparedMealThrownAwayMessage(String name) {
    return '$name weggeworfen.';
  }

  @override
  String get preparedMealPiecesLabel => 'Stück';

  @override
  String get preparedMealSaveTemplateAction => 'Als Rezept speichern';

  @override
  String get preparedMealTemplateNameSave => 'Speichern';

  @override
  String get preparedMealTemplateNoFoods =>
      'Kein Lebensmittel im Vorrat hat Bestand und vollständige Nährwerte.';

  @override
  String get preparedMealTemplateCreateFailed =>
      'Das Rezept konnte nicht gespeichert werden.';

  @override
  String get preparedMealTemplateSavedMessage => 'Rezept gespeichert.';

  @override
  String get preparedMealTemplateCreateFromRecipeAction => 'Aus Rezept anlegen';

  @override
  String get preparedMealTemplateCreateFailedMessage =>
      'Rezept konnte nicht erstellt werden.';

  @override
  String get preparedMealTemplateRecipeImportFailedMessage =>
      'Rezeptdaten konnten nicht importiert werden.';

  @override
  String get preparedMealTemplateRecipeSheetTitle => 'Rezept anlegen';

  @override
  String get preparedMealTemplateRecipeSheetSubtitle =>
      'Füge einen Rezept-Link ein, zum Beispiel von Chefkoch.';

  @override
  String get preparedMealTemplateRecipeGreetingSubtitle =>
      'Kopiere die Web-Adresse deines Lieblingsrezepts und wir lesen alle Zutaten automatisch für dich aus.';

  @override
  String get preparedMealTemplateClipboardTitle =>
      'Aus Zwischenablage einfügen';

  @override
  String get preparedMealTemplateClipboardPasteHelper =>
      'Hier tippen, um die Zwischenablage nach einem Rezept-Link zu durchsuchen.';

  @override
  String preparedMealTemplateClipboardPasteSuccess(String url) {
    return 'Rezept von $url eingefügt';
  }

  @override
  String get preparedMealTemplateClipboardNoLinkFound =>
      'Kein gültiger Rezept-Link in der Zwischenablage gefunden.';

  @override
  String get preparedMealTemplateAdvancedOptionsTitle =>
      'Weitere Optionen (Optional)';

  @override
  String get preparedMealTemplateRecipeUrlLabel => 'Rezept-Link';

  @override
  String get preparedMealTemplateRecipeUrlHint => 'https://www.chefkoch.de/…';

  @override
  String get preparedMealTemplateRecipeUrlInvalid =>
      'Bitte gib einen gültigen Rezept-Link ein.';

  @override
  String get preparedMealTemplateNameLabel => 'Rezeptname';

  @override
  String get preparedMealTemplateNameHelper =>
      'Optional. Wenn leer, wird der Name aus dem Link abgeleitet.';

  @override
  String get preparedMealTemplatePortionsLabel => 'Portionen';

  @override
  String get preparedMealTemplatePortionsHelper =>
      'Optional. Wenn leer, werden die Portionen aus dem Rezept übernommen.';

  @override
  String get kitchenUtensilsPageTitle => 'Utensilien';

  @override
  String get kitchenUtensilsToolLabel => 'Utensilien';

  @override
  String get kitchenUtensilsEmptyState => 'Noch keine Utensilien gespeichert.';

  @override
  String get kitchenUtensilsLoadFailed =>
      'Utensilien konnten nicht geladen werden.';

  @override
  String get kitchenUtensilEditTitle => 'Utensil bearbeiten';

  @override
  String get kitchenUtensilAddTitle => 'Utensil hinzufügen';

  @override
  String get kitchenUtensilDeleteAction => 'Utensil löschen';

  @override
  String get kitchenUtensilSavedMessage => 'Utensil gespeichert.';

  @override
  String get kitchenUtensilUpdatedMessage => 'Utensil aktualisiert.';

  @override
  String get kitchenUtensilDeletedMessage => 'Utensil gelöscht.';

  @override
  String get kitchenUtensilUnnamedLabel => 'Unbenanntes Utensil';

  @override
  String get kitchenUtensilNameLabel => 'Name';

  @override
  String get kitchenUtensilWeightLabel => 'Gewicht, leer';

  @override
  String kitchenUtensilWeightValue(int grams) {
    final intl.NumberFormat gramsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String gramsString = gramsNumberFormat.format(grams);

    return '$gramsString g';
  }

  @override
  String get kitchenUtensilRemoveImageAction => 'Foto entfernen';

  @override
  String get kitchenUtensilImageCameraAction => 'Foto machen';

  @override
  String get kitchenUtensilImageGalleryAction => 'Galerie';

  @override
  String get kitchenUtensilImagePickFailed =>
      'Foto konnte nicht ausgewählt werden.';

  @override
  String get kitchenUtensilImageUploadFailed =>
      'Foto konnte nicht hochgeladen werden.';

  @override
  String get kitchenUtensilSaveFailed =>
      'Utensil konnte nicht gespeichert werden.';

  @override
  String get kitchenUtensilDeleteFailed =>
      'Utensil konnte nicht gelöscht werden.';

  @override
  String get kitchenUtensilInvalidWeight =>
      'Bitte gib ein Gewicht größer als 0 ein.';

  @override
  String kitchenUtensilDeleteQuestion(String name) {
    return '$name löschen?';
  }

  @override
  String get kitchenUtensilDeleteConsequence =>
      'Name, Gewicht und Foto sind dann weg.';

  @override
  String get kitchenUtensilDiscardNewQuestion => 'Utensil verwerfen?';

  @override
  String get kitchenUtensilDiscardNewConsequence =>
      'Wir speichern das Utensil nicht.';

  @override
  String get kitchenUtensilDiscardChangesConsequence =>
      'Das Utensil bleibt, wie es war.';

  @override
  String get kitchenUtensilIdentityRequired =>
      'Füge einen Namen oder ein Foto hinzu.';

  @override
  String get preparedMealTemplateImportReviewTitle => 'Rezept prüfen';

  @override
  String get preparedMealTemplateImportReviewInstructionsTitle =>
      'Kurze Anleitung';

  @override
  String get preparedMealTemplateImportReviewSavingAction => 'Speichert…';

  @override
  String preparedMealTemplatePortions(int count) {
    return '$count Portionen';
  }

  @override
  String get shoppingAddLineImportAction => 'Import';

  @override
  String get shoppingSheetAddToListAction => 'Auf die Liste';

  @override
  String get shoppingAddFavoritesTitle => 'Favoriten';

  @override
  String get shoppingImportTitle => 'Liste importieren';

  @override
  String get shoppingImportModeText => 'Text einfügen';

  @override
  String get shoppingImportModeScan => 'Zettel scannen';

  @override
  String get shoppingImportTextTitle => 'Füge deine Liste ein';

  @override
  String get shoppingImportTextHint =>
      'Aus einem Chat, einer Notiz oder einem Rezept, so wie sie ist. Wir lesen Artikel und Mengen heraus.';

  @override
  String get shoppingImportFieldHint => 'Milch\n2 Paprika\n500 g Hackfleisch';

  @override
  String shoppingImportLineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen eingefügt',
      one: '1 Zeile eingefügt',
      zero: 'Noch keine Zeile',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportClear => 'Leeren';

  @override
  String get shoppingImportPaste => 'Aus Zwischenablage einfügen';

  @override
  String get shoppingImportReadAction => 'Mit KI auslesen';

  @override
  String get shoppingImportScanTitle => 'Scanne deinen Zettel';

  @override
  String get shoppingImportScanHint =>
      'Wir lesen Handschrift, gedruckte Listen und Rezeptseiten. Danach prüfst du, was erkannt wurde.';

  @override
  String get shoppingImportScanAction => 'Scannen';

  @override
  String get shoppingImportScanFailed => 'Der Scan hat nicht geklappt.';

  @override
  String get shoppingImportReading => 'Wir lesen deine Liste …';

  @override
  String get shoppingImportReadFailed => 'Wir konnten die Liste nicht lesen.';

  @override
  String get shoppingImportNothingFound => 'Wir haben keine Artikel gefunden.';

  @override
  String get shoppingImportRetry => 'Erneut versuchen';

  @override
  String get shoppingImportReviewTitle => 'Erkannte Artikel';

  @override
  String shoppingImportFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artikel gefunden',
      one: '1 Artikel gefunden',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportReviewHint =>
      'Tippe auf einen Namen, um ihn zu ändern; Abgewähltes wird nicht übernommen.';

  @override
  String shoppingImportAlreadyListed(int count) {
    return 'Steht schon auf der Liste ($count×)';
  }

  @override
  String shoppingImportRowNote(String note) {
    return 'Notiz: $note';
  }

  @override
  String shoppingImportRowWithNote(String place, String note) {
    return '$place · Notiz: $note';
  }

  @override
  String shoppingImportQuantity(int count) {
    return '$count×';
  }

  @override
  String shoppingImportQuantityOnTop(int count) {
    return '+$count dazu';
  }

  @override
  String shoppingImportSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen überlesen:',
      one: '1 Zeile überlesen:',
    );
    return '$_temp0';
  }

  @override
  String shoppingImportAddAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artikel auf die Liste',
      one: '1 Artikel auf die Liste',
      zero: 'Nichts ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportRenameTitle => 'Name ändern';

  @override
  String get itemIconChangeTitle => 'Icon ändern';

  @override
  String get itemIconChangeQuestion => 'Welches Icon passt?';

  @override
  String get itemIconChangeDone => 'Fertig';

  @override
  String get itemIconChangeFailed =>
      'Das Icon konnte nicht gespeichert werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get shoppingListScopeHousehold => 'Haushalt';

  @override
  String get shoppingListScopePrivate => 'Privat';

  @override
  String get shoppingListScopeBoth => 'Beide';

  @override
  String shoppingListScopeCount(String scope, int count) {
    return '$scope · $count';
  }

  @override
  String get shoppingListScopeHouseholdHint =>
      'Geteilt mit allen in deinem Haushalt.';

  @override
  String get shoppingListScopePrivateHint => 'Nur du siehst diese Liste.';

  @override
  String get shoppingListScopeBothHint =>
      'Beide Listen zusammen, für einen Gang durch den Laden.';

  @override
  String get shoppingListAddAction => 'Artikel hinzufügen';

  @override
  String get shoppingListEmptyState => 'Noch nichts auf der Liste.';

  @override
  String get shoppingListAddFailedError =>
      'Artikel konnte nicht hinzugefügt werden. Bitte erneut versuchen.';

  @override
  String get shoppingListLoadFailed =>
      'Einkaufsartikel konnten nicht geladen werden.';

  @override
  String get shoppingListRetryAction => 'Erneut versuchen';

  @override
  String get shoppingListIncreaseQuantityAction => 'Menge erhöhen';

  @override
  String get shoppingListDecreaseQuantityAction => 'Menge verringern';

  @override
  String shoppingListOpenCount(int count) {
    return '$count offen';
  }

  @override
  String get shoppingListAtHome => 'Zuhause';

  @override
  String get shoppingListInShop => 'Im Laden';

  @override
  String get shoppingListAllRecipes => 'Alles';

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
  String get shoppingTileEditHint => 'Menge und Notiz ändern';

  @override
  String get shoppingTileRemoveHint => 'von der Liste nehmen';

  @override
  String get shoppingTrayInputHint => 'Was fehlt? z. B. Hack 500 g';

  @override
  String get shoppingTrayRecent => 'Zuletzt verwendet';

  @override
  String get shoppingTrayRunningOut => 'Geht aus';

  @override
  String shoppingTrayShowAll(int count) {
    return 'Alle $count';
  }

  @override
  String get shoppingTrayShowLess => 'Weniger';

  @override
  String get shoppingTrayRecentEmpty => 'Was du abhakst, liegt danach hier.';

  @override
  String get shoppingTrayFavoritesEmpty =>
      'Noch keine Favoriten. Tippe oben auf einen Artikel und speichere ihn als Favorit.';

  @override
  String get shoppingTrayRunningOutEmpty => 'Im Vorrat geht gerade nichts aus.';

  @override
  String get shoppingTrayUsedUp => 'Leer';

  @override
  String get shoppingTrayNew => 'neu';

  @override
  String shoppingTrayNeededOn(String day) {
    return 'Für $day';
  }

  @override
  String shoppingTrayOkAdds(String item) {
    return 'Mit OK auf die Liste: $item';
  }

  @override
  String get shoppingTrayExpand => 'Ablage aufklappen';

  @override
  String get shoppingTrayEnlarge => 'Ablage größer machen';

  @override
  String get shoppingTrayShrink => 'Ablage kleiner machen';

  @override
  String get shoppingShopHint => 'Antippen, was du eingepackt hast.';

  @override
  String get shoppingShopTakeBack => 'Zurückholen';

  @override
  String get shoppingShopAdd => 'Ergänzen';

  @override
  String get shoppingShopAllBought => 'Alles gekauft.';

  @override
  String get shoppingNoteLabel => 'Notiz, z. B. 500 g';

  @override
  String get shoppingNotePick250g => '250 g';

  @override
  String get shoppingNotePick500g => '500 g';

  @override
  String get shoppingNotePick1kg => '1 kg';

  @override
  String get shoppingSheetDone => 'Fertig';

  @override
  String get shoppingRecentDeleteAction => 'Löschen';

  @override
  String shoppingRecentDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get shoppingRecentDeleteMessage =>
      'Wir löschen den Artikel aus „Zuletzt verwendet“.';

  @override
  String get shoppingListTickOffHint => 'abhaken';

  @override
  String get shoppingListPutBackHint => 'zurück auf die Liste holen';

  @override
  String get shoppingDetailSeparator => ' · ';

  @override
  String shoppingListRemoveQuestion(String name) {
    return '$name von der Liste nehmen?';
  }

  @override
  String get shoppingListRemoveConsequence =>
      'Wir löschen den Eintrag von der Einkaufsliste.';

  @override
  String get shoppingListRemoveFromListAction => 'Von der Liste nehmen';

  @override
  String get shoppingPrivateListLoadFailed =>
      'Deine private Liste konnte nicht geladen werden.';

  @override
  String get shoppingListSaveFailed =>
      'Die Einkaufsliste konnte nicht gespeichert werden.';

  @override
  String get caloriesOcrFailed =>
      'Nährwertetikett konnte nicht erkannt werden.';

  @override
  String get caloriesOcrAppCheckThrottled =>
      'Nährwertscan ist vorübergehend blockiert. Bitte versuche es später erneut.';

  @override
  String get caloriesOcrRetakePhoto =>
      'Nicht alle Pflichtwerte der Nährwerttabelle waren sicher lesbar. Bitte fotografiere die ganze Tabelle scharf und ohne Spiegelung.';

  @override
  String get caloriesOcrRetakePhotoAction => 'Neues Foto';

  @override
  String get caloriesLoadFailed =>
      'Kalorien-Einträge konnten nicht geladen werden.';

  @override
  String get caloriesRetryAction => 'Erneut versuchen';

  @override
  String get caloriesAuthRequired =>
      'Bitte melde dich an, um Kalorien zu verwalten.';

  @override
  String get caloriesTodayAction => 'Heute';

  @override
  String get caloriesShiftGoalStartAction => 'Ziel gilt ab';

  @override
  String get caloriesCalculatorAction => 'Ziel neu berechnen';

  @override
  String get caloriesGoalSaveFailed =>
      'Kalorienziel konnte nicht gespeichert werden.';

  @override
  String get caloriesGoalStartDialogTitle => 'Ziel gilt ab';

  @override
  String get caloriesGoalStartDateLabel => 'Datum';

  @override
  String get caloriesGoalStartSaveFailed =>
      'Das Datum konnte nicht geändert werden.';

  @override
  String get caloriesCalculatorSheetTitle => 'Kalorienrechner';

  @override
  String get settingsGoalCalculatorSubtitle => 'Aus ein paar Angaben von dir';

  @override
  String caloriesCalculatorStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get caloriesCalculatorBackAction => 'Zurück';

  @override
  String get caloriesCalculatorNextAction => 'Weiter';

  @override
  String get caloriesCalculatorSexLabel => 'Geschlecht';

  @override
  String get caloriesCalculatorSexMale => 'Männlich';

  @override
  String get caloriesCalculatorSexFemale => 'Weiblich';

  @override
  String get caloriesCalculatorWeightLabel => 'Gewicht (kg)';

  @override
  String get caloriesCalculatorWeightEmpty => 'Bitte gib dein Gewicht ein.';

  @override
  String get caloriesCalculatorWeightInvalid =>
      'Bitte gib ein gültiges Gewicht ein.';

  @override
  String get caloriesCalculatorHeightLabel => 'Größe (cm)';

  @override
  String get caloriesCalculatorHeightEmpty => 'Bitte gib deine Größe ein.';

  @override
  String get caloriesCalculatorHeightInvalid =>
      'Bitte gib eine gültige Größe ein.';

  @override
  String get caloriesCalculatorAgeLabel => 'Alter (Jahre)';

  @override
  String get caloriesCalculatorAgeEmpty => 'Bitte gib dein Alter ein.';

  @override
  String caloriesCalculatorAgeInvalid(int minimum, int maximum) {
    return 'Bitte gib ein Alter von $minimum bis $maximum Jahren ein.';
  }

  @override
  String get caloriesCalculatorActivityLevelLabel => 'Aktivitätslevel (PAL)';

  @override
  String get caloriesCalculatorActivityLevelHelp =>
      'Wähle, was zu deinem Alltag passt. Training zählt über die Trainingstage extra.';

  @override
  String get caloriesCalculatorActivityLevelNoneTitle => 'Kaum aktiv';

  @override
  String get caloriesCalculatorActivityLevelNoneDescription =>
      'Büro, viel sitzen, wenige Schritte.';

  @override
  String get caloriesCalculatorActivityLevelLowTitle => 'Leicht aktiv';

  @override
  String get caloriesCalculatorActivityLevelLowDescription =>
      'Überwiegend sitzend, aber mit etwas Bewegung im Alltag.';

  @override
  String get caloriesCalculatorActivityLevelMediumTitle => 'Moderat aktiv';

  @override
  String get caloriesCalculatorActivityLevelMediumDescription =>
      'Viel auf den Beinen, im Beruf oder im Alltag.';

  @override
  String get caloriesCalculatorActivityLevelHighTitle => 'Sehr aktiv';

  @override
  String get caloriesCalculatorActivityLevelHighDescription =>
      'Körperlich aktiver Beruf mit viel Laufen und Tragen.';

  @override
  String get caloriesCalculatorActivityLevelExtremeTitle => 'Extrem aktiv';

  @override
  String get caloriesCalculatorActivityLevelExtremeDescription =>
      'Schwere körperliche Arbeit den ganzen Tag.';

  @override
  String get caloriesCalculatorGoalModeLabel => 'Zielmodus';

  @override
  String get caloriesCalculatorGoalModeLose => 'Abnehmen';

  @override
  String get caloriesCalculatorGoalModeMaintain => 'Halten';

  @override
  String get caloriesCalculatorGoalModeGain => 'Zunehmen';

  @override
  String get caloriesCalculatorGoalSpeedLabel =>
      'Zielgeschwindigkeit (kg/Woche)';

  @override
  String get caloriesCalculatorGoalSpeedHint =>
      'Zum Beispiel 0,25, 0,5 oder 0,75';

  @override
  String get caloriesCalculatorGoalSpeedEmpty =>
      'Bitte gib eine Zielgeschwindigkeit ein.';

  @override
  String get caloriesCalculatorGoalSpeedInvalid =>
      'Bitte gib eine gültige Zielgeschwindigkeit ein.';

  @override
  String get tdeeWeightStatTrend => 'Trendgewicht';

  @override
  String get caloriesCalculatorTargetWeightLabel => 'Zielgewicht (kg)';

  @override
  String get caloriesMaintainUntilTitle => 'Gewicht halten bis';

  @override
  String get caloriesMaintainUntilUnlimited =>
      'Unbegrenzt – bis du ein neues Ziel setzt';

  @override
  String get caloriesMaintainUntilChoose => 'Enddatum wählen';

  @override
  String get caloriesMaintainUntilClear => 'Enddatum entfernen';

  @override
  String get caloriesGoalReachedTitle => 'Ziel erreicht';

  @override
  String get caloriesGoalReachedBody =>
      'Du hast dein Zielgewicht erreicht. Möchtest du den aktuellen 7-Tage-Abschnitt fortsetzen oder jetzt ein neues Ziel setzen?';

  @override
  String get caloriesGoalReachedContinue => 'Abschnitt fortsetzen';

  @override
  String get caloriesGoalReachedNewGoal => 'Neues Ziel setzen';

  @override
  String get caloriesNewGoalTitle => 'Neues Ziel';

  @override
  String caloriesNewGoalStartsOn(String date) {
    return 'Tagesziel ab $date';
  }

  @override
  String caloriesNewGoalTdee(String kcal) {
    return 'Berechneter Verbrauch $kcal kcal';
  }

  @override
  String caloriesNewGoalTargetDetail(String weight, String mode) {
    return 'Aktuelles Gewicht: $weight kg · $mode';
  }

  @override
  String get caloriesNewGoalTargetLabel => 'Zielgewicht';

  @override
  String get caloriesTrainingDaysTitle =>
      'Trainingstage und Kalorienverteilung';

  @override
  String get caloriesTrainingDaysHint =>
      'Jede Einheit zählt zum Verbrauch und landet auf ihrem Trainingstag.';

  @override
  String get caloriesTrainingDaysPickLabel => 'Trainingstage wählen';

  @override
  String get caloriesTrainingDaysKcalLabel => 'Kalorien pro Einheit';

  @override
  String get caloriesTrainingDaysNoOffset => 'Nicht mitzählen';

  @override
  String caloriesTrainingDaysTrainingResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return 'Training ($_temp0)';
  }

  @override
  String caloriesTrainingDaysRestResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return 'Ruhetag ($_temp0)';
  }

  @override
  String get caloriesCalculatorResultsTitle => 'Ergebnisse';

  @override
  String get caloriesCalculatorBmrLabel => 'Grundumsatz';

  @override
  String get caloriesCalculatorTdeeLabel => 'Erhaltungskalorien';

  @override
  String get caloriesCalculatorDailyGoalLabel => 'Tägliches Kalorienziel';

  @override
  String get caloriesCalculatorGoalStartLabel => 'Zielstart';

  @override
  String get caloriesCalculatorGoalStartHint =>
      'Dein Kalorienziel-Verlauf beginnt ab diesem Tag.';

  @override
  String get caloriesCalculatorGoalStartChangeAction => 'Ändern';

  @override
  String caloriesCalculatorMinimumGoalWarning(int minimumKcal) {
    return 'Beim Abnehmen darf das tägliche Ziel nicht unter $minimumKcal kcal fallen. Das Ergebnis wurde auf dieses Minimum begrenzt.';
  }

  @override
  String get caloriesCalculatorSaveAction => 'Ziel speichern';

  @override
  String get caloriesCalculatorSaveFailed =>
      'Das berechnete Kalorienziel konnte nicht gespeichert werden.';

  @override
  String get caloriesGoalStartFoodTrackingTitle =>
      'Hast du dein Essen heute eingetragen?';

  @override
  String caloriesGoalStartFoodTrackingBody(int entryCount) {
    return 'Ich habe heute $entryCount Essenseinträge gefunden. Soll heute als voller Tag mit Einträgen für dieses neue Ziel zählen?';
  }

  @override
  String get caloriesGoalStartNoFoodTrackingTitle =>
      'Heute kein Essen eingetragen';

  @override
  String get caloriesGoalStartNoFoodTrackingBody =>
      'Heute wird ein Starter-Tag. Dein neues Ziel startet jetzt, aber das wöchentliche Lernen startet morgen.';

  @override
  String get caloriesGoalStartFoodTrackingNoAction => 'Frisch starten';

  @override
  String get caloriesGoalStartFoodTrackingYesAction => 'Heute mitzählen';

  @override
  String get caloriesGoalStartFoodTrackingOkAction => 'OK';

  @override
  String get caloriesLearnedTdeeSheetTitle =>
      'Berechneter Verbrauch: Ziel neu berechnen';

  @override
  String get caloriesLearnedTdeeSheetSubtitle =>
      'Verwende deinen letzten erfolgreichen 7-Tage-Rückblick statt einer Aktivitätsschätzung.';

  @override
  String get caloriesLearnedTdeeLabel => 'Berechneter Verbrauch';

  @override
  String get caloriesLearnedTdeeResultLabel => 'Neues Tagesziel';

  @override
  String get caloriesLearnedTdeeUseProfileResetAction =>
      'Auf Profil zurücksetzen';

  @override
  String get caloriesLearnedTdeeSaveFailed =>
      'Das Ziel aus dem berechneten Verbrauch konnte nicht gespeichert werden.';

  @override
  String get caloriesLearnedTdeeRunRestartFailed =>
      'Ziel gespeichert, aber der Abschnitt konnte nicht neu starten.';

  @override
  String get caloriesWeeklyCheckInDialogTitle => '7-Tage-Rückblick';

  @override
  String get caloriesWeeklyCheckInDialogBlockedBody =>
      'Uns fehlen noch ein paar Daten, bevor diese Wochenzusammenfassung vollständig ist.';

  @override
  String get caloriesWeeklyCheckInDialogLowConfidence =>
      'Niedrige Sicherheit: Es lagen nur Start- und Endgewicht vor.';

  @override
  String get caloriesWeeklyCheckInBlockedUnstableWeight =>
      'Die Gewichtsdaten waren diese Woche zu unruhig für eine verlässliche Berechnung des Verbrauchs. Füge gleichmäßigere Wiegewerte hinzu und versuche es erneut.';

  @override
  String get caloriesWeeklyCheckInLaterAction => 'Später';

  @override
  String get caloriesWeeklyCheckInApplyFailed =>
      'Der 7-Tage-Rückblick konnte nicht geschlossen werden.';

  @override
  String get caloriesWeeklyCheckInHintReadyTitle => 'Rückblick bereit';

  @override
  String get caloriesWeeklyCheckInHintReadyBody =>
      'Deine letzten 7 abgeschlossenen Tage sind bereit zur Prüfung.';

  @override
  String get caloriesWeeklyCheckInHintBlockedTitle => 'Rückblick braucht Daten';

  @override
  String get caloriesWeeklyCheckInHintBlockedBody =>
      'Ergänze fehlende Aufnahme- oder Gewichtsdaten, um die Zusammenfassung zu vervollständigen.';

  @override
  String get caloriesWeeklyCheckInHintContinueAction => 'Fortsetzen';

  @override
  String get caloriesWeeklyCheckInHintStaleTitle => 'Ziel wird alt';

  @override
  String get caloriesWeeklyCheckInHintStaleBody =>
      'Nutze den nächsten Rückblick, damit dein Ziel aktuell bleibt.';

  @override
  String get caloriesWeeklyCheckInHintUrgentTitle =>
      'Ziel braucht Aktualisierung';

  @override
  String get caloriesWeeklyCheckInHintUrgentBody =>
      'Du verwendest schon länger ältere Zieldaten.';

  @override
  String get caloriesWeeklyCheckInRedoAction => 'Rückblick wiederholen';

  @override
  String get caloriesWeeklyCheckInShowAgainAction =>
      '7-Tage-Rückblick anzeigen';

  @override
  String get caloriesWeeklyCheckInShowAgainFailed =>
      'Der 7-Tage-Rückblick konnte nicht erneut geöffnet werden.';

  @override
  String get caloriesWeeklyCheckInSkipDayAction =>
      'Tag als ausgelassen markieren';

  @override
  String get caloriesWeeklyCheckInUnskipDayAction =>
      'Ausgelassen-Markierung entfernen';

  @override
  String get caloriesWeeklyCheckInAutoAdjustedHint =>
      'Ziel durch 7-Tage-Rückblick aktualisiert:';

  @override
  String get caloriesWeeklyCheckInTrackMissingWeightAction =>
      'Fehlendes Gewicht eintragen';

  @override
  String get caloriesWeeklyCheckInBlockedMissingIntake =>
      'Mindestens ein Tag in diesem Zeitraum hat noch keine Aufnahme. Trage ihn ein oder markiere 1 oder 2 leere Tage als ausgelassen.';

  @override
  String get caloriesWeeklyCheckInBlockedTooManyMissingIntake =>
      'Dieser Zeitraum hat 3 oder mehr fehlende Aufnahmetage. Wir behalten dein letztes gelerntes Ziel, bis du wieder mehr vollständige Tage eingetragen hast.';

  @override
  String get caloriesWeeklyCheckInBlockedSkippedWithoutAverage =>
      'Ein ausgelassener Tag braucht frühere eingetragene Aufnahme im selben Zeitraum, bevor wir ihn schätzen können.';

  @override
  String caloriesWeeklyCheckInBlockedMissingStartWeightOn(Object date) {
    return 'Füge ein Gewicht für den ersten Tag dieses Zeitraums ($date) hinzu, um fortzufahren.';
  }

  @override
  String caloriesWeeklyCheckInBlockedMissingEndWeightOn(Object date) {
    return 'Füge ein Gewicht für den letzten Tag dieses Zeitraums ($date) hinzu, um fortzufahren.';
  }

  @override
  String caloriesWeeklyCheckInBlockedMissingWeightDates(Object dates) {
    return 'Füge Gewichte für diese Daten hinzu, um fortzufahren: $dates.';
  }

  @override
  String get caloriesDebugActionsTooltip => 'Kalorien-Debug-Aktionen';

  @override
  String get caloriesDebugDumpAction => 'Kalorien-Debug-TXT herunterladen';

  @override
  String get caloriesDebugDumpSaveDialogTitle => 'Kalorien-Debug-TXT speichern';

  @override
  String caloriesDebugDumpPrinted(int rowCount) {
    return 'Kalorien-Debug-TXT heruntergeladen ($rowCount Zeilen).';
  }

  @override
  String get caloriesDebugDumpCanceled =>
      'Kalorien-Debug-TXT-Download abgebrochen.';

  @override
  String get caloriesDebugDumpFailed =>
      'Kalorien-Debug-TXT konnte nicht heruntergeladen werden.';

  @override
  String get caloriesSettingsDebugDumpAction =>
      'Kalorien-Einstellungen als JSON ausgeben';

  @override
  String caloriesSettingsDebugDumpPrinted(int entryCount) {
    return 'Kalorien-Einstellungen-Debug-Ausgabe gedruckt ($entryCount Zieleinträge).';
  }

  @override
  String get caloriesSettingsDebugDumpFailed =>
      'Kalorien-Einstellungen-Debug-Ausgabe konnte nicht gedruckt werden.';

  @override
  String get caloriesWeeklyCheckInDebugDumpAction =>
      'Rückblick-Status ausgeben';

  @override
  String get caloriesWeeklyCheckInDebugDumpPrinted =>
      'Rückblick-Debug-Ausgabe gedruckt.';

  @override
  String get caloriesWeeklyCheckInDebugDumpFailed =>
      'Rückblick-Debug-Ausgabe konnte nicht gedruckt werden.';

  @override
  String burnWeekPracticeDayBadge(Object date) {
    return 'Übungstag · zählt ab $date';
  }

  @override
  String get caloriesProteinLabel => 'Eiweiß';

  @override
  String get caloriesCarbsLabel => 'Kohlenhydrate';

  @override
  String get caloriesCarbsShortLabel => 'KH';

  @override
  String get caloriesFatLabel => 'Fett';

  @override
  String diaryWeightDialogTitle(String date) {
    return 'Gewicht für $date setzen';
  }

  @override
  String get diaryWeightSaveAction => 'Speichern';

  @override
  String get diaryWeightSaveFailed =>
      'Gewicht konnte nicht gespeichert werden.';

  @override
  String get caloriesRemoveEntryAction => 'Eintrag entfernen';

  @override
  String get caloriesRemoveEntryDialogTitle => 'Eintrag entfernen';

  @override
  String get caloriesRemoveEntryDialogMessage =>
      'Möchtest du das Nahrungsmittel wieder in den Vorrat zurücklegen?';

  @override
  String get caloriesRemoveEntryPreparedMealMessage =>
      'Möchtest du die Mahlzeit wieder in den Vorrat zurücklegen?';

  @override
  String get caloriesRemoveEntryOnlyAction => 'Nur aus Tagebuch löschen';

  @override
  String get caloriesRemoveAndRestoreAction => 'In den Vorrat zurücklegen';

  @override
  String get caloriesReturnPreparedMealFailed =>
      'Die Mahlzeit konnte nicht zurück in den Vorrat gelegt werden.';

  @override
  String get caloriesDeleteRestoreFailed =>
      'Das Nahrungsmittel konnte nicht zurück in den Vorrat gelegt werden.';

  @override
  String get caloriesMissingInventorySourceDialogTitle =>
      'Nahrungsmittel nicht mehr im Vorrat';

  @override
  String caloriesMissingInventorySourceDialogMessage(String name) {
    return '\"$name\" ist nicht mehr im Vorrat und kann nicht zurückgelegt werden. Nur aus dem Tagebuch löschen?';
  }

  @override
  String get caloriesDeleteDiaryOnlyConfirmAction => 'Aus Tagebuch löschen';

  @override
  String caloriesRemoveEntryQuestion(String name) {
    return '$name entfernen?';
  }

  @override
  String get caloriesRemoveEntryConsequence =>
      'Wir löschen den Eintrag aus dem Tagebuch.';

  @override
  String get caloriesDeleteFailed => 'Eintrag konnte nicht gelöscht werden.';

  @override
  String get caloriesAddEntryTitle => 'Kalorien-Eintrag hinzufügen';

  @override
  String get caloriesEntryDetailsTitle => 'Kalorien-Eintragsdetails';

  @override
  String get caloriesEntryUpdatedMessage => 'Eintrag aktualisiert';

  @override
  String get caloriesNutritionTableEnergy => 'Brennwert';

  @override
  String get caloriesUnitKilojoule => 'kJ';

  @override
  String get caloriesNutritionTableSaturatedFat =>
      'davon gesättigte Fettsäuren';

  @override
  String get caloriesNutritionTablePolyunsaturatedFat =>
      'davon mehrfach ungesättigte Fettsäuren';

  @override
  String get caloriesNutritionTableSugar => 'davon Zucker';

  @override
  String get caloriesNutritionTableFiber => 'Ballaststoffe';

  @override
  String get caloriesNutritionTableSalt => 'Salz';

  @override
  String caloriesNutritionTableAtLeast(String value) {
    return 'mind. $value';
  }

  @override
  String get caloriesEntryDeletedMessage => 'Eintrag entfernt';

  @override
  String get caloriesEntryReturnedToInventoryMessage => 'Zurück im Vorrat';

  @override
  String get caloriesEatAgainMissedStockMessage =>
      'Nochmal eingetragen. Dein Vorrat hat nicht gereicht und ist jetzt leer.';

  @override
  String get diaryEntryDiscardConsequence => 'Der Eintrag bleibt, wie er war.';

  @override
  String get diaryEntryAgainAction => 'Nochmal eintragen';

  @override
  String get diaryEntryMoveAction => 'Verschieben';

  @override
  String get diaryMoveDayTitle => 'Verschieben auf';

  @override
  String diaryMovedToMeal(String name, String meal) {
    return '$name zum $meal verschoben';
  }

  @override
  String diaryMovedToDay(String name, String day) {
    return '$name auf den $day verschoben';
  }

  @override
  String diaryMovedToToday(String name) {
    return '$name auf heute verschoben';
  }

  @override
  String caloriesEntryPer100Label(String unit) {
    return 'Je 100 $unit';
  }

  @override
  String get caloriesEntryAmountStockExhaustedMessage =>
      'Menge geändert. Dein Vorrat hat nicht gereicht und ist jetzt leer.';

  @override
  String get caloriesEntryAmountSourceMissingMessage =>
      'Menge geändert. Das Produkt ist nicht mehr in deinem Vorrat.';

  @override
  String get caloriesEntryNotFound => 'Eintrag wurde nicht gefunden.';

  @override
  String get caloriesEntryNameLabel => 'Name';

  @override
  String get caloriesEntryBrandLabel => 'Marke (optional)';

  @override
  String get caloriesEntryMealLabel => 'Mahlzeit';

  @override
  String get caloriesEntryAmountLabel => 'Verzehrte Menge';

  @override
  String get caloriesEntryUnitLabel => 'Einheit';

  @override
  String get caloriesPer100SectionTitle => 'Nährwerte pro 100';

  @override
  String get caloriesPer100KcalLabel => 'Brennwert (kcal)';

  @override
  String get caloriesPer100ProteinLabel => 'Eiweiß (g)';

  @override
  String get caloriesPer100CarbsLabel => 'Kohlenhydrate (g)';

  @override
  String get caloriesPer100FatLabel => 'Fett (g)';

  @override
  String get inventoryReceiptReviewManualAddNutritionAction =>
      'Weitere Nährwerte eintragen';

  @override
  String get caloriesEntryDateTimeLabel => 'Datum und Uhrzeit';

  @override
  String get caloriesSaveEntryAction => 'Speichern';

  @override
  String get caloriesSaveFailed => 'Eintrag konnte nicht gespeichert werden.';

  @override
  String get caloriesRequiredField => 'Pflichtfeld';

  @override
  String get caloriesInvalidNumber => 'Bitte gültige Zahlen eingeben.';

  @override
  String get caloriesPositiveNumberValidation =>
      'Bitte eine Zahl größer als null eingeben.';

  @override
  String get caloriesNonNegativeNumberValidation =>
      'Bitte eine Zahl größer oder gleich null eingeben.';

  @override
  String get caloriesMealBreakfast => 'Frühstück';

  @override
  String get caloriesMealLunch => 'Mittagessen';

  @override
  String get caloriesMealDinner => 'Abendessen';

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
  String get diaryTodayTitle => 'Heute';

  @override
  String get diaryJumpToTodayAction => 'Zu heute springen';

  @override
  String get diaryYesterdayTitle => 'Gestern';

  @override
  String get diaryTomorrowTitle => 'Morgen';

  @override
  String get diaryDayAfterTomorrowTitle => 'Übermorgen';

  @override
  String diaryDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String diaryInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String diaryDateLine(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get diaryDayTypeTraining => 'Trainingstag';

  @override
  String get diaryDayTypeNormal => 'Normaler Tag';

  @override
  String get diaryDayTypePause => 'Pausentag';

  @override
  String get diaryDayTypeTrainingShort => 'Training';

  @override
  String get diaryDayTypeNormalShort => 'Normal';

  @override
  String get diaryDayTypePauseShort => 'Pause';

  @override
  String get diaryMealsLoadFailed => 'Mahlzeiten konnten nicht geladen werden';

  @override
  String get diaryQuickEatSourceBarcode => 'Barcode';

  @override
  String get diaryQuickEatSourceManualSearch => 'Suche';

  @override
  String get diaryQuickEatSourceAi => 'Mit KI schätzen';

  @override
  String get diaryQuickEatInventoryTitle => 'Aus Vorrat essen';

  @override
  String get diaryQuickEatInventoryEmpty => 'Kein verfügbares Essen im Vorrat.';

  @override
  String get diaryQuickEatSourceQuickEntry => 'Schnell';

  @override
  String get diaryQuickEntryDefaultName => 'Schnelleintrag';

  @override
  String get diaryQuickEntryKcalLabel => 'Kalorien';

  @override
  String get diaryQuickEntryValuesHeader => 'Gegessen';

  @override
  String get diaryQuickEntryKcalMissing => 'Noch offen: Kalorien';

  @override
  String get diaryQuickEntryAiHint =>
      'Fehlende Nährwerte zählen als 0 g. Die KI-Schätzung ist genauer.';

  @override
  String get diaryQuickEntryDiscardQuestion => 'Schnelleintrag verwerfen?';

  @override
  String get diaryQuickEntryDiscardConsequence =>
      'Wir speichern den Eintrag nicht.';

  @override
  String get diaryQuickEntryAiAction => 'Lieber mit KI schätzen';

  @override
  String diaryPlanSavedFor(String day) {
    return 'Für $day geplant';
  }

  @override
  String get diaryPlanSavedToday => 'heute';

  @override
  String get diaryPlanSavedTomorrow => 'morgen';

  @override
  String get diaryPlanSaved => 'Für den Tag geplant';

  @override
  String diaryPlanDeleted(String name) {
    return '$name aus dem Plan entfernt';
  }

  @override
  String get diaryPlanDeleteFailed => 'Plan konnte nicht gelöscht werden';

  @override
  String get diaryPlanSaveAction => 'Plan speichern';

  @override
  String get diaryPlanChanged => 'Plan geändert';

  @override
  String get diaryPlanChangeFailed => 'Plan konnte nicht geändert werden';

  @override
  String get diaryPlanCopyAction => 'Auch planen für…';

  @override
  String get diaryPlanCopyTitle => 'Auch planen für';

  @override
  String diaryPlanCopyRange(String month) {
    return '$month · 2 Wochen';
  }

  @override
  String get diaryPlanCopyPlannedLegend => '• schon geplant';

  @override
  String diaryPlanCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage planen',
      one: '1 Tag planen',
      zero: 'Tage wählen',
    );
    return '$_temp0';
  }

  @override
  String diaryPlanCopyConfirmKcal(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage planen',
      one: '1 Tag planen',
    );
    return '$_temp0 · $kcal kcal';
  }

  @override
  String diaryPlanCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count weiteren Tagen geplant',
      one: 'An 1 weiteren Tag geplant',
    );
    return '$_temp0';
  }

  @override
  String get diaryMealCopyLine => 'Mahlzeit kopieren';

  @override
  String get diaryMealCopyAction => 'Als Plan kopieren';

  @override
  String get diaryMealCopyPickMeal => 'Mahlzeit wählen';

  @override
  String get diaryMealCopyDaysLabel => 'Auf welche Tage';

  @override
  String get diaryPlanCopyFailed => 'Pläne konnten nicht gespeichert werden';

  @override
  String get diaryPlanSemanticsLabel => 'Plan';

  @override
  String get diaryPlanAcceptAction => 'Wie geplant gegessen';

  @override
  String get diaryPlanAcceptedWithoutStock =>
      'Eingetragen – nicht mehr im Vorrat';

  @override
  String get diaryPlanAcceptedRecipe => 'Eingetragen – Vorrat nicht abgezogen';

  @override
  String get diaryPlanAcceptFailed => 'Plan konnte nicht eingetragen werden';

  @override
  String get diaryPlanRemoveAction => 'Aus Plan entfernen';

  @override
  String diaryOverduePlansHint(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offene Pläne an $count Tagen, zuletzt $day',
      one: 'Offene Pläne vom $day',
    );
    return '$_temp0';
  }

  @override
  String diaryPlanAcceptFromHint(String date) {
    return 'Geht erst am $date';
  }

  @override
  String get diaryPlanAcceptAllAction => 'Alle wie geplant gegessen';

  @override
  String diaryPlansAccepted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pläne gegessen',
      one: '1 Plan gegessen',
    );
    return '$_temp0';
  }

  @override
  String diaryPlansAcceptedPartly(int eaten, int total) {
    return '$eaten von $total Plänen gegessen';
  }

  @override
  String diaryPlansAcceptedWithoutStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pläne gegessen – nicht alles aus dem Vorrat',
      one: '1 Plan gegessen – nicht alles aus dem Vorrat',
    );
    return '$_temp0';
  }

  @override
  String get diaryPlanAcceptMealInPot =>
      'Erst das Gericht als „Gekocht“ eintragen';

  @override
  String get diaryPlanAcceptMealGone => 'Das Gericht ist nicht mehr im Vorrat';

  @override
  String get diaryPlanAcceptNutritionPending =>
      'Erst die offenen Zeilen des Gerichts füllen';

  @override
  String get diaryPlanAcceptRecipePending =>
      'Das Rezept hat noch keine Nährwerte.';

  @override
  String get diaryPlanNutritionPending => 'kcal offen';

  @override
  String get diaryPlanRowEstimatedNotCooked => 'Geschätzt, noch nicht gekocht';

  @override
  String get diaryPlanRowCookedInStock => 'Gekocht, im Vorrat';

  @override
  String get diaryPlanTakeAmountTitle => 'Wie viel hast du genommen?';

  @override
  String get diaryPlanLogAction => 'Eintragen';

  @override
  String get diaryPlanShortTag => 'Fehlt im Vorrat';

  @override
  String get diaryPlanMealQuestion => 'Zu welcher Mahlzeit?';

  @override
  String get diaryPlanSectionTitle => 'Geplant';

  @override
  String diaryPlanForMeal(String meal) {
    return 'Für $meal planen';
  }

  @override
  String diaryPlanForMealDone(String meal) {
    return 'Für $meal geplant';
  }

  @override
  String diaryMoveToMeal(String meal) {
    return 'Zum $meal verschieben';
  }

  @override
  String diaryMoveToMealDone(String meal) {
    return 'Zum $meal verschoben';
  }

  @override
  String diaryDropHint(String action) {
    return 'Loslassen: $action';
  }

  @override
  String get diaryIntroTitle => 'So geht dein Tagebuch';

  @override
  String get diaryIntroPlannedTitle => 'Geplantes steht oben';

  @override
  String get diaryIntroPlannedText =>
      'Was du planst, landet zuerst im Abschnitt „Geplant“.';

  @override
  String get diaryIntroDragTitle => 'Halten und ziehen';

  @override
  String get diaryIntroDragText =>
      'So kommt es zu einer Mahlzeit. Das geht auch mit Gegessenem.';

  @override
  String get diaryIntroEatenTitle => 'Gegessen? Haken antippen';

  @override
  String get diaryIntroEatenText => 'Erst dann zählt es als gegessen.';

  @override
  String get diaryIntroConfirm => 'Verstanden';

  @override
  String get diaryPlanMealPrepTag => 'Vorgekocht';

  @override
  String get diaryDashboardDone => 'Fertig';

  @override
  String get diaryDashboardTileKcal => 'Kalorien';

  @override
  String get diaryDashboardKcalModeNumber => 'Zahl';

  @override
  String get diaryDashboardKcalModeBar => 'Balken';

  @override
  String get diaryDashboardKcalModeRing => 'Ring';

  @override
  String get diaryDashboardTileMacros => 'Nährwerte';

  @override
  String get diaryDashboardMacrosModeBars => 'Balken';

  @override
  String get diaryDashboardMacrosModeRings => 'Ringe';

  @override
  String get diaryDashboardMacrosModeNumbers => 'Zahlen';

  @override
  String get diaryDashboardMacroProteinShort => 'E';

  @override
  String get diaryDashboardMacroCarbsShort => 'K';

  @override
  String get diaryDashboardMacroFatShort => 'F';

  @override
  String get diaryDashboardResetQuestion => 'Kachel-Anordnung zurücksetzen?';

  @override
  String get diaryDashboardResetConsequence =>
      'Wir löschen deine Anordnung und zeigen die Kacheln wie am Anfang.';

  @override
  String get diaryDashboardReset => 'Zurücksetzen';

  @override
  String get diaryDashboardAddTile => 'Kachel hinzufügen';

  @override
  String get diaryDashboardTileMeals => 'Mahlzeiten';

  @override
  String get diaryDashboardMealsModeBars => 'Balken';

  @override
  String get diaryDashboardMealsModeList => 'Liste';

  @override
  String get diaryDashboardTileEntries => 'Essensliste';

  @override
  String get diaryDashboardTileOverdue => 'Offene Pläne';

  @override
  String get diaryDashboardOverdueModeCount => 'Anzahl';

  @override
  String get diaryDashboardOverdueModeDays => 'Tage';

  @override
  String diaryDashboardOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage mit offenen Plänen',
      one: 'Tag mit offenen Plänen',
    );
    return '$_temp0';
  }

  @override
  String get diaryDashboardOverdueNone => 'Keine offenen Pläne';

  @override
  String get diaryDashboardSaveFailed =>
      'Kachel-Anordnung konnte nicht gespeichert werden.';

  @override
  String get diaryDashboardTileLoadFailed =>
      'Kachel konnte nicht geladen werden.';

  @override
  String get diaryDashboardResizeTile => 'Größe ändern';

  @override
  String get diaryDashboardTileDayType => 'Tagesart';

  @override
  String get diaryDashboardModeIcon => 'Symbol';

  @override
  String get diaryDashboardModeToggle => 'Knöpfe';

  @override
  String diaryDayTypeTileSemantics(String type) {
    return '$type, tippen wechselt Training';
  }

  @override
  String get diaryDashboardHideTile => 'Ausblenden';

  @override
  String get diaryDashboardTileBackground => 'Hintergrund';

  @override
  String get diaryDashboardStackCreate => 'Stapel erstellen';

  @override
  String get diaryDashboardStackAdd => 'Zum Stapel';

  @override
  String get diaryDashboardModesLabel => 'Ansicht';

  @override
  String get diaryEntriesViewPictures => 'Mit Bildern';

  @override
  String get diaryEntriesViewTable => 'Tabelle';

  @override
  String get diaryDashboardTileWeight => 'Gewicht';

  @override
  String get diaryDashboardWeightModeNumber => 'Zahl';

  @override
  String get diaryDashboardWeightModeSparkline => 'Verlauf';

  @override
  String diaryDashboardWeightPerWeek(String kg) {
    return '$kg kg/Woche';
  }

  @override
  String get diaryDashboardTileTdee => 'Verbrauch';

  @override
  String get diaryDashboardTdeeModeNumber => 'Zahl';

  @override
  String get diaryDashboardTdeeModeCompare => 'Gegen das Ziel';

  @override
  String get diaryDashboardTdeePerDay => 'Verbrauch pro Tag';

  @override
  String get diaryDashboardTdeeDeficit => 'Defizit';

  @override
  String get diaryDashboardTdeeSurplus => 'Überschuss';

  @override
  String diaryDashboardTdeeAgainst(String goal, String tdee) {
    return 'Ziel $goal · Verbrauch $tdee';
  }

  @override
  String get diaryDashboardSizesLabel => 'Größe';

  @override
  String diaryDashboardSizeLabel(int columns, int rows) {
    return '$columns×$rows';
  }

  @override
  String get diaryDashboardSizeWide => 'Ganze Breite';

  @override
  String get diaryDashboardEditHint =>
      'Kachel antippen für Optionen · halten zum Verschieben';

  @override
  String get diaryDashboardTileBudget => 'Tagesbudget';

  @override
  String get diaryDashboardMainTilesLabel => 'Hauptkacheln';

  @override
  String get diaryDashboardExtraTilesLabel => 'Zusatzkacheln';

  @override
  String get diaryBalanceLoadFailed => 'Balance konnte nicht geladen werden';

  @override
  String get diaryBalanceEatenLabel => 'Gegessen';

  @override
  String get diaryBalanceLeftLabel => 'Übrig';

  @override
  String get diaryBalanceAfterPlanChip => 'Nach Plan';

  @override
  String get diaryBalanceLeftAfterPlanLabel => 'Übrig nach Plan';

  @override
  String get diaryMealsEmptyTitle => 'Noch nichts gegessen';

  @override
  String get diaryMealsEmptyHint =>
      'Über „Essen“ unten per Barcode, Vorrat, Suche oder KI eintragen.';

  @override
  String get diaryMealsPlanEmptyTitle => 'Noch nichts geplant';

  @override
  String get diaryMealsPlanEmptyHint =>
      'Über „Essen“ unten trägst du ein, was du an diesem Tag essen willst.';

  @override
  String get diaryMealPageWithPlanned => 'Mit Geplantem';

  @override
  String get diaryMealPageAdd => 'Hinzufügen';

  @override
  String diaryMealPageKcalPlanned(String kcal) {
    return '+$kcal geplant';
  }

  @override
  String get diaryMealPageEatAll => 'Alle essen';

  @override
  String get diaryMealPageEmpty => 'Noch nichts eingetragen';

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
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get progressScopeThisGoal => 'Dieses Ziel';

  @override
  String get progressScopeEarlier => 'Frühere';

  @override
  String progressGoalTime(String start, String end) {
    return '$start bis $end';
  }

  @override
  String get progressTileWeight => 'Gewicht';

  @override
  String get progressTileTdee => 'Verbrauch';

  @override
  String get progressTileWeek => 'Dieser Abschnitt';

  @override
  String get progressTilePhotos => 'Fotos';

  @override
  String get progressTileTraining => 'Trainingstage';

  @override
  String progressPace(String kg) {
    return '$kg kg pro Woche';
  }

  @override
  String progressWayLeft(String kg, String target) {
    return 'noch $kg kg bis $target';
  }

  @override
  String progressWayBack(String kcal) {
    return 'Zum Ziel: $kcal kcal am Tag';
  }

  @override
  String get progressWayReached => 'Ziel erreicht';

  @override
  String get progressWayMaintain => 'Gewicht halten';

  @override
  String progressWayArrival(String date) {
    return 'um den $date';
  }

  @override
  String progressWayTarget(String kg) {
    return '$kg kg';
  }

  @override
  String progressWayTargetLine(String kg) {
    return 'Ziel $kg kg';
  }

  @override
  String progressWayFromTo(String from, String to) {
    return '$from → $to kg';
  }

  @override
  String get progressWayEmpty =>
      'Trag dein Gewicht ein, dann zeichnen wir deinen Weg.';

  @override
  String get progressWayLabel =>
      'Gewicht vom Start bis heute und der Weg zum Ziel';

  @override
  String get progressTdeeFairlySure => 'ziemlich sicher';

  @override
  String get progressTdeeGettingSurer => 'wird sicherer';

  @override
  String get progressTdeeUnsure => 'noch unsicher';

  @override
  String progressTdeeNotWeighed(String days) {
    return 'unsicher: $days Tage nicht gewogen';
  }

  @override
  String progressTdeeOnDay(String date) {
    return 'am $date';
  }

  @override
  String get progressTdeeFirstGoal =>
      'Der Wert beginnt mit deinem ersten Ziel.';

  @override
  String get progressTdeeLabel =>
      'Verbrauch im Verlauf. Je schmaler die Fläche, desto sicherer.';

  @override
  String progressWeekPerDay(String kcal) {
    return 'am Tag, Ziel $kcal';
  }

  @override
  String progressWeekToday(String kcal) {
    return 'heute, Ziel $kcal';
  }

  @override
  String get progressWeekNoGoal => 'am Tag';

  @override
  String progressPhotoChange(String kg, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: '1 Woche',
      zero: 'weniger als 1 Woche',
    );
    return '$kg kg, $_temp0';
  }

  @override
  String get progressPhotosNone => 'Noch keine Fotos';

  @override
  String get progressTrainingAgainst => 'gegen normale Tage';

  @override
  String get progressTrainingNoTraining =>
      'Noch keine Trainingstage mit Essen im Tagebuch.';

  @override
  String get progressTrainingNoNormal =>
      'Noch keine normalen Tage mit Essen im Tagebuch.';

  @override
  String get progressDetailWeightLabel =>
      'Gewicht im Verlauf: Trend und Wiegungen';

  @override
  String get progressDetailTrendInPeriod => 'Trend im Zeitraum';

  @override
  String progressDetailTrend(String kg) {
    return 'Trend $kg kg';
  }

  @override
  String get progressDetailNotWeighed => 'Trend, nicht gewogen';

  @override
  String get progressDetailNoWeights => 'Keine Gewichte in diesem Zeitraum.';

  @override
  String get progressLegendTrend => 'Trend';

  @override
  String get progressLegendWeighed => 'gewogen';

  @override
  String get progressLegendTdee => 'Verbrauch';

  @override
  String get progressLegendLikely => 'wahrscheinlich';

  @override
  String get progressLegendEaten => 'gegessen am Tag (Wochenschnitt)';

  @override
  String get progressPeriodThreeMonths => '3 Monate';

  @override
  String get progressPeriodBack => 'Früherer Zeitraum';

  @override
  String get progressPeriodOn => 'Späterer Zeitraum';

  @override
  String progressDetailToTarget(String kg) {
    return 'Bis $kg kg';
  }

  @override
  String progressDetailLeft(String kg) {
    return 'noch $kg kg';
  }

  @override
  String progressDetailLeftBy(String kg, String date) {
    return 'noch $kg kg, um den $date';
  }

  @override
  String progressDetailTodayAt(String time) {
    return 'Heute, $time';
  }

  @override
  String progressDetailDayAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get progressDetailToday => 'Heute';

  @override
  String progressDetailLikely(String low, String high) {
    return 'wahrscheinlich $low bis $high';
  }

  @override
  String get progressDetailEatenPerDay => 'Gegessen am Tag';

  @override
  String get progressDetailEatenOnDay => 'Gegessen';

  @override
  String get progressDetailEatenSoFar => 'Gegessen bis jetzt';

  @override
  String get progressDetailNothingLogged => 'nichts eingetragen';

  @override
  String get progressDetailWhyArea => 'Warum eine Fläche?';

  @override
  String get progressDetailWhyAreaBody =>
      'Den genauen Verbrauch kann niemand messen. Wir rechnen ihn aus deinem Gewicht und deinem Essen. Je schmaler die Fläche, desto sicherer ist der Wert. Jede Wiegung und jeder volle Tag helfen.';

  @override
  String get progressDetailNextReview => 'Nächster Rückblick';

  @override
  String get progressWeekLeft => 'kcal übrig';

  @override
  String get progressWeekOver => 'kcal drüber';

  @override
  String get progressWeekEaten => 'kcal gegessen';

  @override
  String progressWeekDay(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String progressWeekEatenOf(String eaten, String goal) {
    return '$eaten von $goal kcal gegessen';
  }

  @override
  String progressWeekDays(
    String firstDay,
    String lastDay,
    String start,
    String end,
  ) {
    return '$firstDay. – $end';
  }

  @override
  String progressWeekGoalGrams(String grams) {
    return 'Ziel $grams g';
  }

  @override
  String get progressWeekDayByDay => 'Tag für Tag';

  @override
  String get progressWeekGoal => 'Ziel';

  @override
  String progressWeekOf(String goal) {
    return 'von $goal';
  }

  @override
  String get progressWeekPause => 'Pause';

  @override
  String get progressWeekWhyGoal =>
      'Dein Ziel ist an Trainingstagen höher. Es wächst oder sinkt auch mit deinem Verbrauch.';

  @override
  String progressWeekAverage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days volle Tage',
      one: '1 voller Tag',
    );
    return 'Im Schnitt, $_temp0';
  }

  @override
  String progressWeekOfKcal(String goal) {
    return 'von $goal kcal';
  }

  @override
  String get progressTrainingOnDays => 'an Trainingstagen';

  @override
  String get progressTrainingKcal => 'Kalorien';

  @override
  String get progressTrainingBar => 'Training';

  @override
  String get progressTrainingNormalBar => 'Normal';

  @override
  String progressTrainingSince(String date) {
    return 'seit $date';
  }

  @override
  String progressTrainingFromTo(String start, String end) {
    return 'vom $start bis $end';
  }

  @override
  String progressTrainingCount(String period, int training, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      training,
      locale: localeName,
      other: '$training Trainingstage',
      one: '1 Trainingstag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rest,
      locale: localeName,
      other: '$rest normale Tage',
      one: '1 normaler Tag',
    );
    return 'Gegessen am Tag im Schnitt, $period: $_temp0 und $_temp1.';
  }

  @override
  String get progressScopeGoal => 'Aktuelles Ziel';

  @override
  String get progressScopeAll => 'Alles';

  @override
  String progressGoalMarker(int number) {
    return 'Ziel $number';
  }

  @override
  String progressGoalMenuSince(String date) {
    return 'seit $date';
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
    return '$kg kg / Woche';
  }

  @override
  String get progressToday => 'heute';

  @override
  String get progressTdeeCheckInOpen => 'Rückblick wartet im Tagebuch';

  @override
  String progressKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get progressLoadFailed =>
      'Dieser Bereich konnte nicht geladen werden.';

  @override
  String get diaryBalanceBaseLabel => 'Basis';

  @override
  String get diaryBalancePlannedLabel => 'Geplant';

  @override
  String diaryPreviousDayCloseAction(String weekday) {
    return '$weekday abschließen';
  }

  @override
  String diaryPreviousDayClosed(String weekday) {
    return '$weekday abgeschlossen';
  }

  @override
  String get diaryDayTypeSaveFailed => 'Tagesart konnte nicht geändert werden.';

  @override
  String diaryPreviousDayCloseFailed(String weekday) {
    return '$weekday konnte nicht abgeschlossen werden.';
  }

  @override
  String diaryPreviousDayReopenFailed(String weekday) {
    return '$weekday konnte nicht wieder geöffnet werden.';
  }

  @override
  String diaryPreviousDayReopenAction(String weekday) {
    return '$weekday wieder öffnen';
  }

  @override
  String get diaryBalancePauseDayValue => 'Pausentag';

  @override
  String get diaryBalancePauseDaySubtitle => 'Fürs Lernen ignoriert';

  @override
  String get diaryBudgetDetailsTitle => 'Tagesbudget-Details';

  @override
  String get diaryBudgetDetailsButtonLabel => 'Details';

  @override
  String get diaryBudgetDetailsTodaySectionTitle => 'Tagesrechnung';

  @override
  String get diaryBudgetDetailsWeeklyAverageGoalLabel =>
      'Basisziel (Wochenschnitt)';

  @override
  String get diaryBudgetDetailsTrainingDayAdjustmentLabel =>
      'Trainingstag-Anpassung';

  @override
  String get diaryBudgetDetailsRestDayAdjustmentLabel =>
      'Normaler-Tag-Anpassung';

  @override
  String get diaryBudgetDetailsBaseGoalLabel => 'Basis-Tagesziel';

  @override
  String get diaryBudgetDetailsCarryoverLabel => 'Ausgleich aus Vortagen';

  @override
  String get diaryBudgetDetailsEffectiveGoalLabel => 'Effektives Tagesziel';

  @override
  String get diaryBudgetDetailsEatenLabel => 'Bisher gegessen';

  @override
  String get diaryBudgetDetailsPlannedLabel => 'Offene Pläne';

  @override
  String get diaryBudgetDetailsLeftLabel => 'Noch übrig';

  @override
  String get diaryBudgetDetailsCarryoverSectionTitle =>
      'Ausgleich aus den Vortagen';

  @override
  String get diaryBudgetDetailsCarryoverExplanation =>
      'Der Ausgleich ist die Bilanz abgeschlossener Tage, verteilt auf die verbleibenden Tage dieses 7-Tage-Abschnitts.';

  @override
  String get diaryBudgetDetailsDaySavedLabel => 'eingespart';

  @override
  String get diaryBudgetDetailsDayOverLabel => 'überzogen';

  @override
  String get diaryBudgetDetailsDayExactLabel => 'Ziel erreicht';

  @override
  String get diaryBudgetDetailsPauseDayLabel => 'Pausentag';

  @override
  String get diaryBudgetDetailsTotalCarryoverLabel => 'Gesamtbilanz Vortage';

  @override
  String diaryBudgetDetailsDistributionFormula(
    String total,
    int days,
    String daily,
  ) {
    return '$total aufgeteilt auf $days verbleibende Tage = $daily / Tag';
  }

  @override
  String diaryBudgetDetailsMacroAdjustment(String carbs, String fat) {
    return 'Nährwert-Anpassung: Kohlenhydrate $carbs · Fett $fat';
  }

  @override
  String get diaryBudgetDetailsSafetyCapActive =>
      'Schutzregel aktiv: Tageskürzung wurde begrenzt, um Heißhunger zu verhindern.';

  @override
  String get diaryBudgetDetailsNoPreviousDays =>
      'Dies ist der erste Tag deines aktuellen Abschnitts. Es gibt noch keinen Ausgleich.';

  @override
  String get diaryWeightTitle => 'Gewicht';

  @override
  String get diaryWeightMissingPrompt =>
      'Trage dein Gewicht ein für bessere Berechnung.';

  @override
  String get diaryWeightTrackNowAction => 'Jetzt eintragen';

  @override
  String get diaryWeightAddAction => 'Gewicht eintragen';

  @override
  String get diaryOkAction => 'OK';

  @override
  String caloriesCombinedFoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lebensmittel',
      one: '1 Lebensmittel',
    );
    return '$_temp0';
  }

  @override
  String get caloriesCombinedEntryLabel => 'Kombiniert';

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
    return '$consumed von $total Portionen';
  }

  @override
  String get settingsProfileGuestSubtitle => 'Gastmodus';

  @override
  String get settingsProfileSummaryHeightLabel => 'Größe';

  @override
  String settingsProfileSummaryHeightValue(String height) {
    return '$height cm';
  }

  @override
  String get settingsProfileSummaryAgeLabel => 'Alter';

  @override
  String settingsProfileSummaryAgeValue(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String get settingsProfileSummaryNoProfile =>
      'Noch keine Körperdaten. Der Kalorienrechner speichert sie.';

  @override
  String settingsProfileSummaryCaloriesValue(String kcal) {
    return '$kcal kcal/Tag';
  }

  @override
  String settingsProfileSummaryWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get settingsProfileSummaryLoadFailed =>
      'Profil konnte nicht geladen werden.';

  @override
  String get settingsHealthGoalsSectionTitle => 'Gesundheit und Ziele';

  @override
  String get settingsMacroGoalsTitle => 'Nährwert-Ziele';

  @override
  String get settingsMacroGoalsSubtitle => 'Fett, Kohlenhydrate und Eiweiß';

  @override
  String get settingsMacroGoalsSportActiveLabel => 'Sportlich aktiv';

  @override
  String get settingsMacroGoalsSportActiveSubtitle =>
      'Passt die Empfehlungen an Training an';

  @override
  String get settingsMacroGoalsProteinLabel => 'Eiweiß pro kg Körpergewicht';

  @override
  String get settingsMacroGoalsFatLabel => 'Fett pro kg Körpergewicht';

  @override
  String settingsMacroGoalsCarbsAutoLabel(int percent) {
    return 'Kohlenhydrate füllen die restlichen Kalorien auf, höchstens $percent %';
  }

  @override
  String macroAdjustedWeightNote(String weight) {
    return 'Für Eiweiß und Fett rechnen wir mit einem angepassten Körpergewicht von $weight kg, weil Fettgewebe kaum Eiweiß braucht. Das sind Richtwerte, keine medizinische Beratung. Bei starkem Übergewicht oder Vorerkrankungen wie Diabetes oder Nierenproblemen sprich deine Ernährung mit deiner Ärztin oder deinem Arzt ab.';
  }

  @override
  String get settingsMacroGoalsPreviewTitle => 'Vorschau Tagesziel';

  @override
  String get settingsMacroGoalsResetButton => 'Auf Empfehlung zurücksetzen';

  @override
  String get settingsMacroGoalsSaveButton => 'Speichern';

  @override
  String settingsMacroGoalsGramPerKg(String value) {
    return '$value g/kg';
  }

  @override
  String get settingsMacroGoalsWarningBudgetExceeded =>
      'Eiweiß und Fett übersteigen das Tages-Kalorienziel';

  @override
  String get settingsMacroGoalsNoticeMore => 'Mehr';

  @override
  String get settingsMacroGoalsNoticeLess => 'Weniger';

  @override
  String get settingsMacroGoalsSaved => 'Gespeichert.';

  @override
  String get settingsMacroGoalsSaveError =>
      'Nährwert-Ziele konnten nicht gespeichert werden.';

  @override
  String get settingsMacroGoalsFatLowered =>
      'Wir senken Fett, damit genug Kohlenhydrate bleiben.';

  @override
  String settingsMacroGoalsFatRaised(int percent) {
    return 'Wir erhöhen Fett, weil Kohlenhydrate höchstens $percent % ausmachen.';
  }

  @override
  String settingsMacroGoalsGrams(String value) {
    return '$value g';
  }

  @override
  String settingsMacroGoalsPercent(int percent) {
    return '$percent %';
  }

  @override
  String settingsMacroGoalsPreviewBasis(String kcal, String weight) {
    return '$kcal kcal · $weight kg';
  }

  @override
  String get settingsAppearanceSectionTitle => 'Darstellung';

  @override
  String get settingsAppSectionTitle => 'App';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get settingsLanguageEnglish => 'Englisch';

  @override
  String get settingsLanguageGerman => 'Deutsch';

  @override
  String get settingsThemeModeTitle => 'Design';

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsThemeModeLight => 'Hell';

  @override
  String get settingsThemeModeDark => 'Dunkel';

  @override
  String get settingsAccentTitle => 'Akzentfarbe';

  @override
  String get settingsAccentLime => 'Limette';

  @override
  String get settingsAccentPink => 'Pink';

  @override
  String get settingsAccentViolet => 'Violett';

  @override
  String get settingsAccentCyan => 'Cyan';

  @override
  String get settingsAccentEmerald => 'Smaragd';

  @override
  String get settingsDesignCustom => 'Eigenes';

  @override
  String get settingsCustomBaseTitle => 'Worauf aufbauen?';

  @override
  String get settingsCustomBaseMessage =>
      'Dein eigenes Design startet als Kopie. Danach kannst du jede Farbe ändern.';

  @override
  String get settingsCustomColorsTitle => 'Farben bearbeiten';

  @override
  String get settingsCustomColorsBasedOnLight => 'Aufgebaut auf Hell';

  @override
  String get settingsCustomColorsBasedOnDark => 'Aufgebaut auf Dunkel';

  @override
  String get settingsCustomColorsReset => 'Farben zurücksetzen';

  @override
  String get settingsCustomColorsUndo => 'Letzte Änderung rückgängig';

  @override
  String get settingsCustomColorApply => 'Übernehmen';

  @override
  String get settingsCustomColorRecent => 'Zuletzt';

  @override
  String settingsCustomColorRecentSwatch(String hex) {
    return 'Zuletzt verwendet: $hex';
  }

  @override
  String get settingsCustomColorPaper => 'Hintergrund';

  @override
  String get settingsCustomColorCard => 'Karten';

  @override
  String get settingsCustomColorInk => 'Text';

  @override
  String get settingsCustomColorMuted => 'Nebentext';

  @override
  String get settingsCustomColorLines => 'Linien';

  @override
  String get settingsCustomColorAccent => 'Akzent';

  @override
  String get settingsCustomColorPlan => 'Plan';

  @override
  String get settingsCustomColorSignal => 'Signal';

  @override
  String get settingsCustomPreviewCurry => 'Linsen-Curry';

  @override
  String get settingsCustomPreviewBar => 'Proteinriegel';

  @override
  String get settingsCustomPreviewScan => 'Scannen';

  @override
  String get colorPickerHue => 'Farbton';

  @override
  String get colorPickerSaturation => 'Sättigung';

  @override
  String get colorPickerBrightness => 'Helligkeit';

  @override
  String colorPickerPercent(int value) {
    return '$value %';
  }

  @override
  String colorPickerDegrees(int value) {
    return '$value°';
  }

  @override
  String get settingsDiaryGoalSetGoalFirst => 'Zuerst Ziel setzen';

  @override
  String get settingsPrivacyTitle => 'Datenschutz';

  @override
  String get settingsPrivacySubtitle => 'Welche Daten wir speichern und wofür';

  @override
  String get settingsPrivacyUrl => 'https://yamt.de/datenschutz-app/';

  @override
  String get settingsHouseholdTitle => 'Haushalt';

  @override
  String get settingsHouseholdSubtitle =>
      'Mitglieder einladen und gemeinsam nutzen';

  @override
  String get settingsAccountTitle => 'Konto';

  @override
  String get settingsHealthConnectPlatformTitle => 'Health Connect';

  @override
  String get settingsHealthConnectSubtitle =>
      'Erlaube uns, dein Gewicht in Health Connect zu lesen und zu speichern.';

  @override
  String get settingsAppleHealthTitle => 'Apple Health';

  @override
  String get settingsAppleHealthConnectSubtitle =>
      'Erlaube uns, dein Gewicht in Apple Health zu lesen und zu speichern.';

  @override
  String get settingsHealthHistorySubtitle =>
      'Erlaube ältere Health-Connect-Historie, damit frühere Wiegungen laden.';

  @override
  String get settingsHealthInstallSubtitle =>
      'Installiere Health Connect, bevor du hier Gesundheitsdaten verbinden kannst.';

  @override
  String get settingsHealthConnectedSubtitle =>
      'Wir lesen und speichern dort dein Gewicht.';

  @override
  String get settingsHealthConnectedStepsSubtitle =>
      'Wir lesen dort Gewicht und Schritte und speichern dein Gewicht.';

  @override
  String get settingsHealthConnectedLabel => 'Verbunden';

  @override
  String get settingsHealthDisconnectDialogTitle => 'Health-Zugriff trennen?';

  @override
  String get settingsHealthDisconnectDialogBody =>
      'Wir lesen und speichern dein Gewicht dort nicht mehr, bis du Health Connect erneut verbindest.';

  @override
  String get settingsAppleHealthDisconnectDialogBody =>
      'Wir nutzen deine Daten aus Apple Health nicht mehr, bis du es erneut verbindest. Die Berechtigungen auf deinem iPhone bleiben unverändert.';

  @override
  String settingsHealthDisconnectStepsNote(String switchTitle) {
    return 'Dabei schaltet sich auch „$switchTitle“ aus.';
  }

  @override
  String get settingsHealthDisconnectAction => 'Trennen';

  @override
  String get settingsHealthDisconnectSuccess =>
      'Health-Zugriff getrennt. Starte die App neu, bevor du Health Connect erneut verbindest.';

  @override
  String get settingsAppleHealthDisconnectSuccess =>
      'Apple Health getrennt. Du kannst es jederzeit in den Einstellungen wieder verbinden.';

  @override
  String get settingsHealthDisconnectOpenedSettings =>
      'Einstellungen geöffnet, damit du den Apple-Health-Zugriff verwalten kannst.';

  @override
  String get settingsHealthDisconnectFailed =>
      'Health-Zugriff konnte nicht getrennt werden.';

  @override
  String get settingsHealthConnectFailed =>
      'Health-Zugriff konnte nicht verbunden werden.';

  @override
  String get accountPageNoSession => 'Keine aktive Kontositzung.';

  @override
  String get accountPageGuestTitle => 'Gastkonto';

  @override
  String get accountPageGuestDescription =>
      'Verknüpfe dein Gastkonto mit Google, um den Zugriff geräteübergreifend zu behalten.';

  @override
  String get accountPageLinkGoogle => 'Mit Google verknüpfen';

  @override
  String get accountPageLinkEmailPassword => 'Mit E-Mail & Passwort verknüpfen';

  @override
  String get accountPageLinkEmailPasswordTitle => 'Gastkonto verknüpfen';

  @override
  String get accountPageLinkEmailPasswordDescription =>
      'Lege E-Mail-Anmeldedaten für dieses Gastkonto an.';

  @override
  String get accountPageLinkEmailPasswordConfirmAction => 'Konto verknüpfen';

  @override
  String get healthUnsupportedHint =>
      'Health Connect oder Apple Health ist auf diesem Gerät nicht verfügbar.';

  @override
  String get accountPageLinkSuccess => 'Konto erfolgreich verknüpft.';

  @override
  String get accountPageLinkNotCompleted =>
      'Die Kontoverknüpfung wurde nicht abgeschlossen. Bitte erneut versuchen.';

  @override
  String get accountPageLinkConflictTitle => 'Konto bereits vergeben';

  @override
  String get accountPageLinkConflictDescription =>
      'Diese Anmeldeinformation ist bereits mit einem anderen Profil verknüpft. Wähle, wie du fortfahren möchtest.';

  @override
  String get accountPageLinkConflictOverwriteAction =>
      'Mit diesem Gastkonto überschreiben';

  @override
  String get accountPageLinkConflictOverwriteSubtitle =>
      'Dieses Gastkonto behalten und das alte verknüpfte Konto ersetzen.';

  @override
  String get accountPageLinkConflictDeleteGuestAction =>
      'Gastkonto löschen und anmelden';

  @override
  String get accountPageLinkConflictDeleteGuestSubtitle =>
      'Dieses Gastkonto löschen und mit dem bestehenden Konto weitermachen.';

  @override
  String get accountPageLinkConflictOverwriteDone =>
      'Anmeldeinformation wurde auf dieses Gastkonto übertragen.';

  @override
  String get accountPageLinkConflictDeleteGuestDone =>
      'Gastkonto gelöscht. Mit bestehendem Konto angemeldet.';

  @override
  String get accountPageGuestSessionRequired =>
      'Diese Aktion ist nur für Gastkonten verfügbar.';

  @override
  String get accountPageSignOut => 'Abmelden';

  @override
  String get accountPageDeleteAction => 'Konto löschen';

  @override
  String get accountPageDeleteDialogTitle => 'Konto löschen?';

  @override
  String get accountPageDeleteDialogMessage =>
      'Dadurch wird dein Konto dauerhaft gelöscht und kann nicht rückgängig gemacht werden.';

  @override
  String get accountPageDeleteDialogConfirmAction => 'Löschen';

  @override
  String get accountPageDeleteSuccess => 'Konto gelöscht.';

  @override
  String get accountPageDisplayName => 'Anzeigename';

  @override
  String get accountPageEmail => 'E-Mail';

  @override
  String get accountPageUserId => 'Benutzer-ID';

  @override
  String get accountPageNotSet => 'Nicht gesetzt';

  @override
  String get householdTitle => 'Haushalt';

  @override
  String get householdJoinLinkLabel => 'Einladungslink';

  @override
  String get householdJoinLinkHint => 'Link einfügen oder QR-Code scannen';

  @override
  String get householdJoinAction => 'Beitreten';

  @override
  String get householdJoinSuccess => 'Haushalt beigetreten.';

  @override
  String get householdJoinInvalidCode => 'Ungültige Einladung.';

  @override
  String get householdJoinExpiredCode => 'Diese Einladung ist abgelaufen.';

  @override
  String get householdJoinOwnCode => 'Du bist schon in diesem Haushalt.';

  @override
  String get householdJoinNameDialogTitle => 'Name angeben';

  @override
  String get householdJoinNameDialogMessage =>
      'Bitte gib deinen Namen ein, damit andere Haushaltsmitglieder dich erkennen können.';

  @override
  String get householdJoinNameDialogFieldLabel => 'Dein Name';

  @override
  String get householdJoinNameDialogRequiredError =>
      'Bitte gib einen Namen ein.';

  @override
  String get householdJoinNameDialogAction => 'Speichern & Beitreten';

  @override
  String get householdInviteCreate => 'Mitglieder einladen';

  @override
  String get householdInviteValidFor => 'Für eine Person, 24 Stunden gültig';

  @override
  String get householdInviteCopyLink => 'Link kopieren';

  @override
  String get householdInviteLinkCopied => 'Link kopiert.';

  @override
  String get householdInviteRefresh => 'Neue Einladung erstellen';

  @override
  String get householdInviteVerificationRequired =>
      'Verknüpfe dein Konto erst mit Google oder E-Mail, bevor du Leute einlädst.';

  @override
  String get householdJoinScanQr => 'QR-Code scannen';

  @override
  String get householdKeyUnavailable =>
      'Dein Schlüssel wird noch geladen. Versuche es gleich noch einmal.';

  @override
  String householdKeyRestoreMemberMessage(Object name) {
    return '$name hat neu gestartet und kann den gemeinsamen Vorrat nicht mehr lesen. Erstelle einen Freigabe-Code und gib ihn weiter.';
  }

  @override
  String get householdKeyRestoreCodeLabel => 'Freigabe-Code';

  @override
  String get householdKeyRestoreAction => 'Vorrat freigeben';

  @override
  String get householdKeyRestoreSuccess => 'Vorrat freigegeben.';

  @override
  String get householdKeyRestoreInvalidCode =>
      'Dieser Freigabe-Code passt nicht.';

  @override
  String get householdKeyRestoreCreateAction => 'Freigabe-Code erstellen';

  @override
  String householdKeyRestoreCodeHint(Object name) {
    return 'Gib diesen Code an $name weiter. Er gilt, bis er benutzt wird oder du einen neuen erstellst.';
  }

  @override
  String get householdKeyRestoreCopyAction => 'Code kopieren';

  @override
  String get householdKeyRestoreCopied => 'Code kopiert.';

  @override
  String get householdHostVerificationHint =>
      'Um andere Personen in deinen Haushalt einzuladen, verknüpfe dein Gastkonto mit Google oder E-Mail & Passwort.';

  @override
  String get householdRemoveMemberTitle => 'Mitglied entfernen?';

  @override
  String householdRemoveMemberMessage(Object name) {
    return '$name aus diesem Haushalt entfernen? Die gemeinsamen Sachen bleiben hier.';
  }

  @override
  String get householdRemoveMemberAction => 'Entfernen';

  @override
  String get householdRemoveMemberSuccess => 'Mitglied entfernt.';

  @override
  String get householdLeaveTitle => 'Haushalt verlassen?';

  @override
  String get householdLeaveMessage =>
      'Du wechselst zurück in deinen eigenen Haushalt. Die gemeinsamen Sachen bleiben hier.';

  @override
  String get householdLeaveAction => 'Haushalt verlassen';

  @override
  String get householdLeaveSuccess => 'Haushalt verlassen.';

  @override
  String get householdActionFailed =>
      'Haushaltsaktion fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get householdLoadFailed => 'Haushalt konnte nicht geladen werden.';

  @override
  String get householdKeyRestoreSelfMessage =>
      'Du hast neu gestartet, darum ist der Vorrat dieses Haushalts gesperrt. Lass dir von einem anderen Mitglied einen Freigabe-Code geben und gib ihn hier ein.';

  @override
  String get householdAdminBadge => 'Admin';

  @override
  String householdMemberSelf(Object name) {
    return '$name (du)';
  }

  @override
  String get householdMemberNoName => 'Ohne Namen';

  @override
  String get householdMemberActions => 'Mitglied verwalten';

  @override
  String get householdMakeAdminAction => 'Zum Admin machen';

  @override
  String householdMakeAdminTitle(Object name) {
    return '$name zum Admin machen?';
  }

  @override
  String householdMakeAdminMessage(Object name) {
    return '$name lädt dann Mitglieder ein und entfernt sie. Du bleibst als Mitglied im Haushalt.';
  }

  @override
  String householdMakeAdminSuccess(Object name) {
    return '$name ist jetzt Admin.';
  }

  @override
  String get householdMemberNotFound =>
      'Diese Person ist nicht mehr im Haushalt.';

  @override
  String get householdChanged =>
      'Der Haushalt hat sich inzwischen geändert. Prüfe ihn und versuche es erneut.';

  @override
  String get householdAdminOnly => 'Das kann nur der Admin.';

  @override
  String get householdJoinLeaveFirst =>
      'Verlasse erst deinen geteilten Haushalt, bevor du einem anderen beitrittst.';

  @override
  String get householdLeaveOwnMessage =>
      'Du bekommst einen neuen, leeren Haushalt. Die anderen behalten alles hier.';

  @override
  String get householdLeaveSuccessorLabel =>
      'Wer leitet den Haushalt nach dir?';

  @override
  String get householdDeleteTitle => 'Haushalt löschen?';

  @override
  String get householdDeleteMessage =>
      'Du bist das letzte Mitglied. Wenn du gehst, wird dieser Haushalt mit allen Sachen gelöscht.';

  @override
  String get householdDeleteAction => 'Verlassen und löschen';

  @override
  String get householdAccessLostTitle => 'Nicht mehr im Haushalt';

  @override
  String get householdAccessLostBody =>
      'Du hast keinen Zugang mehr zum geteilten Haushalt. Wir zeigen dir wieder deinen eigenen Haushalt.';

  @override
  String get settingsAboutTitle => 'Über die App';

  @override
  String get settingsSourcesTitle => 'Quellen';

  @override
  String get settingsSourcesSubtitle => 'Woher unsere Produktdaten kommen';

  @override
  String get settingsSourcesUse =>
      'Viele Produktdaten und Produktfotos kommen von Open Food Facts, einer freien Datenbank, an der alle mitschreiben können.';

  @override
  String get settingsSourcesNotice =>
      'Enthält Informationen aus Open Food Facts, verfügbar unter der Open Database License (ODbL).';

  @override
  String get settingsSourcesOpenFoodFacts => 'Open Food Facts';

  @override
  String get settingsSourcesDatabase => 'Lizenz der Datenbank';

  @override
  String get settingsSourcesDatabaseLicense =>
      'Open Database License (ODbL) 1.0';

  @override
  String get settingsSourcesContents => 'Lizenz der Inhalte';

  @override
  String get settingsSourcesContentsLicense =>
      'Database Contents License (DbCL) 1.0';

  @override
  String get settingsSourcesPhotos => 'Lizenz der Fotos';

  @override
  String get settingsSourcesPhotosLicense =>
      'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)';

  @override
  String get settingsSourcesLinkFailed =>
      'Der Link konnte nicht geöffnet werden.';

  @override
  String get settingsSourcesOpensInBrowser => 'Öffnet im Browser';

  @override
  String get settingsSourcesPlainFoodsUse =>
      'Die Nährwerte von Lebensmitteln ohne Marke kommen aus dem Bundeslebensmittelschlüssel, die Portionsgrößen aus einer norwegischen und einer niederländischen Tabelle.';

  @override
  String get settingsSourcesPlainFoodsNotice =>
      'Bei einigen Lebensmitteln haben wir die Kalorien nach der Korrektur des Max Rubner-Instituts vom August 2026 neu berechnet.';

  @override
  String get settingsSourcesBls => 'Deutsche Nährwerttabelle';

  @override
  String get settingsSourcesBlsCredit =>
      'Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI: 10.25826/Data20251217-134202-0';

  @override
  String get settingsSourcesMatvaretabellen => 'Norwegische Portionsgrößen';

  @override
  String get settingsSourcesMatvaretabellenCredit =>
      'Matvaretabellen, Mattilsynet, www.matvaretabellen.no';

  @override
  String get settingsSourcesPortieOnline => 'Niederländische Portionsgrößen';

  @override
  String get settingsSourcesPortieOnlineCredit =>
      'Voedingseenheden en matenbestand, Portie-online versie 2026/2.1, Rijksinstituut voor Volksgezondheid en Milieu';

  @override
  String get settingsSourcesTables => 'Lizenz der drei Tabellen';

  @override
  String get settingsSourcesTablesLicense =>
      'Creative Commons Attribution 4.0 International (CC BY 4.0)';

  @override
  String get settingsHomeWidgetVerboseModeTitle =>
      'Mehr auf dem Startbildschirm';

  @override
  String get settingsHomeWidgetVerboseModeSubtitle =>
      'Auch Mahlzeiten und Nährwerte zeigen';

  @override
  String get settingsPlanShortageReminderTitle =>
      'An fehlende Zutaten erinnern';

  @override
  String get settingsPlanShortageReminderSubtitle =>
      'Am Vortag, wenn für geplantes Essen etwas fehlt';

  @override
  String get settingsPlanShortageReminderBlocked =>
      'Benachrichtigungen sind aus. Tippen zum Erlauben.';

  @override
  String get settingsPlanShortageReminderTimeTitle => 'Uhrzeit';

  @override
  String get commonOr => 'Oder';

  @override
  String get login => 'Login';

  @override
  String get loginWithGoogle => 'Mit Google anmelden';

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authBrandTitle => 'yamt';

  @override
  String get authBrandSubtitle =>
      'Erfasse, was du isst, und koche, was du hast.';

  @override
  String get authContinueAsGuest => 'Als Gast fortfahren';

  @override
  String get authForgotPassword => 'Passwort vergessen?';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get confirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get confirmKeep => 'Behalten';

  @override
  String get confirmKeepEditing => 'Weiter bearbeiten';

  @override
  String get confirmNotNow => 'Nicht jetzt';

  @override
  String get validationPasswordsDoNotMatch =>
      'Passwörter stimmen nicht überein';

  @override
  String get authFailed => 'Authentifizierung fehlgeschlagen';

  @override
  String get authErrorInvalidEmail => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get authErrorUserDisabled => 'Dieses Benutzerkonto wurde deaktiviert.';

  @override
  String get authErrorUserNotFound => 'Kein Konto mit dieser E-Mail gefunden.';

  @override
  String get authErrorWrongPassword => 'Das Passwort ist falsch.';

  @override
  String get authErrorInvalidCredential => 'Die Anmeldedaten sind ungültig.';

  @override
  String get authErrorEmailAlreadyInUse =>
      'Für diese E-Mail existiert bereits ein Konto.';

  @override
  String get authErrorWeakPassword => 'Das Passwort ist zu schwach.';

  @override
  String get authErrorOperationNotAllowed =>
      'Diese Anmeldemethode ist nicht aktiviert.';

  @override
  String get authErrorTooManyRequests =>
      'Zu viele Anfragen. Bitte später erneut versuchen.';

  @override
  String get authErrorNetworkRequestFailed =>
      'Netzwerkfehler. Bitte Internetverbindung prüfen.';

  @override
  String get authErrorRequiresRecentLogin =>
      'Bitte melde dich erneut an, um fortzufahren.';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Es existiert bereits ein Konto mit einer anderen Anmeldemethode.';

  @override
  String get authErrorCredentialAlreadyInUse =>
      'Diese Anmeldeinformation wird bereits von einem anderen Konto verwendet.';

  @override
  String get authErrorProviderAlreadyLinked =>
      'Dieser Anmeldeanbieter ist bereits mit deinem Konto verknüpft.';

  @override
  String get authErrorGoogleSignInCanceled =>
      'Google-Anmeldung fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get authErrorGoogleIdTokenMissing =>
      'Google-Anmeldung hat kein gültiges Token geliefert.';

  @override
  String loggedEntryMessage(String name) {
    return '$name eingetragen';
  }

  @override
  String loggedEntryDetail(String amount) {
    return '$amount · gerade eben';
  }

  @override
  String get commonUndoAction => 'Rückgängig';

  @override
  String get commonDiscardAction => 'Verwerfen';

  @override
  String get commonDiscardChangesQuestion => 'Änderungen verwerfen?';

  @override
  String get commonUndoFailed => 'Rückgängig fehlgeschlagen.';

  @override
  String get commonNotImplementedYet => 'Noch nicht implementiert';

  @override
  String get commonPerPortion => 'pro Portion';

  @override
  String get commonPerPiece => 'pro Stück';

  @override
  String get commonApproximately => 'ungefähr';

  @override
  String commonKcalValue(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '$kcalString kcal';
  }

  @override
  String get onboardingNextAction => 'Weiter';

  @override
  String get onboardingFinishOffline =>
      'Keine Internetverbindung. Deine Angaben bleiben erhalten, versuch es erneut, sobald du online bist.';

  @override
  String get onboardingGoalWeightSubtitle =>
      'Lass uns dein Zielgewicht festlegen.';

  @override
  String get onboardingGoalWeightTargetLabel => 'Wunschgewicht (kg)';

  @override
  String get onboardingGoalWeightLoseFeedback => 'Du möchtest abnehmen.';

  @override
  String get onboardingGoalWeightGainFeedback => 'Du möchtest zunehmen.';

  @override
  String get onboardingGoalWeightMaintainFeedback =>
      'Du möchtest dein Gewicht halten.';

  @override
  String get onboardingPaceTitle => 'Dein Tempo';

  @override
  String get onboardingPaceSubtitle =>
      'Wie schnell möchtest du dein Ziel erreichen?';

  @override
  String get onboardingPaceMaintainMessage =>
      'Da du dein Gewicht halten möchtest, berechnen wir einfach deinen Erhaltungsbedarf. Du brauchst kein Tempo festlegen.';

  @override
  String get onboardingPaceWarningLoseMessage =>
      'Mehr als 0,5 kg pro Woche abzunehmen ist recht hoch. Achte darauf, dass du ausreichend Nährstoffe zu dir nimmst!';

  @override
  String get onboardingPaceWarningGainMessage =>
      'Mehr als 0,5 kg pro Woche zuzunehmen ist recht hoch. Ein moderateres Tempo hilft dir, Muskeln aufzubauen, ohne zu viel Fett anzusetzen.';

  @override
  String trainingWeekDepotTrainingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'Training ($_temp0)';
  }

  @override
  String trainingWeekDepotRestDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'Normaler Tag ($_temp0)';
  }

  @override
  String onboardingTrainingDaysTrainingResult(int days) {
    return '🏋️ Training ($days Tage)';
  }

  @override
  String onboardingTrainingDaysRestResult(int days) {
    return '🛋️ Normaler Tag ($days Tage)';
  }

  @override
  String get onboardingReadyTitle => 'Alles bereit!';

  @override
  String get introWelcomeTitle => 'Willkommen bei YAMT';

  @override
  String get introWelcomeBody =>
      'Trag ein, was du isst, lerne, was dein Körper wirklich verbrennt, und behalte deine Küche im Griff.';

  @override
  String get introStartAction => 'Los geht\'s';

  @override
  String get introLoginAction => 'Ich habe schon ein Konto';

  @override
  String get introCalorieModelTitle =>
      'Alles beginnt mit dem, was du hineingibst.';

  @override
  String get introCalorieModelBody =>
      'Dein Gewicht folgt einer einfachen Gleichung: Energie, die du isst, gegen Energie, die dein Körper verbrennt. Isst du mehr, als du verbrennst, nimmst du zu. Isst du weniger, nimmst du ab.';

  @override
  String get introInputQualityTitle =>
      'Dein Körper ist ein Ofen, der niemals schläft.';

  @override
  String get introInputQualityBody =>
      'Rund um die Uhr verbrennst du Energie: für deinen Herzschlag, dein Gehirn, die Atmung und konstante Wärme. Dazu kommt jede kleine Geste im Alltag – Treppensteigen, Zappeln, Frieren, Gehen.';

  @override
  String get introFollowTargetTitle => 'Deine Waage korrigiert die Schätzung.';

  @override
  String get introFollowTargetBody =>
      'Nach den ersten sieben Tagen vergleichen wir diesen Startwert damit, wie sich dein Gewicht wirklich entwickelt hat, und korrigieren ihn. Danach Woche für Woche.';

  @override
  String get introGoalDirectionBody =>
      'Zum Abnehmen ziehen wir Kalorien von deinem Verbrauch ab, zum Zunehmen legen wir welche drauf. Beim Halten entspricht dein Ziel genau deinem Verbrauch.';

  @override
  String get introGoalDirectionTitle => 'Dein Ziel biegt die Zahl.';

  @override
  String get introTrendTitle => 'Ein Wiegen sagt nichts. Die Woche sagt alles.';

  @override
  String get introTrendBody =>
      'Wasser, Salz und ein spätes Abendessen bewegen die Waage über Nacht um ein Kilo. Das ist Rauschen, kein Fett.';

  @override
  String get introExtrasTitle => 'Und der Rest deiner Küche kommt mit.';

  @override
  String get introExtrasBody =>
      'Speichere Rezepte und plane mit der Einkaufsliste, scanne Barcodes für deinen Vorrat, übernimm Lebensmittel vom Kassenbon oder beschreibe sie und lass die KI den Rest ergänzen.';

  @override
  String get introIdentityTitle =>
      'Erstmal brauchen wir ein ungefähres Bild von dir.';

  @override
  String get introIdentitySubtitle =>
      'Bevor die App deine echten Werte lernt, brauchen wir einen wissenschaftlichen Ausgangspunkt für deinen Grundumsatz.';

  @override
  String get introBirthDateLabel => 'Geburtstag';

  @override
  String get introBirthDateEmpty => 'Bitte wähle deinen Geburtstag.';

  @override
  String get introCalorieModelHighlight => 'was du hineingibst';

  @override
  String get introCalorieModelNote =>
      'Die Essens-Hälfte der Gleichung ist greifbar: Was du isst, lässt sich wiegen, sehen und fast auf das Gramm genau erfassen.';

  @override
  String get introInputQualityHighlight => 'der niemals schläft';

  @override
  String get introInputQualityNote =>
      'Der Haken: Diesen Verbrauch kann niemand direkt messen. Deshalb starten wir mit einem Startwert, geschätzt aus deinen Angaben.';

  @override
  String get introFollowTargetHighlight => 'korrigiert die Schätzung';

  @override
  String get introFollowTargetNote =>
      'Die erste Woche ist also eine Messung, kein Urteil. Lies nicht zu viel hinein.';

  @override
  String get introGoalDirectionHighlight => 'biegt die Zahl';

  @override
  String get introGoalDirectionNote =>
      'Du wählst das Tempo. Das Rechnen übernehmen wir, jeden Tag.';

  @override
  String get introTrendHighlight => 'Die Woche sagt alles';

  @override
  String get introTrendNote =>
      'Für die Korrektur lesen wir deshalb den Trend der ganzen Woche. Ein schlechter Morgen wirft deinen Plan nicht um.';

  @override
  String get introExtrasHighlight => 'der Rest deiner Küche';

  @override
  String get introExtrasNote =>
      'Erfassen fühlt sich nicht mehr nach Hausaufgabe an, wenn das Essen schon in der App liegt.';

  @override
  String get introSummarySubtitle =>
      'Das ist dein geschätzter Startwert. Ab deinem Starttag vergleicht YAMT sieben Tage lang dein Essen mit deinem Gewicht und korrigiert die Zahl, danach jede Woche.';

  @override
  String get introBodyTitle => 'Wie sind deine aktuellen Eckdaten?';

  @override
  String get introBodySubtitle =>
      'Körpergewicht und Körpergröße bestimmen, wie viele Zellen in Ruhe mit Sauerstoff und Glukose versorgt werden müssen.';

  @override
  String get introWeightKgUnit => 'kg';

  @override
  String get introSportTitle => 'An welchen Tagen trainierst du?';

  @override
  String get introSportSubtitle =>
      'Jede Einheit zählt zu deinem Verbrauch. Trainingstage bekommen sie dazu, normale Tage etwas weniger.';

  @override
  String get introWeekDepotTitle => 'Kalorien pro Tag über die Woche';

  @override
  String get introIdentityPrivacyNote =>
      'Deine Angaben dienen nur der Energieberechnung.';

  @override
  String get introBodyWeighInNote =>
      'Wieg dich am besten morgens nach dem Aufstehen. So bleiben deine Werte vergleichbar.';

  @override
  String get introSummaryDepotHint =>
      'Deine Einheiten stecken im Wochenbudget. Ein Trainingstag bekommt eine Einheit mehr als ein normaler Tag.';

  @override
  String get introStartDayTitle => 'Wann startet deine erste Woche?';

  @override
  String get introStartDayToday => 'Heute';

  @override
  String get introStartDayTodayHint =>
      'Trag auch nach, was du heute schon gegessen hast.';

  @override
  String get introStartDayTomorrow => 'Morgen';

  @override
  String get introStartDayTomorrowHint =>
      'Heute in Ruhe ausprobieren. Es zählt noch nicht.';

  @override
  String get introStartDayOther => 'Anderer Tag';

  @override
  String get introStartDayOtherHint =>
      'Bis dahin übst du, ohne dass etwas zählt.';

  @override
  String get introStartTodayAction => 'Heute starten';

  @override
  String get introStartTomorrowAction => 'Morgen starten';

  @override
  String introStartOnDateAction(String date) {
    return 'Am $date starten';
  }

  @override
  String get introCategoryHowItWorks => 'Wie YAMT rechnet';

  @override
  String get introCategoryYourProfile => 'Dein Profil';

  @override
  String get introCategoryYourStart => 'Dein Start';

  @override
  String get introCategoryBeyondCalories => 'Mehr als Kalorien';

  @override
  String get introChapterEnergyBalance => 'Energiebilanz';

  @override
  String get introChapterStartValue => 'Der Startwert';

  @override
  String get introChapterCorrection => 'Die Korrektur';

  @override
  String get introChapterGoalDirection => 'Dein Ziel';

  @override
  String get introChapterTrend => 'Der Trend';

  @override
  String get introChapterKitchen => 'Deine Küche';

  @override
  String get introChapterProfile => 'Über dich';

  @override
  String get introChapterBody => 'Körpermaße';

  @override
  String get introChapterTargetWeight => 'Zielgewicht';

  @override
  String get introChapterActivity => 'Alltagsaktivität';

  @override
  String get introChapterTraining => 'Training';

  @override
  String get introChapterPace => 'Tempo';

  @override
  String get introChapterResult => 'Dein Startwert';

  @override
  String introChapterKicker(int number, String name) {
    return 'Kapitel $number · $name';
  }

  @override
  String introNextChapterAction(String name) {
    return 'Weiter: $name';
  }

  @override
  String introChapterCounter(String current, String total) {
    return '$current / $total';
  }

  @override
  String get introTargetWeightHint =>
      'Dreh das Rad oder lass es stehen, um dein Gewicht zu halten.';

  @override
  String get introTargetTitle => 'Wo willst du hin?';

  @override
  String get introBirthDayLabel => 'Tag';

  @override
  String get introBirthMonthLabel => 'Monat';

  @override
  String get introBirthYearLabel => 'Jahr';

  @override
  String get introHeightCmUnit => 'cm';

  @override
  String get introCurrentWeightLabel => 'Aktuelles Gewicht';

  @override
  String get introPaceLabel => 'Tempo';

  @override
  String get introPacePerWeekUnit => 'kg / Woche';

  @override
  String get introActivityTitle => 'Wie aktiv ist deine typische Woche?';

  @override
  String get introActivitySubtitle =>
      'Nur dein Alltag: Beruf und Wege. Dein Training fragen wir gleich extra.';

  @override
  String get introActivitySittingTitle => 'Kaum aktiv';

  @override
  String get introActivitySittingBody =>
      'Schreibtisch, Auto, Sofa, wenige Schritte';

  @override
  String get introActivityLightTitle => 'Leicht aktiv';

  @override
  String get introActivityLightBody =>
      'Überwiegend sitzend, täglich etwas zu Fuß';

  @override
  String get introActivityOnFeetTitle => 'Moderat aktiv';

  @override
  String get introActivityOnFeetBody =>
      'Viel auf den Beinen, z. B. Verkauf oder Pflege';

  @override
  String get introActivityHardLabourTitle => 'Sehr aktiv';

  @override
  String get introActivityHardLabourBody =>
      'Harte körperliche Arbeit, z. B. Bau oder Lager';

  @override
  String get introSummaryExpenditureLabel => 'Dein berechneter Verbrauch';

  @override
  String get introSummaryExpenditureHint =>
      'Was dein Körper an einem normalen Tag verbrennt.';

  @override
  String get introSummaryTargetLabel => 'Dein Tagesziel';

  @override
  String get introSummaryTargetMaintainHint =>
      'Entspricht deinem Verbrauch, dein Gewicht bleibt also gleich.';

  @override
  String introSummaryKcalValue(int kcal) {
    return '$kcal kcal';
  }

  @override
  String introSummaryTargetDeficitHint(int kcal) {
    return '$kcal kcal unter deinem Verbrauch, damit du abnimmst.';
  }

  @override
  String introSummaryTargetSurplusHint(int kcal) {
    return '$kcal kcal über deinem Verbrauch, damit du zunimmst.';
  }

  @override
  String introBirthDateValue(String date, String age) {
    return '$date ($age Jahre)';
  }

  @override
  String introTargetDateEstimate(String date) {
    return 'In diesem Tempo erreichst du dein Ziel etwa am $date.';
  }

  @override
  String get caloriesProteinShortLetter => 'E';

  @override
  String get caloriesCarbsShortLetter => 'K';

  @override
  String get caloriesFatShortLetter => 'F';

  @override
  String shoppingListPlanNeedMissing(String amount) {
    return '$amount fehlen';
  }

  @override
  String shoppingListPlanNeedAmount(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String shoppingListPlannedFor(String day, String meal) {
    return 'Für $day · $meal';
  }

  @override
  String shoppingListPlanNeedBrand(String brand, String amount) {
    return '$brand · $amount';
  }

  @override
  String get shoppingListLowStock => 'Fast leer';

  @override
  String get shoppingListSchedule => 'Regelmäßig kaufen';

  @override
  String get shoppingListStopSchedule => 'Nicht mehr regelmäßig kaufen';

  @override
  String get shoppingListSaveSettings => 'Speichern';

  @override
  String get shoppingListRemoveFavorite => 'Favorit entfernen';

  @override
  String get shoppingListAddFavorite => 'Als Favorit speichern';

  @override
  String shoppingListSchedulePieces(int count) {
    return '$count Stück';
  }

  @override
  String shoppingListScheduleSummary(String schedule, String next) {
    return '$schedule · $next';
  }

  @override
  String shoppingListScheduleComesBack(String name) {
    return '$name kommt dann von selbst wieder auf die Liste.';
  }

  @override
  String get shoppingListScheduleHowOften => 'Wie oft?';

  @override
  String get shoppingListScheduleEveryWeek => 'Jede Woche';

  @override
  String get shoppingListScheduleEveryTwoWeeks => 'Alle 2 Wochen';

  @override
  String get shoppingListScheduleEveryFourWeeks => 'Alle 4 Wochen';

  @override
  String get shoppingListScheduleOther => 'Andere';

  @override
  String get shoppingListScheduleEvery => 'Alle';

  @override
  String shoppingListScheduleDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListScheduleHowMany => 'Wie viel?';

  @override
  String get shoppingListScheduleFirstTime => 'Zum ersten Mal';

  @override
  String shoppingListScheduleInterval(String preset, int days) {
    String _temp0 = intl.Intl.selectLogic(preset, {
      'day': 'jeden Tag',
      'week': 'jede Woche',
      'twoWeeks': 'alle 2 Wochen',
      'fourWeeks': 'alle 4 Wochen',
      'other': 'alle $days Tage',
    });
    return '$_temp0';
  }

  @override
  String get shoppingListScheduleDayLess => 'Ein Tag weniger';

  @override
  String get shoppingListScheduleDayMore => 'Ein Tag mehr';

  @override
  String get shoppingListScheduleNumberOfDays => 'Anzahl der Tage';

  @override
  String shoppingListNextDue(String date) {
    return 'Nächster Termin: $date';
  }

  @override
  String get receiptReviewTitle => 'Beleg prüfen';

  @override
  String get receiptReviewAddItem => 'Position hinzufügen';

  @override
  String get receiptReviewSaveAction => 'Ins Inventar übernehmen';

  @override
  String get receiptReviewStoreEdit => 'Händler anpassen';

  @override
  String get receiptReviewStoreLabel => 'Händlername';

  @override
  String get receiptReviewProcessingFailed =>
      'Beleg konnte nicht verarbeitet werden.';

  @override
  String get receiptCameraFailed =>
      'Kamera für den Beleg konnte nicht geöffnet werden.';

  @override
  String get receiptReviewNoDate => 'Kein Datum erkannt';

  @override
  String get receiptReviewUnknownStore => 'Unbekannter Händler';

  @override
  String get receiptReviewPrintedTotal => 'Bon-Summe';

  @override
  String get receiptReviewCalculatedTotal => 'Berechnete Summe';

  @override
  String receiptReviewDifference(String difference) {
    return 'Differenz: $difference';
  }

  @override
  String get receiptReviewSumMatches => 'Summe stimmt';

  @override
  String receiptReviewDiscount(String amount) {
    return 'Rabatt: -$amount';
  }

  @override
  String receiptReviewDeposit(String amount) {
    return 'Pfand: $amount';
  }

  @override
  String receiptReviewOpenItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Positionen',
      one: '1 Position',
    );
    return 'Noch $_temp0 offen';
  }

  @override
  String get receiptReviewReceiptPrefix => 'Bon';

  @override
  String get receiptReviewDepositBadge => 'Pfand';

  @override
  String get receiptReviewConfirmSuggestionTooltip => 'Vorschlag übernehmen';

  @override
  String get receiptReviewAcceptSuggestionAction => 'Übernehmen';

  @override
  String get receiptReviewOriginalReceiptText => 'Originaltext vom Kassenbon';

  @override
  String get receiptReviewQuantityLabel => 'Menge:';

  @override
  String get receiptReviewScanBarcode => 'Barcode scannen';

  @override
  String get receiptReviewSearchProduct => 'Produkt suchen';

  @override
  String get receiptReviewIncludeItem => 'Einbeziehen';

  @override
  String get receiptReviewIgnoreItem => 'Ignorieren';

  @override
  String get receiptReviewDeleteItem => 'Löschen';

  @override
  String get receiptReviewSuggestedAlternatives =>
      'Vorgeschlagene Alternativen:';

  @override
  String get receiptReviewSelectCandidateAction => 'Wählen';

  @override
  String get receiptReviewNoProductAssigned => 'Kein Produkt zugewiesen';

  @override
  String get receiptReviewSuggestionsUnavailable =>
      'Vorschläge konnten nicht geladen werden.';

  @override
  String get receiptReviewClearProductMatchTooltip => 'Zuordnung aufheben';

  @override
  String get receiptReviewSwitchProductAction => 'Produkt wechseln';

  @override
  String get receiptReviewSearchProductAction => 'Produkt suchen';

  @override
  String get receiptReviewItemNameLabel => 'Artikelbezeichnung';

  @override
  String get receiptReviewItemNameHint => 'z. B. Hafermilch Barista';

  @override
  String get receiptReviewItemQuantityLabel => 'Menge';

  @override
  String get receiptReviewPriceLabel => 'Preis';

  @override
  String get receiptReviewIsDepositLabel => 'Ist Pfand';

  @override
  String get receiptReviewAddAction => 'Hinzufügen';

  @override
  String get receiptReviewPriceEditTitle => 'Preis anpassen';

  @override
  String get receiptReviewNutritionPer100g => 'Nährwerte je 100 g/ml';

  @override
  String receiptReviewPackageSize(String size) {
    return 'Packung: $size';
  }

  @override
  String get receiptReviewNutritionFat => 'Fett';

  @override
  String get receiptReviewNutritionCarbs => 'KH';

  @override
  String get receiptReviewNutritionProtein => 'Eiweiß';

  @override
  String receiptDraftUnfinished(String store, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Beleg von $store, $dateString noch nicht fertig';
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

    return 'Beleg vom $dateString, $timeString noch nicht analysiert';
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

    return 'Den Beleg vom $dateString, $timeString können wir nicht mehr lesen';
  }

  @override
  String receiptDraftCount(int count) {
    return '$count Belege noch nicht fertig';
  }

  @override
  String get receiptDraftResume => 'Fortsetzen';

  @override
  String get receiptDraftReanalyze => 'Erneut analysieren';

  @override
  String get receiptDraftDiscard => 'Verwerfen';

  @override
  String get receiptDraftDiscardTitle => 'Beleg verwerfen?';

  @override
  String get receiptDraftDiscardMessage =>
      'Wir löschen den Beleg und seine Fotos von diesem Handy.';

  @override
  String receiptDraftDiscardSavedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artikel',
      one: '1 Artikel',
    );
    return 'Wir haben schon $_temp0 in deinen Vorrat gelegt. Sollen sie dort bleiben?';
  }

  @override
  String get receiptDraftKeepSaved => 'Behalten';

  @override
  String get receiptDraftRemoveSaved => 'Entfernen';

  @override
  String get receiptDraftDiscardFailed =>
      'Wir konnten den Beleg nicht verwerfen.';

  @override
  String get receiptSaveFailed =>
      'Wir konnten den Beleg nicht speichern. Deine Änderungen sind gesichert.';

  @override
  String get receiptDraftsLoadFailed =>
      'Wir konnten deine angefangenen Belege nicht laden.';

  @override
  String get receiptReviewResolveOpenItems =>
      'Bitte alle offenen Positionen bestätigen oder ignorieren.';

  @override
  String receiptDraftAnalyzing(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'dd.MM.',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH:mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Beleg vom $dateString, $timeString wird analysiert …';
  }

  @override
  String get receiptAnalysisDone => 'Analyse ist fertig';

  @override
  String get receiptAnalysisFailed => 'Analyse fehlgeschlagen';

  @override
  String get receiptAnalysisOpen => 'Beleg öffnen';

  @override
  String get receiptAnalysisLater => 'Später';

  @override
  String get recoveryKeyTitle => 'Wiederherstellungsschlüssel';

  @override
  String get recoveryKeyExplanation =>
      'Dein Tagebuch, dein Gewicht und deine Körperdaten werden verschlüsselt, bevor sie dieses Handy verlassen. Ein neues Handy mit demselben Google- oder Apple-Konto bekommt den Schlüssel meist automatisch. Diesen Wiederherstellungsschlüssel brauchst du nur, wenn du zwischen Android und iPhone wechselst oder dein Handy verlierst. Niemand kann ihn für dich wiederherstellen, auch wir nicht.';

  @override
  String get recoveryKeySaveToPasswordManagerAction =>
      'Im Passwortmanager speichern';

  @override
  String get recoveryKeySaved => 'Wiederherstellungsschlüssel gespeichert';

  @override
  String get recoveryKeySaveFailed =>
      'Wiederherstellungsschlüssel konnte nicht gespeichert werden.';

  @override
  String get recoveryKeyNotSavedHint => 'Noch nicht gesichert';

  @override
  String get recoveryKeyCopyTooltip => 'Wiederherstellungsschlüssel kopieren';

  @override
  String get recoveryKeyCopied => 'Wiederherstellungsschlüssel kopiert';

  @override
  String get recoveryKeyConfirmAction => 'Ich habe ihn gespeichert';

  @override
  String get recoveryKeyConfirmFailed =>
      'Bestätigung konnte nicht gespeichert werden.';

  @override
  String get recoveryKeyUnavailable =>
      'Gäste haben keinen Wiederherstellungsschlüssel. Verknüpfe ein Konto, um einen zu bekommen.';

  @override
  String get dataKeyRestoreTitle => 'Daten wiederherstellen';

  @override
  String get dataKeyRestoreExplanation =>
      'Deine Daten sind verschlüsselt. Gib den Wiederherstellungsschlüssel ein, den du beim Anlegen deines Kontos gespeichert hast.';

  @override
  String get dataKeyRestoreAction => 'Wiederherstellen';

  @override
  String get dataKeyRestoreInvalid =>
      'Dieser Wiederherstellungsschlüssel stimmt nicht.';

  @override
  String get dataKeyRestoreFailed =>
      'Daten konnten nicht wiederhergestellt werden.';

  @override
  String get dataKeyStartFreshAction => 'Ohne alte Daten neu starten';

  @override
  String get dataKeyStartFreshDialogTitle => 'Alte Daten löschen?';

  @override
  String get dataKeyStartFreshDialogMessage =>
      'Ohne den Wiederherstellungsschlüssel können dein Tagebuch, dein Gewicht und deine Ziele nicht gelesen werden. Sie werden gelöscht. Dein Vorrat wird auch gelöscht, außer andere Mitglieder teilen deinen Haushalt: Dann kann ein Mitglied ihn dir wieder freigeben.';

  @override
  String get dataKeyStartFreshConfirmAction => 'Löschen und neu starten';

  @override
  String get dataKeyStartFreshFailed => 'Neustart fehlgeschlagen.';

  @override
  String get dataKeyLoadFailed =>
      'Dein Datenschlüssel konnte nicht geladen werden. Prüfe deine Verbindung.';

  @override
  String get dataKeyRetryAction => 'Erneut versuchen';

  @override
  String get calorieGoalLoadFailed =>
      'Dein Ziel konnte nicht geladen werden. Prüfe deine Verbindung.';

  @override
  String get calorieGoalLoadRetryAction => 'Erneut versuchen';

  @override
  String get calorieGoalLoadFailedSignOutAction => 'Abmelden';

  @override
  String get calorieGoalLoadFailedSignOutFailed =>
      'Abmelden hat nicht geklappt. Prüfe deine Verbindung.';

  @override
  String get dataKeyPickFromPasswordManagerAction =>
      'Aus Passwortmanager einfügen';

  @override
  String get dataKeyPickFailed =>
      'Passwortmanager konnte nicht geöffnet werden.';

  @override
  String get foodEstimateHeadline => 'Was isst du?';

  @override
  String get foodEstimateHint => 'Foto, Text oder beides. Eins reicht.';

  @override
  String get foodEstimateDescriptionHint =>
      'z. B. ohne Zwiebeln, extra Soße, großer Teller';

  @override
  String get foodEstimateChipLargePortion => 'große Portion';

  @override
  String get foodEstimateChipRestaurant => 'Restaurant';

  @override
  String get foodEstimateChipHomemade => 'selbst gekocht';

  @override
  String get foodEstimateChipHalfEaten => 'halb gegessen';

  @override
  String get foodEstimateAnalyze => 'Analysieren';

  @override
  String get foodEstimateAnalyzing => 'Analysiere …';

  @override
  String get foodEstimateNotFood => 'Auf den Fotos ist kein Essen zu erkennen.';

  @override
  String get foodEstimateUnclear =>
      'Das Essen ist nicht zu erkennen. Nimm ein helleres Foto oder beschreibe es.';

  @override
  String get foodEstimateFailed =>
      'Die Schätzung hat nicht geklappt. Bitte versuche es erneut.';

  @override
  String get foodEstimateOverline => 'KI-Schätzung';

  @override
  String get foodEstimateReanalyze => 'Neu analysieren';

  @override
  String get foodEstimateAddToStock => 'In Vorrat';

  @override
  String get foodEstimateApply => 'Übernehmen';

  @override
  String get foodEstimateLevelLean => 'mager';

  @override
  String get foodEstimateLevelNormal => 'normal';

  @override
  String get foodEstimateLevelRich => 'reichhaltig';

  @override
  String get foodEstimateTakePhoto => 'Foto machen';

  @override
  String get foodEstimateTakePhotoHint => 'Teller, Verpackung oder Speisekarte';

  @override
  String get foodEstimateFromGallery => 'oder Bild aus Galerie';

  @override
  String get foodEstimateAnotherPhoto => 'Noch eins';

  @override
  String get foodEstimatePhotoNotSaved =>
      'Das Foto konnte nicht gespeichert werden. Das Essen wird ohne Bild gespeichert.';

  @override
  String get foodEstimateDiscardQuestion => 'KI-Suche verwerfen?';

  @override
  String get foodEstimateDiscardConsequence =>
      'Wir speichern deine Fotos und deine Beschreibung nicht.';

  @override
  String foodEstimateRemovePhoto(int index) {
    return 'Foto $index entfernen';
  }

  @override
  String get homeMenuClose => 'Menü schließen';

  @override
  String get homeMenuSectionYou => 'Du';

  @override
  String get homeMenuSectionKitchen => 'Küche';

  @override
  String get homeMenuSectionApp => 'App';

  @override
  String get homeMenuLinkAccount => 'Konto verknüpfen';

  @override
  String get homeMenuGuest => 'Gastmodus';

  @override
  String get appName => 'YAMT';

  @override
  String get profileNoValue => '–';

  @override
  String profileWeightChartDays(int days) {
    return '$days Tage';
  }

  @override
  String get profileWeightMeasuredLabel => 'Gemessen';

  @override
  String profileWeighInDay(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vor $days Tagen',
      one: 'gestern',
      zero: 'heute',
    );
    return '$_temp0';
  }

  @override
  String get profileWeightStartLabel => 'Start';

  @override
  String get profileWeightStartNote => 'am Zielstart';

  @override
  String get profileWeightTrendLabel => 'Trend';

  @override
  String get profileWeightPerWeek => 'pro Woche';

  @override
  String get profileBodySection => 'Körper';

  @override
  String get profileTrainingLabel => 'Training';

  @override
  String get profileTrainingNone => 'Keine';

  @override
  String profileTrainingOffset(String kcal) {
    return '$kcal kcal pro Einheit';
  }

  @override
  String get profileMacroWeightLabel => 'Gewicht für Nährwerte';

  @override
  String profileMacroWeightSince(String date) {
    return 'seit $date';
  }

  @override
  String get profileTdeeLabel => 'Verbrauch';

  @override
  String get profileTdeeLearned => 'gelernt';

  @override
  String get profileTdeeEstimated => 'geschätzt';

  @override
  String progressGoalLose(String weight) {
    return 'Abnehmen auf $weight kg';
  }

  @override
  String progressGoalGain(String weight) {
    return 'Zunehmen auf $weight kg';
  }

  @override
  String get progressGoalMaintain => 'Gewicht halten';

  @override
  String get profileHeightTitle => 'Größe';

  @override
  String get profileBirthDateTitle => 'Geburtstag';

  @override
  String get profileSexTitle => 'Geschlecht';

  @override
  String get profileStartWeightTitle => 'Startgewicht';

  @override
  String get profileWeightSection => 'Gewicht';

  @override
  String get profileUnitCm => 'cm';

  @override
  String get profileUnitKg => 'kg';

  @override
  String profileHeightRange(String min, String max) {
    return 'Zwischen $min und $max cm';
  }

  @override
  String profileStartWeightRange(String min, String max) {
    return 'Zwischen $min und $max kg';
  }

  @override
  String get profileEditCancel => 'Abbrechen';

  @override
  String get profileEditApply => 'Übernehmen';

  @override
  String get profileEditSaveFailed =>
      'Die Änderung konnte nicht gespeichert werden.';

  @override
  String get profileEditEffectToday => 'Das ändert sich ab heute';

  @override
  String profileEditEffectFromGoalStart(String date) {
    return 'Das ändert sich ab Zielstart am $date';
  }

  @override
  String get profileEditKcalLabel => 'Kalorienziel';

  @override
  String profileEditKcalStays(String kcal) {
    return 'bleibt $kcal kcal';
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
  String get profileEditMacrosLabel => 'Nährwerte';

  @override
  String get profileEditMacrosStay => 'bleiben gleich';

  @override
  String get profileEditNoteLearned =>
      'Dein Verbrauch ist gelernt. Deshalb ändert sich nur die Aufteilung der Nährwerte.';

  @override
  String get profileEditNoteManual =>
      'Dein Kalorienziel ist fest eingestellt. Deshalb ändert sich nur die Aufteilung der Nährwerte.';

  @override
  String get profileEditNoteCorrection =>
      'Noch ist kein Verbrauch gelernt. Deshalb rechnet die App dein Kalorienziel ab dem Zielstart neu.';

  @override
  String get profileEditNoteNoGoal =>
      'Du hast gerade kein Ziel. Die Angabe zählt ab deinem nächsten Ziel.';

  @override
  String profileTrainingRunRange(String start, String end) {
    return 'Abschnitt $start – $end';
  }

  @override
  String profileTrainingRunNote(String date) {
    return 'diesen Abschnitt bis $date';
  }

  @override
  String get profileTrainingEffectTitle =>
      'Das ändert sich in diesem Abschnitt';

  @override
  String profileTrainingBecomesTraining(String date) {
    return '$date wird Trainingstag';
  }

  @override
  String profileTrainingBecomesRest(String date) {
    return '$date wird normaler Tag';
  }

  @override
  String get profileTrainingRunSum => 'Summe des Abschnitts';

  @override
  String get profileTrainingNote =>
      'Gilt nur für diesen Abschnitt, wie ein Tagestyp im Tagebuch. Die Summe des Abschnitts bleibt. Bei eingeschaltetem Ausgleich verteilen wir auf die restlichen Tage, um wie viel vergangene Tage darüber oder darunter lagen.';

  @override
  String get profileTrainingPauseDay => 'Pausentag';

  @override
  String profileTrainingOtherRestDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übrige normale Tage',
      one: 'Übriger normaler Tag',
    );
    return '$_temp0';
  }

  @override
  String profileTrainingOtherTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übrige Trainingstage',
      one: 'Übriger Trainingstag',
    );
    return '$_temp0';
  }

  @override
  String get caloriesGoalBodyStepTitle => 'Deine Körperdaten';

  @override
  String get caloriesGoalBodyEditInProfile => 'Im Profil bearbeiten';

  @override
  String caloriesGoalBodyHeightValue(String height) {
    return '$height cm';
  }

  @override
  String caloriesGoalBodyAgeValue(int age) {
    return '$age Jahre';
  }

  @override
  String caloriesGoalBodyAgeWithBirthday(int age, String birthday) {
    return '$age Jahre · $birthday';
  }

  @override
  String get homeActionEat => 'Essen';

  @override
  String get inventoryAddBarcodeDescription =>
      'Packung scannen und in den Vorrat legen';

  @override
  String get diaryQuickEatBarcodeDescription =>
      'Packung scannen und Gegessenes eintragen';

  @override
  String get diaryQuickEatInventoryDescription =>
      'Etwas aus deinem Vorrat essen';

  @override
  String get diaryQuickEatQuickEntryDescription =>
      'Kalorien und Nährwerte von Hand eintragen';

  @override
  String get diaryQuickEatAiDescription =>
      'Beschreib eine Mahlzeit, die KI schätzt sie';

  @override
  String get diaryQuickEatSearchDescription =>
      'Lebensmittel nach Name oder Marke finden';

  @override
  String diaryCheckInRunKicker(int run, String range) {
    return 'Abschnitt $run · $range';
  }

  @override
  String diaryCheckInRangeKicker(String range) {
    return '$range';
  }

  @override
  String get diaryCheckInReviewTitle => 'Abschnitt geschafft';

  @override
  String get diaryCheckInBlockedTitle => 'Rückblick braucht Daten';

  @override
  String diaryCheckInGoalSince(String weight, String date) {
    return 'Ziel $weight kg · seit $date';
  }

  @override
  String diaryCheckInSince(String date) {
    return 'Seit $date';
  }

  @override
  String get diaryCheckInTrendFact => 'Trend';

  @override
  String diaryCheckInTrendChange(String change) {
    return '$change kg seit Start';
  }

  @override
  String get diaryCheckInEatenFact => 'Gegessen';

  @override
  String get diaryCheckInPerDay => 'kcal / Tag';

  @override
  String get diaryCheckInTrainingFact => 'Training';

  @override
  String get diaryCheckInTrainingDaysCaption => 'Tage im Abschnitt';

  @override
  String get diaryCheckInWeightChart => 'Gewicht';

  @override
  String get diaryCheckInTrend => 'Trend';

  @override
  String get diaryCheckInTdeeChart => 'Berechneter Verbrauch je Abschnitt';

  @override
  String get diaryCheckInMeasuredTdee => 'Berechneter Verbrauch';

  @override
  String diaryCheckInMeasuredTdeeDetail(String kcal) {
    return '$kcal kcal aus diesem Abschnitt';
  }

  @override
  String get diaryCheckInGoalKcalCaption => 'kcal Ziel';

  @override
  String get diaryCheckInChangeGoal => 'Ziel ändern';

  @override
  String get diaryCheckInChangeGoalDetail =>
      'Zielgewicht oder Tempo neu setzen';

  @override
  String get diaryCheckInNext => 'Weiter';

  @override
  String get diaryCheckInBack => 'Zurück';

  @override
  String get diaryCheckInTrainingTitle => 'Wann trainierst du?';

  @override
  String get diaryCheckInTrainingSubtitle =>
      'Tippe die Tage an, an denen du trainierst';

  @override
  String get diaryCheckInSessions => 'Einheiten';

  @override
  String get diaryCheckInSameAsLastRun => 'Wie letzter Abschnitt';

  @override
  String get diaryCheckInNoSession => 'Keine Einheit';

  @override
  String get diaryCheckInAverageGoal => 'Tagesziel im Schnitt';

  @override
  String get diaryCheckInMeasuredSource => 'gemessen';

  @override
  String get diaryCheckInPreviousSource => 'bisher';

  @override
  String diaryCheckInGoalChange(String change) {
    return '$change zur Vorwoche';
  }

  @override
  String diaryCheckInDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get diaryCheckInMacros => 'Nährwerte';

  @override
  String get diaryCheckInMacrosPrevious => 'bisher';

  @override
  String get diaryCheckInMacrosNew => 'neu';

  @override
  String diaryCheckInGramsValue(int grams) {
    return '$grams g';
  }

  @override
  String diaryCheckInMacroWeightDetail(String weight) {
    return 'Eiweiß und Fett zählen mit $weight kg.';
  }

  @override
  String get diaryCheckInStartWeek => 'Woche starten';

  @override
  String get diaryCheckInGoalReachedKicker => 'Ziel erreicht';

  @override
  String diaryCheckInGoalReachedBody(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: '1 Woche',
    );
    return 'Du hast dein Zielgewicht in $_temp0 erreicht.';
  }

  @override
  String get diaryCheckInStartFact => 'Start';

  @override
  String get diaryCheckInTodayFact => 'Heute';

  @override
  String get diaryCheckInDoneFact => 'Geschafft';

  @override
  String diaryCheckInPerWeek(String change) {
    return '$change kg / Woche';
  }

  @override
  String get diaryCheckInStartNewGoal => 'Neues Ziel starten';

  @override
  String get diaryCheckInClose => 'Schließen';

  @override
  String get diaryCheckInLoadFailed =>
      'Der Rückblick konnte nicht geladen werden.';

  @override
  String get diaryHoloPreviewAction => 'Vorschau Holo-Budgetkarte';

  @override
  String get diaryCheckInPreviewAction => '7-Tage-Rückblick Vorschau';

  @override
  String get diaryCheckInGoalReachedPreviewAction => 'Vorschau Ziel erreicht';

  @override
  String diaryCheckInPreviewResult(String action, int days) {
    return 'Vorschau: $action, $days Trainingstage, nichts gespeichert';
  }

  @override
  String get diaryCheckInMissingDataPreviewAction => 'Vorschau Daten fehlen';

  @override
  String get homeMenuDebugSection => 'Debug';

  @override
  String get diaryCheckInFixedDaysHint =>
      'Vergangene Tage und Pausentage bleiben, wie sie sind.';

  @override
  String cookbookOpenMealRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen offen',
      one: '1 Zeile offen',
    );
    return 'Im Vorrat · $_temp0';
  }

  @override
  String get cookbookContinueAction => 'Weiter';

  @override
  String cookbookInPotOpenRows(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen offen',
      one: '1 Zeile offen',
    );
    return 'Im Topf seit $time · $_temp0';
  }

  @override
  String get cookbookNewTemplateTitle => 'Neue Vorlage';

  @override
  String get cookbookRecipesEmpty =>
      'Noch keine Rezepte. Fotografier eins ab, füg es ein, tipp es oder nimm einen Link.';

  @override
  String get cookbookRecipePlanAction => 'Planen';

  @override
  String get cookbookRecipeMoreTooltip => 'Mehr';

  @override
  String get cookbookPinFailed =>
      'Wir konnten den Favoriten nicht speichern. Versuch es noch einmal.';

  @override
  String get cookbookAllRecipesTitle => 'Alle Rezepte';

  @override
  String get cookbookSwitchFavorites => 'Favoriten';

  @override
  String get cookbookSwitchTemplates => 'Vorlagen';

  @override
  String get cookbookFavoriteLabel => 'Favorit';

  @override
  String get cookbookEmptyLastCookedLine =>
      'Was du kochst, zeigen wir dir hier.';

  @override
  String get cookbookEmptyFavoritesLine =>
      'Tipp bei einem Rezept auf das Herz, dann zeigen wir es dir hier.';

  @override
  String get cookbookSortLastCooked => 'Zuletzt gekocht';

  @override
  String get cookbookSortNewestFirst => 'Neueste zuerst';

  @override
  String get cookbookSortAlphabetical => 'A–Z';

  @override
  String get cookbookSortFewestKcal => 'Wenigste kcal zuerst';

  @override
  String get cookbookLoadFailed => 'Das Kochbuch konnte nicht geladen werden.';

  @override
  String get cookbookRemoveAction => 'Entfernen';

  @override
  String get cookbookEntryMenuHint => 'Aktionen zeigen';

  @override
  String cookbookRemovedMessage(String name) {
    return '$name entfernt';
  }

  @override
  String cookbookRemoveQuestion(String name) {
    return '$name entfernen?';
  }

  @override
  String get cookbookRemoveRecipeConsequence =>
      'Wir löschen das Rezept aus dem Kochbuch.';

  @override
  String get cookbookRemoveTemplateConsequence =>
      'Wir löschen die Vorlage aus dem Kochbuch.';

  @override
  String cookbookRemoveFailed(String name) {
    return '$name konnte nicht entfernt werden.';
  }

  @override
  String get homeActionWeigh => 'Wiegen';

  @override
  String get homeActionProgress => 'Erfassen';

  @override
  String get cookbookFreeCookingAction => 'Frei kochen';

  @override
  String recipeIngredientsPortions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'für $count Portionen',
      one: 'für 1 Portion',
    );
    return '$_temp0';
  }

  @override
  String get cookingIngredientsTitle => 'Zutaten';

  @override
  String cookingAmountWithUnit(int amount, String unit) {
    return '$amount $unit';
  }

  @override
  String cookingPieces(int count) {
    return '$count Stk.';
  }

  @override
  String get cookingTypeAction => 'Schreiben';

  @override
  String get cookingTypeHint => 'z. B. 200 g Reis';

  @override
  String get cookingAddAction => 'Hinzufügen';

  @override
  String get cookingCookAction => 'Kochen';

  @override
  String get cookingSaveFailed =>
      'Die Mahlzeit konnte nicht gespeichert werden.';

  @override
  String get cookingDiscardTitle => 'Mahlzeit verwerfen?';

  @override
  String get cookingDiscardAction => 'Verwerfen';

  @override
  String get cookingVoiceUnavailable =>
      'Spracheingabe geht auf diesem Gerät nicht.';

  @override
  String get cookingVoicePermissionDenied =>
      'Erlaube das Mikrofon, um Zutaten zu sagen.';

  @override
  String get cookingVoiceFailed => 'Die Spracheingabe konnte nicht starten.';

  @override
  String get preparedMealFillTitle => 'Zeile füllen';

  @override
  String get preparedMealFillStockMatch => 'Im Vorrat gefunden';

  @override
  String get preparedMealFillTake => 'Übernehmen';

  @override
  String get preparedMealFillStock => 'Vorrat';

  @override
  String get preparedMealFillStockDescription => 'Anderes Lebensmittel wählen';

  @override
  String get preparedMealFillSearch => 'Suche';

  @override
  String get preparedMealFillSearchDescription => 'Produkt im Katalog finden';

  @override
  String get preparedMealFillBarcode => 'Barcode';

  @override
  String get preparedMealFillBarcodeDescription => 'Packung scannen';

  @override
  String get preparedMealFillAi => 'KI';

  @override
  String get preparedMealFillAiDescription => 'Aus Foto oder Text schätzen';

  @override
  String get preparedMealFillShoppingList => 'Auf die Einkaufsliste';

  @override
  String get preparedMealFillShoppingListFailed =>
      'Die Zeile konnte nicht auf die Einkaufsliste.';

  @override
  String get preparedMealFillShoppingListDescription =>
      'Zeile bleibt, wie sie ist';

  @override
  String get preparedMealFillIgnore => 'Zeile ignorieren';

  @override
  String preparedMealFillStockLeft(String amount) {
    return '$amount übrig';
  }

  @override
  String get keyboardDoneAction => 'Fertig';

  @override
  String get cookedKicker => 'Gekocht';

  @override
  String cookedOpenRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen offen',
      one: '1 Zeile offen',
    );
    return '$_temp0';
  }

  @override
  String get cookedFillRows => 'Füllen';

  @override
  String get cookedPotTitle => 'Aufteilen';

  @override
  String get cookedPortions => 'Portionen';

  @override
  String get cookedPortionsLess => 'Eine Portion weniger';

  @override
  String get cookedPortionsMore => 'Eine Portion mehr';

  @override
  String get cookedUtensil => 'Behälter';

  @override
  String get cookedPickUtensil => 'Wählen';

  @override
  String cookedUtensilOption(String name, int grams) {
    return '$name · $grams g';
  }

  @override
  String cookedUtensilWeight(int grams) {
    return '$grams g';
  }

  @override
  String get cookedGrossWeight => 'Auf der Waage';

  @override
  String get cookedWeighTip => 'Tipp: wiegen, wenn das Essen abgekühlt ist.';

  @override
  String cookedNetWeight(int grams) {
    return '$grams g Essen';
  }

  @override
  String get cookedTooLight => 'Nicht schwerer als der leere Behälter';

  @override
  String cookedPerPortionWeighed(int grams, int kcal) {
    return 'Portion $grams g · $kcal kcal';
  }

  @override
  String cookedPerPortion(int kcal) {
    return '$kcal kcal pro Portion';
  }

  @override
  String get cookedPieces => 'Stück';

  @override
  String get cookedPiecesLess => 'Ein Stück weniger';

  @override
  String get cookedPiecesMore => 'Ein Stück mehr';

  @override
  String cookedPiecesHint(int count) {
    return 'Stück brauchen kein Gewicht. Jedes Stück ist 1/$count der Nährwerte.';
  }

  @override
  String cookedPerPiece(int kcal) {
    return '$kcal kcal pro Stück';
  }

  @override
  String inventoryRowMealFromRecipePieces(String left, int total) {
    return 'Aus Rezept · $left von $total Stück';
  }

  @override
  String inventoryEatSheetPiecesHeader(num count, String amount) {
    return '$amount Stück';
  }

  @override
  String preparedMealPiecesRemaining(String remaining, int total) {
    return '$remaining/$total Stück';
  }

  @override
  String get cookedCombinedKicker => 'Kombiniert';

  @override
  String get cookedWeight => 'Gewicht';

  @override
  String cookedIngredientsWeight(int grams) {
    return '$grams g aus den Zutaten';
  }

  @override
  String get cookedWeighInstead => 'Gewicht stimmt nicht? Mit Behälter wiegen';

  @override
  String get cookedDiscardBody => 'Die Zutaten gehen zurück in den Vorrat.';

  @override
  String get cookedDiscardFailed =>
      'Mahlzeit konnte nicht verworfen werden. Die Zutaten sind noch nicht zurück im Vorrat.';

  @override
  String get cookedSave => 'In den Vorrat';

  @override
  String get cookedNeedsUtensil => 'Erst den Behälter wählen';

  @override
  String cookedSaved(String name) {
    return '$name ist im Vorrat';
  }

  @override
  String get cookedToCookbook => 'Ins Kochbuch';

  @override
  String get cookedToCookbookNote => 'Zutaten und Mengen von heute';

  @override
  String cookedSavedWithCookbook(String name) {
    return '$name ist im Vorrat und im Kochbuch';
  }

  @override
  String get cookedCookbookFailed =>
      'Die Mahlzeit ist im Vorrat, konnte aber nicht ins Kochbuch.';

  @override
  String recipeOriginalPortions(int count) {
    return 'Original für $count';
  }

  @override
  String recipeVersionDiffSwap(String food, String originalFood) {
    return '$food statt $originalFood';
  }

  @override
  String recipeVersionDiffSwapAmount(
    String amount,
    String food,
    String originalAmount,
    String originalFood,
  ) {
    return '$amount $food statt $originalAmount $originalFood';
  }

  @override
  String recipeVersionDiffSwapNewAmount(
    String amount,
    String food,
    String originalFood,
  ) {
    return '$amount $food statt $originalFood';
  }

  @override
  String recipeVersionDiffSwapOriginalAmount(
    String food,
    String originalAmount,
    String originalFood,
  ) {
    return '$food statt $originalAmount $originalFood';
  }

  @override
  String recipeVersionDiffAmount(
    String food,
    String amount,
    String originalAmount,
    String unit,
  ) {
    return '$food $amount statt $originalAmount $unit';
  }

  @override
  String recipeVersionDiffAmountFull(
    String food,
    String amount,
    String originalAmount,
  ) {
    return '$food $amount statt $originalAmount';
  }

  @override
  String recipeVersionDiffWithout(String food) {
    return 'ohne $food';
  }

  @override
  String recipeVersionDiffAdded(String food) {
    return '+ $food';
  }

  @override
  String recipeVersionDiffFor(int count) {
    return 'Für $count';
  }

  @override
  String get recipeVersionDiffStepsChanged => 'Schritte geändert';

  @override
  String get recipeVersionDiffSameAsOriginal => 'Wie das Original';

  @override
  String get recipeVersionOriginal => 'Original';

  @override
  String get recipeVersionTitle => 'Fassung';

  @override
  String recipeVersionLastTime(String date) {
    return 'Wie letztes Mal · $date';
  }

  @override
  String get recipeVersionDelete => 'Fassung löschen';

  @override
  String recipeVersionLastTimeOmitted(String food) {
    return '$food (letztes Mal weggelassen)';
  }

  @override
  String get recipeVersionLastTimeName => 'Wie letztes Mal';

  @override
  String recipeVersionOriginalAmount(String amount) {
    return 'Original: $amount';
  }

  @override
  String recipeVersionKeepAmountQuestion(String amount, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: '$portions Portionen',
      one: '1 Portion',
    );
    return 'Letztes Mal $amount bei $_temp0. So lassen?';
  }

  @override
  String recipeVersionKeepAmount(String amount) {
    return 'Bei $amount bleiben';
  }

  @override
  String get recipeVersionNameLabel => 'Name der Fassung';

  @override
  String recipeVersionNameDefault(int number) {
    return 'Fassung $number';
  }

  @override
  String get recipeVersionNameTaken => 'Diesen Namen hat schon eine Fassung.';

  @override
  String get recipeVersionSaveTitle => 'Als Fassung speichern';

  @override
  String get recipeVersionSaveAsNew => 'Als neue Fassung';

  @override
  String get recipeVersionKeepAsVersion => 'Als Fassung merken';

  @override
  String recipeVersionSaveChanges(String name) {
    return '„$name“ ändern';
  }

  @override
  String recipeVersionSaved(String name) {
    return '„$name“ gespeichert. Das Original bleibt.';
  }

  @override
  String recipeVersionChangedSaved(String name) {
    return '„$name“ gespeichert';
  }

  @override
  String get recipeVersionOriginalStays => 'Das Original bleibt, wie es ist.';

  @override
  String get recipeVersionSaveFailed =>
      'Wir konnten die Fassung nicht speichern.';

  @override
  String recipeVersionDeleteQuestion(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get recipeVersionDeleteConsequence =>
      'Wir löschen diese Fassung. Das Original bleibt.';

  @override
  String recipeVersionDeleted(String name) {
    return '„$name“ gelöscht';
  }

  @override
  String get recipeCookingEditTitle => 'Für dieses Kochen ändern';

  @override
  String get recipeCookingEditSave => 'Für dieses Kochen übernehmen';

  @override
  String get recipeCookingEditNote =>
      'Das Original bleibt, wie es ist. Nach dem Kochen kannst du dir das als Fassung merken.';

  @override
  String recipeChangedForCooking(String changes) {
    return 'Für dieses Kochen geändert: $changes';
  }

  @override
  String recipePortionsHint(int count, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengen im Text gelten für $count Portionen. Du kochst $portions.',
      one: 'Mengen im Text gelten für 1 Portion. Du kochst $portions.',
    );
    return '$_temp0';
  }

  @override
  String get recipeRowReady => 'bereit';

  @override
  String recipeRowSwapped(String food) {
    return 'statt $food';
  }

  @override
  String recipeRowInRecipe(String amount) {
    return 'Im Rezept $amount';
  }

  @override
  String recipeVersionGone(String name) {
    return '„$name“ gibt es nicht mehr.';
  }

  @override
  String get recipeStepsTitle => 'Zubereitung';

  @override
  String get recipeNotFound => 'Das Rezept gibt es nicht mehr.';

  @override
  String get recipeLoadFailed =>
      'Das Rezept oder der Vorrat konnte nicht geladen werden.';

  @override
  String get recipeAssignmentNoAnswer =>
      'Wir konnten die Zutaten gerade nicht zuordnen. Wir holen das später nach.';

  @override
  String get cookedDoneElsewhere =>
      'Diese Mahlzeit ist schon gekocht und im Vorrat.';

  @override
  String get cookedLoadFailed => 'Die Mahlzeit konnte nicht geladen werden.';

  @override
  String get preparedMealGone => 'Mahlzeit nicht mehr im Vorrat';

  @override
  String cookbookInPotSince(String time) {
    return 'Im Topf seit $time';
  }

  @override
  String get cookbookRunningTitle => 'Läuft';

  @override
  String get cookbookRunFreeName => 'Frei kochen';

  @override
  String get cookbookRunStatusPots => 'Utensilien wählen';

  @override
  String cookbookRunStatusPausedShopping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pausiert bis eingekauft · $count im Einkauf',
      one: 'Pausiert bis eingekauft · 1 im Einkauf',
      zero: 'Pausiert bis eingekauft',
    );
    return '$_temp0';
  }

  @override
  String get cookbookRunStatusCook => 'Kochen';

  @override
  String cookbookRunStatusCookTimer(String time) {
    return 'Kochen · Timer bis $time';
  }

  @override
  String cookbookRunStatusCookStep(int step) {
    return 'Kochen · Schritt $step';
  }

  @override
  String get cookbookRunStatusPortion => 'Portionieren';

  @override
  String cookbookRunStartedBy(String who, String since) {
    return '$who · seit $since';
  }

  @override
  String get cookbookRunStartedByYou => 'du';

  @override
  String get cookbookRunStartedBySomeone => 'Jemand';

  @override
  String get appUpdateRequiredTitle => 'yamt aktualisieren';

  @override
  String get appUpdateRequiredBody =>
      'Diese Version von yamt ist zu alt für deine Daten. Aktualisiere die App, um weiterzumachen.';

  @override
  String get appUpdateAction => 'Aktualisieren';

  @override
  String appUpdateAvailable(String version) {
    return 'yamt $version ist verfügbar';
  }

  @override
  String get appUpdateStoreOpenFailed =>
      'Der Store konnte nicht geöffnet werden.';

  @override
  String whatsNewNotice(String version, String point) {
    return 'Neu in $version: $point';
  }

  @override
  String get whatsNewShowAll => 'Alles ansehen';

  @override
  String whatsNewTitle(String version) {
    return 'Neu in $version';
  }

  @override
  String get whatsNewAdded => 'Neu';

  @override
  String get whatsNewImproved => 'Verbessert';

  @override
  String get whatsNewFixed => 'Behoben';

  @override
  String whatsNewPoint(String point) {
    return '• $point';
  }

  @override
  String get connectivityOfflineBanner => 'Offline – keine Verbindung';

  @override
  String get connectivityBackOnline => 'Wieder online';

  @override
  String get progressPhotoCaptureTitle => 'Foto hinzufügen';

  @override
  String get progressPhotoPoseLabel => 'Pose';

  @override
  String get progressPhotoPoseFront => 'Vorne';

  @override
  String get progressPhotoPoseSide => 'Seitlich';

  @override
  String get progressPhotoPoseBack => 'Hinten';

  @override
  String get progressPhotoDayLabel => 'Tag';

  @override
  String get progressPhotoWeightLabel => 'Gewicht in kg (optional)';

  @override
  String get progressPhotoWeightHelper => 'Leer lassen: Gewicht des Tages';

  @override
  String progressPhotoWeightInvalid(String min, String max) {
    return 'Gib ein Gewicht zwischen $min und $max kg ein.';
  }

  @override
  String get progressPhotoReplaceHint =>
      'Für diesen Tag und diese Pose gibt es schon ein Foto. Ein neues ersetzt es.';

  @override
  String get progressPhotoSaveFailed =>
      'Das Foto konnte nicht gespeichert werden.';

  @override
  String get progressPhotoFromGallery => 'Aus Galerie';

  @override
  String get progressPhotoCamera => 'Kamera';

  @override
  String get progressPhotoPrivacy =>
      'Verschlüsselt. Nur du siehst deine Fotos.';

  @override
  String get progressPhotoSaved => 'Foto gespeichert';

  @override
  String progressPhotoCaption(String day, String kg) {
    return '$day · $kg kg';
  }

  @override
  String get progressPhotosLoadFailed =>
      'Die Fotos konnten nicht geladen werden.';

  @override
  String get progressPhotoLoadFailed => 'Das Foto konnte nicht geladen werden.';

  @override
  String get progressPhotoLabel => 'Fortschrittsfoto';

  @override
  String get progressActionWeighDescription => 'Gewicht für heute eintragen';

  @override
  String get progressActionPhoto => 'Foto';

  @override
  String get progressActionPhotoDescription =>
      'Fortschrittsfoto aufnehmen oder aus der Galerie';

  @override
  String get diaryCheckInPhotoTitle => 'Dein Weg bisher';

  @override
  String get diaryCheckInPhotoSubtitle =>
      'Gleiche Pose, gleiches Licht wie beim letzten Mal.';

  @override
  String get diaryCheckInPhotoFirst => 'Erstes';

  @override
  String get diaryCheckInPhotoMiddle => 'Mitte';

  @override
  String get diaryCheckInPhotoNew => 'Neu';

  @override
  String get diaryCheckInPhotoAdd => 'Foto';

  @override
  String get progressPhotosEmpty =>
      'Noch keine Fotos. Füg eins hinzu oder mach es im nächsten Rückblick.';

  @override
  String get progressPhotosEmptyPastGoal => 'Keine Fotos aus diesem Ziel.';

  @override
  String get progressPhotoEmptyHint => 'Kein Foto';

  @override
  String get progressPhotosAdd => 'Foto hinzufügen';

  @override
  String get progressPhotosAll => 'Alle Fotos';

  @override
  String get progressPhotosCompare => 'Vergleichen';

  @override
  String get progressPhotosBefore => 'Vorher';

  @override
  String get progressPhotosAfter => 'Nachher';

  @override
  String get progressPhotosTitle => 'Fotos';

  @override
  String progressPhotosGoalGroup(int number, String date) {
    return 'Ziel $number · seit $date';
  }

  @override
  String get progressPhotosBeforeGoals => 'Vor dem ersten Ziel';

  @override
  String progressPhotosWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'in $weeks Wochen',
      one: 'in 1 Woche',
      zero: 'in weniger als 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String get progressPhotoDeleteTitle => 'Foto löschen?';

  @override
  String get progressPhotoDeleteBody => 'Das Foto wird endgültig gelöscht.';

  @override
  String get progressPhotoDelete => 'Löschen';

  @override
  String get progressPhotoDeleteFailed =>
      'Das Foto konnte nicht gelöscht werden.';

  @override
  String get progressPhotoReplace => 'Ersetzen';

  @override
  String get progressPhotoMove => 'Verschieben';

  @override
  String get progressPhotoOpen => 'Foto öffnen';

  @override
  String get progressPhotoMoveTitle => 'Foto verschieben';

  @override
  String get progressPhotoMoveReplaceTitle => 'Foto ersetzen?';

  @override
  String get progressPhotoMoveReplaceBody =>
      'An diesem Tag gibt es schon ein Foto dieser Pose. Es wird gelöscht.';

  @override
  String get progressPhotoMoveFailed =>
      'Das Foto konnte nicht verschoben werden.';

  @override
  String get progressPhotoMissing => 'Dieses Foto gibt es nicht mehr.';

  @override
  String progressPhotoViewerCaption(String pose, String caption) {
    return '$pose · $caption';
  }

  @override
  String get progressPhotoCompareTitle => 'Vergleich';

  @override
  String get progressPhotoCompareSlider => 'Vorher und Nachher vergleichen';

  @override
  String get progressWeightsTitle => 'Gewichte';

  @override
  String get progressWeightsAll => 'Alle Gewichte';

  @override
  String get progressWeightsRangeGoal => 'Ziel';

  @override
  String get progressWeightsRangeFourWeeks => '4 Wochen';

  @override
  String get progressWeightsRangeAll => 'Alles';

  @override
  String progressWeightsSinceGoal(String date) {
    return 'Seit Zielstart $date';
  }

  @override
  String progressWeightsSince(String date) {
    return 'Seit $date';
  }

  @override
  String progressWeightsTrend(String kg) {
    return 'Trend $kg kg';
  }

  @override
  String progressWeightsToTarget(String kg) {
    return 'noch $kg kg bis zum Ziel';
  }

  @override
  String progressWeightsTarget(String kg) {
    return 'Ziel $kg kg';
  }

  @override
  String progressWeightsRun(int number, String date) {
    return 'Abschnitt $number · seit $date';
  }

  @override
  String progressWeightsRunTrend(String trend, String change) {
    return 'Trend $trend kg · $change kg';
  }

  @override
  String get progressWeightsSourceManual => 'Von Hand';

  @override
  String get progressWeightsSourceScale => 'Waage';

  @override
  String get progressWeightsEmpty =>
      'In diesem Zeitraum gibt es noch keine Gewichte.';

  @override
  String get progressWeightsHealthTitle => 'Waage automatisch übernehmen';

  @override
  String get progressWeightsHealthBody =>
      'Verbinde Health, dann kommen die Gewichte deiner Waage von selbst.';

  @override
  String get progressWeightsHealthConnect => 'Health verbinden';

  @override
  String get progressWeightsHealthDismiss => 'Ausblenden';

  @override
  String shoppingPlanNeedsDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten fehlen',
      one: '1 Zutat fehlt',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPlanNeedsDialogMessage => 'Auf die Einkaufsliste setzen?';

  @override
  String get shoppingPlanNeedsDialogSkip => 'Nicht jetzt';

  @override
  String get shoppingPlanNeedsDialogAdd => 'Auf die Liste';

  @override
  String get shoppingPlanNeedsDialogNeverAsk => 'Nicht mehr fragen';

  @override
  String get planShortageReminderChannelName => 'Fehlende Zutaten';

  @override
  String planShortageReminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Für morgen fehlen $count Zutaten',
      one: 'Für morgen fehlt 1 Zutat',
    );
    return '$_temp0';
  }

  @override
  String get planShortageReminderBody => 'Auf die Einkaufsliste setzen?';

  @override
  String get planShortageReminderCheckFailed =>
      'Die fehlenden Zutaten ließen sich nicht prüfen.';

  @override
  String get planShortageReminderSettingsFailed =>
      'Die Benachrichtigungseinstellungen ließen sich nicht öffnen.';

  @override
  String get planShortageReminderAllThere => 'Für den Plan ist alles da.';

  @override
  String get progressWeighingEditTitle => 'Gewicht bearbeiten';

  @override
  String get progressWeighingDayLabel => 'Tag';

  @override
  String get progressWeighingTimeLabel => 'Uhrzeit';

  @override
  String get progressWeighingDelete => 'Löschen';

  @override
  String get progressWeighingIgnore => 'Ignorieren';

  @override
  String get progressWeighingCount => 'Wieder zählen';

  @override
  String get progressWeighingOpenHealth => 'In Health öffnen';

  @override
  String get progressWeighingOtherDevice =>
      'Auf einem anderen Gerät in Health gespeichert. Ändern kannst du es nur dort.';

  @override
  String get progressWeighingDeleteQuestion => 'Gewicht löschen?';

  @override
  String get progressWeighingDeleteConsequence => 'Wir löschen dieses Gewicht.';

  @override
  String get progressWeighingDiscardConsequence =>
      'Das Gewicht bleibt, wie es war.';

  @override
  String get progressWeighingDeleteFailed =>
      'Das Gewicht konnte nicht gelöscht werden.';

  @override
  String get progressWeighingIgnoreFailed =>
      'Das Gewicht konnte nicht geändert werden.';

  @override
  String get progressWeighingOpenHealthFailed =>
      'Health konnte nicht geöffnet werden.';

  @override
  String get progressWeighingHealthReadFailed =>
      'Health konnte nicht gelesen werden.';

  @override
  String get diaryBudgetKcalLeft => 'kcal übrig';

  @override
  String get diaryBudgetKcalLeftAfterPlan => 'kcal übrig nach Plan';

  @override
  String get diaryBudgetKcalOver => 'kcal drüber';

  @override
  String diaryBudgetOverValue(String kcal) {
    return '+$kcal';
  }

  @override
  String diaryBudgetPauseEaten(String kcal) {
    return '$kcal kcal gegessen';
  }

  @override
  String diaryBudgetPausePlanned(String kcal) {
    return '+ $kcal geplant';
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
  String get diaryBudgetCarbsLabel => 'Kohlenh.';

  @override
  String get diaryBudgetViewLeft => 'Übrig';

  @override
  String get diaryBudgetViewEaten => 'Gegessen';

  @override
  String diaryBudgetKcalEatenOf(String target) {
    return 'kcal gegessen\nvon $target';
  }

  @override
  String diaryBudgetKcalWithPlanOf(String target) {
    return 'kcal mit Plan\nvon $target';
  }

  @override
  String diaryBudgetKcalEatenOfTarget(String eaten, String target) {
    return '$eaten / $target kcal';
  }

  @override
  String diaryBudgetMacroEaten(String grams) {
    return '$grams g gegessen';
  }

  @override
  String diaryBudgetMacroPlanned(String grams) {
    return '$grams geplant';
  }

  @override
  String get diaryBudgetBufferRow => 'Puffer-Anpassung';

  @override
  String get diaryBudgetCarryoverRow => 'Ausgleich aus der Woche';

  @override
  String get weekBalanceTitle => 'Wochenbudget';

  @override
  String get weekBalanceOff => 'Aus';

  @override
  String get weekBalanceOffHint => 'Jeder Tag steht für sich.';

  @override
  String get weekBalanceShow => 'Nur anzeigen';

  @override
  String get weekBalanceShowHint =>
      'Zeigt die Woche. Dein Tagesbudget bleibt gleich.';

  @override
  String get weekBalanceCarryover => 'Ausgleichen';

  @override
  String weekBalanceCarryoverHint(String kcal) {
    return 'Gleicht die Woche aus, höchstens $kcal kcal pro Tag.';
  }

  @override
  String get weekBalanceChangeLater => 'Später ändern: in den Einstellungen.';

  @override
  String get weekBalanceSaveFailed =>
      'Wochenbudget konnte nicht geändert werden.';

  @override
  String get diaryWeekCardMenuOpen => 'Wochenbudget öffnen';

  @override
  String get diaryWeekToday => 'Heute';

  @override
  String get diaryWeekDayPause => 'Pause';

  @override
  String get diaryWeekDayEmpty => 'leer';

  @override
  String diaryWeekDayOver(String kcal) {
    return '+$kcal';
  }

  @override
  String diaryWeekDayUnder(String kcal) {
    return '−$kcal';
  }

  @override
  String get diaryBudgetPlannedCountedRow => 'Geplant · eingerechnet';

  @override
  String get diaryBudgetOverRow => 'Drüber';

  @override
  String get diaryBudgetAllDays => 'Alle Tage';

  @override
  String get diaryBudgetWeekTitle => 'Tagesarten im Abschnitt';

  @override
  String diaryBudgetRunEndedNotice(String date) {
    return 'Abschnitt beendet · neuer Abschnitt zählt ab $date';
  }

  @override
  String diaryBudgetWeekDaySemantics(String day, String type) {
    return '$day: $type, tippen zum Wechseln';
  }

  @override
  String diaryBudgetWeekPauseDaySemantics(String day, String type) {
    return '$day: $type, mit dem Pause-Knopf setzen';
  }

  @override
  String diaryBudgetTrainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainingstage',
      one: '1 Trainingstag',
    );
    return '$_temp0';
  }

  @override
  String diaryMealKcalOfTarget(String eaten, String target) {
    return '$eaten / $target kcal';
  }

  @override
  String get diaryMealSharesTitle => 'Tagesabschnitte';

  @override
  String diaryMealSharesPart(String percent, String kcal) {
    return '$percent % · $kcal kcal';
  }

  @override
  String get diaryMealSharesResetQuestion => 'Mahlzeiten zurücksetzen?';

  @override
  String get diaryMealSharesResetConsequence =>
      'Wir setzen Anteile und Uhrzeiten aller Mahlzeiten auf den Standard zurück.';

  @override
  String get diaryMealSharesReset => 'Zurücksetzen';

  @override
  String diaryMealSharesPercent(String percent) {
    return '$percent %';
  }

  @override
  String diaryMealSharesBorder(String before, String after) {
    return 'Grenze zwischen $before und $after';
  }

  @override
  String diaryMealSharesBorderValue(String before, String after) {
    return '$before % / $after %';
  }

  @override
  String get diaryMealSharesOff => 'Aus';

  @override
  String get diaryMealTimesDayStart => 'Tagesbeginn';

  @override
  String diaryMealTimesFrom(String time) {
    return 'ab $time';
  }

  @override
  String diaryMealTimesBy(String time) {
    return 'bis $time';
  }

  @override
  String get diaryBudgetNowWord => 'jetzt';

  @override
  String get diaryBudgetGoalWord => 'Ziel';

  @override
  String get diaryBudgetMenuOpen => 'Tagesbudget-Menü öffnen';

  @override
  String get diaryBudgetMenuTitle => 'Tagesbudget';

  @override
  String get diaryBudgetMenuPace => 'Soll-Strich';

  @override
  String get diaryBudgetMenuPaceHint =>
      'Zeigt auf der kcal-Linie von heute, wo du jetzt stehen solltest, und bei jeder Mahlzeit ihr Ziel';

  @override
  String get diaryBudgetMenuPaceOffNote =>
      'Aus: Die Essensliste zeigt die Liste statt der Balken.';

  @override
  String get diaryBudgetMenuPaceNotice => 'Meldung bei freien kcal';

  @override
  String get diaryBudgetMenuPaceNoticeHint =>
      'Zu Beginn jeder Tageszeit, wenn du kcal frei hast';

  @override
  String get diaryBudgetMenuPaceNoticeBlocked =>
      'Benachrichtigungen sind in den Systemeinstellungen aus';

  @override
  String get diaryBudgetMenuPaceNoticeDebug => 'Test-Meldung in 5 s (Debug)';

  @override
  String get diaryStepsLabel => 'Schritte';

  @override
  String get diaryStepsUnknown => '–';

  @override
  String get diaryStepsLoadFailed => 'Schritte konnten nicht gelesen werden';

  @override
  String diaryStepsSemantics(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String diaryStepsValue(String count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: 'Schritte',
      one: 'Schritt',
    );
    return '$count $_temp0';
  }

  @override
  String diaryStepsOfGoal(String steps, String goal) {
    return '$steps von $goal Schritten';
  }

  @override
  String diaryStepsGoalSemantics(int steps, int goal) {
    return '$steps von $goal Schritten';
  }

  @override
  String get diaryStepsMenuTitle => 'Schritte';

  @override
  String get diaryStepsMenuGoal => 'Schrittziel';

  @override
  String get diaryStepsMenuGoalNone => 'Kein Ziel';

  @override
  String get diaryStepsMenuPerDay => 'Schritte am Tag';

  @override
  String diaryStepsMenuLess(String steps) {
    return '$steps weniger';
  }

  @override
  String diaryStepsMenuMore(String steps) {
    return '$steps mehr';
  }

  @override
  String get diaryStepsMenuShow => 'Im Tagebuch zeigen';

  @override
  String get diaryStepsMenuGoalFailed =>
      'Das Schrittziel ließ sich nicht speichern';

  @override
  String get diaryStepsMenuShowHint =>
      'Wieder einschalten in den Einstellungen unter Health';

  @override
  String diaryStepsRaiseText(String steps) {
    return 'Du hast in deinem letzten 7-Tage-Abschnitt durchschnittlich dein Schrittziel erreicht. Möchtest du die Herausforderung annehmen und $steps Schritte täglich mehr machen?';
  }

  @override
  String get diaryStepsRaiseYes => 'Ja';

  @override
  String get diaryStepsRaiseNo => 'Nein';

  @override
  String get settingsStepsTitle => 'Schritte im Tagebuch';

  @override
  String get settingsStepsSubtitle => 'Unter dem Tagesbudget';

  @override
  String get settingsStepsDenied =>
      'Kein Zugriff auf deine Schritte. Erlaube ihn in Health und versuch es noch einmal.';

  @override
  String get settingsStepsFailed => 'Schritte ließen sich nicht umstellen';

  @override
  String get diaryPaceNoticeChannelName => 'Freie kcal';

  @override
  String diaryPaceNoticeTitle(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Hey, du hast wieder $kcalString kcal frei';
  }

  @override
  String diaryPaceNoticeMacro(String macro) {
    String _temp0 = intl.Intl.selectLogic(macro, {
      'protein': 'Eiweiß',
      'carbs': 'Kohlenhydrate',
      'other': 'Fett',
    });
    return 'Versuch, mehr $_temp0 zu essen.';
  }

  @override
  String get dataExportTitle => 'Exportieren';

  @override
  String get dataExportActionDescription =>
      'Essen, Gewicht und Ziele teilen – mit KI, Berater oder dir selbst';

  @override
  String get settingsDataExportTitle => 'Daten exportieren';

  @override
  String get dataExportPurposeHeader => 'Für wen';

  @override
  String get dataExportPurposeAi => 'Meine KI';

  @override
  String get dataExportPurposeAiDescription =>
      'Text mit Frage und erklärten Feldern · .txt';

  @override
  String get dataExportPurposeAdvisor => 'Ernährungsberater';

  @override
  String get dataExportPurposeAdvisorDescription =>
      'Bericht und Tabelle · .pdf + .xlsx';

  @override
  String get dataExportPurposeSelf => 'Für mich';

  @override
  String get dataExportPurposeSelfDescription => 'Bericht mit Grafiken · .pdf';

  @override
  String get dataExportRangeHeader => 'Zeitraum';

  @override
  String get dataExportRangeSevenDays => '7 Tage';

  @override
  String get dataExportRangeFourWeeks => '4 Wochen';

  @override
  String get dataExportRangeThreeMonths => '3 Monate';

  @override
  String get dataExportRangeCustom => 'Eigener …';

  @override
  String dataExportSummary(
    String from,
    String to,
    int days,
    int entries,
    int weighings,
  ) {
    return '$from – $to · Tage: $days · Einträge: $entries · Wiegungen: $weighings';
  }

  @override
  String get dataExportPrivacyNote =>
      'Die Datei ist nicht verschlüsselt. Wer sie bekommt, sieht deine Gesundheitsdaten.';

  @override
  String get dataExportShare => 'Teilen';

  @override
  String get dataExportShareFailed => 'Export konnte nicht erstellt werden.';

  @override
  String get dataExportLoadFailed => 'Daten konnten nicht geladen werden.';

  @override
  String get dataExportReportTitle => 'Ernährungsbericht';

  @override
  String dataExportReportPeriod(String from, String to, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$from – $to · $_temp0';
  }

  @override
  String get dataExportAiPrompt =>
      'Ich trage mein Essen mit der App yamt ein. Unten stehen meine Daten aus diesem Zeitraum. Bewerte bitte meine Ernährung: Was mache ich gut, was falsch, und was soll ich konkret ändern, um mein Ziel zu erreichen? Beachte Trainings- und Pausentage.';

  @override
  String get dataExportFieldsHeader => 'Felder';

  @override
  String get dataExportFieldsText =>
      '- kcal: Kilokalorien. E, K, F: Eiweiß, Kohlenhydrate, Fett in Gramm.\n- Ziel: kcal- und Nährwertziel des Tages. Trainingstage haben ein höheres kcal-Ziel, Ruhetage ein niedrigeres, damit die Woche aufgeht.\n- Pausentag: ein Tag ohne Ziel, zum Beispiel bei Krankheit oder im Urlaub.\n- Berechneter Verbrauch: geschätzter Tagesverbrauch, gelernt aus Gewicht und Essen, wie im Fortschritt. Das Training steckt schon drin; Trainingstage verschieben nur das Tagesziel.\n- Tageswert: der berechnete Verbrauch, den das geglättete Essen und der Gewichtstrend des Tages ergeben, vor dem Tagesdeckel des Verbrauchs; er schwankt stark, der berechnete Verbrauch folgt ihm langsam.\n- Gewicht: Wiegung des Tages; Trend: geglättetes Gewicht.\n- Tagesabschnitte: wie sich das kcal-Ziel des Tages auf die Mahlzeiten aufteilt.';

  @override
  String get dataExportGoalsHeader => 'Ziele';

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
    return 'Ziel $number: $mode, $start – $end, Startgewicht $startWeight kg, Zielgewicht $targetWeight kg, $speed kg pro Woche, $kcal kcal pro Tag vor Trainings- und Ruhetag-Ausgleich';
  }

  @override
  String get dataExportGoalRunning => 'läuft';

  @override
  String get dataExportNoGoal => 'Kein Ziel in diesem Zeitraum.';

  @override
  String dataExportMealShares(String shares) {
    return 'Tagesabschnitte: $shares';
  }

  @override
  String dataExportMealShare(String meal, int percent) {
    return '$meal $percent %';
  }

  @override
  String get dataExportOverviewHeader => 'Übersicht';

  @override
  String dataExportOverviewLine(
    String kcal,
    String protein,
    String carbs,
    String fat,
    String tdee,
    String dayValue,
  ) {
    return 'Im Schnitt pro Tag mit Einträgen: $kcal kcal, Eiweiß $protein g, Kohlenhydrate $carbs g, Fett $fat g. Berechneter Verbrauch $tdee kcal (wie im Fortschritt), Tageswert im Schnitt $dayValue kcal (aus geglättetem Essen und Gewichtstrend, nicht weiter geglättet).';
  }

  @override
  String dataExportWeightLine(String first, String last, String change) {
    return 'Gewicht: $first kg → $last kg ($change kg)';
  }

  @override
  String dataExportDayTypesLine(int training, int normal, int pause) {
    return 'Tage: $training Training, $normal normal, $pause Pause';
  }

  @override
  String get dataExportDaysHeader => 'Tage';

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
    return '$date · $type · $kcal / $goal kcal · E $protein/$proteinGoal g · K $carbs/$carbsGoal g · F $fat/$fatGoal g';
  }

  @override
  String dataExportDayWeight(String weight, String trend) {
    return 'Gewicht $weight kg, Trend $trend kg';
  }

  @override
  String dataExportDayTdee(String tdee) {
    return 'Berechneter Verbrauch $tdee kcal';
  }

  @override
  String dataExportDayTdeeDayValue(String dayValue) {
    return 'Tageswert $dayValue kcal';
  }

  @override
  String get dataExportNoEntries => 'Keine Einträge';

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
    return '$name · $amount · $kcal kcal · E $protein g · K $carbs g · F $fat g';
  }

  @override
  String get dataExportKpiEaten => 'Im Schnitt gegessen';

  @override
  String get dataExportKpiTdee => 'Berechneter Verbrauch im Schnitt';

  @override
  String dataExportKpiTdeeDayValue(String dayValue) {
    return 'kcal · Tageswert im Schnitt $dayValue';
  }

  @override
  String get dataExportKpiWeight => 'Gewicht';

  @override
  String get dataExportKpiDays => 'Training / Pause';

  @override
  String dataExportKpiGoal(String kcal) {
    return 'kcal · Ziel $kcal';
  }

  @override
  String get dataExportChartCombined =>
      'Essen, Gewicht und berechneter Verbrauch zusammen';

  @override
  String get dataExportChartWeight => 'Gewicht';

  @override
  String get dataExportChartTdee => 'Verlauf des berechneten Verbrauchs';

  @override
  String get dataExportChartKcal => 'kcal gegessen im Vergleich zum Ziel';

  @override
  String get dataExportChartMacros =>
      'Nährwerte im Schnitt, im Vergleich zum Ziel';

  @override
  String get dataExportLegendEaten => 'gegessen';

  @override
  String get dataExportLegendGoal => 'Ziel';

  @override
  String get dataExportLegendWeight => 'Gewicht';

  @override
  String get dataExportLegendTdee => 'Berechneter Verbrauch';

  @override
  String get dataExportColumnDate => 'Datum';

  @override
  String get dataExportColumnDayType => 'Tagestyp';

  @override
  String get dataExportColumnGoal => 'Ziel kcal';

  @override
  String get dataExportColumnKcal => 'kcal';

  @override
  String get dataExportColumnProtein => 'Eiweiß g';

  @override
  String get dataExportColumnProteinGoal => 'Eiweiß Ziel g';

  @override
  String get dataExportColumnCarbs => 'KH g';

  @override
  String get dataExportColumnCarbsGoal => 'KH Ziel g';

  @override
  String get dataExportColumnFat => 'Fett g';

  @override
  String get dataExportColumnFatGoal => 'Fett Ziel g';

  @override
  String get dataExportColumnWeight => 'Gewicht kg';

  @override
  String get dataExportColumnTrend => 'Trend kg';

  @override
  String get dataExportColumnTdee => 'Verbrauch kcal';

  @override
  String get dataExportColumnTdeeDayValue => 'Tageswert kcal';

  @override
  String get dataExportColumnMeal => 'Mahlzeit';

  @override
  String get dataExportColumnMealGoal => 'Tagesabschnitt kcal';

  @override
  String get dataExportColumnFood => 'Lebensmittel';

  @override
  String get dataExportColumnBrand => 'Marke';

  @override
  String get dataExportColumnAmount => 'Menge';

  @override
  String get dataExportColumnUnit => 'Einheit';

  @override
  String get dataExportColumnNumber => 'Ziel';

  @override
  String get dataExportColumnMode => 'Modus';

  @override
  String get dataExportColumnStart => 'Start';

  @override
  String get dataExportColumnEnd => 'Ende';

  @override
  String get dataExportColumnStartWeight => 'Startgewicht kg';

  @override
  String get dataExportColumnTargetWeight => 'Zielgewicht kg';

  @override
  String get dataExportColumnSpeed => 'kg pro Woche';

  @override
  String get dataExportColumnBaseKcal => 'Basis kcal';

  @override
  String get dataExportColumnShare => 'Anteil %';

  @override
  String get dataExportSheetDays => 'Tage';

  @override
  String get dataExportSheetMeals => 'Mahlzeiten';

  @override
  String get dataExportSheetFoods => 'Lebensmittel';

  @override
  String get dataExportSheetGoals => 'Ziele';

  @override
  String get dataExportFooter => 'Erstellt mit yamt';

  @override
  String dataExportMacroBar(String name, String value, String goal) {
    return '$name $value / $goal g';
  }

  @override
  String dataExportKpiWeightRange(String first, String last) {
    return '$first → $last kg';
  }

  @override
  String get dataExportCopy => 'Kopieren';

  @override
  String get dataExportCopied => 'Kopiert. Füge es in deinen KI-Chat ein.';

  @override
  String get dataExportSave => 'Speichern';

  @override
  String get dataExportSaved => 'Gespeichert.';

  @override
  String get dataExportRangeAll => 'Alle Daten';

  @override
  String get dataExportRangeGoals => 'Ziele';

  @override
  String dataExportRangeGoalSpan(int first, int last) {
    return 'Ziele $first–$last';
  }

  @override
  String dataExportFoodPending(String name) {
    return '$name · Nährwerte noch offen';
  }

  @override
  String dataExportFoodEstimated(String name) {
    return '$name · Nährwerte geschätzt';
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
  String get cookStepCooking => 'Kochen';

  @override
  String cookPortionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen',
      one: '1 Portion',
    );
    return '$_temp0';
  }

  @override
  String get cookFewer => 'Weniger';

  @override
  String get cookMore => 'Mehr';

  @override
  String get cookIngredients => 'Zutaten';

  @override
  String get cookAssign => 'Zuordnen';

  @override
  String get cookPortionTitle => 'Fertig gekocht';

  @override
  String get cookMealName => 'Name';

  @override
  String cookNetWeight(int grams) {
    return 'Essen: $grams g';
  }

  @override
  String cookWeightTooLow(int grams) {
    return 'Schwerer als der leere Topf ($grams g)';
  }

  @override
  String get cookCountPortions => 'Portionen';

  @override
  String get cookCountPieces => 'Stück';

  @override
  String get cookToStock => 'In den Vorrat legen';

  @override
  String get cookPickerApply => 'Übernehmen';

  @override
  String kochmodusEnteredPack(String pack, String need, String rest) {
    return '$pack eingetragen. Wir nehmen $need davon, $rest bleiben.';
  }

  @override
  String kochmodusEnteredPackAll(String pack) {
    return '$pack eingetragen. Wir nehmen alles.';
  }

  @override
  String kochmodusEnteredEstimated(String need) {
    return 'Werte geschätzt. Wir nehmen $need.';
  }

  @override
  String kochmodusEnteredFromStock(String amount) {
    return 'Aus dem Vorrat. $amount da.';
  }

  @override
  String get kochmodusEnteredChange => 'Ändern';

  @override
  String macroFatGrams(String grams) {
    return '$grams g Fett';
  }

  @override
  String macroCarbsGrams(String grams) {
    return '$grams g Kohlenh.';
  }

  @override
  String macroCarbsGramsLong(String grams) {
    return '$grams g Kohlenhydrate';
  }

  @override
  String macroProteinGrams(String grams) {
    return '$grams g Eiweiß';
  }

  @override
  String macroGramsSemanticLabel(int fat, int carbs, int protein) {
    return 'Fett $fat Gramm, Kohlenhydrate $carbs Gramm, Eiweiß $protein Gramm';
  }

  @override
  String get macroGramsCarbsShort => 'KH';

  @override
  String get recipeLineNotCounted => 'nicht gewogen';

  @override
  String get kochmodusPickerHeld => 'verplant';

  @override
  String kochmodusPickerHeldFor(String name) {
    return 'für $name verplant';
  }

  @override
  String get recipeFoodGuessWorking => 'Wir suchen typische Werte …';

  @override
  String get aiChefIdeaFailed =>
      'Wir konnten gerade kein Rezept zusammenstellen.';

  @override
  String get kochmodusEnteredNothing =>
      'Eingetragen. Die Menge fehlt uns noch.';

  @override
  String recipeLineNutritionPortions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Für $count Portionen',
      one: 'Für 1 Portion',
    );
    return '$_temp0';
  }

  @override
  String kochmodusWeightEstimated(String amount) {
    return '≈ $amount geschätzt';
  }

  @override
  String get recipeNutritionPortionEstimated => '1 Portion · geschätzt';

  @override
  String recipeNutritionPortionCooked(String date) {
    return '1 Portion · zuletzt gekocht am $date';
  }

  @override
  String get recipeNutritionPortionCooking => '1 Portion · dieses Kochen';

  @override
  String get recipeNutritionEstimating => 'Nährwerte werden geschätzt …';

  @override
  String get recipeNutritionFailed =>
      'Wir konnten die Nährwerte noch nicht schätzen.';

  @override
  String kochmodusWeighPotsAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Töpfe wiegen',
      one: 'Topf wiegen',
    );
    return '$_temp0';
  }

  @override
  String get kitchenUtensilAddShort => 'Hinzufügen';

  @override
  String get kochmodusTakeAskTitle => 'Wie viel nimmst du?';

  @override
  String kochmodusTakeAskRecipe(String amount) {
    return '$amount · wie im Rezept';
  }

  @override
  String kochmodusTakeAskAmountAll(String amount) {
    return '$amount · alles';
  }

  @override
  String kochmodusTakeAskAmountFood(String amount, String food) {
    return '$amount $food da';
  }

  @override
  String get kochmodusTakeAskOther => 'Andere Menge';

  @override
  String get kochmodusTakeAskLater => 'Beim Kochen wiegen';

  @override
  String kochmodusEnteredFromStockTake(String take, String there) {
    return 'Aus dem Vorrat. Wir nehmen $take von $there.';
  }

  @override
  String kochmodusEnteredFromStockWeigh(String amount) {
    return 'Aus dem Vorrat. $amount da. Gewogen wird beim Kochen.';
  }

  @override
  String get kochmodusPickerSuggested => 'Passt vielleicht';

  @override
  String get kochmodusPickerTypical => 'typische Werte';

  @override
  String get kochmodusPickerNewest => 'Neu dazu';

  @override
  String get kochmodusPickerSortAZ => 'A–Z';

  @override
  String kochmodusPickerFor(String amount, String name) {
    return 'Für $amount $name';
  }

  @override
  String get kochmodusPickerItemGone =>
      'Diesen Artikel gibt es nicht mehr im Vorrat.';

  @override
  String get kochmodusLineGone =>
      'Diese Zutat gibt es in diesem Kochen nicht mehr.';

  @override
  String get kochmodusPickerAll => 'Alles im Vorrat';

  @override
  String get kochmodusNutritionPortionEstimated => 'Portion · geschätzt';

  @override
  String get kochmodusCardWeighWhileCooking =>
      'Gewicht fehlt: beim Kochen wiegen';

  @override
  String get kochmodusGuideAddedSettled => 'Gerade dazu';

  @override
  String get kochmodusBlockNoFood => 'Noch keine Zutat aus dem Vorrat';

  @override
  String get kochmodusEstimatesMustWeigh =>
      'Zeilen ohne Gewicht musst du wiegen. Bei den anderen ist Wiegen freiwillig.';

  @override
  String kochmodusEnteredPackWeigh(String pack) {
    return '$pack eingetragen. Gewogen wird beim Kochen.';
  }

  @override
  String kochmodusPotGrossOptional(String pot) {
    return '$pot mit Essen (g) · freiwillig';
  }

  @override
  String get kochmodusToWeighNote => 'Diese Zutaten musst du noch wiegen.';

  @override
  String get recipeIdeaPictureComing => 'Bild wird generiert …';

  @override
  String kochmodusVoiceTyped(String text) {
    return 'Geschrieben: $text';
  }

  @override
  String kochmodusMealPerCount(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Pro Portion'});
    return '$_temp0: $grams g';
  }

  @override
  String kochmodusMealPerCountEstimated(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Pro Portion'});
    return '$_temp0: ≈ $grams g';
  }

  @override
  String get kochmodusTimerCountdownChannelName => 'Laufende Koch-Timer';

  @override
  String recipePlannedKcal(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '$kcalString kcal pro Portion';
  }

  @override
  String kochmodusTimerCountdownTitle(String label) {
    return '$label läuft';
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
    return '$amount Stk.';
  }

  @override
  String cookAmountOf(String amount, String food) {
    return '$amount $food';
  }

  @override
  String get kochmodusAmountKicker => 'Menge für dieses Kochen';

  @override
  String kochmodusAmountRecipe(String amount, int portions) {
    return 'Rezept: $amount für $portions';
  }

  @override
  String get kochmodusAmountNote =>
      'Gilt für dieses Kochen. Das Rezept bleibt, wie es ist.';

  @override
  String kochmodusAmountPresetAvailable(String amount) {
    return 'Vorhandenes · $amount';
  }

  @override
  String kochmodusAmountPresetRecipe(String amount) {
    return 'Rezept · $amount';
  }

  @override
  String get kochmodusEstimateKicker => 'Schätzung ändern';

  @override
  String get kochmodusWeigh => 'Wiegen';

  @override
  String kochmodusWeighConfirm(int grams) {
    return 'Gewogen: $grams g';
  }

  @override
  String kochmodusEstimateConfirm(int grams) {
    return 'Übernehmen: $grams g';
  }

  @override
  String get kochmodusSaveFailed => 'Wir konnten das Kochen nicht speichern.';

  @override
  String get kochmodusDiscardFailed =>
      'Wir konnten das Kochen nicht verwerfen.';

  @override
  String get kochmodusFinishFailed =>
      'Wir konnten die Mahlzeit nicht in den Vorrat legen. Prüfe die Zeilen und versuch es noch einmal.';

  @override
  String get kochmodusDiscardQuestion => 'Kochen verwerfen?';

  @override
  String get kochmodusDiscardConsequence =>
      'Wir löschen dieses Kochen; was du nur dafür neu in den Vorrat gelegt hast, löschen wir mit.';

  @override
  String get kochmodusDiscarded => 'Kochen verworfen';

  @override
  String get kochmodusLoadFailed => 'Wir konnten das Kochen nicht laden.';

  @override
  String get kochmodusGone => 'Dieses Kochen gibt es nicht mehr.';

  @override
  String get kochmodusBackToCookbook => 'Zum Kochbuch';

  @override
  String kochmodusRunKicker(String name, int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: '$portions Portionen',
      one: '1 Portion',
    );
    return '$name · $_temp0';
  }

  @override
  String get kochmodusPotsTitle => 'Worin kochst du?';

  @override
  String get kochmodusPotsAdd => 'Topf oder Pfanne hinzufügen';

  @override
  String get kochmodusPotsOr => 'oder';

  @override
  String get kochmodusPotsCountedTitle => 'Ohne Topf';

  @override
  String get kochmodusPotsCountedHint =>
      'Wir zählen fertige Stücke, z. B. Pfannkuchen oder Frikadellen';

  @override
  String get kochmodusPotsResultLabel => 'Ergibt:';

  @override
  String get kochmodusPotsResultCounted => 'Fertige Stücke, wird gezählt';

  @override
  String kochmodusPotsResultTogether(String pot) {
    return 'alles zusammen in $pot';
  }

  @override
  String kochmodusPotsResultSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Töpfe, getrennt',
      one: '1 Topf, getrennt',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusPotsNextCook => 'Weiter · Kochen';

  @override
  String get kochmodusPotsShowAll => 'Alle zeigen';

  @override
  String get kochmodusPotsChooseHint => 'Wähl einen Topf oder „Ohne Topf“';

  @override
  String get kochmodusAssignTitle => 'Was hast du da?';

  @override
  String get kochmodusAssignSettledTitle => 'Alles bereit';

  @override
  String kochmodusAssignToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten kommen auf die Einkaufsliste.',
      one: 'Eine Zutat kommt auf die Einkaufsliste.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusAssignAlmostTitle => 'Fast alles da';

  @override
  String get kochmodusAssignAll => 'Alle Zutaten';

  @override
  String kochmodusAssignReadyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen. Du kannst loslegen.',
      one: 'Eine Portion. Du kannst loslegen.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusCardAsk => 'Hast du das da?';

  @override
  String get kochmodusCardReady => 'Bereit';

  @override
  String get kochmodusCardChangeAmount => 'Menge ändern';

  @override
  String get kochmodusCardOtherFood => 'Etwas anderes nehmen';

  @override
  String get kochmodusCardUnpick => 'Auswahl zurücknehmen';

  @override
  String get kochmodusCardUnpicked => 'Die Zutat ist wieder offen';

  @override
  String get kochmodusCardNotWeighedNote =>
      'Kommt rein, wir schätzen die Menge';

  @override
  String get kochmodusCardIgnoredNote => 'Kommt nicht rein';

  @override
  String kochmodusCardBackToRecipe(String amount) {
    return 'Zurück auf $amount geht auch hier';
  }

  @override
  String kochmodusRecipeAmountChanged(String recipeAmount, String amount) {
    return 'Im Rezept $recipeAmount, geändert auf $amount';
  }

  @override
  String get kochmodusKeepVersionTitle => 'Als Fassung merken?';

  @override
  String get kochmodusKeepSaveAction => 'Merken';

  @override
  String get kochmodusKeepOnlyThisTime => 'Nur dieses Mal';

  @override
  String kochmodusStockOf(String total) {
    return 'von $total';
  }

  @override
  String kochmodusStockApprox(String amount, String total) {
    return 'etwa $amount von $total';
  }

  @override
  String get kochmodusRowShopping => 'im Einkauf';

  @override
  String get kochmodusRowIgnored => 'weggelassen';

  @override
  String get kochmodusRowNotCounted => 'nicht gewogen';

  @override
  String get kochmodusRowOpen => 'offen';

  @override
  String get kochmodusRowShort => 'zu wenig da';

  @override
  String get kochmodusRowUnclear => 'Menge unklar';

  @override
  String get kochmodusAssignReopenedHint =>
      'Zurück vom Einkauf: Was auf der Einkaufsliste stand, ist wieder offen.';

  @override
  String get kochmodusAssignShop => 'Kaufen';

  @override
  String get kochmodusAssignIgnore => 'Weglassen';

  @override
  String get kochmodusAssignHave => 'Hab ich';

  @override
  String get kochmodusAssignPendingShopping => 'Kommt auf die Einkaufsliste';

  @override
  String get kochmodusChange => 'Ändern';

  @override
  String get kochmodusChangeTitle => 'Zutat ändern';

  @override
  String get kochmodusChangeHaveSub => 'Aus dem Vorrat oder neu eintragen';

  @override
  String get kochmodusChangeIgnoreSub => 'Wir kochen ohne diese Zutat';

  @override
  String get kochmodusAssignSetAmount => 'Menge eintragen';

  @override
  String kochmodusAssignItems(String name, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: ' + $more weitere',
      zero: '',
    );
    return '$name$_temp0';
  }

  @override
  String kochmodusAssignItemThere(String items, String amount) {
    return '$items · $amount da';
  }

  @override
  String kochmodusAmountMissing(String amount) {
    return 'Es fehlen $amount';
  }

  @override
  String kochmodusAmountBuyRest(String amount) {
    return '$amount kaufen';
  }

  @override
  String get kochmodusAmountSecondPack => 'Zweite Packung';

  @override
  String kochmodusAmountTakeOnly(String amount) {
    return 'Nur $amount nehmen';
  }

  @override
  String kochmodusReadyOnly(String amount) {
    return 'Nur $amount';
  }

  @override
  String get kochmodusReadyRestOnList => 'Rest kommt auf die Einkaufsliste';

  @override
  String kochmodusReadyPerPortion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen',
      one: '1 Portion',
    );
    return 'pro Portion · $_temp0';
  }

  @override
  String kochmodusOnlyAvailable(String amount) {
    return 'nur $amount da';
  }

  @override
  String get kochmodusEntryMissing => 'Eintrag fehlt';

  @override
  String get kochmodusNutritionMissing => 'Nährwerte fehlen';

  @override
  String get kochmodusToWeigh => 'Noch zu wiegen';

  @override
  String get kochmodusWeightMissing => 'Gewicht fehlt';

  @override
  String get kochmodusAssignWithGuide => 'Mit Anleitung';

  @override
  String get kochmodusAssignWithGuideSub =>
      'Schritt für Schritt durch die Zubereitung';

  @override
  String get kochmodusAssignLaterDone =>
      'Pausiert. Der Vorrat bleibt verplant.';

  @override
  String get kochmodusTopPauseAction => 'Pause';

  @override
  String get kochmodusPausedState => 'Pausiert.';

  @override
  String get kochmodusAssignCook => 'Kochen';

  @override
  String get kochmodusAssignPause => 'Erst einkaufen';

  @override
  String get kochmodusPausedForShopping =>
      'Steht auf der Einkaufsliste. Nach dem Einkauf: Weiter.';

  @override
  String get kochmodusShoppingListAction => 'Einkaufsliste';

  @override
  String get kochmodusPauseFailed =>
      'Wir konnten die Zutaten nicht auf die Einkaufsliste setzen.';

  @override
  String get kochmodusFoodAddFailed =>
      'Wir konnten das Lebensmittel nicht in den Vorrat legen.';

  @override
  String get kochmodusToPortion => 'Fertig · Portionieren';

  @override
  String kochmodusTimerName(int number) {
    return 'Timer $number';
  }

  @override
  String get kochmodusShowGuide => 'Mit Anleitung kochen';

  @override
  String get kochmodusTimerAction => 'Timer';

  @override
  String kochmodusCookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten',
      one: '1 Zutat',
    );
    return '$_temp0';
  }

  @override
  String kochmodusCookCountAdded(int count, int added) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten',
      one: '1 Zutat',
    );
    return '$_temp0 · $added gerade dazu';
  }

  @override
  String get kochmodusCookEmptyTitle => 'Noch nichts im Topf';

  @override
  String get kochmodusCookEmptyHint =>
      'Sag einfach, was du hineingibst: „200 g Reis“.';

  @override
  String get kochmodusCookNewOpen => 'Neu · wird beim Portionieren geklärt';

  @override
  String kochmodusWeightWeighed(int grams) {
    return '$grams g gewogen';
  }

  @override
  String kochmodusCookLineSub(String food, String weight) {
    return '$food · $weight';
  }

  @override
  String get kochmodusAddLine => 'Zutat dazu';

  @override
  String get kochmodusTileWeighState => 'wiegen';

  @override
  String kochmodusTileReplacedState(String amount) {
    return 'statt $amount';
  }

  @override
  String kochmodusTileEstimate(String amount) {
    return '≈ $amount';
  }

  @override
  String get kochmodusRemoveLine => 'Entfernen';

  @override
  String get kochmodusLineOptions => 'Optionen';

  @override
  String kochmodusLineInRecipe(String amount) {
    return 'Im Rezept $amount';
  }

  @override
  String get kochmodusLineChangeAmountNote => 'Auf der Waage oder eintippen';

  @override
  String get kochmodusLineNotWeighNote => 'Wir schätzen das Gewicht';

  @override
  String get kochmodusLineWeighAgain => 'Doch wiegen';

  @override
  String get kochmodusLineWeighAgainNote => 'Wieder wie vorher';

  @override
  String get kochmodusLineLeaveOutNote => 'Kommt nicht rein';

  @override
  String get kochmodusLineAddBackNote => 'Kommt wieder rein';

  @override
  String kochmodusLineReadySemantics(String line) {
    return '$line, liegt bereit';
  }

  @override
  String kochmodusLineNotReadySemantics(String line) {
    return '$line, liegt nicht bereit';
  }

  @override
  String kochmodusLineOptionsSemantics(String line) {
    return '$line, Optionen';
  }

  @override
  String kochmodusLineRemoved(String line) {
    return '$line entfernt';
  }

  @override
  String kochmodusGuideTimerLabel(int step) {
    return 'Schritt $step';
  }

  @override
  String kochmodusGuideTimerLabelNumbered(int step, int number) {
    return 'Schritt $step · $number';
  }

  @override
  String kochmodusGuideProgress(int step, int count) {
    return 'Schritt $step von $count';
  }

  @override
  String get kochmodusGuideAdded =>
      'Gerade dazu · wird beim Portionieren geklärt';

  @override
  String get kochmodusGuideBack => 'Zurück';

  @override
  String get kochmodusGuideNext => 'Nächster Schritt';

  @override
  String kochmodusGuidePortions(int portions) {
    String _temp0 = intl.Intl.pluralLogic(
      portions,
      locale: localeName,
      other: '$portions Portionen',
      one: '1 Portion',
    );
    return 'Mengen im Text gelten für $_temp0.';
  }

  @override
  String get kochmodusGuideTilesHaveAmounts =>
      'Deine Mengen stehen auf den Kacheln.';

  @override
  String kochmodusTimerLeft(int minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get kochmodusTimerExtend => '+1 Min';

  @override
  String get kochmodusTimerStop => 'Stopp';

  @override
  String kochmodusTimerMinutes(int minutes) {
    return '$minutes Min';
  }

  @override
  String kochmodusTimerMinutesSeconds(int minutes, int seconds) {
    return '$minutes Min $seconds Sek';
  }

  @override
  String kochmodusTimerSeconds(int seconds) {
    return '$seconds Sek';
  }

  @override
  String kochmodusTimerMinuteRange(int from, int to) {
    return '$from–$to Min';
  }

  @override
  String get kochmodusTimerSheetHint => 'Ein Tipp startet.';

  @override
  String get kochmodusTimerOtherTime => 'Andere Zeit';

  @override
  String get kochmodusTypeTitle => 'Was kommt dazu?';

  @override
  String kochmodusVoiceHeard(String text) {
    return 'Gehört: $text';
  }

  @override
  String get kochmodusVoiceSpeak => 'Sprechen';

  @override
  String get kochmodusVoiceHintList =>
      '„200 g Reis“ · „nein“ nimmt die letzte Zeile zurück';

  @override
  String kochmodusMealNameInPot(String recipe, String pot) {
    return '$recipe · $pot';
  }

  @override
  String kochmodusMealNameWith(String first, String second) {
    return '$first mit $second';
  }

  @override
  String get kochmodusMealNameFree => 'Frei gekocht';

  @override
  String kochmodusPotNumbered(int number) {
    return 'Topf $number';
  }

  @override
  String kochmodusPotGross(String pot) {
    return '$pot mit Essen (g) · Pflicht';
  }

  @override
  String get kochmodusPotWeighHint => 'Tippen zum Wiegen';

  @override
  String kochmodusPotWeighSub(int grams) {
    return 'Leer $grams g · Topf samt Essen auf die Waage';
  }

  @override
  String kochmodusMealCountQuestion(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'Wie viele Stück sind es?',
      'other': 'Wie viele Portionen sind es?',
    });
    return '$_temp0';
  }

  @override
  String get kochmodusPortionLinesSwitch => 'Zutaten · Topf antippen wechselt';

  @override
  String kochmodusNewLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Zeilen',
      one: '1 neue Zeile',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusLineNotAssigned => 'noch nicht zugewiesen';

  @override
  String get kochmodusReview => 'Ansehen';

  @override
  String kochmodusEstimatedIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bei $count Zutaten haben wir das Gewicht geschätzt',
      one: 'Bei einer Zutat haben wir das Gewicht geschätzt',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusEstimatesNote =>
      'Wiegen ist freiwillig. Die Nährwerte rechnen mit dem, was aus dem Vorrat entnommen wird.';

  @override
  String kochmodusEstimateRow(String amount) {
    return 'nicht gewogen · ≈ $amount';
  }

  @override
  String get kochmodusEstimateSub => 'Schon verkocht · nur ungefähr';

  @override
  String get kochmodusEstimatesDone => 'Passt so';

  @override
  String get kochmodusToCookbookNote => 'als Rezept merken';

  @override
  String kochmodusBlockShort(String line, String amount) {
    return '$line: nur $amount da';
  }

  @override
  String kochmodusBlockEntryMissing(String line) {
    return '$line: Eintrag fehlt';
  }

  @override
  String kochmodusBlockNutritionMissing(String line) {
    return '$line: Nährwerte fehlen';
  }

  @override
  String kochmodusBlockWeighPots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erst die Töpfe wiegen',
      one: 'Erst den Topf wiegen',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusBlockPotEmpty => 'Topf ohne Zutaten';

  @override
  String kochmodusBlockWithoutTake(String line) {
    return '$line: erst wiegen oder entfernen';
  }

  @override
  String kochmodusBlockOtherFood(String line) {
    return '$line: anderes Lebensmittel wählen oder entfernen';
  }

  @override
  String kochmodusBlockPotEmptyNamed(String pot) {
    return '$pot: ohne Zutaten';
  }

  @override
  String get kochmodusTakesNothing =>
      'Wir wissen nicht, wie viel davon in den Topf kommt.';

  @override
  String get kochmodusTakeOther => 'Anderes nehmen';

  @override
  String kochmodusUncounted(String food) {
    return '$food zählt noch nicht mit: Gewicht fehlt';
  }

  @override
  String get kochmodusBlockLinesOpen => 'Erst neue Zeilen klären';

  @override
  String kochmodusNutritionPer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'Stück',
      'other': 'Portion',
    });
    return '$_temp0';
  }

  @override
  String kochmodusNutritionPerWeight(String kind, int grams) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'piece': 'Stück',
      'other': 'Portion',
    });
    return '$_temp0 · $grams g';
  }

  @override
  String kochmodusDonePortions(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen $name liegen jetzt im Vorrat.',
      one: 'Eine Portion $name liegt jetzt im Vorrat.',
    );
    return '$_temp0';
  }

  @override
  String kochmodusDonePieces(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stück $name liegen jetzt im Vorrat.',
      one: 'Ein Stück $name liegt jetzt im Vorrat.',
    );
    return '$_temp0';
  }

  @override
  String get kochmodusDoneEat => 'Jetzt essen';

  @override
  String get kochmodusDoneInCookbook =>
      'Das Rezept steht jetzt auch im Kochbuch.';

  @override
  String get kochmodusTimerInexactHint =>
      'Ohne Erlaubnis für genaue Wecker kann der Timer ein paar Minuten später klingeln.';

  @override
  String get kochmodusTimerAllowExact => 'Erlauben';

  @override
  String get kochmodusTimerNotificationsOffHint =>
      'Benachrichtigungen sind aus: Der Timer klingelt nicht.';

  @override
  String get kochmodusTimerChannelName => 'Koch-Timer';

  @override
  String kochmodusTimerAlarmTitle(String label) {
    return '$label ist abgelaufen';
  }

  @override
  String kochmodusTimerAlarmBody(String runName) {
    return '$runName · Tippe, um weiterzukochen';
  }

  @override
  String get kochmodusTimerAlarmBodyFree =>
      'Freies Kochen · Tippe, um weiterzukochen';

  @override
  String get kochmodusBarUtensils => 'Utensilien';

  @override
  String get kochmodusBarGetReady => 'Bereitlegen';

  @override
  String get kochmodusViewStep => 'Schritt';

  @override
  String get kochmodusPrepTitle => 'Mise en place';

  @override
  String get kochmodusPrepLead =>
      'Mach es wie die Profis: Leg alles bereit und lies einmal durch, was kommt.';

  @override
  String get kochmodusPrepSteps => 'So geht’s';

  @override
  String get kochmodusPrepReady => 'Alles liegt bereit';

  @override
  String get kochmodusPotsLeadEmpty =>
      'Wir ziehen das leere Gewicht später ab, damit deine Portionen stimmen.';

  @override
  String kochmodusStepThen(String text) {
    return 'Danach: $text';
  }

  @override
  String get kochmodusStepThenWeighPortion =>
      'Danach: Essen wiegen und in Portionen teilen.';

  @override
  String get kochmodusStepThenPortion => 'Danach: In Portionen teilen.';

  @override
  String kochmodusTimerStart(String time) {
    return '$time starten';
  }

  @override
  String kochmodusLineSteps(String steps) {
    return 'Schritt $steps';
  }

  @override
  String get kochmodusTimerRungTitle => 'Zeit ist um';

  @override
  String get kochmodusTimerDoneAction => 'Fertig';

  @override
  String get kochmodusVoiceListenAction => 'Wir hören zu';

  @override
  String get kochmodusVoiceSpeakExamples =>
      'Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“.';

  @override
  String get kochmodusTypeExamples =>
      'Schreib zum Beispiel „200 g Reis“ oder „3 EL Öl“.';

  @override
  String kochmodusWeighEstimateHint(String amount) {
    return 'Wiegen ist freiwillig. Sonst rechnen wir mit $amount.';
  }

  @override
  String get kochmodusWeighAskMoreOrLess =>
      'Hast du mehr oder weniger genommen?';

  @override
  String get kochmodusWeighAskAmount => 'Wie viel hast du genommen?';

  @override
  String kochmodusWeighTakeAction(String grams) {
    return '$grams g übernehmen';
  }

  @override
  String get kochmodusWeighNotWeighAction => 'Nicht wiegen';

  @override
  String get kochmodusWeighAddBackAction => 'Doch dazugeben';

  @override
  String get kochmodusDoneInEachPortion => 'In jede Portion kommen';

  @override
  String get kochmodusDoneInOnePortion => 'In die Portion kommen';

  @override
  String kochmodusDonePortionsKcal(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen · je $kcal kcal',
      one: '1 Portion · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String kochmodusDonePiecesKcal(int count, String kcal) {
    return '$count Stück · je $kcal kcal';
  }

  @override
  String kochmodusDoneMealInStock(String name) {
    return '$name liegt jetzt im Vorrat.';
  }

  @override
  String get diaryEntryNutritionEstimated => '≈ Nährwerte geschätzt';

  @override
  String get cookbookNewRecipeTitle => 'Neues Rezept';

  @override
  String get cookbookNewRecipeScan => 'Scannen';

  @override
  String get cookbookNewRecipePaste => 'Liste einfügen';

  @override
  String get cookbookNewRecipeType => 'Selbst tippen';

  @override
  String get cookbookNewRecipeLink => 'Aus Link';

  @override
  String get cookbookNewRecipeFab => 'Rezept';

  @override
  String get cookbookNewRecipeScanLine => 'Kochbuch- oder Zettelseite';

  @override
  String get cookbookNewRecipePasteLine => 'Kopierten Text einfügen';

  @override
  String get cookbookNewRecipeTypeLine => 'Wir führen dich durch';

  @override
  String get cookbookNewRecipeLinkLine => 'Rezept von einer Webseite';

  @override
  String get cookbookNewRecipeIdeaLine => 'Wir schlagen dir eins vor';

  @override
  String get cookbookGuidedStep1Title => 'Neues Rezept · 1 von 3';

  @override
  String cookbookGuidedStep2Title(String name) {
    return '$name · 2 von 3';
  }

  @override
  String cookbookGuidedStep3Title(String name) {
    return '$name · 3 von 3 · freiwillig';
  }

  @override
  String get cookbookGuidedClose => 'Schließen';

  @override
  String get cookbookGuidedBack => 'Zurück';

  @override
  String get cookbookGuidedNameQuestion => 'Wie heißt dein Gericht?';

  @override
  String get cookbookGuidedNameHint => 'z. B. Nudelsalat';

  @override
  String get cookbookGuidedPortionsQuestion => 'Für wie viele Portionen?';

  @override
  String get cookbookGuidedPhotoAction => 'Foto dazu';

  @override
  String get cookbookGuidedPhotoLaterNote => '· geht auch später';

  @override
  String get cookbookGuidedToIngredients => 'Weiter zu den Zutaten';

  @override
  String get cookbookGuidedIngredientsQuestion => 'Was kommt rein?';

  @override
  String get cookbookGuidedIngredientsLead =>
      'Schreib eine Zutat mit Menge und tipp auf das Plus.';

  @override
  String get cookbookGuidedIngredientHint => 'z. B. 1 Zwiebel';

  @override
  String get cookbookGuidedAddIngredient => 'Zutat hinzufügen';

  @override
  String cookbookGuidedIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten. Mehrere auf einmal? Trenn sie mit Komma.',
      one: '1 Zutat. Mehrere auf einmal? Trenn sie mit Komma.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookGuidedPhotoList => 'Liste abfotografieren';

  @override
  String get cookbookGuidedToSteps => 'Weiter zur Zubereitung';

  @override
  String get cookbookGuidedStepsQuestion => 'Wie machst du es?';

  @override
  String get cookbookGuidedStepsLead =>
      'Freiwillig. Mit Schritten führen wir dich später beim Kochen durch das Rezept.';

  @override
  String get cookbookGuidedStepHint => 'Erster Schritt, z. B. Nudeln kochen';

  @override
  String get cookbookGuidedAddStep => 'Schritt hinzufügen';

  @override
  String get cookbookGuidedNutritionNote =>
      'Nach dem Speichern schätzen wir die Nährwerte pro Portion.';

  @override
  String get cookbookGuidedSaveWithoutSteps => 'Ohne Anleitung speichern';

  @override
  String cookbookSplitNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aus deiner Zeile haben wir $count Zutaten gemacht.',
      one: 'Aus deiner Zeile haben wir 1 Zutat gemacht.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookSplitMerge => 'Als eine Zeile';

  @override
  String get cookbookEditIngredientHint => 'Nächste Zutat, z. B. 1 Zwiebel';

  @override
  String get cookbookStepHintNext => 'Nächster Schritt';

  @override
  String get cookbookEditStepsOptional => 'wenn du magst';

  @override
  String get recipeEditorPhoto => 'Foto';

  @override
  String get recipeEditorEdit => 'Bearbeiten';

  @override
  String get recipeEditNameLabel => 'Name';

  @override
  String get recipeEditNameShared => 'Name und Foto gelten für alle Fassungen.';

  @override
  String get recipePortionsLabel => 'Portionen';

  @override
  String recipeEditorMissing(String missing) {
    String _temp0 = intl.Intl.selectLogic(missing, {
      'both': 'Noch nötig: Name und eine Zutat',
      'name': 'Noch nötig: Name',
      'other': 'Noch nötig: eine Zutat',
    });
    return '$_temp0';
  }

  @override
  String get recipeEditorPaste => 'Einfügen';

  @override
  String get recipeEditorPasteEmpty => 'In der Zwischenablage ist kein Text.';

  @override
  String get recipeEditorPasteTooLong =>
      'Der Text ist zu lang. Füg nur das Rezept ein.';

  @override
  String get recipeEditorDiscardTitle => 'Rezept verwerfen?';

  @override
  String get recipeEditorDiscardBody =>
      'Deine Änderungen werden nicht gespeichert.';

  @override
  String get recipeLinkFailedTitle =>
      'Von dieser Seite konnten wir nichts lesen';

  @override
  String get recipeLinkFailedHint =>
      'Manche Seiten verstecken ihr Rezept. Kopier den Text von der Seite und füg ihn ein – oder scanne oder tipp ihn.';

  @override
  String get recipeLinkRetry => 'Nochmal versuchen';

  @override
  String get recipeLinkReading => 'Rezept wird gelesen …';

  @override
  String get recipeNutritionDetails => 'Nährwerte im Detail';

  @override
  String recipeEstimateKcal(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '≈ $kcalString kcal pro Portion · geschätzt';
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
      'pro Portion · geschätzt, noch nie gekocht';

  @override
  String recipeValuesNoteCooked(String date) {
    return 'pro Portion · zuletzt gekocht am $date';
  }

  @override
  String recipeValuesNoteCookingOpen(int count) {
    return 'pro Portion · dieses Kochen, noch $count offen';
  }

  @override
  String get recipeValuesNoteCooking => 'pro Portion · dieses Kochen';

  @override
  String get recipeEditorSharedKicker => 'Geteilt';

  @override
  String get recipeShareUnreadable => 'Das konnten wir nicht lesen.';

  @override
  String get recipeEditorLineRemoved => 'Zeile entfernt';

  @override
  String get recipeEditorStepRemoved => 'Schritt entfernt';

  @override
  String recipeLinesOpenTitle(int count) {
    return 'Noch $count offen';
  }

  @override
  String get recipeLinesReadyTitle => 'Alles bereit';

  @override
  String recipeLinesShopping(int count) {
    return '$count im Einkauf';
  }

  @override
  String get recipeLineOpen => 'offen';

  @override
  String get recipeLineShopping => 'im Einkauf';

  @override
  String recipeLineStockAndRest(String stock, String rest) {
    return '$stock da · $rest im Einkauf';
  }

  @override
  String get recipeLineIgnored => 'weggelassen';

  @override
  String get recipeLineSwapAction => 'Austauschen';

  @override
  String get recipeFromListScan => 'Scannen';

  @override
  String get recipeFromListScanning => 'Liste wird gelesen …';

  @override
  String get recipeFromListScanFailed => 'Liste konnte nicht gelesen werden.';

  @override
  String get recipeFromListSave => 'Rezept speichern';

  @override
  String get recipeFromListSaveFailed =>
      'Rezept konnte nicht gespeichert werden.';

  @override
  String commonKcalEstimated(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '≈ $kcalString kcal';
  }

  @override
  String get recipePrepareAction => 'Vorbereiten';

  @override
  String get recipeContinuePreparing => 'Weiter vorbereiten';

  @override
  String get recipeContinueCooking => 'Weiter kochen';

  @override
  String recipeContinueCookingStep(int step) {
    return 'Weiter kochen · Schritt $step';
  }

  @override
  String recipeFoodFor(String ingredient) {
    return 'Für $ingredient';
  }

  @override
  String recipeFoodTitle(String food) {
    return 'Was für $food hast du?';
  }

  @override
  String get recipeFoodTitleFallback => 'Was nimmst du dafür?';

  @override
  String get recipeFoodScanTitle => 'Packung scannen';

  @override
  String get recipeFoodScanLine =>
      'Strichcode vor die Kamera halten. Liegt es schon im Vorrat, nehmen wir es von dort.';

  @override
  String get recipeFoodOrPick => 'oder aussuchen';

  @override
  String get recipeFoodFromStock => 'Aus dem Vorrat nehmen';

  @override
  String get recipeFoodFromStockLine => 'Etwas anderes, das du schon hast';

  @override
  String recipeFoodInStock(String amount) {
    return '$amount da';
  }

  @override
  String recipeFoodBrandAndSize(String brand, String size) {
    return '$brand · $size';
  }

  @override
  String get recipeFoodOwnEntry => 'Selbst eintragen';

  @override
  String get recipeFoodGuess => 'Egal, irgendeins';

  @override
  String get recipeFoodGuessLine => 'Wir nehmen typische Werte für dich.';

  @override
  String get recipeFoodStockSheetTitle => 'Was nimmst du aus dem Vorrat?';

  @override
  String get recipeFoodStockEmpty => 'Im Vorrat ist gerade nichts.';

  @override
  String get recipeFoodStockLoadFailed => 'Den Vorrat konnten wir nicht laden.';

  @override
  String get recipePhotoPrompt =>
      'Möchtest du für das Rezept ein Foto hinzufügen?';

  @override
  String get recipePhotoPromptAfterCooking =>
      'Möchtest du für das Rezept ein Foto hinzufügen?\nDas kannst du auch später erledigen, wenn du die Mahlzeit ins Tagebuch einträgst.';

  @override
  String get recipePhotoYes => 'Ja';

  @override
  String get recipePhotoLater => 'Später';

  @override
  String get recipePhotoSaving => 'Foto wird gespeichert …';

  @override
  String get recipePhotoSaveFailed =>
      'Das Foto konnte nicht gespeichert werden.';

  @override
  String get eatPlanDaysTitle => 'Für welche Tage?';

  @override
  String eatPlanDaysRange(int count) {
    return 'Nächste $count Tage';
  }

  @override
  String eatPlanDaysConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage planen',
      one: '1 Tag planen',
      zero: 'Tage wählen',
    );
    return '$_temp0';
  }

  @override
  String get eatPlanDaysTooltip => 'Mehrere Tage planen';

  @override
  String eatPlanDaySaved(String name, String day) {
    return '$name für $day geplant';
  }

  @override
  String eatPlanDaysSaved(String name, int count) {
    return '$name für $count Tage geplant';
  }

  @override
  String get inventoryRestToStockDontAskAgainAllFoods =>
      'Gilt für alle Lebensmittel';

  @override
  String get settingsRestToStockQuestionTitle => 'Nach Resten fragen';

  @override
  String get settingsItemIconRequestsTitle => 'Icons für Artikel ohne Bild';

  @override
  String inventoryRestToStockTitle(String amount, String food) {
    return '$amount $food übrig – in den Vorrat?';
  }

  @override
  String get inventoryRestToStockDontAskAgain => 'Nicht mehr fragen';

  @override
  String get settingsQuestionsRemindersSection => 'Fragen und Erinnerungen';

  @override
  String get settingsRestToStockQuestionSubtitle =>
      'Ob der Rest einer Packung in den Vorrat kommt';

  @override
  String get settingsItemIconRequestsSubtitle =>
      'Dafür geht der Name des Artikels an unseren Server und an einen KI-Dienst';

  @override
  String get feedbackSendAction => 'Feedback senden';

  @override
  String get feedbackShakeTitle => 'Etwas klemmt?';

  @override
  String get feedbackShakeMessage =>
      'Du hast das Handy geschüttelt. Willst du uns schreiben?';

  @override
  String get feedbackShakeDecline => 'Nein';

  @override
  String get feedbackTextLabel => 'Was ist passiert oder was wünschst du dir?';

  @override
  String get feedbackTextMissing => 'Schreib noch kurz dazu, worum es geht.';

  @override
  String get feedbackAttachHint => 'Bild anhängen, wenn du magst';

  @override
  String get feedbackAttachPage => 'Diese Seite';

  @override
  String get feedbackAttachGallery => 'Aus Galerie';

  @override
  String get feedbackMarkHint =>
      'Tippe auf ein Bild, um etwas zu markieren oder zu schwärzen.';

  @override
  String feedbackPictureOpen(int number) {
    return 'Bild $number bearbeiten';
  }

  @override
  String feedbackPictureRemove(int number) {
    return 'Bild $number entfernen';
  }

  @override
  String feedbackContext(
    String version,
    String platform,
    String page,
    String language,
  ) {
    return 'Mit dabei: Version $version · $platform · $page · $language';
  }

  @override
  String get feedbackLanguage => 'Deutsch';

  @override
  String get feedbackPrivacyNote =>
      'Text und Bild können wir lesen. Dein Tagebuch bleibt verschlüsselt und geht nicht mit.';

  @override
  String get feedbackSubmit => 'Senden';

  @override
  String get feedbackSendFailed =>
      'Wir konnten dein Feedback nicht senden. Prüfe die Verbindung und versuche es noch einmal.';

  @override
  String get feedbackPictureFailed => 'Wir konnten das Bild nicht anhängen.';

  @override
  String get feedbackThanksTitle => 'Danke dir!';

  @override
  String get feedbackThanksMessage =>
      'Wir lesen jede Meldung. Unsere Antwort findest du im „Verlauf“.';

  @override
  String get feedbackDone => 'Fertig';

  @override
  String get feedbackShowReports => 'Verlauf ansehen';

  @override
  String get feedbackReportsTitle => 'Verlauf';

  @override
  String get feedbackReportsEmpty => 'Du hast uns noch nichts geschrieben.';

  @override
  String get feedbackReportsLoadFailed =>
      'Wir konnten deine Meldungen nicht laden.';

  @override
  String get feedbackNews => 'Neue Antwort';

  @override
  String get feedbackStatusSent => 'Gesendet';

  @override
  String get feedbackStatusRead => 'Gelesen';

  @override
  String feedbackStatusFixed(String version) {
    return 'Behoben in $version';
  }

  @override
  String feedbackAnswer(String answer) {
    return 'Wir: $answer';
  }

  @override
  String get feedbackDiscardTitle => 'Feedback verwerfen?';

  @override
  String get feedbackDiscardConsequence =>
      'Dein Text und deine Bilder gehen verloren.';

  @override
  String get feedbackMarkTool => 'Markieren';

  @override
  String get feedbackRedactTool => 'Schwärzen';

  @override
  String get feedbackMarkTitle => 'Bild bearbeiten';

  @override
  String get settingsShakeFeedbackTitle => 'Schütteln für Feedback';

  @override
  String get settingsShakeFeedbackSubtitle =>
      'Handy schütteln, um uns zu schreiben';

  @override
  String get feedbackRetryAction => 'Erneut versuchen';

  @override
  String get feedbackThisPage => 'diese Seite';

  @override
  String get feedbackPlatformAndroid => 'Android';

  @override
  String get feedbackPlatformIos => 'iOS';

  @override
  String get feedbackShakeSaveFailed =>
      'Wir konnten den Schalter nicht speichern.';

  @override
  String diaryCalendarHitDays(String hits, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$hits von $count Tagen',
      one: '$hits von 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get diaryCalendarOnTarget => 'im Ziel';

  @override
  String get diaryCalendarNoCountedDays => 'Noch kein Tag gezählt';

  @override
  String get diaryCalendarLoadFailed => 'Wir konnten die Tage nicht laden.';

  @override
  String diaryCalendarSectionEnd(String date) {
    return 'Abschnitt bis $date';
  }

  @override
  String get diaryCalendarPlanned => 'geplant';

  @override
  String get diaryCalendarPlanMissed => 'Plan offen';
}
