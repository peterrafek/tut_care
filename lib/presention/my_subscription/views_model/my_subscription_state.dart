import '../../../api/subscription/usage.dart';

final class MySubscriptionState {
  const MySubscriptionState({this.loading = true, this.usage});

  final bool loading;

  /// Null while loading, and when there is nothing to show (no backend
  /// usage endpoint yet).
  final UsageSnapshot? usage;

  MySubscriptionState copyWith({bool? loading, UsageSnapshot? usage}) =>
      MySubscriptionState(
        loading: loading ?? this.loading,
        usage: usage ?? this.usage,
      );
}
