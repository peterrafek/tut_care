/// The account's role. `unknown` is a role string this app has not heard of.
enum UserRole {
  seeker,
  assistant,
  admin,
  unknown;

  static UserRole parse(Object? value) => switch (value) {
        'seeker' => seeker,
        'assistant' => assistant,
        'admin' => admin,
        _ => unknown,
      };

  String get wire => name;
}

/// `GET /users/me`, the fields this app uses. The phone number is kept off
/// `toString` so it never reaches a log.
class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.role,
    this.phone,
    this.language,
    this.status,
    this.statusReason,
    this.termsVersion,
    this.name,
  });

  final String id;
  final UserRole role;
  final String? phone;
  final String? language;
  final String? status;

  /// Why the account is restricted, when the server says so.
  final String? statusReason;
  final String? termsVersion;

  /// The account's name, trimmed; null when the server sent none or an empty
  /// one. (`GET /users/me` does not document `name`; sign-in does.)
  final String? name;

  bool get isActive => status == null || status == 'active';

  /// Throws a [FormatException] when the id or role is missing: the response
  /// is then reported as malformed instead of being guessed at.
  factory CurrentUser.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('user is not an object');
    final id = json['_id'];
    if (id is! String || json['role'] is! String) {
      throw const FormatException('user has no _id or role');
    }
    String? text(String key) =>
        json[key] is String ? json[key] as String : null;
    return CurrentUser(
      id: id,
      role: UserRole.parse(json['role']),
      phone: text('phone'),
      language: text('language'),
      status: text('status'),
      statusReason: text('statusReason'),
      termsVersion: text('termsVersion'),
      name: _clean(text('name')),
    );
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  String toString() => 'CurrentUser(role: ${role.name})';
}
