/// Where the purchase is. Only [subscribed] means the plan is active.
enum PurchaseStatus {
  /// Nothing started, or the user closed the store's sheet (no message).
  idle,

  /// The store took the payment; the backend is checking it.
  confirming,

  /// Verified by the backend.
  subscribed,

  /// The payment isn't final yet.
  pending,

  failed,
}
