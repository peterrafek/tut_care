/// The first name in [name], to greet someone with: "Mona Zaki" → "Mona".
///
/// Names such as "عبد الرحمن" and "Abd El Rahman" are one name in several
/// words, so they stay whole. Null when there is no name.
String? firstNameOf(String? name) {
  final words = [
    for (final word in (name ?? '').trim().split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];
  if (words.isEmpty) return null;
  var count = 1;
  if (_starts.contains(words.first.toLowerCase())) {
    count++;
    if (words.length > 1 && _articles.contains(words[1].toLowerCase())) count++;
  }
  return words.take(count).join(' ');
}

const _starts = {'عبد', 'أبو', 'ابو', 'abd', 'abdel', 'abdul', 'abo', 'abu'};
const _articles = {'el', 'al'};
