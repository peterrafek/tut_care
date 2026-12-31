import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/device/torch.dart';
import '../../../core/live_assist/live_assistant.dart';
import '../../live_assist/views_model/live_assist_state.dart';
import 'share_screen_intent.dart';
import 'share_screen_state.dart';

/// One Share Screen session: its status, the torch and asking.
///
/// Nothing is captured or sent yet: that comes with the AI, and until then
/// `LiveAssistFeature` keeps this screen out of release builds.
@injectable
class ShareScreenCubit extends Cubit<ShareScreenState> {
  ShareScreenCubit(this._torch, this._assistant)
      : super(const ShareScreenState());

  final Torch _torch;
  final LiveAssistant _assistant;

  bool _hidden = false;

  /// The torch is being switched: another tap waits for the answer.
  bool _switching = false;

  Future<void> doIntent({required ShareScreenIntent intent}) async {
    switch (intent) {
      case StartShareIntent():
        final hasTorch = await _torch.isAvailable();
        _emit(state.copyWith(hasTorch: hasTorch));
      case TogglePauseShareIntent():
        _togglePause();
      case ToggleShareTorchIntent():
        await _toggleTorch();
      case AskAboutScreenIntent():
        await _ask(intent.languageCode);
      case EndShareIntent():
        if (state.status == LiveStatus.ended) return;
        final torchOn = state.torchOn;
        _emit(state.copyWith(status: LiveStatus.ended, torchOn: false));
        if (torchOn) await _torch.set(on: false);
      case ShareHiddenIntent():
        _hidden = true;
        await _torchOff();
      case ShareShownIntent():
        _hidden = false;
    }
  }

  void _togglePause() {
    switch (state.status) {
      case LiveStatus.live:
        _emit(state.copyWith(status: LiveStatus.paused));
      case LiveStatus.paused:
        _emit(state.copyWith(status: LiveStatus.live));
      case LiveStatus.starting || LiveStatus.ended || LiveStatus.error:
        break;
    }
  }

  bool get _mayShine =>
      !isClosed && !_hidden && state.status != LiveStatus.ended;

  Future<void> _toggleTorch() async {
    if (_switching || !state.hasTorch || !_mayShine) return;
    final on = !state.torchOn;
    _switching = true;
    final done = await _torch.set(on: on);
    _switching = false;
    if (!done) return;
    // Left, or gone to the background, while it was coming on.
    if (on && !_mayShine) {
      await _torch.set(on: false);
      return;
    }
    _emit(state.copyWith(torchOn: on));
  }

  Future<void> _torchOff() async {
    if (!state.torchOn) return;
    _emit(state.copyWith(torchOn: false));
    await _torch.set(on: false);
  }

  Future<void> _ask(String languageCode) async {
    if (!_assistant.isAvailable) {
      _emit(state.copyWith(askRefusals: state.askRefusals + 1));
      return;
    }
    if (state.status == LiveStatus.live) {
      await _assistant.ask(languageCode: languageCode);
    }
  }

  void _emit(ShareScreenState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    await _torchOff();
    await super.close();
  }
}
