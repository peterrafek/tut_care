enum RoleOption { needAssistance, wantToHelp }

final class RoleState {
  const RoleState({
    this.selected = RoleOption.needAssistance,
    this.assistantNotice = false,
  });

  final RoleOption selected;

  /// "I want to help" was chosen and Continue pressed: the app has no
  /// assistant screens yet, so a message is shown and nothing is sent.
  final bool assistantNotice;
}
