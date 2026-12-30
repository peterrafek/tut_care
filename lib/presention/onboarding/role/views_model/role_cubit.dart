import 'package:flutter_bloc/flutter_bloc.dart';

import 'role_intent.dart';
import 'role_state.dart';

class RoleCubit extends Cubit<RoleState> {
  RoleCubit() : super(const RoleState());

  void doIntent({required RoleIntent intent}) {
    switch (intent) {
      case SelectRoleIntent():
        emit(RoleState(selected: intent.role));
      case ContinueIntent():
        if (state.selected == RoleOption.wantToHelp) {
          emit(const RoleState(
            selected: RoleOption.wantToHelp,
            assistantNotice: true,
          ));
        }
    }
  }
}
