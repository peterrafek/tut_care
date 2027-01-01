import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/auth/auth_models.dart';
import '../../../../api/auth/auth_repository.dart';
import '../../../../api/client/api_error.dart';
import '../../../../api/client/api_result.dart';
import '../../../../api/config/config_repository.dart';
import '../../../../core/cache/local_user_data.dart';
import '../../../../core/cache/profile_store.dart';
import '../../../../core/router/launch_destination.dart';
import '../../auth_error_text.dart';

/// What the phone screen hands over.
class VerificationArgs {
  const VerificationArgs({
    required this.phone,
    required this.challenge,
    required this.sentAt,
    required this.language,
  });

  final String phone;
  final OtpChallenge challenge;
  final DateTime sentAt;
  final String language;
}

sealed class VerificationIntent {
  const VerificationIntent();
}

final class VerifyCodeIntent extends VerificationIntent {
  const VerifyCodeIntent(this.code);
  final String code;
}

final class ResendCodeIntent extends VerificationIntent {
  const ResendCodeIntent();
}

enum VerificationStatus { idle, verifying, resending, failed, signedIn }

final class VerificationState {
  const VerificationState({
    required this.resendAt,
    required this.expiresAt,
    this.status = VerificationStatus.idle,
    this.error,
    this.incomplete = false,
    this.lockedUntil,
    this.destination,
    this.sentCount = 1,
    this.failedCall = AuthCall.verifyCode,
  });

  /// The code can be sent again from this moment.
  final DateTime resendAt;

  /// The code stops working at this moment (null: the server did not say).
  final DateTime? expiresAt;
  final VerificationStatus status;
  final ApiError? error;

  /// The user pressed Verify with fewer than 6 digits.
  final bool incomplete;

  /// After a 429, nothing is sent before this moment.
  final DateTime? lockedUntil;
  final LaunchDestination? destination;

  /// How many codes were sent in this visit (the view announces a new one).
  final int sentCount;

  /// Which call [error] belongs to (verify or resend).
  final AuthCall failedCall;

  bool get busy =>
      status == VerificationStatus.verifying ||
      status == VerificationStatus.resending;

  VerificationState copyWith({
    DateTime? resendAt,
    DateTime? expiresAt,
    VerificationStatus? status,
    ApiError? error,
    bool clearError = false,
    bool? incomplete,
    DateTime? lockedUntil,
    LaunchDestination? destination,
    int? sentCount,
    AuthCall? failedCall,
  }) =>
      VerificationState(
        resendAt: resendAt ?? this.resendAt,
        expiresAt: expiresAt ?? this.expiresAt,
        status: status ?? this.status,
        error: clearError ? null : (error ?? this.error),
        incomplete: incomplete ?? false,
        lockedUntil: lockedUntil ?? this.lockedUntil,
        destination: destination ?? this.destination,
        sentCount: sentCount ?? this.sentCount,
        failedCall: failedCall ?? this.failedCall,
      );
}

/// Verifies the code and sends a new one. All times are moments on the
/// clock, not counters, so they stay right after the app was in the
/// background. Not registered in DI: it needs the arguments of the screen.
class VerificationCubit extends Cubit<VerificationState> {
  VerificationCubit({
    required VerificationArgs args,
    required AuthRepository auth,
    required ConfigRepository config,
    required LocalUserData userData,
    required ProfileStore profile,
    DateTime Function()? now,
  })  : _args = args,
        _auth = auth,
        _config = config,
        _userData = userData,
        _profile = profile,
        _now = now ?? DateTime.now,
        super(_initial(args));

  final VerificationArgs _args;
  final AuthRepository _auth;
  final ConfigRepository _config;
  final LocalUserData _userData;
  final ProfileStore _profile;
  final DateTime Function() _now;

  static VerificationState _initial(VerificationArgs args) => VerificationState(
        resendAt: args.sentAt.add(
          Duration(seconds: args.challenge.resendAfter ?? 0),
        ),
        expiresAt: args.challenge.expiresIn == null
            ? null
            : args.sentAt.add(Duration(seconds: args.challenge.expiresIn!)),
      );

  String get phone => _args.phone;

  Future<void> doIntent({required VerificationIntent intent}) async {
    switch (intent) {
      case VerifyCodeIntent():
        await _verify(intent.code);
      case ResendCodeIntent():
        await _resend();
    }
  }

  bool get _locked {
    final until = state.lockedUntil;
    return until != null && _now().isBefore(until);
  }

  Future<void> _verify(String code) async {
    if (state.busy || _locked) return; // no double submit
    if (code.length != 6) {
      emit(state.copyWith(
        status: VerificationStatus.failed,
        incomplete: true,
        clearError: true,
      ));
      return;
    }
    emit(state.copyWith(
      status: VerificationStatus.verifying,
      clearError: true,
    ));
    final result = await _auth.verifyOtp(phone: phone, code: code);
    switch (result) {
      case Success(:final data):
        final user = data.data.user;
        await _userData.rememberRole(user.role.wire);
        emit(state.copyWith(
          status: VerificationStatus.signedIn,
          destination: LaunchDestination.forUser(
            user,
            hasLocalName: _profile.name != null || _userData.nameSkipped,
          ),
        ));
      case Failure(:final responseException):
        final error = responseException.error;
        emit(state.copyWith(
          status: VerificationStatus.failed,
          error: error,
          failedCall: AuthCall.verifyCode,
          lockedUntil: _lockFor(error),
        ));
    }
  }

  Future<void> _resend() async {
    if (state.busy || _locked) return;
    if (_now().isBefore(state.resendAt)) return;
    emit(state.copyWith(
      status: VerificationStatus.resending,
      clearError: true,
    ));
    if (_config.current?.termsVersion == null) await _config.load();
    final terms = _config.current?.termsVersion;
    if (terms == null) {
      emit(state.copyWith(
        status: VerificationStatus.failed,
        error: const ApiError(kind: ApiErrorKind.network),
        failedCall: AuthCall.requestCode,
      ));
      return;
    }
    final result = await _auth.requestOtp(
      phone: phone,
      language: _args.language,
      termsVersion: terms,
    );
    switch (result) {
      case Success(:final data):
        final sentAt = _now();
        final challenge = data.data;
        emit(VerificationState(
          resendAt: sentAt.add(Duration(seconds: challenge.resendAfter ?? 0)),
          expiresAt: challenge.expiresIn == null
              ? null
              : sentAt.add(Duration(seconds: challenge.expiresIn!)),
          sentCount: state.sentCount + 1,
        ));
      case Failure(:final responseException):
        final error = responseException.error;
        emit(state.copyWith(
          status: VerificationStatus.failed,
          error: error,
          failedCall: AuthCall.requestCode,
          lockedUntil: _lockFor(error),
        ));
    }
  }

  DateTime? _lockFor(ApiError? error) {
    final wait = error?.retryAfter;
    return error?.kind == ApiErrorKind.rateLimited && wait != null
        ? _now().add(wait)
        : null;
  }
}
