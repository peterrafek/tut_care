import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/live_assist/views/live_icon.dart';
import 'package:tut_care/presention/share_screen/views/share_screen_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

typedef _Copy = ({
  Locale locale,
  String card,
  String back,
  String flashlight,
  String on,
  String off,
  String end,
  String pause,
  String resume,
  String ask,
  String askUnavailable,
  String live,
  String paused,
});

const _en = (
  locale: Locale('en'),
  card: 'Share Screen',
  back: 'Back',
  flashlight: 'Flashlight',
  on: 'On',
  off: 'Off',
  end: 'End',
  pause: 'Pause',
  resume: 'Resume',
  ask: 'Ask',
  askUnavailable: "Asking isn't available yet.",
  live: 'Live',
  paused: 'Paused',
);

const _ar = (
  locale: Locale('ar'),
  card: 'مشاركة الشاشة',
  back: 'رجوع',
  flashlight: 'الكشاف',
  on: 'شغّال',
  off: 'مطفي',
  end: 'إنهاء',
  pause: 'إيقاف مؤقت',
  resume: 'استئناف',
  ask: 'اسأل',
  askUnavailable: 'السؤال لسه مش متاح.',
  live: 'مباشر',
  paused: 'متوقف مؤقتًا',
);

const _phone = Size(390, 844);

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is LiveIcon && w.asset == asset);

/// The circle around [icon].
Finder _circle(String icon) =>
    find.ancestor(of: _icon(icon), matching: find.byType(Material)).first;

final Finder _sign = find.byWidgetPredicate(
  (w) => w is TcIcon && w.asset == AppIcons.screenSharing,
);

Color? _fill(WidgetTester tester, String icon) =>
    tester.widget<Material>(_circle(icon)).color;

Color _iconColor(WidgetTester tester, String icon) =>
    tester.widget<LiveIcon>(_icon(icon)).color;

BorderSide _outline(WidgetTester tester, String icon) =>
    (tester.widget<Material>(_circle(icon)).shape! as CircleBorder).side;

/// Home, and Share Screen opened from its card.
Future<TestHarness> _open(
  WidgetTester tester, {
  _Copy copy = _en,
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
  void Function(FakeTorch torch)? prepare,
}) async {
  final services = await setUpServices(tester);
  prepare?.call(services.torch);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    initialRoute: RouteNames.home,
    locale: copy.locale,
    themeMode: themeMode,
  );
  await tester.ensureVisible(find.text(copy.card));
  await tester.tap(find.text(copy.card));
  await settle(tester);
  expect(find.byType(ShareScreenView), findsOneWidget);
  return services;
}

