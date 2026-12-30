import '../router/launch_destination.dart';

sealed class GlobalState {}

final class GlobalInitial extends GlobalState {}

final class LoadedRedirectedScreen extends GlobalState {}

final class ChangeLanguageIndexState extends GlobalState {}

/// A newer `GET /config` arrived (or the cached one was re-read).
final class ConfigLoadedState extends GlobalState {}

/// The session check finished after the app had already opened from what it
/// knew (or a fresh config now requires an update): go to [destination].
final class LateRedirectState extends GlobalState {
  LateRedirectState(this.destination);
  final LaunchDestination destination;
}
