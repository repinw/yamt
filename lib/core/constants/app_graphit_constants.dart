/// Sizes of the Graphit design language: paper, ink and one lime.
///
/// Square shapes show content, round shapes are tapped. Buttons carry a
/// word, sit on a soft tile surface and have no frame or hard shadow.
abstract final class AppGraphit {
  /// Height of the main and the secondary button.
  static const double buttonHeight = 48;

  /// Height of a chip, such as a row action or a filter.
  static const double chipHeight = 34;

  /// Edge length of a tool button: a symbol with a word under it.
  static const double toolButton = 56;

  /// Icon inside a tool button or a chip.
  static const double toolIcon = 20;

  /// Icon inside a chip.
  static const double chipIcon = 16;

  /// Width of one segment of the step progress.
  static const double progressSegmentWidth = 18;

  /// Height of one segment of the step progress.
  static const double progressSegmentHeight = 4;

  /// Gap between two progress segments.
  static const double progressSegmentGap = 3;

  /// Edge length of the framed picture tile in a list row.
  static const double rowTile = 44;

  /// Edge length of the symbol large on the card of a line of "Was hast du
  /// da?".
  static const double cardSymbol = 64;

  /// How many tiles of a line stand in one row, on a step of a cooking and on
  /// "Mise en place".
  static const int stepTileColumns = 3;

  /// Columns of the tiles under a step at the normal text size.
  static const int stepTileColumnsAtStep = 4;

  /// Width of a phone from which [stepTileColumnsAtStep] fit.
  static const double fourColumnsMinWidth = 360;

  /// Height to the eye of a place in the bar and of "Schritt | Zutaten"; their
  /// touch areas stay higher.
  static const double compactHeight = 36;

  /// Screen width per text scale from which the microphone fits in the row of
  /// "Zurück" and the main button of a step.
  static const double oneRowFootWidth = 270;

  /// Characters up to which a step's sentence stands large.
  static const int longSentenceLength = 120;

  /// Text size of a longer sentence.
  static const double longSentenceSize = 20;

  /// Line height of a longer sentence.
  static const double longSentenceLineHeight = 1.3;

  /// How many of those tiles stand in one row at a large text.
  static const int stepTileColumnsLargeText = 2;

  /// Edge length of the round picture on such a tile.
  static const double tilePicture = 64;

  /// Gap between that picture and the outer edge of its ring.
  static const double tileRingGap = 4;

  /// Line width of the ring around the picture.
  static const double tileRingWidth = 1.5;

  /// Line width of the ring of a ticked line.
  static const double tileRingTickedWidth = 2.5;

  /// Edge length of the circle that ticks a line, at the upper right of its
  /// picture.
  static const double tileTickCircle = 24;

  /// How far that circle reaches right of the ring.
  static const double tileTickCircleOutset = 4;

  /// How far that circle reaches above the ring.
  static const double tileTickCircleLift = 2;

  /// Line width of the circle while the line is not ticked.
  static const double tileTickCircleWidth = 2;

  /// The tick inside the circle.
  static const double tileTick = 16;

  /// Space above and below a tile, inside its tap area.
  static const double tilePadding = 6;

  /// Font size of the amount on a tile, the strongest text there.
  static const double tileAmountSize = 15;

  /// Line height of the texts of a tile.
  static const double tileLineHeight = 1.25;

  /// Gap between the first text of a tile and the arrow that says it opens.
  static const double tileArrowGap = 1;

  /// Opacity of the tile of a line that is left out.
  static const double leftOutTileOpacity = 0.45;

  /// Edge length of the framed picture in a Vorrat row.
  static const double stockRowPicture = 42;

  /// Edge length of the framed picture in a Vorrat tile.
  static const double stockTilePicture = 64;

  /// Tilt of a framed picture in radians. Rows alternate the sign.
  static const double pictureTilt = 0.05;

  /// Icon in the small round badge at the lower right of a framed picture,
  /// such as the action of a Vorrat history row.
  static const double pictureBadgeIcon = 12;

  /// Edge length of the round selection mark at the upper right of a framed
  /// picture in a Vorrat row.
  static const double pictureSelectMark = 20;

  /// Edge length of the picture at the head of the sheet of one line.
  static const double sheetHeadPicture = 52;

  /// Smallest height of an action row in such a sheet.
  static const double sheetActionRowHeight = 58;

  /// Height of one stock bar segment.
  static const double stockBarHeight = 5;

  /// Gap between two stock bar segments.
  static const double stockBarGap = 3;

  /// Most stock bar segments; more packs draw one continuous bar.
  static const int stockBarMaxSegments = 12;

  /// Share of the stock under which a row turns to the low color.
  static const double lowStockShare = 0.25;

  /// Least height of the floating tab capsule and of the action button beside
  /// it in the home bar; large text makes the bar taller.
  static const double navBarHeight = 62;

