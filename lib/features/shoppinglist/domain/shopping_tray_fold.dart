/// The most tiles the tray shows while it is folded.
const shoppingTrayFoldedCount = 40;

/// The [tiles] the tray shows: all of them when [isUnfolded], else the first
/// [shoppingTrayFoldedCount]. More than that many can be unfolded.
List<T> shownShoppingTrayTiles<T>(List<T> tiles, {required bool isUnfolded}) =>
    isUnfolded || tiles.length <= shoppingTrayFoldedCount
    ? tiles
    : tiles.sublist(0, shoppingTrayFoldedCount);
