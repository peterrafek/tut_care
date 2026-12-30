import 'package:equatable/equatable.dart';

import '../../../../core/speech/speech_service.dart';

/// Where voice input is: not running, getting ready or listening.
enum HelpSupportSpeechPhase { idle, preparing, listening }

/// One-off results the view reacts to. Each is a new object, so the view can
/// tell a new one from an old one still in the state.
sealed class HelpSupportEffect {
  const HelpSupportEffect();
}

/// Recognised speech: the field's text before listening plus what has been
/// heard so far.
final class SuggestionTextEffect extends HelpSupportEffect {
  const SuggestionTextEffect(this.text);

  final String text;
}

/// Voice input failed; the view says why.
final class SpeechFailedEffect extends HelpSupportEffect {
  const SpeechFailedEffect(this.failure);

  final SpeechFailure failure;
}

/// The suggestion was kept; clear the field and go back to Profile.
final class SentEffect extends HelpSupportEffect {
  const SentEffect();
}

class HelpSupportState extends Equatable {
  const HelpSupportState({
    this.speechPhase = HelpSupportSpeechPhase.idle,
    this.sending = false,
    this.effect,
  });

  final HelpSupportSpeechPhase speechPhase;
  final bool sending;
  final HelpSupportEffect? effect;

  bool get isListening => speechPhase != HelpSupportSpeechPhase.idle;

  HelpSupportState copyWith({
    HelpSupportSpeechPhase? speechPhase,
    bool? sending,
    HelpSupportEffect? effect,
  }) {
    return HelpSupportState(
      speechPhase: speechPhase ?? this.speechPhase,
      sending: sending ?? this.sending,
      // An effect is delivered once.
      effect: effect,
    );
  }

  @override
  List<Object?> get props => [speechPhase, sending, effect];
}
