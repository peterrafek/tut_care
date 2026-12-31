import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/tc_ui_scale.dart';
import 'package:tut_care/core/camera/live_camera.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/presention/bookings/views/bookings_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/live_assist/views/live_assist_view.dart';
import 'package:tut_care/presention/live_assist/views/live_controls.dart';
import 'package:tut_care/presention/live_assist/views/live_icon.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

class _Copy {
  const _Copy({
    required this.back,
    required this.flashlight,
    required this.on,
    required this.off,
    required this.end,
    required this.pause,
    required this.resume,
    required this.ask,
    required this.askUnavailable,
    required this.cameraDenied,
    required this.settings,
    required this.cameraFailed,
    required this.retry,
    required this.live,
    required this.paused,
    required this.askAi,
    required this.announced,
  });

  final String back, flashlight, on, off, end, pause, resume, ask;
  final String askUnavailable, cameraDenied, settings, live, paused, askAi;
  final String cameraFailed, retry;

  /// Started, paused, resumed, ended.
  final List<String> announced;
}

const _en = _Copy(
  back: 'Back',
  flashlight: 'Flashlight',
  on: 'On',
  off: 'Off',
  end: 'End',
  pause: 'Pause',
  resume: 'Resume',
  ask: 'Ask',
  askUnavailable: "Asking isn't available yet.",
  cameraDenied: 'Camera access is off. Turn it on in Settings.',
  settings: 'Settings',
  cameraFailed: "The camera didn't open. Try again.",
  retry: 'Try again',
  live: 'Live',
  paused: 'Paused',
  askAi: 'Ask AI Live',
  announced: [
    'Live session started',
    'Live session paused',
    'Live session resumed',
    'Live session ended',
  ],
);

const _ar = _Copy(
  back: 'رجوع',
  flashlight: 'الكشاف',
  on: 'شغّال',
  off: 'مطفي',
  end: 'إنهاء',
  pause: 'إيقاف مؤقت',
  resume: 'استئناف',
  ask: 'اسأل',
  askUnavailable: 'السؤال لسه مش متاح.',
  cameraDenied: 'إذن الكاميرا مقفول. شغّله من الإعدادات.',
  settings: 'الإعدادات',
  cameraFailed: 'الكاميرا ما فتحتش. جرّب تاني.',
  retry: 'حاول تاني',
  live: 'مباشر',
  paused: 'متوقف مؤقتًا',
  askAi: 'اسأل الذكاء الاصطناعي',
  announced: [
    'الجلسة المباشرة بدأت',
    'الجلسة المباشرة متوقفة مؤقتًا',
    'الجلسة المباشرة رجعت تشتغل',
    'الجلسة المباشرة انتهت',
  ],
);

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is LiveIcon && w.asset == asset);

/// The circle around [icon].
Finder _circle(String icon) =>
    find.ancestor(of: _icon(icon), matching: find.byType(Material)).first;

/// The baseline of the label [text], from the top of the screen.
double _baseline(WidgetTester tester, String text) {
  final box = tester.renderObject<RenderBox>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  return box.localToGlobal(Offset.zero).dy +
      box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
}

