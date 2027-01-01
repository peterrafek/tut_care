import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';

/// "Not available in this app yet", for a control whose screen or backend
/// doesn't exist yet, so that a tap always gets an answer. Screen readers
/// announce it.
///
/// [message] is the key of a text that says it more precisely.
void showNotAvailable(
  BuildContext context, {
  String message = LocaleKeys.roleAssistantUnavailableTitle,
}) {
  ScaffoldMessenger.of(context)
    // Tapping again shows it again, not a queue of them.
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message.tr())));
}
