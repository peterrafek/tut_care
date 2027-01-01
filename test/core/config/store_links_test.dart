import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/config/store_links.dart';

void main() {
  test('no store page while the app has the example ID, or none', () {
    for (final id in ['com.example.tut_care', '', null]) {
      expect(StoreLinks.forApp(platform: 'android', appId: id), isNull);
    }
  });

  test('the Play page follows from the final app ID', () {
    expect(
      StoreLinks.forApp(platform: 'android', appId: 'org.sample.app'),
      Uri.parse('https://play.google.com/store/apps/details?id=org.sample.app'),
    );
  });

  test('an iPhone needs the App Store address, not the app ID', () {
    expect(StoreLinks.forApp(platform: 'ios', appId: 'org.sample.app'), isNull);
  });
}
