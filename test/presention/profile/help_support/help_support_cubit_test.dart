import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/cache/suggestion_store.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/presention/profile/help_support/views_model/help_support_cubit.dart';
import 'package:tut_care/presention/profile/help_support/views_model/help_support_intent.dart';
import 'package:tut_care/presention/profile/help_support/views_model/help_support_state.dart';

import '../../../helpers/fake_services.dart';

void main() {
  late FakeSpeechService speech;
  late SuggestionStore store;
  late HelpSupportCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    speech = FakeSpeechService();
    store = SuggestionStore(
      SharedPreferencesHelper(await SharedPreferences.getInstance()),
    );
    cubit = HelpSupportCubit(speech, store);
  });

  tearDown(() => cubit.close());

  ToggleSpeechIntent toggle([String text = '', String code = 'en']) =>
      ToggleSpeechIntent(currentText: text, languageCode: code);

  group('canSend', () {
    test('needs some text', () {
      expect(HelpSupportCubit.canSend(''), isFalse);
      expect(HelpSupportCubit.canSend('  \n'), isFalse);
      expect(HelpSupportCubit.canSend('Hi'), isTrue);
    });
  });

  group('Send', () {
    test('keeps the suggestion and reports it sent', () async {
      await cubit.doIntent(intent: SendIntent(' More drivers '));
      expect(store.all, ['More drivers']);
      expect(cubit.state.effect, isA<SentEffect>());
      expect(cubit.state.sending, isFalse);
    });

    test('does nothing for blank text', () async {
      await cubit.doIntent(intent: SendIntent('   '));
      expect(store.all, isEmpty);
      expect(cubit.state.effect, isNull);
    });

    test('stops listening first', () async {
      await cubit.doIntent(intent: toggle());
      expect(cubit.state.isListening, isTrue);
      await cubit.doIntent(intent: SendIntent('Hi'));
      expect(speech.stopCalls, 1);
      expect(cubit.state.isListening, isFalse);
      expect(store.all, ['Hi']);
    });
  });

  group('Voice input', () {
    test('listens in the app language and adds words after the text', () async {
      await cubit.doIntent(intent: toggle('I want', 'ar'));
      expect(speech.lastLanguageCode, 'ar');
      expect(cubit.state.speechPhase, HelpSupportSpeechPhase.listening);
      speech.hear('more drivers');
      final effect = cubit.state.effect as SuggestionTextEffect;
      expect(effect.text, 'I want more drivers');
    });

    test('an empty field takes just the words', () async {
      await cubit.doIntent(intent: toggle());
      speech.hear('Hello');
      expect((cubit.state.effect as SuggestionTextEffect).text, 'Hello');
    });

    test('the mic again stops listening', () async {
      await cubit.doIntent(intent: toggle());
      await cubit.doIntent(intent: toggle());
      expect(speech.stopCalls, 1);
      expect(cubit.state.speechPhase, HelpSupportSpeechPhase.idle);
    });

    test('ends when the recogniser stops', () async {
      await cubit.doIntent(intent: toggle());
      speech.finish();
      expect(cubit.state.isListening, isFalse);
    });

    for (final failure in SpeechFailure.values) {
      test('reports $failure when it cannot prepare', () async {
        speech.prepareResult = failure;
        await cubit.doIntent(intent: toggle());
        expect(cubit.state.isListening, isFalse);
        expect((cubit.state.effect as SpeechFailedEffect).failure, failure);
        expect(speech.startCalls, 0);
      });
    }

    test('reports a failure to start', () async {
      speech.startResult = SpeechFailure.unavailable;
      await cubit.doIntent(intent: toggle());
      expect(
        (cubit.state.effect as SpeechFailedEffect).failure,
        SpeechFailure.unavailable,
      );
    });

    test('silence after words is not an error', () async {
      await cubit.doIntent(intent: toggle());
      speech.hear('Hi');
      speech.fail(SpeechFailure.noMatch);
      expect(cubit.state.effect, isNot(isA<SpeechFailedEffect>()));
      expect(cubit.state.isListening, isFalse);
    });

    test('silence with nothing heard says so', () async {
      await cubit.doIntent(intent: toggle());
      speech.fail(SpeechFailure.noMatch);
      expect(
        (cubit.state.effect as SpeechFailedEffect).failure,
        SpeechFailure.noMatch,
      );
    });

    test('closing while listening cancels', () async {
      await cubit.doIntent(intent: toggle());
      await cubit.close();
      expect(speech.cancelCalls, 1);
    });
  });

  test('Settings opens the app settings', () async {
    await cubit.doIntent(intent: OpenSettingsIntent());
    expect(speech.openSettingsCalls, 1);
  });
}
