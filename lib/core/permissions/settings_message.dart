import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';

/// A message at the bottom of the screen; with [onSettings] it has a
/// "Settings" button, for a permission that was refused.
///
/// With a button Flutter would keep the message up until someone swipes it
/// away, over the screen's own button (Save, Send). It leaves by itself
/// instead, after enough time to read it and tap Settings.
SnackBar settingsMessage(String text, {VoidCallback? onSettings}) {
  if (onSettings == null) return SnackBar(content: Text(text));
  return SnackBar(
    content: Text(text),
    persist: false,
    duration: const Duration(seconds: 10),
    action: SnackBarAction(
      label: LocaleKeys.requestPersonSettings.tr(),
      onPressed: onSettings,
    ),
  );
}
