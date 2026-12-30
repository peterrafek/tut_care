import 'package:equatable/equatable.dart';

/// The two text fields that can be filled by voice.
enum SpeechTarget { description, address }

/// Where voice input is: not running, getting ready (microphone permission,
/// recogniser start-up) or listening.
enum SpeechPhase { idle, preparing, listening }

/// Things the screen tells the user when voice input or the location fails.
enum RequestPersonMessage {
  micPermissionDenied,
  speechUnavailable,
  speechLanguageUnavailable,
  speechNoMatch,
  speechError,
  locationServiceDisabled,
  locationPermissionDenied,
  locationPermissionDeniedForever,
  locationAddressNotFound,
  locationError,
}

/// One-off results the view reacts to (fill a field, show a message, open a
/// screen). Each is a new object, so the view can tell a new one from an
/// old one that is still in the state.
sealed class RequestPersonEffect {
  const RequestPersonEffect();
}

/// Recognised speech for [target]: the field's text before listening plus
/// what has been heard so far.
final class SpeechTextEffect extends RequestPersonEffect {
  const SpeechTextEffect({required this.target, required this.text});

  final SpeechTarget target;
  final String text;
}

/// The current location was found: fill the address field.
final class AddressFoundEffect extends RequestPersonEffect {
  const AddressFoundEffect({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;
}

final class MessageEffect extends RequestPersonEffect {
  const MessageEffect(this.message);

  final RequestPersonMessage message;
}

/// Continue to another screen.
final class OpenRouteEffect extends RequestPersonEffect {
  const OpenRouteEffect(this.routeName);

  final String routeName;
}

class RequestPersonState extends Equatable {
  const RequestPersonState({
    this.price = initialPrice,
    this.speechTarget,
    this.speechPhase = SpeechPhase.idle,
    this.locating = false,
    this.area,
    this.effect,
  });

  /// The offer the design starts with, in EGP.
  static const int initialPrice = 80;

  final int price;

  /// The field voice input is for; null when it is [SpeechPhase.idle].
  final SpeechTarget? speechTarget;
  final SpeechPhase speechPhase;

  /// True while the current location is being looked up.
  final bool locating;

  /// Neighbourhood of the user's current location, once known.
  final String? area;

  /// The latest one-off result (see [RequestPersonEffect]).
  final RequestPersonEffect? effect;

  bool get isListeningToDescription =>
      speechTarget == SpeechTarget.description &&
      speechPhase != SpeechPhase.idle;

  bool get isListeningToAddress =>
      speechTarget == SpeechTarget.address && speechPhase != SpeechPhase.idle;

  RequestPersonState copyWith({
    int? price,
    SpeechPhase? speechPhase,
    SpeechTarget? speechTarget,
    bool clearSpeechTarget = false,
    bool? locating,
    String? area,
    RequestPersonEffect? effect,
  }) {
    return RequestPersonState(
      price: price ?? this.price,
      speechTarget:
          clearSpeechTarget ? null : (speechTarget ?? this.speechTarget),
      speechPhase: speechPhase ?? this.speechPhase,
      locating: locating ?? this.locating,
      area: area ?? this.area,
      effect: effect ?? this.effect,
    );
  }

  @override
  List<Object?> get props => [
        price,
        speechTarget,
        speechPhase,
        locating,
        area,
        effect,
      ];
}
