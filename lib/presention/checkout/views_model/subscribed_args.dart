import '../../../api/subscription/subscription_backend.dart';

/// What the subscribed screen shows: the subscription the backend verified,
/// and whether it came back from an earlier purchase.
class SubscribedArgs {
  const SubscribedArgs(this.subscription, {this.restored = false});

  final ActiveSubscription subscription;
  final bool restored;
}
