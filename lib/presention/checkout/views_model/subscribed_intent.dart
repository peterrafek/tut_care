sealed class SubscribedIntent {
  const SubscribedIntent();
}

/// Asks the store whether the subscription still renews: when the screen opens
/// from the app, and when the user comes back from Google Play.
final class RefreshSubscriptionIntent extends SubscribedIntent {
  const RefreshSubscriptionIntent();
}

/// The user said yes to cancelling: open the subscription's page in Google
/// Play, where it is cancelled.
final class CancelSubscriptionIntent extends SubscribedIntent {
  const CancelSubscriptionIntent();
}
