import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/tc_ui_scale.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/camera_access/views/camera_off_view.dart';
import 'package:tut_care/presention/camera_access/views/camera_permission_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/live_assist/views/live_assist_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/share_screen/views/share_screen_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/whole_words.dart';

const _en = Locale('en');
const _ar = Locale('ar');

/// The design's copy: title, text, main button, and what is read for the text.
typedef _Copy = ({
  String title,
  String message,
  String spoken,
  String main,
  String notNow,
});

final _allow = <Locale, _Copy>{
  _en: (
    title: 'Allow camera access',
    message: 'Tut Care uses the camera only while this screen is open, to read '
        'text and describe what’s in front of you.',
    spoken: 'Tut Care uses the camera only while this screen is open, to read '
        'text and describe what’s in front of you.',
    main: 'Allow camera',
    notNow: 'Not now',
  ),
  _ar: (
    title: 'اسمح باستخدام الكاميرا',
    message: 'يستخدم توت كير الكاميرا فقط أثناء فتح هذه الشاشة، لقراءة النصوص '
        'ووصف ما أمامك.',
    spoken: 'يستخدم توت كير الكاميرا فقط أثناء فتح هذه الشاشة، لقراءة النصوص '
        'ووصف ما أمامك.',
    main: 'السماح بالكاميرا',
    notNow: 'ليس الآن',
  ),
};

final _off = <Locale, _Copy>{
  _en: (
    title: 'Camera access is off',
    message: 'To read with the camera, turn it on in your phone settings: '
        'Settings → Tut Care → Camera.',
    spoken: 'To read with the camera, turn it on in your phone settings: '
        'Settings, Tut Care, Camera.',
    main: 'Open phone settings',
    notNow: 'Not now',
  ),
  _ar: (
    title: 'الوصول للكاميرا متوقف',
    message: 'للقراءة بالكاميرا، فعّلها من إعدادات الهاتف: '
        'الإعدادات ← توت كير ← الكاميرا.',
    spoken: 'للقراءة بالكاميرا، فعّلها من إعدادات الهاتف: '
        'الإعدادات، توت كير، الكاميرا.',
    main: 'فتح إعدادات الهاتف',
    notNow: 'ليس الآن',
  ),
};

final _permission = find.byType(CameraPermissionView);
final _accessOff = find.byType(CameraOffView);
final _live = find.byType(LiveAssistView);
final _home = find.byType(HomeView);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TcButton));

Finder get _circle => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    );

Future<TestHarness> _open(
  WidgetTester tester,
  String route, {
  Locale locale = _en,
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  double scale = 1,
  CameraAccess camera = CameraAccess.canAsk,
  Widget? home,
}) async {
  final services = await setUpServices(tester);
  services.permissions.camera = camera;
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    initialRoute: route,
    home: home,
    wrap: (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          // The design's status bar.
          padding: scale == 1 ? const EdgeInsets.only(top: 47) : null,
        ),
        child: TcUiScale(factor: scale, child: child),
      ),
    ),
  );
  await settle(tester);
  return services;
}

