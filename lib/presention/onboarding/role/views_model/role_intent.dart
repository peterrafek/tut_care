import 'role_state.dart';

sealed class RoleIntent {
  const RoleIntent();
}

final class SelectRoleIntent extends RoleIntent {
  const SelectRoleIntent({required this.role});

  final RoleOption role;
}