void main() {
  setUpAll(loadAppFonts);
  tearDown(() => LiveAssistFeature.simulateRelease = false);

  group('Design, 390 x 844', () {
    for (final copy in [_en, _ar]) {
      final code = copy.locale.languageCode;
      final rtl = copy == _ar;

      /// The design's box, mirrored in Arabic.
      Rect at(double left, double top, double size) =>
          Rect.fromLTWH(rtl ? 390 - left - size : left, top, size, size);

      testWidgets('$code: every element is where the design has it',
          (tester) async {
        await _open(tester, copy: copy);
        void isAt(Finder finder, Rect box) {
          final now = tester.getRect(finder);
          expect(now.left, moreOrLessEquals(box.left, epsilon: .5));
          expect(now.top, moreOrLessEquals(box.top, epsilon: .5));
          expect(now.width, moreOrLessEquals(box.width, epsilon: .01));
          expect(now.height, moreOrLessEquals(box.height, epsilon: .01));
        }

        isAt(_circle(AppIcons.liveBack), at(24, 36, 48));
        isAt(_circle(AppIcons.flashlight), at(318, 36, 48));
        isAt(_circle(AppIcons.cross), at(24, 704, 64));
        isAt(_circle(AppIcons.pause), at(155, 696, 80));
        isAt(_circle(AppIcons.liveMic), at(302, 704, 64));
        // The sign's 24-unit box; what is drawn starts 4 units down.
        isAt(_sign, at(143, 309.67, 104));
        expect(find.text(copy.end), findsOneWidget);
        expect(find.text(copy.pause), findsOneWidget);
        expect(find.text(copy.ask), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$code ${mode.name}: colours', (tester) async {
          await _open(tester, copy: copy, themeMode: mode);
          final dark = mode == ThemeMode.dark;
          final c = dark ? TcColors.dark : TcColors.light;
          final scaffold = tester.widget<Scaffold>(
            find.descendant(
              of: find.byType(ShareScreenView),
              matching: find.byType(Scaffold),
            ),
          );
          expect(scaffold.backgroundColor, TcColors.dark.bgOverlay);
          expect(
            tester.widget<TcIcon>(_sign).color,
            dark ? c.bgBrand : c.bgAccent,
          );
          expect(tester.widget<TcIcon>(_sign).matchTextDirection, isTrue);
          for (final icon in [AppIcons.liveBack, AppIcons.flashlight]) {
            expect(_fill(tester, icon), c.bgSurfaceRaised);
            expect(_iconColor(tester, icon), c.textPrimary);
          }
          expect(_fill(tester, AppIcons.cross), c.borderDanger);
          expect(_iconColor(tester, AppIcons.cross), c.textOnDanger);
          expect(
            _fill(tester, AppIcons.pause),
            dark ? c.bgBrand : c.bgCanvas,
          );
          expect(
            _fill(tester, AppIcons.liveMic),
            TcColors.dark.bgSurfaceRaised,
          );
          expect(
            _outline(tester, AppIcons.liveMic),
            dark
                ? BorderSide(color: c.borderSubtle, width: TcBorders.regular)
                : BorderSide.none,
          );
          for (final label in [copy.end, copy.pause, copy.ask]) {
            final style = tester.widget<Text>(find.text(label)).style!;
            expect(style.color, TcColors.light.textOnBrand);
            expect(
              style.fontFamily,
              rtl ? TcFonts.arabic : TcFonts.english,
            );
          }
        });
      }
    }

    testWidgets('the phone’s own icons are light in both themes',
        (tester) async {
      await _open(tester);
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );
    });
  });

  group('Other sizes', () {
    testWidgets('a tablet keeps the buttons together', (tester) async {
      await _open(tester, size: const Size(1024, 1366));
      final back = tester.getRect(_circle(AppIcons.liveBack));
      final torch = tester.getRect(_circle(AppIcons.flashlight));
      expect(
        torch.right - back.left,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(tester.getSize(_sign), const Size.square(104));
    });

    testWidgets('lying down, the sign stays between the buttons',
        (tester) async {
      await _open(tester, size: const Size(844, 390));
      final sign = tester.getRect(
        find.ancestor(of: _sign, matching: find.byType(FittedBox)).first,
      );
      expect(
        sign.top,
        greaterThanOrEqualTo(
          tester.getRect(_circle(AppIcons.liveBack)).bottom,
        ),
      );
      expect(
        sign.bottom,
        lessThanOrEqualTo(tester.getRect(_circle(AppIcons.pause)).top),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Behaviour', () {
    for (final copy in [_en, _ar]) {
      final code = copy.locale.languageCode;
      for (final leave in ['back', 'end', 'system back']) {
        testWidgets('$code: $leave goes back to Home', (tester) async {
          final services = await _open(tester, copy: copy);
          await tester.tap(_icon(AppIcons.flashlight));
          await settle(tester);
          expect(services.torch.isOn, isTrue);
          switch (leave) {
            case 'back':
              await tester.tap(_icon(AppIcons.liveBack));
            case 'end':
              await tester.tap(find.text(copy.end));
            default:
              await tester.binding.handlePopRoute();
          }
          await settle(tester);
          expect(find.byType(ShareScreenView), findsNothing);
          expect(find.byType(HomeView), findsOneWidget);
          expect(services.torch.isOn, isFalse);
        });
      }

      testWidgets('$code: Pause becomes Resume and back', (tester) async {
        await _open(tester, copy: copy);
        await tester.tap(find.text(copy.pause));
        await settle(tester);
        expect(find.text(copy.resume), findsOneWidget);
        expect(_icon(AppIcons.play), findsOneWidget);
        await tester.tap(_icon(AppIcons.play));
        await settle(tester);
        expect(find.text(copy.pause), findsOneWidget);
      });

      testWidgets('$code: Ask says it is not available, above the buttons',
          (tester) async {
        final services = await _open(tester, copy: copy);
        await tester.tap(find.text(copy.ask));
        await settle(tester);
        final message = find.text(copy.askUnavailable);
        expect(message, findsOneWidget);
        expect(
          tester.getRect(message).bottom,
          lessThan(tester.getRect(_circle(AppIcons.pause)).top),
        );
        expect(services.speech.startCalls, 0);
      });
    }

    testWidgets('opened without Home underneath, Back still goes there',
        (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.shareScreen);
      await tester.tap(_icon(AppIcons.liveBack));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('the camera is never opened', (tester) async {
      final services = await _open(tester);
      await tester.tap(_icon(AppIcons.flashlight));
      await settle(tester);
      expect(services.camera.log, isEmpty);
    });

    testWidgets('the flashlight inverts while it is on', (tester) async {
      await _open(tester);
      await tester.tap(_icon(AppIcons.flashlight));
      await settle(tester);
      expect(_fill(tester, AppIcons.flashlight), TcColors.light.textPrimary);
      expect(
        _iconColor(tester, AppIcons.flashlight),
        TcColors.light.textOnBrand,
      );
    });

    testWidgets('no torch, no flashlight button', (tester) async {
      await _open(tester, prepare: (t) => t.available = false);
      expect(_icon(AppIcons.flashlight), findsNothing);
      expect(_icon(AppIcons.liveBack), findsOneWidget);
    });

    testWidgets('a double tap on the card opens it once', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.home);
      await tester.tap(find.text('Share Screen'));
      await tester.tap(find.text('Share Screen'), warnIfMissed: false);
      await settle(tester);
      expect(find.byType(ShareScreenView, skipOffstage: false), findsOneWidget);
      await tester.tap(_icon(AppIcons.liveBack));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('off in release: no entry, no route', (tester) async {
      LiveAssistFeature.simulateRelease = true;
      await setUpServices(tester);
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.home);
      await tester.tap(find.text('Share Screen'));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: RouteNames.shareScreen),
        ),
        isNull,
      );
    });
  });

  group('Accessibility', () {
    for (final copy in [_en, _ar]) {
      testWidgets('${copy.locale.languageCode}: names, states and targets',
          (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, copy: copy);
        SemanticsNode node(String label) =>
            tester.getSemantics(find.bySemanticsLabel(label));

        expect(find.bySemanticsLabel(copy.card), findsOneWidget);
        for (final label in [
          copy.back,
          copy.flashlight,
          copy.end,
          copy.pause,
          copy.ask,
        ]) {
          expect(
            node(label),
            isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
            reason: label,
          );
        }
        expect(node(copy.flashlight).value, copy.off);
        expect(node(copy.pause).value, copy.live);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(_icon(AppIcons.flashlight));
        await tester.tap(find.text(copy.pause));
        await settle(tester);
        expect(node(copy.flashlight).value, copy.on);
        expect(node(copy.resume).value, copy.paused);
        handle.dispose();
      });
    }
  });
}
