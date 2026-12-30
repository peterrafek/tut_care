import '../../api/user/current_user.dart';
import 'route_names.dart';

/// Why the signed-in account cannot use this app.
enum AccountIssue { suspended, unsupportedRole, unknown }

/// What [RouteNames.accountUnavailable] needs to explain itself.
class AccountUnavailableArgs {
  const AccountUnavailableArgs({
    this.issue = AccountIssue.unknown,
    this.reason,
  });

  final AccountIssue issue;

  /// `statusReason` from the server, shown when it sends one.
  final String? reason;
}

/// A route and its arguments: where the app goes next.
class LaunchDestination {
  const LaunchDestination(this.route, [this.arguments]);

  final String route;
  final Object? arguments;

  static const LaunchDestination welcome = LaunchDestination(
    RouteNames.welcome,
  );
  static const LaunchDestination home = LaunchDestination(RouteNames.home);
  static const LaunchDestination offline = LaunchDestination(
    RouteNames.offline,
  );
  static const LaunchDestination updateRequired = LaunchDestination(
    RouteNames.updateRequired,
  );

  static LaunchDestination unavailable(
    AccountIssue issue, [
    String? reason,
  ]) =>
      LaunchDestination(
        RouteNames.accountUnavailable,
        AccountUnavailableArgs(issue: issue, reason: reason),
      );

  /// Where a signed-in [user] goes. This app has screens for the client
  /// (`seeker`) only. A client without a name is asked for one, unless they
  /// already gave or skipped it on this device.
  static LaunchDestination forUser(
    CurrentUser user, {
    required bool hasLocalName,
  }) {
    if (!user.isActive) {
      return unavailable(
        user.status == 'suspended'
            ? AccountIssue.suspended
            : AccountIssue.unknown,
        user.statusReason,
      );
    }
    if (user.role != UserRole.seeker) {
      return unavailable(AccountIssue.unsupportedRole);
    }
    if (user.name == null && !hasLocalName) {
      return const LaunchDestination(RouteNames.yourName);
    }
    return home;
  }

  @override
  bool operator ==(Object other) =>
      other is LaunchDestination && other.route == route;

  @override
  int get hashCode => route.hashCode;
}