/// What the screen readers were told, in order.
List<String> _recordAnnouncements(WidgetTester tester) {
  final heard = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      if (message
          case {
            'type': 'announce',
            'data': {'message': final String m},
          }) {
        heard.add(m);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return heard;
}

/// Live Assist opened on top of Home, or on its own when Home can't take the
/// [scale] on so small a phone.
Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  double scale = 1,
  void Function(FakeLiveCamera camera)? prepare,
}) async {
  final services = await setUpServices(tester);
  prepare?.call(services.camera);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: scale == 1 ? RouteNames.home : RouteNames.liveAssist,
    wrap: (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: TcUiScale(factor: scale, child: child),
      ),
    ),
  );
  if (scale == 1) {
    openLiveAssist(tester.element(find.byType(HomeView)));
    // It looks at the camera permission first.
    await tester.pump();
  }
  await settle(tester);
  expect(find.byType(LiveAssistView), findsOneWidget);
  return services;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  tearDown(() => LiveAssistFeature.simulateRelease = false);

  for (final (locale, copy) in [
    (const Locale('en'), _en),
    (const Locale('ar'), _ar),
  ]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final dark = mode == ThemeMode.dark;

      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('the design\'s copy, places and sizes', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(tester.takeException(), isNull);
          for (final label in [copy.end, copy.pause, copy.ask]) {
            expect(find.text(label), findsOneWidget);
            expect(_baseline(tester, label), closeTo(800, .5), reason: label);
          }
          double x(double fromStart) => arabic ? 390 - fromStart : fromStart;
          for (final (icon, center, size, glyph) in [
            (AppIcons.liveBack, Offset(x(48), 60), 48.0, 24.0),
            (AppIcons.flashlight, Offset(x(342), 60), 48.0, 24.0),
            (AppIcons.cross, Offset(x(56), 736), 64.0, 32.0),
            (AppIcons.pause, const Offset(195, 736), 80.0, 40.0),
            (AppIcons.liveMic, Offset(x(334), 736), 64.0, 32.0),
          ]) {
            final rect = tester.getRect(_circle(icon));
            expect(rect.size, Size.square(size), reason: icon);
            expect((rect.center - center).distance, lessThan(.5), reason: icon);
            expect(tester.getSize(_icon(icon)), Size.square(glyph));
          }
          // Each label under the middle of its button.
          expect(tester.getCenter(find.text(copy.end)).dx, closeTo(x(56), .5));
          expect(tester.getCenter(find.text(copy.ask)).dx, closeTo(x(334), .5));
          // The arrow points the way back.
          expect(
            tester.widget<LiveIcon>(_icon(AppIcons.liveBack)).mirror,
            isTrue,
          );
          expect(
            Directionality.of(tester.element(find.text(copy.end))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            DefaultTextStyle.of(tester.element(find.text(copy.end))).style,
            isNotNull,
          );
          expect(
            tester.widget<Text>(find.text(copy.end)).style!.fontFamily,
            arabic ? TcFonts.arabic : TcFonts.english,
          );
        });

        testWidgets('colours and gradients', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final c = dark ? TcColors.dark : TcColors.light;
          void circle(
            String icon,
            Color fill,
            Color glyph, {
            bool ring = false,
          }) {
            final material = tester.widget<Material>(_circle(icon));
            expect(material.color, fill, reason: icon);
            expect(tester.widget<LiveIcon>(_icon(icon)).color, glyph);
            final side = (material.shape! as CircleBorder).side;
            expect(
              side,
              ring
                  ? BorderSide(color: c.borderSubtle, width: 1.5)
                  : BorderSide.none,
              reason: icon,
            );
          }

          circle(
            AppIcons.liveBack,
            c.bgSurfaceRaised,
            c.textPrimary,
            ring: dark,
          );
          circle(
            AppIcons.flashlight,
            c.bgSurfaceRaised,
            c.textPrimary,
            ring: dark,
          );
          // Inverted while it is on, in the same place and size.
          final off = tester.getRect(_circle(AppIcons.flashlight));
          await tester.tap(_icon(AppIcons.flashlight));
          await settle(tester);
          circle(
            AppIcons.flashlight,
            dark ? c.bgBrand : c.textPrimary,
            c.textOnBrand,
          );
          expect(tester.getRect(_circle(AppIcons.flashlight)), off);
          circle(
            AppIcons.liveBack,
            c.bgSurfaceRaised,
            c.textPrimary,
            ring: dark,
          );
          await tester.tap(_icon(AppIcons.flashlight));
          await settle(tester);
          circle(
            AppIcons.flashlight,
            c.bgSurfaceRaised,
            c.textPrimary,
            ring: dark,
          );
          circle(AppIcons.cross, c.borderDanger, c.textOnDanger);
          circle(
            AppIcons.pause,
            dark ? c.bgBrand : c.bgCanvas,
            dark ? c.textOnBrand : c.textPrimary,
          );
          circle(
            AppIcons.liveMic,
            dark ? c.bgSurfaceRaised : c.bgOverlay,
            dark ? c.textPrimary : c.textOnBrand,
            ring: dark,
          );
          expect(
            tester.widget<Text>(find.text(copy.end)).style!.color,
            const Color(0xFFFFFFFF),
          );

          final shades = find.descendant(
            of: find.byType(LiveGradients),
            matching: find.byType(DecoratedBox),
          );
          final rects = [
            for (final e in shades.evaluate())
              tester.getRect(find.byWidget(e.widget)),
          ];
          expect(
            rects,
            dark
                ? const [
                    Rect.fromLTWH(0, 0, 390, 200),
                    Rect.fromLTWH(0, 560, 390, 284),
                  ]
                : const [Rect.fromLTWH(0, 620, 390, 224)],
          );
        });

        testWidgets('names, states and announcements', (tester) async {
          final handle = tester.ensureSemantics();
          final heard = _recordAnnouncements(tester);
          await _open(tester, locale: locale, themeMode: mode);

          SemanticsData data(String label) => tester
              .getSemantics(find.bySemanticsLabel(label))
              .getSemanticsData();
          for (final label in [
            copy.back,
            copy.flashlight,
            copy.end,
            copy.pause,
            copy.ask,
          ]) {
            expect(data(label).flagsCollection.isButton, isTrue, reason: label);
            expect(data(label).hasAction(ui.SemanticsAction.tap), isTrue);
          }
          expect(data(copy.flashlight).value, copy.off);
          await tester.tap(_icon(AppIcons.flashlight));
          await settle(tester);
          expect(data(copy.flashlight).value, copy.on);

          expect(data(copy.pause).value, copy.live);
          await tester.tap(find.text(copy.pause));
          await settle(tester);
          expect(data(copy.resume).value, copy.paused);
          expect(_icon(AppIcons.play), findsOneWidget);
          expect(_icon(AppIcons.pause), findsNothing);
          expect(find.text(copy.pause), findsNothing);
          await tester.tap(find.text(copy.resume));
          await settle(tester);
          expect(find.text(copy.pause), findsOneWidget);
          await tester.tap(find.text(copy.end));
          await settle(tester);
          expect(heard, copy.announced);
          handle.dispose();
        });

        testWidgets('Ask says it is not available, without a microphone', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          final services = await _open(tester, locale: locale, themeMode: mode);
          await tester.tap(find.text(copy.ask));
          await settle(tester);
          expect(find.text(copy.askUnavailable), findsOneWidget);
          // Screen readers read a live region out when it appears.
          final snackBar = find.ancestor(
            of: find.text(copy.askUnavailable),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.liveRegion ?? false),
            ),
          );
          expect(snackBar, findsOneWidget);
          expect(services.speech.prepareCalls, 0);
          expect(services.speech.startCalls, 0);
          // Above the buttons, not over them.
          expect(
            tester.getBottomLeft(find.text(copy.askUnavailable)).dy,
            lessThan(tester.getTopLeft(_circle(AppIcons.pause)).dy),
          );
          handle.dispose();
        });

        testWidgets('camera refused: the message with Settings', (
          tester,
        ) async {
          final heard = _recordAnnouncements(tester);
          final services = await _open(
            tester,
            locale: locale,
            themeMode: mode,
            prepare: (c) => c.failure = const CameraPermissionDenied(),
          );
          expect(find.text(copy.cameraDenied), findsOneWidget);
          expect(find.byKey(FakeLiveCamera.previewKey), findsNothing);
          expect(_icon(AppIcons.flashlight), findsNothing);
          await tester.tap(find.text(copy.settings));
          await settle(tester);
          expect(services.permissions.openSettingsCalls, 1);
          // Nothing started, so nothing ends; End still leaves.
          await tester.tap(find.text(copy.end));
          await settle(tester);
          expect(find.byType(LiveAssistView), findsNothing);
          expect(heard, isEmpty);
        });

        testWidgets('a camera that will not open: the message, and again', (
          tester,
        ) async {
          final heard = _recordAnnouncements(tester);
          final services = await _open(
            tester,
            locale: locale,
            themeMode: mode,
            prepare: (c) => c.failure = const CameraUnavailable('busy'),
          );
          final message = find.text(copy.cameraFailed);
          expect(message, findsOneWidget);
          // Screen readers read a live region out when it appears.
          expect(
            find.ancestor(
              of: message,
              matching: find.byWidgetPredicate(
                (w) => w is Semantics && (w.properties.liveRegion ?? false),
              ),
            ),
            findsOneWidget,
          );
          expect(find.text(copy.settings), findsNothing);
          // It doesn't go away by itself.
          await tester.pump(const Duration(seconds: 30));
          expect(message, findsOneWidget);

          await tester.tap(find.text(copy.retry));
          await settle(tester);
          expect(message, findsOneWidget, reason: 'still busy');
          services.camera.failure = null;
          await tester.tap(find.text(copy.retry));
          await settle(tester);
          expect(message, findsNothing);
          expect(find.byKey(FakeLiveCamera.previewKey), findsOneWidget);
          expect(heard, [copy.announced.first]);
        });

        for (final (size, scale) in [
          (const Size(320, 640), 2.0),
          (const Size(390, 844), 1.5),
          (const Size(390, 844), 2.0),
          (const Size(390, 844), .8),
        ]) {
          testWidgets('at ${(scale * 100).round()}% on ${size.width} wide', (
            tester,
          ) async {
            await _open(
              tester,
              locale: locale,
              themeMode: mode,
              size: size,
              scale: scale,
            );
            for (final middle in [copy.pause, copy.resume]) {
              expect(tester.takeException(), isNull);
              final rects = [
                for (final l in [copy.end, middle, copy.ask])
                  tester.getRect(find.text(l)),
              ];
              final screen = Offset.zero & size;
              for (final (i, r) in rects.indexed) {
                expect(screen.contains(r.topLeft), isTrue);
                expect(screen.contains(r.bottomRight), isTrue);
                for (final other in rects.skip(i + 1)) {
                  expect(r.overlaps(other), isFalse);
                }
              }
              expect({
                for (final l in [copy.end, middle, copy.ask])
                  _baseline(tester, l).toStringAsFixed(1),
              }, hasLength(scale <= 1 ? 1 : greaterThan(0)));
              final circles = [
                for (final i in [
                  AppIcons.cross,
                  middle == copy.pause ? AppIcons.pause : AppIcons.play,
                  AppIcons.liveMic,
                  AppIcons.liveBack,
                ])
                  tester.getRect(_circle(i)),
              ];
              for (final (i, r) in circles.indexed) {
                expect(r.shortestSide, greaterThanOrEqualTo(48));
                for (final other in circles.skip(i + 1)) {
                  expect(r.overlaps(other), isFalse);
                }
              }
              if (middle == copy.pause) {
                await tester.tap(find.text(copy.pause));
                await settle(tester);
              }
            }
          });
        }
      });
    }
  }

  testWidgets('the picture fills the screen and is never darkened as a whole', (
    tester,
  ) async {
    await _open(tester, themeMode: ThemeMode.dark);
    expect(
      tester.getRect(find.byKey(FakeLiveCamera.previewKey)),
      Offset.zero & const Size(390, 844),
    );
  });

  testWidgets('the picture is cropped to fill, not stretched', (tester) async {
    setScreenSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      const Center(
        child: CoverPreview(size: Size(720, 1280), child: Placeholder()),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byType(Placeholder));
    final corner = box.localToGlobal(box.size.bottomRight(Offset.zero)) -
        box.localToGlobal(Offset.zero);
    expect(corner.dy, closeTo(844, .1));
    expect(corner.dx / corner.dy, closeTo(720 / 1280, .001));
  });

  testWidgets('without a torch there is no flashlight button', (tester) async {
    await _open(tester, prepare: (c) => c.hasTorch = false);
    expect(_icon(AppIcons.flashlight), findsNothing);
    expect(tester.getCenter(_circle(AppIcons.liveBack)), const Offset(48, 60));
  });

  testWidgets('Ask only covers the camera message for a moment', (
    tester,
  ) async {
    await _open(
      tester,
      prepare: (c) => c.failure = const CameraUnavailable('busy'),
    );
    await tester.tap(find.text('Ask'));
    await settle(tester);
    await tester.tap(find.text('Ask'));
    await settle(tester);
    expect(find.text("Asking isn't available yet."), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text("Asking isn't available yet."), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('every icon has a 2 px line, whatever its size', (tester) async {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(390, 844), 2.0),
    ]) {
      await _open(tester, size: size, scale: scale);
      final sizes = <double>{};
      for (final paused in [false, true]) {
        for (final e in find.byType(LiveIcon).evaluate()) {
          final icon = e.widget as LiveIcon;
          final file = File(icon.asset).readAsStringSync();
          expect(file, contains('viewBox="0 0 24 24"'), reason: icon.asset);
          final loader = tester
              .widget<SvgPicture>(
                find.descendant(
                  of: find.byWidget(icon),
                  matching: find.byType(SvgPicture),
                ),
              )
              .bytesLoader as LiveIconLoader;
          final drawn = loader.provideSvg(
            ByteData.sublistView(File(icon.asset).readAsBytesSync()),
          );
          final lines = RegExp('stroke-width="([^"]*)"').allMatches(drawn);
          expect(lines, isNotEmpty);
          for (final line in lines) {
            expect(
              double.parse(line[1]!) * e.size!.width / 24,
              closeTo(2, .001),
              reason: icon.asset,
            );
          }
          sizes.add(e.size!.width);
        }
        if (!paused) {
          await tester.tap(find.text('Pause'));
          await settle(tester);
        }
      }
      expect(sizes.length, greaterThan(1));
    }
  });

  testWidgets('on a tablet the controls keep their size, in the middle', (
    tester,
  ) async {
    await _open(tester, size: const Size(1024, 1366));
    expect(tester.getSize(_circle(AppIcons.pause)), const Size.square(80));
    expect(tester.getCenter(_circle(AppIcons.pause)).dx, 512);
    final end = tester.getRect(_circle(AppIcons.cross));
    final ask = tester.getRect(_circle(AppIcons.liveMic));
    expect(ask.right - end.left, TcSizes.contentMaxWidth);
    expect(end.width, 64);
  });

  testWidgets('safe areas push the controls in', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 48 * 3);
    addTearDown(tester.view.resetPadding);
    await _open(tester);
    expect(tester.getTopLeft(_circle(AppIcons.liveBack)).dy, 59 + 8);
    expect(
      tester.getBottomLeft(find.text('End')).dy,
      lessThanOrEqualTo(844 - 48),
    );
  });

  testWidgets('the app in the background: camera closed, then back', (
    tester,
  ) async {
    final services = await _open(tester);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    expect(services.camera.isOpen, isFalse);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    expect(services.camera.isOpen, isTrue);
    expect(find.byKey(FakeLiveCamera.previewKey), findsOneWidget);
  });

  testWidgets('Pause is off when the camera is refused', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(
      tester,
      prepare: (c) => c.failure = const CameraPermissionDenied(),
    );
    final pause =
        tester.getSemantics(find.bySemanticsLabel('Pause')).getSemanticsData();
    expect(pause.flagsCollection.isEnabled, ui.Tristate.isFalse);
    handle.dispose();
  });

  group('Navigation', () {
    Future<TestHarness> app(
      WidgetTester tester,
      String route, [
      Locale locale = const Locale('en'),
    ]) async {
      final services = await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: route, locale: locale);
      return services;
    }

    for (final (locale, copy) in [
      (const Locale('en'), _en),
      (const Locale('ar'), _ar),
    ]) {
      for (final entry in ['Live tab', 'Ask AI Live']) {
        for (final leave in ['Back', 'End', 'the phone\'s back']) {
          testWidgets('$entry opens it, $leave returns Home ($locale)', (
            tester,
          ) async {
            final services = await app(tester, RouteNames.home, locale);
            await tester.tap(
              find.text(entry == 'Live tab' ? copy.live : copy.askAi),
            );
            await settle(tester);
            expect(find.byType(LiveAssistView), findsOneWidget);
            expect(services.camera.isOpen, isTrue);
            switch (leave) {
              case 'Back':
                await tester.tap(_icon(AppIcons.liveBack));
              case 'End':
                await tester.tap(find.text(copy.end));
              default:
                await tester.binding.handlePopRoute();
            }
            await settle(tester);
            expect(find.byType(LiveAssistView), findsNothing);
            expect(find.byType(HomeView), findsOneWidget);
            expect(services.camera.isOpen, isFalse);
          });
        }
      }
    }

    for (final (route, screen) in [
      (RouteNames.profile, ProfileView),
      (RouteNames.bookings, BookingsView),
    ]) {
      testWidgets('the Live tab on $screen returns there', (tester) async {
        await app(tester, route);
        await tester.tap(find.text('Live'));
        await settle(tester);
        expect(find.byType(LiveAssistView), findsOneWidget);
        await tester.tap(find.text('End'));
        await settle(tester);
        expect(find.byType(screen), findsOneWidget);
      });
    }

    testWidgets('a double tap, or both entries, open it once', (tester) async {
      final services = await app(tester, RouteNames.home);
      await tester.tap(find.text('Ask AI Live'));
      await tester.tap(find.text('Ask AI Live'), warnIfMissed: false);
      await tester.tap(find.text('Live'), warnIfMissed: false);
      await settle(tester);
      expect(find.byType(LiveAssistView, skipOffstage: false), findsOneWidget);
      expect(services.camera.log, ['start']);
      await tester.tap(find.text('End'));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('leaving while the camera opens works', (tester) async {
      final services = await setUpServices(tester);
      services.camera.hold = Completer();
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.home);
      await tester.tap(find.text('Ask AI Live'));
      await settle(tester);
      await tester.tap(_icon(AppIcons.liveBack));
      await settle(tester);
      expect(find.byType(LiveAssistView), findsNothing);
      services.camera.hold!.complete();
      await settle(tester);
      expect(services.camera.isOpen, isFalse);
    });

    testWidgets('off in release: no entry, no route', (tester) async {
      LiveAssistFeature.simulateRelease = true;
      final services = await app(tester, RouteNames.home);
      await tester.tap(find.text('Ask AI Live'));
      await tester.tap(find.text('Live'));
      await settle(tester);
      expect(find.byType(LiveAssistView), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
      expect(services.camera.log, isEmpty);
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: RouteNames.liveAssist),
        ),
        isNull,
      );
    });
  });

  testWidgets('back from Settings without the camera: the message again', (
    tester,
  ) async {
    final services = await _open(
      tester,
      prepare: (c) => c.failure = const CameraPermissionDenied(),
    );
    services.permissions.states[AppPermission.camera] =
        AppPermissionState.notAllowed;
    final message = find.text('Camera access is off. Turn it on in Settings.');
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(message, findsNothing);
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
    expect(message, findsOneWidget);
    expect(services.camera.log, ['start'], reason: 'not opened again');
  });

  testWidgets('back from Settings with the camera allowed starts it', (
    tester,
  ) async {
    final services = await _open(
      tester,
      prepare: (c) => c.failure = const CameraPermissionDenied(),
    );
    services.camera.failure = null;
    services.permissions.states[AppPermission.camera] =
        AppPermissionState.allowed;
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
    expect(find.byKey(FakeLiveCamera.previewKey), findsOneWidget);
    expect(
      find.text('Camera access is off. Turn it on in Settings.'),
      findsNothing,
    );
  });
}
