import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/ai_settings_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';

Future<AiSettingsStore> _store([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  return AiSettingsStore(
    SharedPreferencesHelper(await SharedPreferences.getInstance()),
  );
}

void main() {
  test('the design\'s choices are the defaults', () async {
    final store = await _store();
    expect(store.assistant, AiAssistant.adel);
    expect(store.speed, 1);
    expect(store.speedLabel, '1.0×');
    expect(store.detailedAnswers, isTrue);
    expect(store.readAloud, isTrue);
  });

  test('assistants are in the design order, with their gender', () {
    expect(AiAssistant.values.map((a) => a.name), [
      'adel',
      'sherif',
      'hanan',
      'mona',
    ]);
    expect(AiAssistant.values.map((a) => a.female), [false, false, true, true]);
  });

  test('every choice is saved, tells listeners and survives', () async {
    final store = await _store();
    var notified = 0;
    store.addListener(() => notified++);
    await store.setAssistant(AiAssistant.mona);
    await store.setSpeed(1.5);
    await store.setDetailedAnswers(false);
    await store.setReadAloud(false);
    expect(notified, 4);

    final again = AiSettingsStore(
      SharedPreferencesHelper(await SharedPreferences.getInstance()),
    );
    expect(again.assistant, AiAssistant.mona);
    expect(again.speed, 1.5);
    expect(again.detailedAnswers, isFalse);
    expect(again.readAloud, isFalse);
  });

  test('speed stays within 0.5× to 2.0× in steps of 0.1', () async {
    final store = await _store();
    await store.setSpeed(0.1);
    expect(store.speed, 0.5);
    await store.setSpeed(9);
    expect(store.speed, 2);
    await store.setSpeed(1.2000000000000002);
    expect(store.speed, 1.2);
    expect(store.speedLabel, '1.2×');
  });

  test('an unknown saved assistant falls back to the first', () async {
    final store = await _store({'aiAssistant': 'nour'});
    expect(store.assistant, AiAssistant.adel);
  });
}
