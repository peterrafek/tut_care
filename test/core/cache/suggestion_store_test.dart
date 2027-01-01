import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/cache/suggestion_store.dart';
import 'package:tut_care/core/constans/const_key.dart';

Future<(SuggestionStore, SharedPreferences)> _fresh() async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  return (SuggestionStore(SharedPreferencesHelper(preferences)), preferences);
}

void main() {
  test('starts empty', () async {
    final (store, _) = await _fresh();
    expect(store.all, isEmpty);
  });

  test('keeps suggestions in order, trimmed, under their key', () async {
    final (store, preferences) = await _fresh();
    await store.add('  First  ');
    await store.add('Second');
    expect(store.all, ['First', 'Second']);
    expect(preferences.getStringList(ConstKeys.helpSuggestions), [
      'First',
      'Second',
    ]);
  });

  test('ignores blank text', () async {
    final (store, _) = await _fresh();
    await store.add('');
    await store.add('  \n ');
    expect(store.all, isEmpty);
  });

  test('a new store over the same data still has them', () async {
    final (store, preferences) = await _fresh();
    await store.add('Kept');
    expect(SuggestionStore(SharedPreferencesHelper(preferences)).all, [
      'Kept',
    ]);
  });
}
