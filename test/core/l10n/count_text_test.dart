import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/l10n/count_text.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  Future<String> say(
    WidgetTester tester,
    Locale locale,
    CountUnit unit,
    int n,
  ) async {
    late String text;
    await pumpApp(
      tester,
      locale: locale,
      home: Builder(
        builder: (context) {
          text = countText(context, unit, n);
          return const SizedBox();
        },
      ),
    );
    await settle(tester);
    return text;
  }

  testWidgets('Arabic images: 1, 2, 3, 10, 11, 0', (tester) async {
    const ar = Locale('ar');
    expect(await say(tester, ar, CountUnit.image, 1), 'صورة واحدة');
    expect(await say(tester, ar, CountUnit.image, 2), 'صورتين');
    expect(await say(tester, ar, CountUnit.image, 3), '٣ صور');
    expect(await say(tester, ar, CountUnit.image, 10), '١٠ صور');
    expect(await say(tester, ar, CountUnit.image, 11), '١١ صورة');
    expect(await say(tester, ar, CountUnit.image, 0), '٠ صورة');
  });

  testWidgets('Arabic minutes, voice commands and days', (tester) async {
    const ar = Locale('ar');
    expect(await say(tester, ar, CountUnit.minute, 1), 'دقيقة واحدة');
    expect(await say(tester, ar, CountUnit.minute, 2), 'دقيقتين');
    expect(await say(tester, ar, CountUnit.minute, 15), '١٥ دقيقة');
    expect(await say(tester, ar, CountUnit.voiceCommand, 2), 'أمرين صوتيين');
    expect(await say(tester, ar, CountUnit.voiceCommand, 8), '٨ أوامر صوتية');
    expect(await say(tester, ar, CountUnit.day, 2), 'يومين');
    expect(await say(tester, ar, CountUnit.day, 3), '٣ أيام');
  });

  testWidgets('English uses one and many', (tester) async {
    const en = Locale('en');
    expect(await say(tester, en, CountUnit.image, 1), '1 image');
    expect(await say(tester, en, CountUnit.image, 2), '2 images');
    expect(await say(tester, en, CountUnit.minute, 15), '15 minutes');
    expect(await say(tester, en, CountUnit.day, 1), '1 day');
  });
}
