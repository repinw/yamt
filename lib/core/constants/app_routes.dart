/// Named route paths used by `go_router`.
abstract final class AppRoutes {
  /// App root route.
  static const root = '/';

  /// Splash route.
  static const splash = '/splash';

  /// Welcome route.
  static const welcome = '/welcome';

  /// Calorie goal setup route.
  static const calorieGoalSetup = '/welcome/calorie-goal';

  /// Shown when the onboarding state of a signed-in user could not load, for
  /// example offline on a new device.
  static const calorieGoalLoadFailed = '/calorie-goal-load-failed';

  /// Data key route: shows a new recovery key or asks for it on a new device.
  static const dataKey = '/data-key';

  /// Shown instead of the app while it is older than the minimum version.
  static const updateRequired = '/update-required';

  /// Home shell route.
  static const home = '/home';

  /// Inventory home route.
  static const homeInventory = '/home/inventory';

  /// Query parameter of [homeInventory] with the id of the Vorrat meal whose
  /// page opens over it.
  static const homeInventoryMealParam = 'meal';

  /// Query parameter of [homeInventory] that says the meal of
  /// [homeInventoryMealParam] was just cooked.
  static const homeInventoryAfterCookingParam = 'cooked';

  /// Builds the Vorrat path that opens the page of the meal [mealId], with
  /// [afterCooking] right from the end of its cooking.
  static String homeInventoryMealPath(
    String mealId, {
    bool afterCooking = false,
  }) => Uri(
    path: homeInventory,
    queryParameters: {
      homeInventoryMealParam: mealId,
      if (afterCooking) homeInventoryAfterCookingParam: 'true',
    },
  ).toString();

  /// Product search hub route.
  static const homeProductSearchHub = '/home/product-search-hub';

  /// Product search that returns the picked food without saving it; it takes
  /// a `FoodPickRouteArgs` in `extra`.
  static const homeFoodPick = '/home/food-pick';

  /// Product-search child flow route.
  static const productSearchChildFlow = '/product-search/child-flow/:flow';

  /// Inventory template list route.
  static const homeInventoryTemplates = '/home/inventory/templates';

  /// Inventory template import review route.
  static const homeInventoryTemplateImportReview =
      '/home/inventory/templates/import-review';

  /// A saved recipe from the Kochbuch, with recipe id parameter.
  static const homeRecipe = '/home/recipe/:recipeId';

  /// Editor of one Vorrat item, with item id parameter.
  static const homeInventoryItemEdit = '/home/inventory/items/:itemId/edit';

  /// "Zuweisen" of one recipe before its cooking, with recipe id parameter
  /// and the optional [homeCookPortionsParam], [homeCookLineParam], and
  /// [homeCookVersionParam].
  static const homeCook = '/home/cook/:recipeId';

  /// Query parameter of [homeCook] with the portions to cook.
  static const homeCookPortionsParam = 'portions';

  /// Query parameter of [homeCook] with the id of the Fassung to cook.
  static const homeCookVersionParam = 'version';

  /// Query parameter of [homeCook] with the index of the recipe line that
  /// "Zuweisen" asks first.
  static const homeCookLineParam = 'line';

  /// A cook run of the household, with run id parameter.
  static const homeCookRun = '/home/cook-run/:runId';

  /// "Für dieses Kochen ändern" of a cook run, with run id parameter.
  static const homeCookRunEdit = '/home/cook-run/:runId/edit';

  /// Free cooking: a cook run without a recipe.
  static const homeFreeCooking = '/home/free-cooking';

  /// The editor of a new recipe; extra: `RecipeEditorRouteArgs`.
  static const homeRecipeNew = '/home/recipe-new';

  /// The guided pages of a new recipe that the cook types by hand.
  static const homeRecipeGuided = '/home/recipe-new/guided';

  /// The editor of a saved recipe, with recipe id parameter.
  static const homeRecipeEdit = '/home/recipe/:recipeId/edit';

  /// The "Gekocht" step of a meal in the pot, with meal id parameter.
  static const homeCookedMeal = '/home/cooked/:mealId';

  /// Builds the "Gekocht" path of the meal [mealId].
  static String homeCookedMealPath(String mealId) => '/home/cooked/$mealId';

  /// The user's own feedback with our answers.
  static const homeFeedback = '/home/feedback';

  /// Kitchen utensils route.
  static const homeKitchenUtensils = '/home/kitchen-utensils';

  /// Receipt review route.
  static const homeInventoryReceiptReview = '/home/inventory/receipt-review';

  /// Shopping home route.
  static const homeShopping = '/home/shopping';

  /// Diary home route.
  static const homeDiary = '/home/calories';

  /// Legacy calorie tab route alias.
  static const String homeCalories = homeDiary;

  /// Path parameter of [homeDiaryMealSegment] with the meal time.
  static const homeDiaryMealParam = 'meal';

  /// Segment of the meal page of the diary, a child of [homeDiary].
  static const homeDiaryMealSegment = 'meal/:$homeDiaryMealParam';

  /// The page of the meal time [meal] (`MealType.name`) of the diary day.
  static String homeDiaryMealPath(String meal) => '$homeDiary/meal/$meal';

  /// Calorie entry details route with entry id parameter.
  static const homeCaloriesEntryDetails =
      '/home/calories/entry/:entryId/details';

  /// Progress home route.
  static const homeProgress = '/home/progress';

  /// The weight of the chosen goal over time.
  static const homeProgressWeight = '/home/progress/weight';

