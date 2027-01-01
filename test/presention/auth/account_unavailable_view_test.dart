import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  const copy = {
    'en': ['This account can’t be used here', 'Back to start'],
    'ar': ['لا يمكن استخدام هذا الحساب هنا', 'العودة إلى البداية'],
  };

  for (final code in copy.keys) {
    testWidgets('$code: shows the message and the action', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: Locale(code),
        initialRoute: RouteNames.accountUnavailable,
      );
      expect(find.text(copy[code]![0]), findsOneWidget);
      expect(find.text(copy[code]![1]), findsOneWidget);
      expect(find.byType(TcStatusMessage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the action signs out on this device', (tester) async {
    await setUpServices(tester);
    final session = getIt<SessionStore>();
    await tester.runAsync(
      () => session.saveTokens(accessToken: 'A', refreshToken: 'R'),
    );
    var ended = 0;
    final sub = session.onSessionEnded.listen((_) => ended++);
    addTearDown(sub.cancel);
    setScreenSize(tester, const Size(390, 844));
    await pumpApp(tester, initialRoute: RouteNames.accountUnavailable);

    await tester.tap(find.text('Back to start'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(ended, 1);
    expect(await tester.runAsync(() => session.hasSession), isFalse);
  });
}
