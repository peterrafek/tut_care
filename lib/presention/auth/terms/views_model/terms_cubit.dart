import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../api/auth/auth_repository.dart';
import '../../../../api/client/api_error.dart';
import '../../../../api/client/api_result.dart';

enum TermsStatus { loading, loaded, empty, failed }

final class TermsState {
  const TermsState(
      {this.status = TermsStatus.loading, this.content, this.error});
  final TermsStatus status;
  final String? content;
  final ApiError? error;
}

/// Reads `GET /config/terms` in the app's language.
@injectable
class TermsCubit extends Cubit<TermsState> {
  TermsCubit(this._auth) : super(const TermsState());

  final AuthRepository _auth;

  Future<void> load(String language) async {
    if (state.status == TermsStatus.loaded) return;
    emit(const TermsState());
    final result = await _auth.terms(language);
    switch (result) {
      case Success(:final data):
        final text = data.data.content?.trim();
        emit(
          text == null || text.isEmpty
              ? const TermsState(status: TermsStatus.empty)
              : TermsState(status: TermsStatus.loaded, content: text),
        );
      case Failure(:final responseException):
        emit(TermsState(
          status: TermsStatus.failed,
          error: responseException.error,
        ));
    }
  }
}