  /// The Verbrauch of the chosen goal over time.
  static const homeProgressTdee = '/home/progress/verbrauch';

  /// The current week, day by day.
  static const homeProgressWeek = '/home/progress/week';

  /// The photos before and after.
  static const homeProgressBeforeAfter = '/home/progress/before-after';

  /// Training days against normal days.
  static const homeProgressTraining = '/home/progress/training';

  /// The page [path] of a tile for the goals of [scope].
  static String homeProgressDetailPath(String path, String scope) =>
      '$path?$homeProgressPhotoScopeParam=$scope';

  /// All progress photos, grouped by goal.
  static const homeProgressPhotos = '/home/progress/photos';

  /// Every weighing with the weight trend, grouped by 7-day runs.
  static const homeProgressWeights = '/home/progress/weights';

  /// The data export: food, goals, weight, and TDEE of a period as files.
  static const homeProgressExport = '/home/progress/export';

  /// The before and after comparison of the progress photos.
  static const homeProgressPhotoCompare = '/home/progress/photos/compare';

  /// One progress photo in full size, with its edits.
  static const homeProgressPhotoViewer = '/home/progress/photos/view';

  /// Query parameter with the id of the photo that the viewer shows.
  static const homeProgressPhotoIdParam = 'photo';

  /// The viewer of the photo [photoId].
  static String homeProgressPhotoViewerPath(String photoId) =>
      '$homeProgressPhotoViewer?$homeProgressPhotoIdParam=$photoId';

  /// Query parameter with the pose that the comparison opens with.
  static const homeProgressPhotoPoseParam = 'pose';

  /// Query parameter with the Fortschritt scope that the comparison covers.
  static const homeProgressPhotoScopeParam = 'scope';

  /// The comparison opened with the pose named [pose] in the scope named
  /// [scope].
  static String homeProgressPhotoComparePath({
    required String pose,
    required String scope,
  }) =>
      '$homeProgressPhotoCompare?$homeProgressPhotoPoseParam=$pose'
      '&$homeProgressPhotoScopeParam=$scope';

  /// Settings route, opened from the home side menu.
  static const homeSettings = '/home/settings';

  /// Query parameter of [homeSettings] that names the section to open at.
  static const homeSettingsSectionParam = 'section';

  /// [homeSettingsSectionParam] value for the Appearance section.
  static const homeSettingsSectionAppearance = 'appearance';

  /// Settings opened at the Appearance section.
  static const homeSettingsAppearance =
      '$homeSettings?$homeSettingsSectionParam=$homeSettingsSectionAppearance';

  /// Profile route, opened from the home side menu.
  static const homeProfile = '/home/profile';

  /// Account settings route.
  static const homeSettingsAccount = '/home/settings/account';

  /// Recovery key route, opened from the account settings.
  static const homeSettingsRecoveryKey = '/home/settings/account/recovery-key';

  /// Color editor of the design "Individuell", opened from the settings.
  static const homeSettingsCustomColors = '/home/settings/colors';

  /// Sources of the product data and photos, opened from the settings.
  static const homeSettingsSources = '/home/settings/sources';

  /// Household settings route.
  static const homeSettingsHousehold = '/home/settings/household';

  /// Path of the household invite deep link `yamt://household/join`.
  static const householdJoinLink = '/join';

  /// Builds calorie entry details path for concrete entry id.
  static String homeCaloriesEntryDetailsPath(String entryId) {
    return '/home/calories/entry/$entryId/details';
  }

  /// Builds product-search child flow path for concrete flow segment.
  static String productSearchChildFlowPath(String flow) {
    return '/product-search/child-flow/$flow';
  }

  /// Builds the path of the recipe page for [recipeId].
  static String homeRecipePath(String recipeId) => '/home/recipe/$recipeId';

  /// Builds the path of "Zuweisen" of the recipe [recipeId] for [portions]
  /// portions, the recipe's own when `null`, asking the recipe line at the
  /// index [line] first when given. A new cooking starts with the Fassung
  /// [versionId], with the Original for `null`.
  static String homeCookPath(
    String recipeId, {
    int? portions,
    int? line,
    String? versionId,
  }) {
    final query = {
      if (portions != null) homeCookPortionsParam: '$portions',
      if (line != null) homeCookLineParam: '$line',
      homeCookVersionParam: ?versionId,
    };
    return Uri(
      path: '/home/cook/$recipeId',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Builds the path of the cook run [runId].
  static String homeCookRunPath(String runId) => '/home/cook-run/$runId';

  /// Builds the path of "Für dieses Kochen ändern" of the cook run [runId].
  static String homeCookRunEditPath(String runId) =>
      '/home/cook-run/$runId/edit';

  /// Builds the path that the recipe page of [recipeId] opens: its cook run
  /// [runId] when one runs and is assigned, else "Zuweisen" for [portions]
  /// portions of the Fassung [versionId].
  static String homeCookRecipePath(
    String recipeId, {
    required String? runId,
    int? portions,
    String? versionId,
  }) => runId == null
      ? homeCookPath(recipeId, portions: portions, versionId: versionId)
      : homeCookRunPath(runId);

  /// Builds the editor path for the saved recipe [recipeId].
  static String homeRecipeEditPath(String recipeId) =>
      '/home/recipe/$recipeId/edit';

  /// Builds the editor path for the Vorrat item with [itemId].
  static String homeInventoryItemEditPath(String itemId) {
    return '/home/inventory/items/$itemId/edit';
  }
}
