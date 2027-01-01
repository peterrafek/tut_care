import 'package:equatable/equatable.dart';

import '../../../core/permissions/permission_status_service.dart';

class CameraAccessState extends Equatable {
  const CameraAccessState({this.access, this.asking = false});

  /// What the phone last answered; null until it was asked.
  final CameraAccess? access;

  /// The phone's dialog is open.
  final bool asking;

  @override
  List<Object?> get props => [access, asking];
}
