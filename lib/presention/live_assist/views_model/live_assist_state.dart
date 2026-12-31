import 'package:equatable/equatable.dart';

enum LiveStatus { starting, live, paused, ended, error }

enum LiveError { cameraDenied, cameraUnavailable }

class LiveAssistState extends Equatable {
  const LiveAssistState({
    this.status = LiveStatus.starting,
    this.error,
    this.cameraOpen = false,
    this.hasTorch = false,
    this.torchOn = false,
    this.askRefusals = 0,
  });

  final LiveStatus status;

  /// Set while [status] is [LiveStatus.error].
  final LiveError? error;

  /// The camera's picture can be shown. False while the app is in the
  /// background, though the session goes on.
  final bool cameraOpen;

  final bool hasTorch;
  final bool torchOn;

  /// How often Ask was tapped while no AI is connected: each time says so.
  final int askRefusals;

  bool get isRunning =>
      status == LiveStatus.live || status == LiveStatus.paused;

  LiveAssistState copyWith({
    LiveStatus? status,
    bool? cameraOpen,
    bool? hasTorch,
    bool? torchOn,
    int? askRefusals,
  }) =>
      LiveAssistState(
        status: status ?? this.status,
        error: status == null ? error : null,
        cameraOpen: cameraOpen ?? this.cameraOpen,
        hasTorch: hasTorch ?? this.hasTorch,
        torchOn: torchOn ?? this.torchOn,
        askRefusals: askRefusals ?? this.askRefusals,
      );

  /// The camera is closed and the session can't go on.
  LiveAssistState failed(LiveError error) => LiveAssistState(
        status: LiveStatus.error,
        error: error,
        askRefusals: askRefusals,
      );

  @override
  List<Object?> get props =>
      [status, error, cameraOpen, hasTorch, torchOn, askRefusals];
}
