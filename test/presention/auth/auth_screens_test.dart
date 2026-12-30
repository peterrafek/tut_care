// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_models.dart';
import 'package:tut_care/api/auth/auth_repository.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/api/user/user_repository.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/launch_destination.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/account_unavailable/views/account_unavailable_view.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/auth/terms/views/terms_view.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/presention/auth/your_name/views/your_name_view.dart';
import 'package:tut_care/presention/offline/views/offline_view.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/update_required/views/update_required_view.dart';

import '../../helpers/auth_fixture.dart';
import '../../helpers/fake_http.dart';
import '../../helpers/pump_app.dart';

/// The sign-in services pointed at [handler] instead of the offline default.
Future<AuthFixture> _useServer(
  WidgetTester tester,
  FakeReply Function(RequestOptions) handler,
) async {
  await setUpServices(tester);
  final f = (await tester.runAsync(() => AuthFixture.create(handler)))!;
  getIt
    ..unregister<AuthRepository>()
    ..unregister<ConfigRepository>()
    ..unregister<UserRepository>()
    ..registerSingleton<AuthRepository>(f.auth)
    ..registerSingleton<ConfigRepository>(f.config)
    ..registerSingleton<UserRepository>(f.users);
  return f;
}

/// What a screen reader was told with `sendAnnouncement`.
List<String> _captureAnnouncements(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      if (message is Map && message['type'] == 'announce') {
        announced.add((message['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility, null),
  );
  return announced;
}

/// Lets real async work (fake adapter, preferences) finish, then pumps.
Future<void> _flush(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await settle(tester);
}

FakeReply _config(String? terms) => FakeReply.json(
      200,
      ok({
        'paymentMethods': ['cash'],
        if (terms != null) 'termsVersion': terms,
      }),
    );

Map<String, Object?> _signedIn({String? name}) => ok({
      'accessToken': 'A1',
      'refreshToken': 'R1',
      'user': {
        '_id': 'u1',
        'phone': '+201012345678',
        'role': 'seeker',
        'status': 'active',
        if (name != null) 'name': name,
      },
    });

VerificationArgs _args(DateTime sentAt, {int resendAfter = 60}) =>
    VerificationArgs(
      phone: '+201012345678',
      challenge: OtpChallenge(expiresIn: 300, resendAfter: resendAfter),
      sentAt: sentAt,
      language: 'en',
    );

Finder get _codeField => find.byType(TextField);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Role: "I want to help"', () {
    testWidgets('shows a message and requests nothing', (tester) async {
      final f = await _useServer(tester, (_) => _config('1.0.0'));
      final announced = _captureAnnouncements(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.role);

      await tester.tap(find.text('I want to help'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await settle(tester);

      expect(find.text('Not available in this app yet'), findsOneWidget);
      expect(find.byType(RoleView), findsOneWidget);
      expect(find.byType(PhoneView), findsNothing);
      expect(f.server.requests, isEmpty);
      expect(announced.join(' '), contains('Not available in this app yet'));
    });

    testWidgets('choosing the other card removes the message', (tester) async {
      await _useServer(tester, (_) => _config('1.0.0'));
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.role);
      await tester.tap(find.text('I want to help'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await settle(tester);
      await tester.tap(find.text('I need assistance'));
      await settle(tester);
      expect(find.text('Not available in this app yet'), findsNothing);
    });

    testWidgets('"I need assistance" still goes to Phone number', (
      tester,
    ) async {
      await _useServer(tester, (_) => _config('1.0.0'));
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.role);
      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(find.byType(PhoneView), findsOneWidget);
    });
  });

  group('Phone number', () {
    testWidgets('an invalid number shows an error and sends nothing', (
      tester,
    ) async {
      final f = await _useServer(tester, (_) => _config('1.0.0'));
      final announced = _captureAnnouncements(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      await tester.enterText(find.byType(TextField), '0101');
      await tester.tap(find.text('Send code'));
      await _flush(tester);
      expect(
          find.textContaining('Enter a valid mobile number'), findsOneWidget);
      expect(announced.join(' '), contains('Enter a valid mobile number'));
      expect(f.server.requests, isEmpty);
    });

    testWidgets('offline: an error banner, the button works again', (
      tester,
    ) async {
      final f = await _useServer(
        tester,
        (o) => o.path == '/config'
            ? _config('1.0.0')
            : FakeReply.fail(connectionError()),
      );
      final announced = _captureAnnouncements(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      await tester.enterText(find.byType(TextField), '01012345678');
      await tester.tap(find.text('Send code'));
      await _flush(tester);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(announced.join(' '), contains('No internet connection'));
      expect(f.requests('/auth/otp/request'), hasLength(1));
      // Not stuck loading: it can be pressed again.
      await tester.tap(find.text('Send code'));
      await _flush(tester);
      expect(f.requests('/auth/otp/request'), hasLength(2));
    });

    testWidgets('the code is sent, announced, and the code screen opens', (
      tester,
    ) async {
      final f = await _useServer(
        tester,
        (o) => o.path == '/config'
            ? _config('1.0.0')
            : FakeReply.json(200, ok({'expiresIn': 300, 'resendAfter': 60})),
      );
      final announced = _captureAnnouncements(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      await tester.enterText(find.byType(TextField), '٠١٠١٢٣٤٥٦٧٨');
      await tester.tap(find.text('Send code'));
      await _flush(tester);
      expect(find.byType(VerificationCodeView), findsOneWidget);
      expect(find.textContaining('+20 10•• ••• 678'), findsOneWidget);
      expect(announced.join(' '), contains('Code sent to +20 10•• ••• 678'));
      expect(
        f.requests('/auth/otp/request').single.data['phone'],
        '+201012345678',
      );
    });

    testWidgets('the terms can be read before the code is sent',
        (tester) async {
      final f = await _useServer(
        tester,
        (o) => o.path == '/config/terms'
            ? FakeReply.json(
                200,
                ok({'termsVersion': '1.0.0', 'content': 'Our terms text.'}),
              )
            : _config('1.0.0'),
      );
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      expect(
        find.text('By continuing you accept the terms and conditions.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Read the terms'));
      await _flush(tester);
      expect(find.byType(TermsView), findsOneWidget);
      expect(find.text('Our terms text.'), findsOneWidget);
      expect(
          f.requests('/config/terms').single.queryParameters, {'lang': 'en'});
      expect(f.requests('/auth/otp/request'), isEmpty);
    });

    testWidgets('the terms are asked for in Arabic when the app is Arabic', (
      tester,
    ) async {
      final f = await _useServer(
        tester,
        (_) => FakeReply.json(200, ok({'content': 'الشروط'})),
      );
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: const Locale('ar'),
        initialRoute: RouteNames.terms,
      );
      await _flush(tester);
      expect(find.text('الشروط'), findsOneWidget);
      expect(
          f.requests('/config/terms').single.queryParameters, {'lang': 'ar'});
    });

    testWidgets('terms failing shows an error and Try again loads them', (
      tester,
    ) async {
      var up = false;
      await _useServer(
        tester,
        (_) => up
            ? FakeReply.json(200, ok({'content': 'Loaded now.'}))
            : FakeReply.fail(connectionError()),
      );
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.terms);
      await _flush(tester);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      up = true;
      await tester.tap(find.text('Try again'));
      await _flush(tester);
      expect(find.text('Loaded now.'), findsOneWidget);
    });

    testWidgets('empty terms say so', (tester) async {
      await _useServer(
        tester,
        (_) => FakeReply.json(200, ok({'termsVersion': '1.0.0'})),
      );
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.terms);
      await _flush(tester);
      expect(find.text('The terms aren’t available right now.'), findsWidgets);
    });
  });

  group('Verification code', () {
    late DateTime now;

    Future<AuthFixture> open(
      WidgetTester tester,
      FakeReply Function(RequestOptions) handler, {
      int resendAfter = 60,
    }) async {
      final f = await _useServer(tester, handler);
      now = DateTime(2026, 1, 1, 12);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        home: VerificationCodeView(
          args: _args(now, resendAfter: resendAfter),
          now: () => now,
        ),
      );
      return f;
    }

    testWidgets('Resend is counted down from the clock, not from ticks', (
      tester,
    ) async {
      await open(tester, (_) => _config('1.0.0'));
      expect(find.text('Resend code in 1:00'), findsOneWidget);
      // The app was away for 45 s: the clock moved, no tick was seen.
      now = now.add(const Duration(seconds: 45));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Resend code in 0:15'), findsOneWidget);
      now = now.add(const Duration(seconds: 16));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Resend code'), findsOneWidget);
    });

    testWidgets('the countdown is not announced, and has a steady label', (
      tester,
    ) async {
      final announced = _captureAnnouncements(tester);
      await open(tester, (_) => _config('1.0.0'));
      final handle = tester.ensureSemantics();
      for (var i = 0; i < 5; i++) {
        now = now.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      expect(announced, isEmpty);
      expect(
        find.bySemanticsLabel('Resend code, not available yet'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a wrong or expired code gets one message, announced', (
      tester,
    ) async {
      final announced = _captureAnnouncements(tester);
      final f = await open(
        tester,
        (_) => FakeReply.json(401, err('INVALID_OTP', 'x')),
      );
      await tester.enterText(_codeField, '123456');
      await tester.tap(find.text('Verify'));
      await _flush(tester);
      const message =
          'That code is wrong or has expired. Check it, or ask for a new code.';
      expect(find.text(message), findsOneWidget);
      expect(announced, contains(message));
      expect(f.requests('/auth/otp/verify'), hasLength(1));
    });

    testWidgets('messages for 409, 403, 429 and offline', (tester) async {
      final cases = <FakeReply, String>{
        FakeReply.json(409, err('ROLE_CONFLICT', 'x')):
            'This number is already registered for another type of account. '
                'Use a different number.',
        FakeReply.json(403, err('FORBIDDEN', 'x')):
            'This account is suspended. Contact support.',
        FakeReply.json(
          429,
          err('RATE_LIMITED', 'x'),
          headers: {'retry-after': '30'},
        ): 'Too many tries. Try again in 0:30.',
        FakeReply.fail(connectionError()):
            'No internet connection. Check Wi-Fi or mobile data and try again.',
      };
      for (final entry in cases.entries) {
        await open(tester, (_) => entry.key);
        await tester.enterText(_codeField, '123456');
        await tester.tap(find.text('Verify'));
        await _flush(tester);
        expect(find.text(entry.value), findsOneWidget, reason: entry.value);
      }
    });

    testWidgets('Arabic digits and a pasted code are sent as 0-9, once', (
      tester,
    ) async {
      final f = await open(
        tester,
        (_) => FakeReply.json(
          401,
          err('INVALID_OTP', 'x'),
          delay: const Duration(milliseconds: 50),
        ),
      );
      await tester.enterText(_codeField, '١٢٣ ٤٥٦');
      await tester.pump();
      await tester.tap(find.text('Verify'));
      await tester.pump();
      // A second tap while the first is running does nothing.
      await tester.tap(find.byType(TcButton).last, warnIfMissed: false);
      await _flush(tester);
      final requests = f.requests('/auth/otp/verify');
      expect(requests, hasLength(1));
      expect((requests.single.data as Map)['code'], '123456');
    });

    testWidgets('a short code asks for 6 digits and sends nothing', (
      tester,
    ) async {
      final f = await open(tester, (_) => _config('1.0.0'));
      await tester.enterText(_codeField, '12');
      await tester.tap(find.text('Verify'));
      await _flush(tester);
      expect(find.text('Enter the 6-digit code.'), findsOneWidget);
      expect(f.requests('/auth/otp/verify'), isEmpty);
    });

    testWidgets('after a 429 the Verify button waits', (tester) async {
      final f = await open(
        tester,
        (_) => FakeReply.json(
          429,
          err('RATE_LIMITED', 'x'),
          headers: {'retry-after': '30'},
        ),
      );
      await tester.enterText(_codeField, '123456');
      await tester.tap(find.text('Verify'));
      await _flush(tester);
      final button = tester.widget<TcButton>(
        find.ancestor(of: find.text('Verify'), matching: find.byType(TcButton)),
      );
      expect(button.onPressed, isNull);
      expect(f.requests('/auth/otp/verify'), hasLength(1));
    });

    testWidgets('an expired code is said so', (tester) async {
      final announced = _captureAnnouncements(tester);
      await open(tester, (_) => _config('1.0.0'));
      now = now.add(const Duration(seconds: 301));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('This code has expired. Ask for a new one.'),
          findsOneWidget);
      expect(announced, contains('This code has expired. Ask for a new one.'));
    });

    testWidgets('Resend sends a new code, clears the field and says so', (
      tester,
    ) async {
      final announced = _captureAnnouncements(tester);
      final f = await open(
        tester,
        (o) => o.path == '/config'
            ? _config('1.0.0')
            : FakeReply.json(200, ok({'expiresIn': 300, 'resendAfter': 60})),
        resendAfter: 0,
      );
      await tester.enterText(_codeField, '123');
      await tester.tap(find.text('Resend code'));
      await _flush(tester);
      expect(f.requests('/auth/otp/request'), hasLength(1));
      expect(announced.join(' '), contains('Code sent to +20 10•• ••• 678'));
      expect(tester.widget<TextField>(_codeField).controller!.text, isEmpty);
    });

    testWidgets('a new client is taken to Your name', (tester) async {
      await open(tester, (_) => FakeReply.json(200, _signedIn()));
      await tester.enterText(_codeField, '123456');
      await tester.tap(find.text('Verify'));
      await _flush(tester);
      expect(find.byType(YourNameView), findsOneWidget);
    });
  });

  group('Your name', () {
    testWidgets('a failed save shows an error and stays', (tester) async {
      final announced = _captureAnnouncements(tester);
      await _useServer(tester, (_) => FakeReply.fail(connectionError()));
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.yourName);
      await tester.enterText(find.byType(TextField), 'Sara');
      await tester.tap(find.text('Go to Home'));
      await _flush(tester);
      expect(find.byType(YourNameView), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(announced.join(' '), contains('No internet connection'));
    });

    testWidgets('a saved name opens Home', (tester) async {
      final f = await _useServer(tester, (_) => FakeReply.json(200, ok({})));
      await f.session.saveTokens(accessToken: 'A', refreshToken: 'R');
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.yourName);
      await tester.enterText(find.byType(TextField), 'Sara');
      await tester.tap(find.text('Go to Home'));
      await _flush(tester);
      await _flush(tester);
      expect(find.byType(YourNameView), findsNothing);
      expect(f.requests('/users/me').single.data, {'name': 'Sara'});
    });
  });

  group('Update required', () {
    testWidgets('no store address: the message, no dead button', (
      tester,
    ) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, home: const UpdateRequiredView());
      expect(find.text('Update required'), findsOneWidget);
      expect(find.byType(TcButton), findsNothing);
    });

    testWidgets('with an address: an Update button opens it', (tester) async {
      Uri? opened;
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        home: UpdateRequiredView(
          storeUrl: Uri.parse('https://store.example/app'),
          open: (url) async => opened = url,
        ),
      );
      await tester.tap(find.text('Update'));
      await tester.pump();
      expect(opened, Uri.parse('https://store.example/app'));
    });

    testWidgets('there is no way past it: Back is blocked', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, home: const UpdateRequiredView());
      final popScope = tester.widget<PopScope>(find.byType(PopScope).first);
      expect(popScope.canPop, isFalse);
    });

    testWidgets('Arabic', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: const Locale('ar'),
        home: const UpdateRequiredView(),
      );
      expect(find.text('التحديث مطلوب'), findsOneWidget);
    });
  });

  group('Offline: Try again', () {
    testWidgets('shows loading, announces, and stays when still offline', (
      tester,
    ) async {
      final announced = _captureAnnouncements(tester);
      await setUpServices(tester);
      var calls = 0;
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        home: OfflineView(
          retry: () async {
            calls++;
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return LaunchDestination.offline;
          },
        ),
      );
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(
        tester.widget<TcButton>(find.byType(TcButton)).loading,
        isTrue,
      );
      expect(announced, contains('Checking your connection…'));
      // A second press while it runs does nothing.
      await tester.tap(find.byType(TcButton), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, 1);
      expect(
        tester.widget<TcButton>(find.byType(TcButton)).loading,
        isFalse,
      );
      expect(announced, contains('Still offline. Try again in a moment.'));
      expect(find.byType(OfflineView), findsOneWidget);
    });

    testWidgets('goes on when the check succeeds', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        home: OfflineView(retry: () async => LaunchDestination.home),
      );
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.byType(OfflineView), findsNothing);
    });
  });

  group('Account unavailable', () {
    Future<void> open(
      WidgetTester tester,
      AccountUnavailableArgs args, {
      Locale locale = const Locale('en'),
    }) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: locale,
        home: AccountUnavailableView(session: getIt(), args: args),
      );
    }

    testWidgets('suspended, with the reason from the server', (tester) async {
      await open(
        tester,
        const AccountUnavailableArgs(
          issue: AccountIssue.suspended,
          reason: 'Repeated no-shows',
        ),
      );
      expect(find.text('This account is suspended'), findsOneWidget);
      expect(find.textContaining('Reason: Repeated no-shows'), findsOneWidget);
    });

    testWidgets('suspended without a reason shows no reason line', (
      tester,
    ) async {
      await open(
        tester,
        const AccountUnavailableArgs(issue: AccountIssue.suspended),
      );
      expect(find.textContaining('Reason:'), findsNothing);
    });

    testWidgets('unsupported role has its own copy', (tester) async {
      await open(
        tester,
        const AccountUnavailableArgs(issue: AccountIssue.unsupportedRole),
      );
      expect(
          find.text('This account type isn’t supported yet'), findsOneWidget);
    });

    testWidgets('unknown cause is generic', (tester) async {
      await open(tester, const AccountUnavailableArgs());
      expect(find.text('This account can’t be used here'), findsOneWidget);
    });

    testWidgets('Arabic suspended', (tester) async {
      await open(
        tester,
        const AccountUnavailableArgs(
          issue: AccountIssue.suspended,
          reason: 'سبب',
        ),
        locale: const Locale('ar'),
      );
      expect(find.text('هذا الحساب موقوف'), findsOneWidget);
      expect(find.textContaining('السبب: سبب'), findsOneWidget);
    });
  });
}
