import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'locale_keys.dart';
import 'plural.dart';
import 'tc_digits.dart';

/// What a count is of.
enum CountUnit { image, minute, voiceCommand, day }

/// "1 image", "3 images"; in Arabic "صورة واحدة", "صورتين", "٣ صور",
/// "١١ صورة": the right number form for [count], written in the language's
/// digits.
String countText(BuildContext context, CountUnit unit, int count) {
  final form = TcPlural.of(
    count,
    isArabic: Localizations.localeOf(context).languageCode == 'ar',
  );
  final key = switch ((unit, form)) {
    (CountUnit.image, PluralForm.one) => LocaleKeys.unitsImageOne,
    (CountUnit.image, PluralForm.two) => LocaleKeys.unitsImageTwo,
    (CountUnit.image, PluralForm.few) => LocaleKeys.unitsImageFew,
    (CountUnit.image, PluralForm.many) => LocaleKeys.unitsImageMany,
    (CountUnit.minute, PluralForm.one) => LocaleKeys.unitsMinuteOne,
    (CountUnit.minute, PluralForm.two) => LocaleKeys.unitsMinuteTwo,
    (CountUnit.minute, PluralForm.few) => LocaleKeys.unitsMinuteFew,
    (CountUnit.minute, PluralForm.many) => LocaleKeys.unitsMinuteMany,
    (CountUnit.voiceCommand, PluralForm.one) => LocaleKeys.unitsCommandOne,
    (CountUnit.voiceCommand, PluralForm.two) => LocaleKeys.unitsCommandTwo,
    (CountUnit.voiceCommand, PluralForm.few) => LocaleKeys.unitsCommandFew,
    (CountUnit.voiceCommand, PluralForm.many) => LocaleKeys.unitsCommandMany,
    (CountUnit.day, PluralForm.one) => LocaleKeys.unitsDayOne,
    (CountUnit.day, PluralForm.two) => LocaleKeys.unitsDayTwo,
    (CountUnit.day, PluralForm.few) => LocaleKeys.unitsDayFew,
    (CountUnit.day, PluralForm.many) => LocaleKeys.unitsDayMany,
  };
  return key.tr(args: [context.localDigits('$count')]);
}
