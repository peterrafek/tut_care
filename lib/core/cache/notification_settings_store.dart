import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'shared_preferences_helper.dart';

/// Which notifications the client wants (Profile → Notifications), kept on
/// the device until notifications come from the backend.
///
/// Everything is on by default except News & offers, as in the design.
@lazySingleton
class NotificationSettingsStore extends ChangeNotifier {
  NotificationSettingsStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  bool get offers => !_get(ConstKeys.notifyOffersOff);
  bool get bookingUpdates => !_get(ConstKeys.notifyBookingUpdatesOff);
  bool get reminders => !_get(ConstKeys.notifyRemindersOff);
  bool get news => _get(ConstKeys.notifyNews);
  bool get sound => !_get(ConstKeys.notifySoundOff);
  bool get vibration => !_get(ConstKeys.notifyVibrationOff);

  Future<void> setOffers(bool on) => _set(ConstKeys.notifyOffersOff, !on);
  Future<void> setBookingUpdates(bool on) =>
      _set(ConstKeys.notifyBookingUpdatesOff, !on);
  Future<void> setReminders(bool on) => _set(ConstKeys.notifyRemindersOff, !on);
  Future<void> setNews(bool on) => _set(ConstKeys.notifyNews, on);
  Future<void> setSound(bool on) => _set(ConstKeys.notifySoundOff, !on);
  Future<void> setVibration(bool on) => _set(ConstKeys.notifyVibrationOff, !on);

  bool _get(String key) => _preferences.getBool(key: key);

  Future<void> _set(String key, bool value) async {
    await _preferences.saveBool(key: key, value: value);
    notifyListeners();
  }
}
