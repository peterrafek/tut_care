import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'shared_preferences_helper.dart';

/// That someone accepted a version of the terms, and when.
typedef TermsConsent = ({String version, DateTime acceptedAt});

/// The accepted terms, kept on the device until the backend can record them
/// for a signed-in account. It belongs to the person, so `LocalUserData`
/// removes it when the session ends.
@lazySingleton
class TermsConsentStore {
  TermsConsentStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  /// The last acceptance, or null when nothing was accepted yet.
  TermsConsent? get consent {
    final version = _preferences.getString(key: ConstKeys.termsAcceptedVersion);
    final acceptedAt = DateTime.tryParse(
      _preferences.getString(key: ConstKeys.termsAcceptedAt),
    );
    if (version.isEmpty || acceptedAt == null) return null;
    return (version: version, acceptedAt: acceptedAt);
  }

  bool hasAccepted(String version) => consent?.version == version;

  /// Records that [version] was accepted at [acceptedAt]. A version already
  /// accepted keeps its first date and time.
  Future<void> accept(String version, DateTime acceptedAt) async {
    if (hasAccepted(version)) return;
    // The date first: a version is never stored with an older version's date.
    await _preferences.saveString(
      key: ConstKeys.termsAcceptedAt,
      value: acceptedAt.toUtc().toIso8601String(),
    );
    await _preferences.saveString(
      key: ConstKeys.termsAcceptedVersion,
      value: version,
    );
  }
}
