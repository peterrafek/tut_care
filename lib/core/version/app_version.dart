/// A dotted version such as `1.10.0`, compared number by number, so 1.10.0 is
/// newer than 1.9.0 (a text comparison would say the opposite).
class AppVersion implements Comparable<AppVersion> {
  const AppVersion._(this.parts);

  final List<int> parts;

  /// Reads `1.2.3`, `v1.2`, `1.2.3+45` or `1.2.3-beta`. Returns null for
  /// anything that is not numbers separated by dots; callers then do not
  /// block the user.
  static AppVersion? tryParse(String? text) {
    if (text == null) return null;
    var value = text.trim();
    if (value.startsWith('v') || value.startsWith('V')) {
      value = value.substring(1);
    }
    // Build number and pre-release tags are not part of the comparison.
    final cut = value.indexOf(RegExp('[+-]'));
    if (cut >= 0) value = value.substring(0, cut);
    if (value.isEmpty) return null;
    final parts = <int>[];
    for (final piece in value.split('.')) {
      final number = int.tryParse(piece);
      if (number == null || number < 0) return null;
      parts.add(number);
    }
    return AppVersion._(parts);
  }

  @override
  int compareTo(AppVersion other) {
    final length =
        parts.length > other.parts.length ? parts.length : other.parts.length;
    for (var i = 0; i < length; i++) {
      final a = i < parts.length ? parts[i] : 0;
      final b = i < other.parts.length ? other.parts[i] : 0;
      if (a != b) return a < b ? -1 : 1;
    }
    return 0;
  }

  bool isOlderThan(AppVersion other) => compareTo(other) < 0;

  /// True only when both versions can be read and [current] is older than
  /// [minimum]. A missing or unreadable version never blocks anyone.
  static bool isBelowMinimum({String? current, String? minimum}) {
    final have = tryParse(current);
    final need = tryParse(minimum);
    if (have == null || need == null) return false;
    return have.isOlderThan(need);
  }

  @override
  String toString() => parts.join('.');
}
