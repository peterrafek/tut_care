enum RoleOption { needAssistance, wantToHelp }

final class RoleState {
  const RoleState({this.selected = RoleOption.needAssistance});

  final RoleOption selected;
}
