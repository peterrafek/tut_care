import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/api/user/account_repository.dart';
import 'package:tut_care/api/user/debug_account_deletion.dart';
import 'package:tut_care/core/accessibility/tc_ui_scale.dart';
import 'package:tut_care/core/billing/subscription_page.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/terms/views/terms_consent.dart';
import 'package:tut_care/presention/onboarding/welcome/views/welcome_view.dart';
import 'package:tut_care/presention/profile/delete_account/views/account_circle.dart';
import 'package:tut_care/presention/profile/delete_account/views/account_deleted_view.dart';
import 'package:tut_care/presention/profile/delete_account/views/delete_account_view.dart';
import 'package:tut_care/presention/profile/delete_account/views/subscription_note.dart';
import 'package:tut_care/presention/profile/delete_account/views_model/delete_account_cubit.dart';
import 'package:tut_care/presention/profile/privacy/views/privacy_view.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/global_fixture.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';
import '../../helpers/whole_words.dart';

class _FakeLauncher extends UrlLauncherPlatform {
  final List<String> opened = [];
  bool hasApp = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    expect(options.mode, PreferredLaunchMode.externalApplication);
    opened.add(url);
    return hasApp;
  }
}

const _en = Locale('en');
const _ar = Locale('ar');

/// The design's texts on "Delete account", without the subscription card.
final _copy = {
  _en: [
    'Delete account',
    'Delete your account?',
    'What happens',
    'Your profile, photos, documents and voice recordings are deleted.',
    "You won't be able to sign in to this account again.",
    'Some data may be kept for the periods in our Privacy Policy.',
    "I understand this can't be undone",
    'Delete my account',
    'Keep my account',
  ],
  _ar: [
    'حذف الحساب',
    'تحذف حسابك؟',
    'إيه اللي هيحصل',
    'هيتحذف ملفك وصورك ومستنداتك وتسجيلاتك الصوتية.',
    'مش هتقدر تدخل على الحساب ده تاني.',
    'ممكن نحتفظ ببعض البيانات للمدة المذكورة في سياسة الخصوصية.',
    'أفهم إن مفيش رجوع بعد كده',
    'احذف حسابي',
    'خلّي حسابي',
  ],
};

final _subscription = {
  _en: "Deleting your account doesn't cancel your subscription. Cancel it in "
      'Google Play first. Open Google Play',
  _ar: 'حذف الحساب مش بيلغي اشتراكك. الغيه من Google Play الأول. '
      'افتح Google Play',
};

final _deletedCopy = {
  _en: [
    'Your account is deleted',
    "You're signed out on this phone. You can create a new account at any "
        'time.',
    'Done',
  ],
  _ar: [
    'حسابك اتحذف',
    'خرجت من الحساب على الموبايل ده. تقدر تعمل حساب جديد في أي وقت.',
    'تمام',
  ],
};

final _privacy = find.byType(PrivacyView);
final _delete = find.byType(DeleteAccountView);
final _deleted = find.byType(AccountDeletedView);
final _welcome = find.byType(WelcomeView);
final _checkbox = find.byType(TermsConsentRow);
final _note = find.byType(SubscriptionNote);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TcButton));

TcButton _confirm(WidgetTester tester) =>
    tester.widget<TcButton>(find.byType(TcButton).first);

bool _checked(WidgetTester tester) =>
    tester.widget<TermsConsentRow>(_checkbox).checked;

Future<TestHarness> _open(
  WidgetTester tester, {
  String route = RouteNames.deleteAccount,
  Locale locale = _en,
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  double scale = 1,
  double? uiScale,
  PlanId? plan,
  bool statusKnown = true,
}) async {
  final services = await setUpServices(tester);
  if (plan != null) await registerRepository(tester, plan: plan);
  if (!statusKnown) {
    getIt.unregister<SubscriptionRepository>();
    getIt.registerSingleton<SubscriptionRepository>(
      SubscriptionRepository(
        FakeBillingService(),
        FakeSubscriptionBackend(),
        useLocal: false,
      ),
    );
  }
  await getIt<SessionStore>().saveTokens(accessToken: 'A', refreshToken: 'R');
  await services.profile.save(name: 'Mona', phone: '+20100', area: 'Giza');
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  // Welcome reads the app's GlobalCubit.
  final cubit = GlobalFixture(SharedPreferencesHelper(prefs)).cubit;
  addTearDown(cubit.close);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    initialRoute: route,
    wrap: (child) => BlocProvider<GlobalCubit>.value(
      value: cubit,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: scale == 1 ? const EdgeInsets.only(top: 47) : null,
          ),
          child: TcUiScale(factor: uiScale ?? scale, child: child),
        ),
      ),
    ),
  );
  return services;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

