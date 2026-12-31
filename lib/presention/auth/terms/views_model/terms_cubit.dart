import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/cache/terms_consent_store.dart';
import '../terms_data/terms_document.dart';
import 'terms_intent.dart';
import 'terms_state.dart';

/// The terms and conditions: which sections are open, and accepting them.
///
/// The checkbox starts checked only for someone who already accepted the
/// current version.
@injectable
class TermsCubit extends Cubit<TermsState> {
  TermsCubit(
    this._consent, [
    DateTime Function()? now,
    Future<TermsDocument> Function(String languageCode)? load,
  ])  : _now = now ?? DateTime.now,
        _load = load ?? TermsDocument.load,
        super(
          TermsState(
            agreed: _consent.hasAccepted(TermsDocument.currentVersion),
          ),
        );

  final TermsConsentStore _consent;
  final DateTime Function() _now;
  final Future<TermsDocument> Function(String languageCode) _load;

  Future<void> doIntent({required TermsIntent intent}) async {
    switch (intent) {
      case LoadTermsIntent():
        final document = await _load(intent.languageCode);
        if (!isClosed) emit(state.copyWith(document: document));
      case ToggleSectionIntent():
        final open = {...state.openSections};
        if (!open.remove(intent.number)) open.add(intent.number);
        emit(state.copyWith(openSections: open));
      case ToggleAgreedIntent():
        if (state.saving) return;
        emit(state.copyWith(agreed: !state.agreed));
      case AcceptTermsIntent():
        await _accept();
    }
  }

  Future<void> _accept() async {
    if (!state.agreed || state.saving) return;
    emit(state.copyWith(saving: true));
    await _consent.accept(TermsDocument.currentVersion, _now());
    if (!isClosed) emit(state.copyWith(saving: false, accepted: true));
  }
}
