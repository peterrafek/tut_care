import 'package:equatable/equatable.dart';

import '../../live_assist/views_model/live_assist_state.dart';

class ShareScreenState extends Equatable {
  const ShareScreenState({
    this.status = LiveStatus.live,
    this.hasTorch = false,
    this.torchOn = false,
    this.askRefusals = 0,
  });

  /// Live, paused or ended.
  final LiveStatus status;

  final bool hasTorch;
  final bool torchOn;

  /// How often Ask was tapped while no AI is connected: each time says so.
  final int askRefusals;

  ShareScreenState copyWith({
    LiveStatus? status,
    bool? hasTorch,
    bool? torchOn,
    int? askRefusals,
  }) =>
      ShareScreenState(
        status: status ?? this.status,
        hasTorch: hasTorch ?? this.hasTorch,
        torchOn: torchOn ?? this.torchOn,
        askRefusals: askRefusals ?? this.askRefusals,
      );

  @override
  List<Object?> get props => [status, hasTorch, torchOn, askRefusals];
}
