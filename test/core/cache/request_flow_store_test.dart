import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/request_flow_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/const_key.dart';

RequestFlowStore _storeOn(SharedPreferences preferences) =>
    RequestFlowStore(SharedPreferencesHelper(preferences));

void main() {
  test('the first request is the default', () async {
    SharedPreferences.setMockInitialValues({});
    final store = _storeOn(await SharedPreferences.getInstance());

    expect(store.isFirstRequest, isTrue);
  });

  test('marking a request sent is saved under the first-request key', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = _storeOn(preferences);

    await store.markRequestSent();

    expect(store.isFirstRequest, isFalse);
    expect(preferences.getBool(ConstKeys.firstRequestSent), isTrue);
  });

  test('a new store over the same saved data still knows', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await _storeOn(preferences).markRequestSent();

    // What a restarted app builds: a fresh store over the saved data.
    expect(_storeOn(preferences).isFirstRequest, isFalse);
  });

  test('data saved by an earlier run is read back', () async {
    SharedPreferences.setMockInitialValues({ConstKeys.firstRequestSent: true});
    final store = _storeOn(await SharedPreferences.getInstance());

    expect(store.isFirstRequest, isFalse);
  });
}