/// The app goes to the background and comes back, as for Settings.
Future<void> _leaveAndReturn(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });
  tearDown(() => LiveAssistFeature.simulateRelease = false);

  for (final (route, texts) in [
    (RouteNames.cameraPermission, _allow),
    (RouteNames.cameraOff, _off),
  ]) {
    final isOff = route == RouteNames.cameraOff;
    for (final locale in const [_en, _ar]) {
      final copy = texts[locale]!;
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$route $locale ${mode.name}: as designed', (tester) async {
          await _open(tester, route, locale: locale, mode: mode);
          final c = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

          final shown = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data)
              .toList();
          expect(shown, [copy.title, copy.message, copy.main, copy.notNow]);
          expect(find.byType(TcAppBar), findsNothing);

          // The design's places. The content is centred, so its height (the
          // Arabic lines are taller) moves the circle.
          final circle = tester.getRect(_circle);
          expect(circle.size, const Size(96, 96));
          expect(circle.left, 147);
          expect(circle.top, closeTo(locale == _en ? 239 : 246.5, .5));
          expect(tester.getRect(find.text(copy.title)).top - circle.bottom, 16);
          expect(
            tester.getRect(_button(copy.main)),
            const Rect.fromLTRB(24, 700, 366, 756),
          );
          expect(
            tester.getRect(_button(copy.notNow)),
            const Rect.fromLTRB(24, 768, 366, 824),
          );
          // The shared bar draws its line 1 lower than the design (683).
          expect(tester.getTopLeft(find.byType(TcStickyActions)).dy, 684);

          expect(
            tester.getSize(find.text(copy.message)).width,
            lessThanOrEqualTo(320),
          );

          final box =
              tester.widget<Container>(_circle).decoration! as BoxDecoration;
          expect(box.color, isOff ? c.bgWarningSubtle : c.bgBrandSubtle);
          final icon = tester.widget<TcIcon>(find.byType(TcIcon));
          expect(icon.asset, AppIcons.cameraLarge);
          expect(icon.size, 44);
          expect(icon.color, isOff ? c.textWarning : c.textBrand);
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            c.bgCanvas,
          );
          expect(
            tester.widget<TcButton>(_button(copy.notNow)).variant,
            TcButtonVariant.tertiary,
          );
        });
      }

      testWidgets('$route $locale: read in order, title first', (tester) async {
        final handle = tester.ensureSemantics();
        final focused = <int>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          (message) async {
            if (message case {'type': 'focus', 'nodeId': final int id}) {
              focused.add(id);
            }
            return null;
          },
        );
        addTearDown(
          () => messenger.setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
        );
        await _open(tester, route, locale: locale);

        final title = tester.getSemantics(find.text(copy.title));
        expect(title.flagsCollection.isHeader, isTrue);
        expect(focused, [title.id]);

        // Nothing for the camera icon; the arrows are only pauses.
        expect(
          tester.semantics
              .simulatedAccessibilityTraversal()
              .map((node) => node.label)
              .where((label) => label.isNotEmpty),
          [copy.title, copy.spoken, copy.main, copy.notNow],
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      for (final size in const [Size(320, 568), Size(390, 844)]) {
        for (final scale in const [1.3, 1.6, 2.0]) {
          testWidgets(
              '$route $locale: ${(scale * 100).round()}% on '
              '${size.width.round()} wide', (tester) async {
            await _open(
              tester,
              route,
              locale: locale,
              size: size,
              scale: scale,
            );
            expect(tester.takeException(), isNull);
            expect(brokenTexts(tester), isEmpty);
            // The buttons stay on screen; the text above scrolls.
            for (final label in [copy.main, copy.notNow]) {
              final r = tester.getRect(_button(label));
              expect(r.bottom, lessThanOrEqualTo(size.height));
              expect(r.height, greaterThan(56 * scale - .01));
            }
            await tester.ensureVisible(find.text(copy.message));
            await settle(tester);
            expect(
              tester.getRect(find.byType(TcStatusMessage)).height,
              greaterThan(80),
              reason: 'room to read the text in',
            );
          });
        }
      }
    }

    testWidgets('$route does not stretch on a tablet', (tester) async {
      await _open(tester, route, size: const Size(1024, 1366));
      final main = tester.getRect(_button(texts[_en]!.main));
      expect(main.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
      expect(main.center.dx, 512);
      expect(
        tester.getRect(find.text(texts[_en]!.message)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  }

  group('The version for reading text, not connected yet', () {
    for (final locale in const [_en, _ar]) {
      testWidgets('$locale: a title with Back, and Upload a photo instead', (
        tester,
      ) async {
        final upload =
            locale == _en ? 'Upload a photo instead' : 'ارفع صورة بدلًا من ذلك';
        var uploads = 0;
        await _open(
          tester,
          RouteNames.home,
          locale: locale,
          home: CameraOffView(title: 'Title', onUploadPhoto: () => uploads++),
        );
        final bar = find.byType(TcAppBar);
        expect(tester.getRect(bar).top, 47);
        final back = tester.widget<TcIcon>(
          find.descendant(of: bar, matching: find.byType(TcIcon)),
        );
        // Points left in English and right in Arabic, in both themes.
        expect(back.asset, AppIcons.chevronLeft);
        expect(back.matchTextDirection, isTrue);
        expect(
          tester.getRect(_circle).top,
          closeTo(locale == _en ? 271 : 278.5, .5),
        );
        expect(_button(_off[locale]!.notNow), findsNothing);
        expect(
          tester.getRect(_button(upload)),
          const Rect.fromLTRB(24, 768, 366, 824),
        );
        await tester.tap(_button(upload));
        expect(uploads, 1);
      });

      testWidgets('$locale: I02 with three buttons', (tester) async {
        final upload =
            locale == _en ? 'Upload a photo instead' : 'ارفع صورة بدلًا من ذلك';
        await _open(
          tester,
          RouteNames.home,
          locale: locale,
          home: CameraPermissionView(onUploadPhoto: () {}),
        );
        for (final (label, top) in [
          (_allow[locale]!.main, 632.0),
          (upload, 700.0),
          (_allow[locale]!.notNow, 768.0),
        ]) {
          expect(tester.getRect(_button(label)).top, top);
        }
        expect(
          tester.getRect(_circle).top,
          closeTo(locale == _en ? 205 : 212.5, .5),
        );
      });
    }
  });

  group('Flow', () {
    for (final (locale, entry) in const [
      (_en, 'Live'),
      (_en, 'Ask AI Live'),
      (_ar, 'مباشر'),
      (_ar, 'اسأل الذكاء الاصطناعي'),
    ]) {
      final allow = _allow[locale]!;
      final off = _off[locale]!;

      testWidgets('$entry: already allowed goes straight to Live Assist', (
        tester,
      ) async {
        final services = await _open(
          tester,
          RouteNames.home,
          locale: locale,
          camera: CameraAccess.allowed,
        );
        await tester.tap(find.text(entry));
        await settle(tester);
        expect(_live, findsOneWidget);
        expect(services.camera.isOpen, isTrue);
        expect(services.permissions.askCalls, 0);
      });

      testWidgets('$entry: not asked, allowed, and Back returns to Home', (
        tester,
      ) async {
        final services = await _open(tester, RouteNames.home, locale: locale);
        await tester.tap(find.text(entry));
        await settle(tester);
        expect(_permission, findsOneWidget);
        expect(services.permissions.askCalls, 0, reason: 'explained first');

        services.permissions.answer = CameraAccess.allowed;
        await tester.tap(_button(allow.main));
        await settle(tester);
        expect(services.permissions.askCalls, 1);
        expect(_live, findsOneWidget);
        expect(services.camera.isOpen, isTrue);

        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(_home, findsOneWidget);
        expect(_permission, findsNothing);
      });

      testWidgets('$entry: refused, then allowed in Settings', (tester) async {
        final services = await _open(tester, RouteNames.home, locale: locale);
        await tester.tap(find.text(entry));
        await settle(tester);
        services.permissions.answer = CameraAccess.canAsk;
        await tester.tap(_button(allow.main));
        await settle(tester);
        expect(_accessOff, findsOneWidget);
        expect(_permission, findsNothing);

        await tester.tap(_button(off.main));
        await settle(tester);
        expect(services.permissions.openSettingsCalls, 1);
        await _leaveAndReturn(tester);
        expect(_accessOff, findsOneWidget, reason: 'still off');

        services.permissions.camera = CameraAccess.allowed;
        await _leaveAndReturn(tester);
        expect(_live, findsOneWidget);
        expect(services.permissions.askCalls, 1, reason: 'not asked again');

        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(_home, findsOneWidget);
      });

      testWidgets('$entry: refused for good opens the second screen', (
        tester,
      ) async {
        final services = await _open(
          tester,
          RouteNames.home,
          locale: locale,
          camera: CameraAccess.refused,
        );
        await tester.tap(find.text(entry));
        await settle(tester);
        expect(_accessOff, findsOneWidget);
        expect(services.permissions.askCalls, 0);
        await tester.tap(_button(off.notNow));
        await settle(tester);
        expect(_home, findsOneWidget);
        expect(services.camera.log, isEmpty);
      });
    }

    testWidgets('refused, and the phone can still ask: explained again', (
      tester,
    ) async {
      final services = await _open(tester, RouteNames.home);
      await tester.tap(find.text('Live'));
      await settle(tester);
      services.permissions.answer = CameraAccess.canAsk;
      await tester.tap(find.text('Allow camera'));
      await settle(tester);
      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(_home, findsOneWidget);

      await tester.tap(find.text('Live'));
      await settle(tester);
      expect(_permission, findsOneWidget);
      services.permissions.answer = CameraAccess.refused;
      await tester.tap(find.text('Allow camera'));
      await settle(tester);
      expect(_accessOff, findsOneWidget);
    });

    for (final (camera, screen) in [
      (CameraAccess.canAsk, CameraPermissionView),
      (CameraAccess.refused, CameraOffView),
    ]) {
      for (final leave in ['Not now', "the phone's back"]) {
        testWidgets('$leave on $screen returns to where it was opened', (
          tester,
        ) async {
          await _open(tester, RouteNames.profile, camera: camera);
          await tester.tap(find.text('Live'));
          await settle(tester);
          expect(find.byType(screen), findsOneWidget);
          if (leave == 'Not now') {
            await tester.tap(find.text(leave));
          } else {
            await tester.binding.handlePopRoute();
          }
          await settle(tester);
          expect(find.byType(screen), findsNothing);
          expect(find.byType(ProfileView), findsOneWidget);
        });
      }
    }

    testWidgets('a double tap, or both entries, open one screen', (
      tester,
    ) async {
      final services = await _open(tester, RouteNames.home);
      final slow = services.permissions.hold = Completer<void>();
      await tester.tap(find.text('Ask AI Live'));
      await tester.tap(find.text('Ask AI Live'));
      await tester.tap(find.text('Live'));
      slow.complete();
      await settle(tester);
      expect(
        find.byType(CameraPermissionView, skipOffstage: false),
        findsOneWidget,
      );
      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(_home, findsOneWidget);
    });

    testWidgets('leaving while the phone is asked opens nothing', (
      tester,
    ) async {
      final services = await _open(tester, RouteNames.home);
      final slow = services.permissions.hold = Completer<void>();
      await tester.tap(find.text('Live'));
      await tester.tap(find.text('Profile'));
      await settle(tester);
      slow.complete();
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(_permission, findsNothing);
    });

    testWidgets('Allow camera twice asks the phone once', (tester) async {
      final services = await _open(tester, RouteNames.cameraPermission);
      final dialog = services.permissions.hold = Completer<void>();
      await tester.tap(find.text('Allow camera'));
      await tester.pump();
      await tester.tap(find.text('Allow camera'));
      services.permissions.answer = CameraAccess.allowed;
      dialog.complete();
      await settle(tester);
      expect(services.permissions.askCalls, 1);
      expect(_live, findsOneWidget);
    });

    testWidgets('off in release: no entry, no routes', (tester) async {
      LiveAssistFeature.simulateRelease = true;
      final services = await _open(tester, RouteNames.home);
      await tester.tap(find.text('Ask AI Live'));
      await tester.tap(find.text('Live'));
      await settle(tester);
      expect(_home, findsOneWidget);
      expect(_permission, findsNothing);
      expect(services.permissions.askCalls, 0);
      for (final name in [RouteNames.cameraPermission, RouteNames.cameraOff]) {
        expect(AppRoutes.onGenerateRoute(RouteSettings(name: name)), isNull);
      }
    });

    for (final camera in CameraAccess.values) {
      testWidgets('Share Screen never asks for the camera (${camera.name})', (
        tester,
      ) async {
        final services = await _open(tester, RouteNames.home, camera: camera);
        await tester.tap(find.text('Share Screen'));
        await settle(tester);
        expect(find.byType(ShareScreenView), findsOneWidget);
        expect(services.permissions.askCalls, 0);
        expect(services.permissions.accessCalls, 0);
        expect(services.camera.log, isEmpty);
        expect(find.byKey(FakeLiveCamera.previewKey), findsNothing);
      });
    }
  });
}
