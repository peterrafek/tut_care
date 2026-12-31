import '../../../api/subscription/subscription_backend.dart';

/// What the subscribed screen shows: the subscription the backend verified,
/// whether it came back from an earlier purchase, and whether the subscriber
/// opened it from the app to look after it ([manage]) or has just paid.
class SubscribedArgs {
  const SubscribedArgs(
    this.subscription, {
    this.restored = false,
    this.manage = false,
  });

  final ActiveSubscription subscription;
  final bool restored;
  final bool manage;
}
