import 'role_state.dart';

sealed class RoleIntent {
  const RoleIntent();
}

final class SelectRoleIntent extends RoleIntent {
  const SelectRoleIntent({required this.role});

  final RoleOption role;
}

/// Continue was pressed.
final class ContinueIntent extends RoleIntent {
  const ContinueIntent();
}
