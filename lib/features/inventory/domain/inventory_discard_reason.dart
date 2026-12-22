/// Why stock was thrown away. The app asks no reason now (#1041); only the
/// draft reason sheet uses it.
enum InventoryDiscardReason {
  /// Past its date.
  expired,

  /// Gone bad.
  spoiled,

  /// More cooked than eaten.
  cookedTooMuch,

  /// Any other reason.
  other,
}
