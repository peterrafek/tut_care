import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../api/auth/auth_models.dart';
import '../../../../api/auth/auth_repository.dart';
import '../../../../api/client/api_error.dart';
import '../../../../api/client/api_result.dart';
import '../../../../api/config/config_repository.dart';
import '../../../../core/phone/phone_number.dart';

sealed class PhoneIntent {
  const PhoneIntent();
}

/// Send the code to [input] (as typed) in [language] (`en`/`ar`).
final class SubmitPhoneIntent extends PhoneIntent {
  const SubmitPhoneIntent({required this.input, required this.language});
  final String input;
  final String language;
}

enum PhoneStatus { idle, sending, failed, sent }

/// Why the number itself was not sent.
enum PhoneFieldIssue { empty, invalid }

final class PhoneState {
  const PhoneState({
    this.status = PhoneStatus.idle,
    this.error,
    this.termsUnavailable = false,
    this.fieldIssue,
    this.phone,
    this.challenge,
    this.sentAt,
  });

  final PhoneStatus status;

  /// The API error of the last failed call.
  final ApiError? error;

  /// The terms version could not be loaded (a retry sends the code).
  final bool termsUnavailable;
  final PhoneFieldIssue? fieldIssue;

  /// Set when [status] is [PhoneStatus.sent].
  final String? phone;
  final OtpChallenge? challenge;
  final DateTime? sentAt;

  bool get sending => status == PhoneStatus.sending;
}

@injectable
class PhoneCubit extends Cubit<PhoneState> {
  PhoneCubit(this._auth, this._config, [DateTime Function()? now])
      : _now = now ?? DateTime.now,
        super(const PhoneState());

  final AuthRepository _auth;
  final ConfigRepository _config;
  final DateTime Function() _now;

  Future<void> doIntent({required PhoneIntent intent}) async {
    switch (intent) {
      case SubmitPhoneIntent():
        await _submit(intent);
    }
  }

  Future<void> _submit(SubmitPhoneIntent intent) async {
    if (state.sending) return; // no double submit
    if (intent.input.trim().isEmpty) {
      emit(const PhoneState(fieldIssue: PhoneFieldIssue.empty));
      return;
    }
    final phone = PhoneNumber.normalize(intent.input);
    if (phone == null) {
      emit(const PhoneState(fieldIssue: PhoneFieldIssue.invalid));
      return;
    }
    emit(const PhoneState(status: PhoneStatus.sending));

    // The terms version comes from the config, never from the code. Use a
    // fresh config when the one we have is only the saved copy.
    if (_config.current?.termsVersion == null || _config.fromCache) {
      await _config.load();
    }
    final terms = _config.current?.termsVersion;
    if (terms == null) {
      emit(const PhoneState(
        status: PhoneStatus.failed,
        termsUnavailable: true,
      ));
      return;
    }

    final result = await _auth.requestOtp(
      phone: phone,
      language: intent.language,
      termsVersion: terms,
    );
    switch (result) {
      case Success(:final data):
        emit(PhoneState(
          status: PhoneStatus.sent,
          phone: phone,
          challenge: data.data,
          sentAt: _now(),
        ));
      case Failure(:final responseException):
        emit(PhoneState(
          status: PhoneStatus.failed,
          error: responseException.error,
        ));
    }
  }
}
