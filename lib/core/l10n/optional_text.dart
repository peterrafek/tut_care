import 'package:easy_localization/easy_localization.dart';

/// The text of [key] with [value] in it, or without it when there is none:
/// "Hi Mona" or "Hi", "My location · Dokki" or "My location".
String textWithOptional(String key, String? value) {
  final known = value?.trim() ?? '';
  final text = key.tr(args: [known]);
  // What separated the value from the text goes with it.
  return known.isEmpty ? text.replaceFirst(RegExp(r'[\s·,،]+$'), '') : text;
}
