# Product Search Hub

Einheitliche Produktsuche, Produkteditor, KI-Drafterstellung und Barcode-Assistent.

## Owns

- Eine Produktsuche-Seite (`ProductSearchHubPage`) ohne Titel: Der Hinweis im Suchfeld nennt den Weg hinein (`ProductSearchHubRouteArgs.searchHint`). Leer zeigt sie „Zuletzt“ mit kcal und Makros. Mit Text stehen zuerst die eigenen Packungen aus dem Vorrat, dann bis zu drei Grundlebensmittel, dann die Marken. Die eine Stelle, die Marken ordnet, ist `application/product_search_hit_order.dart`; die Zeile ist `application/product_search_row.dart` (`ProductSearchRow`), die Zeilen baut `application/product_search_rows.dart` (#940). Was am rechten Ende der zweiten Zeile steht, entscheidet allein `ProductSearchRow.end` (K50). Fehlt einem Lebensmittel ein Wert, steht dort „Nährwerte fehlen“, und statt des Plus steht ein Stift, der die Seite zum Ergänzen öffnet (K19).
- Sammeln im Tagebuch und im Vorrat (`ProductSearchHubRouteArgs.offersPlus`; Beleg, Rezept und Kombinieren haben kein Plus): Das Plus legt ein Lebensmittel in die Sammlung, die Suche bleibt offen. `ProductSearchCollectionController` hält sie, eine je offener Suche; die Sammelleiste und die Listenseite (`ProductSearchCollectionPage`) zeigen sie. `saveProductSearchCollection(asPlan, planDays)` speichert oder plant ein Lebensmittel nach dem anderen; ein Fehler lässt den Rest in der Sammlung. `ProductSearchCollectionHost` hält die Rückfrage beim Verlassen und das Speichern aus der Leiste, aus der Liste und beim Schließen (K30, K31, K53). Die Mengen entscheiden `domain/collected_amount.dart`, `collected_eat.dart` (Tagebuch: kleinste Portion), `collected_stock.dart` (Vorrat: ganze Packung oder ein Stück) und `collected_generic_food.dart`; wo keine Menge bekannt ist, fragt `showProductSearchAskSheet`. Das Plus ist `product_search_hub_collect_flow.dart`; was auf der Seite eines Lebensmittels gewählt wurde, nimmt `product_search_hub_collect_page_flow.dart`. Ist etwas gesammelt, sagt diese Seite „Hinzufügen“ und hat kein „Planen“ (`collects`, K52).
- Ein Scan zeigt die Treffer und sammelt nie von selbst (K51); nur die Rezeptzeile nimmt eine Vorrats-Packung oder den einen Treffer ohne Tipp. In Essen und Vorrat fragt ein Barcode den Katalog, den Suchserver, dessen Barcode-Abfrage und die Codes, die andere vergeben haben. Treffer mit gleichen Werten sind eine Zeile (bei bekannten, verschiedenen Packungsgrößen zwei), andere Werte sind ein eigenes Produkt.
- Ein im Formular ergänztes Lebensmittel kehrt mit Werten und Fotos ins Formular zurück, wenn man seine Seite schließt (Tagebuch und Vorrat, `ProductSearchHubFormPhotos`, K55). „Erstellen“ schreibt ein Produkt mit Barcode nur in Essen und Vorrat (`offersPlus`) sofort in den Katalog, ohne auf das Netz zu warten; in Kombinieren und der Rezeptsuche gibt der Hub das Produkt nur zurück, und das Speichern des Aufrufers teilt es; nicht bei „Bearbeiten“ (K61). Ein erstelltes Produkt zählt für seinen Barcode einmal.
- Eine Menge, die man mit dem Lebensmittel tippt („200g apfel“), liest `application/typed_food_amount.dart` mit Zahl und Einheit wie in Rezeptzeilen, Dezimalen genau; `application/product_search_typed_amount.dart` sagt, was Plus und Seite davon nehmen (K62). Die Zeile zeigt sie. Nur in Essen und Vorrat.
- Grundlebensmittel (#967) in der Suche: Je Weg hinein stehen die gegessene oder die rohe Form zuerst (`ProductSearchHubRouteArgs.genericFoodOrder`; `mealFoodOrder` setzt der Aufrufer von „Kombinieren“). Sie haben keinen Editor. Liegt eines mit Rest im Vorrat, steht es nur einmal, als eigene Packung. Die Rezeptsuche (K44) zeigt sie ohne Plus unter den eigenen Vorrats-Lebensmitteln; ist für eine Zeile in Stücken kein Stückgewicht bekannt, fragt die Köchin, nicht die KI.
- Ein Vorrat, der sich nicht lesen lässt, zeigt eine ruhige Zeile; die Treffer bleiben sammelbar, als neue Lebensmittel (`ProductSearchCollection.isStockUnread`). `ProductSearchHubRouteArgs.replacesProduct` sagt, dass die Wahl das Produkt eines Vorrats-Lebensmittels ersetzt („Produkt wechseln“). Das Formular für einen gewählten Treffer oder ein Lebensmittel aus „Zuletzt“ übernimmt nichts vom alten Item (Werte, Barcode, Bild, Größen, Kategorie); „Selbst eintragen“ behält sie (K66).
- Manueller Produkteditor (`InventoryReceiptManualProductEditorPage`) im Etikett-Look der Eat-Seite: Kopf mit Bild, Marke, Name und Packung, darunter zwei Foto-Kacheln (Vorderseite, Nährwerttabelle) mit Barcode-Zeile und das Nährwertetikett mit Eingaben je 100 g. Die sieben EU-Pflichtwerte sind Pflicht.
- Produktfotos (`ProductPhotoRepository`, `ManualProductPhotoController`): Kamera, Barcode-Suche im Foto (`mobile_scanner`), KI-Lesen der Vorderseite über das Server-Template `product-front-template`, Upload nach Firebase Storage `product_images/{uid}/{photoId}/` als geteiltes Produktbild. Jedes Foto wartet in einer Warteschlange auf dem Gerät (`PhotoUploadRepository`), bis der Upload klappt; neue Versuche beim App-Start und wenn das Netz zurückkommt, Abmelden leert sie (#849). Zeigt die Vorderseite keine Verpackung, geht sie als privates Essensfoto nach `users/{uid}/food_photos/` statt in den geteilten Ordner; das Produkt selbst kommt trotzdem in den Katalog (#658).
- KI-Schätzung von Essen aus Fotos und/oder Beschreibung (`ManualProductAiSearchPage`, `FoodEstimateController`, `FoodEstimateRepository` mit dem Firebase-AI-Server-Template `food-estimate-template`). Das Ergebnis öffnet im Eat-Dialog aus `inventory` (`FoodEstimateResultPage`). Das gespeicherte Item behält die ganze Schätzung, die gewählte Stufe und die Beschreibung (`SavedFoodEstimate` aus `inventory/domain/food_estimate.dart`, #763). Für ein gespeichertes KI-Essen (`InventoryManualProductSearchRequest.startsWithAi`) startet die Seite mit dessen Beschreibung und Fotos; die Fotos behalten ihre Adresse und werden nicht noch einmal hochgeladen, der Knopf heißt „Übernehmen“.
- Koordination der Kontext-Modi (`inventory`, `diary`, `selection`, `mealFood`).
- Aussteuerungsregeln für Barcode-Scan, zuletzt ausgewählte Artikel und eigene Artikeleingabe.
- Barcode-Kandidaten-Scanner, Kandidaten-Karten und Aktionen für Suchergebnisse. Ein leeres Barcode-Ergebnis heißt nur dann „nicht gefunden“, wenn gelernte Kandidaten und Open Food Facts geantwortet haben; ist eine Quelle nicht erreichbar, meldet der Scanner die fehlende Verbindung (#487).
- Eine Suche, die nichts findet, während eine Quelle ausfiel, meldet einen Fehler statt „nichts gefunden“ (Kriterien K3–K5). Die zwei Quellen-Abfragen liegen in `application/product_search_sources.dart`.
- Kind-Routen (`AppRoutes.productSearchChildFlow`) für modale Editor- und KI-Suchen.
- Produktsuche über OFF, Katalog, gelernte Barcode-Kandidaten und zuletzt gewählte Produkte (`ProductSearchService`). Mit `genericFoods` fragt dieselbe Anfrage auch nach Grundlebensmitteln (`ProductSearchHubSearchLookupResult.genericFoods`); bei einem Barcode nie.
- Abschluss eines gewählten Lebensmittels je Modus (`product_search_hub_completion_flow.dart`): Vorrat speichern, im Tagebuch essen oder planen, über die Abläufe aus `inventory`.

## Does Not Own

- Vorrats-Persistenz und Repository (`inventory`).
- Tagebuch- und Kalorien-Persistenz (`diary`, `calories`).
- Ausführung von fachlichen Seiteneffekten fremder Features (keine direkten Controller-Imports wie `InventoryItemsController`).
- Kamera- und generische Barcode-Overlay-Engine (`core/widgets/barcode_scanner/`).
- Nährwert-Etiketten-OCR (`product_nutrition`).

## Public Edges

- `ProductSearchHubPage` für alle Such- und Auswahlrouten.
- `ManualProductSearchRouteArgs`, `buildManualProductSearchRoutePage` für Kind-Flows.
- `ProductSearchHubCompletionResult` für Entkopplung und typsichere Resultate.
- `productSearchServiceProvider` für die Produktsuche.
- `InventoryReceiptManualProductResult` für Rückgabewerte bearbeiteter Artikel.

## Modus- & Entkopplungsregeln

Das Feature führt keine fremden Controller-Mutationen selbst durch. Vorrat- und Tagebuch-Modus schließen über die Speicher- und Eat-Abläufe aus `inventory` ab, das in der Feature-Reihenfolge vor dem Hub liegt:

- **Inventory-Modus**:
  `completeProductSearchHubResult` speichert das Produkt über `saveManualProductResultToInventory` (`inventory`). Hat die Vorrat-Seite oder die KI-Seite „Planen“ gewählt, speichert es die gewählten Packungen (KI-Seite: die Portion) und plant danach aus dem gespeicherten Artikel über `InventoryItemEatFlow.logRequest`, damit der Plan am Tag aus diesem Vorrat isst (#946).
- **Diary-Modus**:
  `completeProductSearchHubResult` speichert den Eintrag über `saveManualProductResultForEatFlow` (`inventory`) zusammen mit dem Bestand, an einem späteren Tag als Plan.
- **Selection-Modus**:
  Speichert nichts, schließt die Ansicht (`pop`) und gibt das Resultat an den Aufrufer zurück.
- **MealFood-Modus** (`AppRoutes.homeFoodPick`, "Kombinieren" im Artikel-Hub):
  Ein Treffer mit vollständigem Etikett überspringt den Editor und öffnet die Eat-Seite aus `inventory` mit "Hinzufügen" und "Bearbeiten" (`product_search_hub_meal_food_flow.dart`). "Bearbeiten" öffnet den Editor und kehrt zur Eat-Seite zurück. Die Ansicht schließt mit einem `InventoryMealFoodPick` (Produkt und eingegebene Menge), ohne etwas zu speichern.
  Die Routenargumente `ingredient` (die Rezeptzeile, z. B. „250 g Mehl“), `pieceWeight` (Gramm oder ml eines Stücks), `pieceWeightEstimated` (das Gewicht hat nur die KI für die Zeile geschätzt; bei „Egal, irgendeins“ gilt dann die gezählte Portion der Liste vor ihm, ein Gewicht aus dem Rezept oder vom Koch bleibt vorn), `unit` und `need` (was die Zeile braucht) und `fromStock` (die Seite bietet den Vorrat an) schalten die Rezeptansicht (`ProductSearchHubRecipeView`, `ProductSearchHubRouteArgs.isRecipe`) ein. Sie fragt „Welches Mehl hast du?“: zuerst ein großer Scan-Knopf, dann „oder aussuchen“ mit dem Suchfeld, in dem der ganze Name des Lebensmittels der Zeile schon steht (ohne Menge, Maß, Zusatz in Klammern und kleine Wörter vor einem großen Wort); den Namen und den Bedarf gibt Kochmodus mit (`cookLineFoodName`, `cookPickNeed`: eine Zeile in Löffeln fragt nach Gewicht). Erste Zeile der Liste ist „Aus dem Vorrat nehmen“ (`stockRowKey`), darunter die Vorrats-Treffer (`stockHitKey`) und die Treffer des Katalogs. Unten steht „Egal, irgendeins“ (`RecipeGuessButton`): Es zeigt einen Arbeitszustand, und die Seite nimmt solange keinen anderen Tipp an. Der Zurück-Pfeil bleibt dabei bedienbar; wer geht, speichert nichts und verwirft die Schätzung. `RecipeFoodGuessController.guess` fragt zuerst die Liste der Grundlebensmittel (`GenericFoodRepository` aus `inventory`) und legt bei einem Treffer ein Grundlebensmittel mit genau der Menge der Zeile an. Die KI (`FoodEstimateRepository`, dieselbe Schätzung wie die KI-Schätzung oben) fragt es nur für ein Lebensmittel, das die Liste nicht kennt (mit dem Namen und dem Zusatz der Zeile in Klammern, `recipeGuessDescription`, ohne Zusatz, wenn er eine Menge nennt), und für das unbekannte Gewicht eines Stücks. Das Ergebnis ist ein `RecipeFoodGuess` (`RecipePlainFoodGuess` oder `RecipeEstimatedFoodGuess`, `recipeGuessItem`), nie im geteilten Katalog.
  Die Ansicht schließt mit einem `RecipeFoodPick` (`inventory`). Ein Lebensmittel, das der Vorrat schon hat (Vorrats-Treffer, „Aus dem Vorrat nehmen“ oder ein gescanntes Produkt, dessen Barcode im Vorrat liegt), kommt als `RecipeFoodInStock` mit den Vorrats-Items zurück; nichts wird neu angelegt. Vorrats-Items, von denen für die Zeile nichts übrig ist (`heldItemIds`, Query `held`), bietet die Ansicht nicht an und nimmt sie auch nicht: ein Scan oder Katalog-Treffer ihres Produkts geht als neue Packung ein (`RecipeFoodNew`). Ein neues Produkt kommt als `RecipeFoodNew`: mit Packungsgröße als eine volle Packung ohne Frage (`recipeFullPackAmount`, `product_search_hub_recipe_food_flow.dart`), sonst fragt die Mengen-Seite aus `inventory` (`countInventoryStockForRecipe`).

## Tests

- Controller-Tests: `test/features/product_search_hub/presentation/controllers/`
- Application-Tests: `test/features/product_search_hub/application/`
- Domain-Tests: `test/features/product_search_hub/domain/`
- Data-Tests: `test/features/product_search_hub/data/`
- Widget- & Flow-Tests: `test/features/product_search_hub/presentation/`

