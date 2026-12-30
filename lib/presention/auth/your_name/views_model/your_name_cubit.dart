import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../api/client/api_error.dart';
import '../../../../api/client/api_result.dart';
import '../../../../api/user/user_repository.dart';
import '../../../../core/cache/local_user_data.dart';
import '../../../../core/cache/profile_store.dart';

sealed class YourNameIntent {
  const YourNameIntent();
}

final class SaveNameIntent extends YourNameIntent {
  const SaveNameIntent(this.name);
  final String name;
}

final class SkipNameIntent extends YourNameIntent {
  const SkipNameIntent();
}

enum YourNameStatus { idle, saving, failed, done }

final class YourNameState {
  const YourNameState({this.status = YourNameStatus.idle, this.error});
  final YourNameStatus status;
  final ApiError? error;
}

/// Saves the name with `PATCH /users/me`. Leaving the field empty or
/// pressing Skip goes on without a name, and is remembered on this device so
/// the screen is not shown at every launch.
@injectable
class YourNameCubit extends Cubit<YourNameState> {
  YourNameCubit(this._users, this._profile, this._userData)
      : super(const YourNameState());

  final UserRepository _users;
  final ProfileStore _profile;
  final LocalUserData _userData;

  Future<void> doIntent({required YourNameIntent intent}) async {
    switch (intent) {
      case SaveNameIntent():
        await _save(intent.name.trim());
      case SkipNameIntent():
        await _skip();
    }
  }

  Future<void> _skip() async {
    if (state.status == YourNameStatus.saving) return;
    await _userData.markNameSkipped();
    emit(const YourNameState(status: YourNameStatus.done));
  }

  Future<void> _save(String name) async {
    if (state.status == YourNameStatus.saving) return; // no double submit
    if (name.isEmpty) return _skip();
    emit(const YourNameState(status: YourNameStatus.saving));
    final result = await _users.updateName(name);
    switch (result) {
      case Success():
        await _profile.saveAccount(name: name);
        emit(const YourNameState(status: YourNameStatus.done));
      case Failure(:final responseException):
        // Never pretend it was saved.
        emit(YourNameState(
          status: YourNameStatus.failed,
          error: responseException.error,
        ));
    }
  }
}