/// What was sent to the screen reader: ('announce', text) or ('focus', node).
List<(String, Object)> _captureAccessibility(WidgetTester tester) {
  final sent = <(String, Object)>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  void handle(Future<Object?> Function(Object?)? handler) =>
      messenger.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        handler,
      );
  handle((message) async {
    switch (message) {
      case {'type': 'announce', 'data': {'message': final String text}}:
        sent.add(('announce', text));
      case {'type': 'focus', 'nodeId': final int node}:
        sent.add(('focus', node));
    }
    return null;
  });
  addTearDown(() => handle(null));
  return sent;
}

/// Opens "Delete account" from Privacy & permissions, as the user does.
Future<TestHarness> _fromPrivacy(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  final services = await _open(tester, route: RouteNames.privacy, size: size);
  await _tap(tester, find.text('Delete account'));
  expect(_delete, findsOneWidget);
  return services;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
    PackageInfo.setMockInitialValues(
      appName: 'Tut Care',
      packageName: 'com.example.tut_care',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  for (final locale in [_en, _ar]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('Delete account: texts and colours', (tester) async {
          await _open(
            tester,
            locale: locale,
            mode: mode,
            plan: PlanId.plus,
          );
          for (final text in _copy[locale]!) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.text(_subscription[locale]!), findsOneWidget);
          final colors = tester.element(_checkbox).tcColors;
          final circle = tester.widget<AccountCircle>(
            find.byType(AccountCircle),
          );
          expect(circle.color, colors.textDanger);
          expect(circle.background, colors.bgDangerSubtle);
          expect(
            Directionality.of(tester.element(_checkbox)),
            locale == _ar ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          // The checkbox is at the start of the row.
          final label = tester.getRect(find.text(_copy[locale]![6]));
          expect(locale == _en ? label.left : 390 - label.right, 24 + 28 + 12);
          expect(tester.takeException(), isNull);
        });

        testWidgets('Account deleted: texts and colours', (tester) async {
          await _open(
            tester,
            route: RouteNames.accountDeleted,
            locale: locale,
            mode: mode,
          );
          for (final text in _deletedCopy[locale]!) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.byType(TcAppBar), findsNothing);
          final colors = tester.element(find.byType(AccountCircle)).tcColors;
          final circle = tester.widget<AccountCircle>(
            find.byType(AccountCircle),
          );
          expect(circle.color, colors.textSuccess);
          expect(circle.ring, isTrue);
          expect(tester.takeException(), isNull);
        });
      });
    }
  }

  testWidgets('sizes and places of the design', (tester) async {
    await _open(tester, plan: PlanId.plus);
    final circle = find.descendant(
      of: find.byType(AccountCircle),
      matching: find.byType(Container),
    );
    expect(tester.getRect(circle), const Rect.fromLTWH(155, 123, 80, 80));
    expect(
      tester.getRect(_button('Delete my account')),
      const Rect.fromLTRB(24, 692, 366, 748),
    );
    expect(
      tester.getRect(_button('Keep my account')),
      const Rect.fromLTRB(24, 760, 366, 816),
    );
    // Everything is above the buttons without scrolling.
    expect(tester.getRect(_note).bottom, lessThan(616));
  });

  group('leaving', () {
    final ways = <String, Future<void> Function(WidgetTester)>{
      'the back arrow': (t) => t.tap(find.byType(IconButton).first),
      "the phone's Back": (t) => t.binding.handlePopRoute(),
      'Keep my account': (t) => t.tap(find.text('Keep my account')),
    };
    for (final MapEntry(key: name, value: leave) in ways.entries) {
      testWidgets('$name returns to the same place', (tester) async {
        final services = await _open(
          tester,
          route: RouteNames.privacy,
          size: const Size(390, 480),
        );
        double offset() => tester
            .state<ScrollableState>(
              find.descendant(
                of: _privacy,
                matching: find.byType(Scrollable),
              ),
            )
            .position
            .pixels;
        await tester.drag(
          find.descendant(
            of: _privacy,
            matching: find.byType(SingleChildScrollView),
          ),
          const Offset(0, -60),
        );
        await settle(tester);
        final before = offset();
        expect(before, greaterThan(0));

        await _tap(tester, find.text('Delete account'));
        expect(_delete, findsOneWidget);
        await leave(tester);
        await settle(tester);

        expect(_delete, findsNothing);
        expect(_privacy, findsOneWidget);
        expect(offset(), before);
        expect(services.deletion.calls, 0);
        expect(await getIt<SessionStore>().hasSession, isTrue);
      });
    }
  });

  group('the checkbox', () {
    testWidgets('starts unchecked and enables the button', (tester) async {
      final services = await _open(tester);
      expect(_checked(tester), isFalse);
      expect(_confirm(tester).onPressed, isNull);
      await _tap(tester, _button('Delete my account'));
      expect(services.deletion.calls, 0);

      await _tap(tester, _checkbox);
      expect(_checked(tester), isTrue);
      expect(_confirm(tester).onPressed, isNotNull);

      await _tap(tester, _checkbox);
      expect(_checked(tester), isFalse);
      expect(_confirm(tester).onPressed, isNull);
    });

    testWidgets('is unchecked again the next time', (tester) async {
      await _fromPrivacy(tester);
      await _tap(tester, _checkbox);
      await _tap(tester, find.text('Keep my account'));
      await _tap(tester, find.text('Delete account'));
      expect(_checked(tester), isFalse);
    });
  });

  group('deleting', () {
    testWidgets('waits for the backend and blocks everything', (tester) async {
      final services = await _fromPrivacy(tester);
      final gate = services.deletion.gate = Completer<void>();
      await _tap(tester, _checkbox);
      await tester.tap(_button('Delete my account'));
      await tester.tap(_button('Delete my account'));
      await settle(tester);

      expect(_confirm(tester).loading, isTrue);
      // The spinner has replaced the label.
      await tester.tap(find.byType(TcButton).first);
      await tester.tap(_checkbox);
      await tester.tap(_button('Keep my account'));
      await tester.tap(find.byType(IconButton).first);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(_delete, findsOneWidget);
      expect(_deleted, findsNothing);
      expect(_checked(tester), isTrue);
      expect(services.deletion.calls, 1);
      // Still signed in: nothing is confirmed yet.
      expect(await getIt<SessionStore>().hasSession, isTrue);
      expect(services.profile.name, 'Mona');

      gate.complete();
      await settle(tester);
      expect(_deleted, findsOneWidget);
      expect(services.deletion.calls, 1);
    });

    testWidgets('signs out, and only Welcome is left', (tester) async {
      for (final back in [false, true]) {
        final services = await _fromPrivacy(tester);
        await _tap(tester, _checkbox);
        await _tap(tester, _button('Delete my account'));
        expect(_deleted, findsOneWidget);
        expect(
            find.byType(DeleteAccountView, skipOffstage: false), findsNothing);
        expect(find.byType(PrivacyView, skipOffstage: false), findsNothing);
        expect(await getIt<SessionStore>().hasSession, isFalse);
        expect(services.profile.name, isNull);

        if (back) {
          await tester.binding.handlePopRoute();
          await settle(tester);
        } else {
          await _tap(tester, find.text('Done'));
        }
        expect(_welcome, findsOneWidget);
        expect(
          Navigator.of(tester.element(_welcome)).canPop(),
          isFalse,
        );
      }
    });

    const noNetwork =
        'No internet connection. Check Wi-Fi or mobile data and try again.';
    const server = 'Something went wrong on our side. Try again in a moment.';
    for (final (kind, message) in [
      (ApiErrorKind.network, noNetwork),
      (ApiErrorKind.timeout, 'The server took too long to answer. Try again.'),
      (ApiErrorKind.rateLimited, 'Too many tries. Try again later.'),
      (ApiErrorKind.server, server),
      (ApiErrorKind.notConfigured, server),
      // Their sign-in messages would make no sense here.
      (ApiErrorKind.conflict, server),
      (ApiErrorKind.forbidden, server),
      (ApiErrorKind.validation, server),
    ]) {
      testWidgets('${kind.name}: stays, explains, and can try again', (
        tester,
      ) async {
        final services = await _open(tester, plan: PlanId.plus);
        services.deletion.failure = kind;
        await _tap(tester, _checkbox);
        await _tap(tester, _button('Delete my account'));

        expect(_delete, findsOneWidget);
        expect(find.text('Something went wrong'), findsOneWidget);
        expect(
          find.text(message.replaceAll('Wi-', 'Wi-\u2060')),
          findsOneWidget,
        );
        // Scrolled into view, above the buttons.
        expect(
          tester.getRect(find.byType(TcBanner)).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byType(TcStickyActions)).top - 12,
          ),
        );
        expect(_checked(tester), isTrue);
        expect(_confirm(tester).loading, isFalse);
        expect(await getIt<SessionStore>().hasSession, isTrue);
        expect(services.profile.name, 'Mona');

        services.deletion.failure = null;
        await _tap(tester, _button('Delete my account'));
        expect(services.deletion.calls, 2);
        expect(_deleted, findsOneWidget);
      });
    }
  });

  testWidgets('a release build never says that the account is deleted', (
    tester,
  ) async {
    DebugAccountDeletion.simulateRelease = true;
    addTearDown(() => DebugAccountDeletion.simulateRelease = false);
    final services = await _open(tester, route: RouteNames.privacy);
    getIt.unregister<DeleteAccountCubit>();
    getIt.registerFactory<DeleteAccountCubit>(
      () => DeleteAccountCubit(
        AccountRepository(
          accountDeletionForThisBuild(),
          getIt<SessionStore>(),
          getIt<LocalUserData>(),
          getIt<SubscriptionRepository>(),
          CachedFiles(folders: () async => const []),
        ),
        getIt<SubscriptionRepository>(),
      ),
    );
    await _tap(tester, find.text('Delete account'));
    await _tap(tester, _checkbox);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, _button('Delete my account'));
      // Longer than the pretend answer takes.
      await tester.pump(const Duration(seconds: 2));
      expect(_deleted, findsNothing);
      expect(_delete, findsOneWidget);
      expect(find.byType(TcBanner), findsOneWidget);
    }
    expect(await getIt<SessionStore>().hasSession, isTrue);
    expect(services.profile.name, 'Mona');
  });

  group('the subscription card', () {
    late _FakeLauncher launcher;
    setUp(() {
      final original = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher = _FakeLauncher();
      addTearDown(() => UrlLauncherPlatform.instance = original);
    });

    testWidgets('is hidden without a subscription', (tester) async {
      await _open(tester);
      expect(_note, findsNothing);
    });

    testWidgets('shows for a subscriber', (tester) async {
      await _open(tester, plan: PlanId.basic);
      expect(_note, findsOneWidget);
    });

    testWidgets("shows when it can't be checked", (tester) async {
      await _open(tester, statusKnown: false);
      expect(_note, findsOneWidget);
    });

    testWidgets('opens Google Play', (tester) async {
      await _open(tester, statusKnown: false);
      await _tap(tester, _note);
      expect(
        launcher.opened,
        ['https://play.google.com/store/account/subscriptions'],
      );
      expect(_delete, findsOneWidget);
    });

    testWidgets('opens the App Store on iPhone', (tester) async {
      await _open(tester, statusKnown: false);
      expect(
        find.text(
          _subscription[_en]!.replaceAll('Google Play', 'App Store'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Google Play'), findsNothing);
      await _tap(tester, _note);
      expect(launcher.opened, ['https://apps.apple.com/account/subscriptions']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    test('a known product opens its own page', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final uri = await SubscriptionPage.address(productId: 'plus_monthly');
      expect(uri.path, '/store/account/subscriptions');
      expect(uri.queryParameters, {
        'sku': 'plus_monthly',
        'package': 'com.example.tut_care',
      });
    });

    testWidgets('copies the address when nothing can open it', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      launcher.hasApp = false;
      await _open(tester, statusKnown: false);
      await _tap(tester, _note);
      expect(copied, launcher.opened.single);
      expect(
        find.text("Couldn't open it. The address was copied."),
        findsOneWidget,
      );
    });
  });

  group('accessibility', () {
    for (final route in [RouteNames.deleteAccount, RouteNames.accountDeleted]) {
      testWidgets('$route: labels, targets and contrast', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await _open(tester, route: route, mode: mode, statusKnown: false);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        semantics.dispose();
      });

      for (final locale in [_en, _ar]) {
        testWidgets('$route: ${locale.languageCode} at 200%', (tester) async {
          await _open(
            tester,
            route: route,
            locale: locale,
            size: const Size(360, 640),
            scale: 2,
            statusKnown: false,
          );
          expect(tester.takeException(), isNull);
          final last = find.byType(TcButton).last;
          await tester.ensureVisible(last);
          await settle(tester);
          expect(tester.getRect(last).bottom, lessThanOrEqualTo(640));
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final locale in [_en, _ar]) {
      final code = locale.languageCode;

      testWidgets('$code: the title gets the focus on each screen', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        for (final (route, title) in [
          (RouteNames.deleteAccount, _copy[locale]![1]),
          (RouteNames.accountDeleted, _deletedCopy[locale]!.first),
        ]) {
          final sent = _captureAccessibility(tester);
          await _open(tester, route: route, locale: locale);
          final node = tester.getSemantics(find.text(title));
          expect(node, isSemantics(label: title, isHeader: true));
          expect(sent, [('focus', node.id)], reason: route);
        }
        semantics.dispose();
      });

      testWidgets('$code: also when it is opened from Privacy', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _open(tester, route: RouteNames.privacy, locale: locale);
        final sent = _captureAccessibility(tester);
        await _tap(tester, find.text(_copy[locale]!.first));
        final title = find.text(_copy[locale]![1]);
        expect(sent, [('focus', tester.getSemantics(title).id)]);
        semantics.dispose();
      });

      testWidgets('$code: loading, errors and the end are said', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final services = await _open(tester, locale: locale);
        final sent = _captureAccessibility(tester);
        final confirm = _button(_copy[locale]![7]);
        final deleting = locale == _en
            ? 'Deleting your account\u2026'
            : 'جارٍ حذف حسابك\u2026';

        services.deletion.failure = ApiErrorKind.network;
        await _tap(tester, _checkbox);
        await _tap(tester, confirm);
        final error = tester
            .widget<TcBanner>(find.byType(TcBanner))
            .message
            .replaceAll('\u2060', '');
        expect(sent, [('announce', deleting), ('announce', error)]);

        sent.clear();
        services.deletion.failure = null;
        await _tap(tester, confirm);
        // Moving the focus to the title reads it: "Your account is deleted".
        final title = find.text(_deletedCopy[locale]!.first);
        expect(sent, [
          ('announce', deleting),
          ('focus', tester.getSemantics(title).id),
        ]);
        semantics.dispose();
      });

      // The phone's text size alone, and the app's "Text & button size".
      for (final buttonsToo in [false, true]) {
        testWidgets(
          '$code: whole words at 200% on 320, buttons too: $buttonsToo',
          (tester) async {
            const size = Size(320, 568);
            void check(String reason) {
              expect(tester.takeException(), isNull, reason: reason);
              expect(brokenTexts(tester), isEmpty, reason: reason);
            }

            Future<TestHarness> open(String route) => _open(
                  tester,
                  route: route,
                  locale: locale,
                  size: size,
                  scale: 2,
                  uiScale: buttonsToo ? 2 : 1,
                  statusKnown: false,
                );

            final services = await open(RouteNames.deleteAccount);
            check('open');
            await tester.ensureVisible(_checkbox);
            await _tap(tester, _checkbox);
            final confirm = find.byType(TcButton).first;
            await tester.ensureVisible(confirm);
            await settle(tester);

            final gate = services.deletion.gate = Completer<void>();
            services.deletion.failure = ApiErrorKind.network;
            await _tap(tester, confirm);
            expect(_confirm(tester).loading, isTrue);
            check('loading');
            gate.complete();
            await settle(tester);
            expect(find.byType(TcBanner), findsOneWidget);
            check('error');
            for (final finder in [_note, confirm, find.byType(TcButton).last]) {
              await tester.ensureVisible(finder);
              await settle(tester);
              final rect = tester.getRect(finder);
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(size.width));
              check('$finder');
            }

            await open(RouteNames.accountDeleted);
            check('deleted');
            await tester.ensureVisible(find.byType(TcButton));
            await _tap(tester, find.byType(TcButton));
            expect(_welcome, findsOneWidget);
          },
        );
      }
    }

    testWidgets('"Wi-Fi" is never split over two lines', (tester) async {
      for (final width in [320.0, 360.0, 390.0, 412.0]) {
        for (final scale in [1.0, 1.3, 1.6, 2.0]) {
          final services = await _open(
            tester,
            size: Size(width, 844),
            scale: scale,
          );
          services.deletion.failure = ApiErrorKind.network;
          await tester.ensureVisible(_checkbox);
          await _tap(tester, _checkbox);
          final confirm = find.byType(TcButton).first;
          await tester.ensureVisible(confirm);
          await _tap(tester, confirm);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.textContaining('Fi or mobile'),
              matching: find.byType(RichText),
            ),
          );
          final text = paragraph.text.toPlainText();
          final start = text.indexOf('Wi-');
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(
              baseOffset: start,
              extentOffset: text.indexOf(' ', start),
            ),
          );
          expect(
            boxes.map((box) => box.top).toSet(),
            hasLength(1),
            reason: '$width at $scale',
          );
        }
      }
    });

    testWidgets('the checkbox says its state', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(tester);
      final row = find.bySemanticsLabel("I understand this can't be undone");
      expect(
        tester.getSemantics(row),
        isSemantics(
            hasCheckedState: true, isChecked: false, hasTapAction: true),
      );
      await _tap(tester, _checkbox);
      expect(
        tester.getSemantics(row),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      semantics.dispose();
    });
  });
}