  /// Gap between the home bar and the system buttons or the screen edge below
  /// it, as large as the gap above the bar.
  static const double navBarBottomMargin = 12;

  /// Gap between the home bar and the gesture bar below it.
  static const double navBarGestureMargin = 4;

  /// Highest system navigation that is a gesture bar (Android 24, iPhone 34);
  /// the three buttons take 48.
  static const double gestureBarMaxInset = 40;

  /// Soft fade of the page into the home bar, above the bar.
  static const double navBarFade = 40;

  /// Space between the capsule edge and its tabs.
  static const double navCapsulePadding = 6;

  /// Corner radius of the selected tab in the home bar capsule.
  static const double navTabRadius = 18;

  /// Width of the action button in the home bar.
  static const double navActionWidth = 68;

  /// Least gap between a word of the home bar and the edge of its tab or of
  /// the action button.
  static const double navWordGap = 4;

  /// Edge length of a letter tile that stands for one food of a meal.
  static const double letterTile = 34;

  /// Least width of the picture with its kcal bar in a recipe row of the
  /// Kochbuch.
  static const double recipeRowPictureWidth = 68;

  /// Height of the picture above the kcal bar in such a row.
  static const double recipeRowPictureHeight = 44;

  /// Height of the kcal bar in such a row.
  static const double recipeRowBarHeight = 20;

  /// Width of a card in a row of the Kochbuch.
  static const double cookbookCardWidth = 264;

  /// Width of such a card with large text.
  static const double cookbookCardLargeTextWidth = 312;

  /// Least width of the picture with its kcal bar at the left of such a card.
  static const double cookbookCardPictureWidth = 100;

  /// Least height of the picture above the kcal bar on such a card.
  static const double cookbookCardPictureHeight = 82;

  /// Height of the kcal bar on such a card.
  static const double cookbookCardBarHeight = 24;

  /// Least height of such a card.
  static const double cookbookCardHeight =
      cookbookCardPictureHeight + cookbookCardBarHeight;

  /// Least room for a recipe name beside its picture; a long kcal text at
  /// large text on a narrow phone gives way to it.
  static const double cookbookNameMinWidth = 120;

  /// Width of the tile "Neue Vorlage" at the head of the row "Vorlagen".
  static const double cookbookNewTemplateWidth = 108;

  /// Smallest height of a Vorrat row.
  static const double stockRowMinHeight = 70;

  /// Edge length of the square badge that shows a step number or an icon.
  static const double badge = 32;

  /// Width of a number field that shows a large value, such as portions.
  static const double numberField = 88;

  /// Line height of a large display number or name.
  static const double displayLineHeight = 1;

  /// Thickness of the underline under a text action, such as "Bearbeiten".
  static const double highlightUnderline = 2;

  /// Opacity of a row that is not real yet: one that speech recognition is
  /// still writing, or a plan.
  static const double pendingRowOpacity = 0.55;

  /// Line width of the dashed frame around a plan.
  static const double dashedFrameWidth = 1.5;

  /// Opacity of a disabled button.
  static const double disabledOpacity = 0.7;

  /// How much of the shorter side of a recipe picture its ingredients take.
  static const double recipePictureIngredientsShare = 0.75;

  /// Opacity of the dark scrim at the lower edge of a photo with text on it.
  static const double photoScrimOpacity = 0.92;

  /// Opacity of the background of a button on a photo: dark enough for a
  /// light sign to read on a white photo.
  static const double photoButtonOpacity = 0.72;

  /// Height of the recipe photo at the top of the recipe page.
  static const double recipeHeroHeight = 268;

  /// Smallest height of the strip of values under the recipe photo.
  static const double recipeValuesStripHeight = 52;

  /// Height over which the shade behind the text on a photo fades in.
  static const double photoShadeFadeHeight = 72;

  /// Opacity of that shade where the text starts, strong enough on a white
  /// photo too.
  static const double photoTextShadeOpacity = 0.72;

  /// Width to height of the picture at the top of a recipe idea.
  static const double recipeIdeaPictureAspectRatio = 16 / 9;

  /// Duration of a state change, such as a progress segment filling.
  static const Duration stateChange = Duration(milliseconds: 240);

  /// Smallest height of the large button that a page offers first, such as
  /// "Packung scannen".
  static const double leadButtonMinHeight = 112;

  /// Icon in the large button that a page offers first.
  static const double leadButtonIcon = 48;

  /// Smallest height of a row that picks one food.
  static const double foodRowMinHeight = 64;

  /// Opacity of the accent behind a line that confirms what the app did,
  /// such as "1 kg eingetragen".
  static const double confirmTintOpacity = 0.16;

  /// Diameter of the check mark circle of such a line.
  static const double confirmCheck = 28;
}
