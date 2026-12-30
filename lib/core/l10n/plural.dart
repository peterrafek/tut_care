/// The grammatical number of a count.
///
/// Arabic has four forms for the counts the app shows: 1 (صورة واحدة),
/// 2 (صورتين), 3 to 10 (٣ صور) and 11 and more (١١ صورة). English only needs
/// [one] and [many].
enum PluralForm { one, two, few, many }

abstract final class TcPlural {
  /// The form Arabic uses for [count] (0 takes the "many" form).
  static PluralForm arabic(int count) {
    final n = count.abs();
    if (n == 1) return PluralForm.one;
    if (n == 2) return PluralForm.two;
    if (n >= 3 && n <= 10) return PluralForm.few;
    return PluralForm.many;
  }

  /// The form English uses for [count].
  static PluralForm english(int count) =>
      count.abs() == 1 ? PluralForm.one : PluralForm.many;

  static PluralForm of(int count, {required bool isArabic}) =>
      isArabic ? arabic(count) : english(count);
}
