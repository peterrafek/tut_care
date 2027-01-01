import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_images.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/trip_map/views/trip_map_view.dart';
import 'package:tut_care/presention/trip_map/views_model/trip_route.dart';

import '../../helpers/pump_app.dart';

/// Plate, make and colour, driver, rating, button, delay, its cause, total.
/// The Arabic frames keep the map's labels and the button in English.
const _copy = {
  'en': [
    'XYZ-7842',
    'Škoda . White',
    'Ahmed Ali',
    '5.0',
    'Your booking',
    '9 min',
    'Heavy traffic',
    '40 min',
  ],
  'ar': [
    'ق ت ن-7842',
    'سكودا . ابيض',
    'احمد علي',
    '5.0',
    'Your booking',
    '9 min',
    'Heavy traffic',
    '40 min',
  ],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.tripMap,
}) async {
  await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
}

Rect _of(WidgetTester tester, Finder finder) => tester.getRect(finder);

Finder _image(String asset) => find.image(AssetImage(asset));

Finder get _panelButton => find.byType(TcButton);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = _copy[locale.languageCode]!;

      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('card colours, ink and direction', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(TcButton));
          final c = ctx.tcColors;
          final dark = mode == ThemeMode.dark;
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            c.bgSurfaceRaised,
          );
          // Pure black on the light card, pure white on the dark one.
          final ink = dark ? Colors.white : Colors.black;
          for (final text in copy.take(4)) {
            expect(
              tester.widget<Text>(find.text(text)).style!.color,
              ink,
              reason: text,
            );
          }
          final button = tester.widget<TcButton>(_panelButton);
          expect(button.variant, TcButtonVariant.primary);
        });

        testWidgets(
          'the car is at the end, the plate and driver at the start',
          (tester) async {
            await _open(tester, locale: locale, themeMode: mode);
            final car = _of(tester, _image(AppImages.tripCar));
            final photo = _of(tester, _image(AppImages.tripDriver));
            final plate = _of(tester, find.text(copy[0]));
            if (arabic) {
              expect(car.right, lessThan(plate.left));
              expect(390 - photo.right, 17);
              expect(car.left, 20);
            } else {
              expect(car.left, greaterThan(plate.right));
              expect(photo.left, 17);
              expect(390 - car.right, 20);
            }
          },
        );
      });
    }
  }

  group('The card', () {
    testWidgets('matches the English frame', (tester) async {
      await _open(tester);
      final button = _of(tester, _panelButton);
      expect(button.left, 22);
      expect(button.width, 342);
      expect(button.height, 56);
      final photo = _of(tester, _image(AppImages.tripDriver));
      expect(photo.size, const Size(60, 60));
      // Frame: photo top 889, button top 985.
      expect(button.top - photo.top, closeTo(96, 2));
      final car = _of(tester, _image(AppImages.tripCar));
      expect(car.size, const Size(148, 78));
      // Frame: car top 784, button top 985.
      expect(button.top - car.top, closeTo(201, 2));
      expect(_of(tester, find.text('Ahmed Ali')).left, closeTo(89, 1));
    });

    testWidgets('the light card fades in over the map', (tester) async {
      await _open(tester);
      final fade = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.gradient is LinearGradient)
          .toList();
      expect(fade, hasLength(1));
      final colors = (fade.single.gradient! as LinearGradient).colors;
      expect(colors.first.a, closeTo(0.89, 0.01));
      expect(colors.last.a, 1);
    });

    testWidgets('the dark card is solid', (tester) async {
      await _open(tester, themeMode: ThemeMode.dark);
      final fade = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.gradient is LinearGradient);
      expect((fade.gradient! as LinearGradient).colors.first.a, 1);
    });
  });

  group('The map', () {
    testWidgets('is a real map with the route in traffic colours', (
      tester,
    ) async {
      await _open(tester);
      expect(find.byType(FlutterMap), findsOneWidget);
      final lines =
          tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;
      final route = TripRoute.designSample();
      expect(lines, hasLength(route.segments.length));
      expect(lines.map((l) => l.color).toSet(), hasLength(3));
      expect(lines.first.points, route.segments.first.points);
    });

    testWidgets('has the driver, the pickup and the two labels', (
      tester,
    ) async {
      await _open(tester);
      final markers =
          tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;
      expect(markers, hasLength(4));
      final route = TripRoute.designSample();
      expect(markers[0].point, route.start);
      expect(markers[1].point, route.end);
    });

    testWidgets('is not mirrored in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final direction = tester.widget<Directionality>(
        find
            .ancestor(
              of: find.byType(FlutterMap),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(direction.textDirection, ui.TextDirection.ltr);
    });

    testWidgets('can be dragged', (tester) async {
      await _open(tester);
      final before = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(
        before.options.interactionOptions.flags & InteractiveFlag.drag,
        isNot(0),
      );
      expect(
        before.options.interactionOptions.flags & InteractiveFlag.rotate,
        0,
      );
    });
  });

  group('Behaviour', () {
    testWidgets('Back returns to the screen before', (tester) async {
      await _open(tester, route: RouteNames.home);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.tripMap);
      await settle(tester);
      expect(find.byType(TripMapView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(TripMapView), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('Your booking opens the booking', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Your booking'));
      await settle(tester);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide in every language', (tester) async {
        for (final language in AppLanguage.values) {
          await _open(tester, locale: language.locale, size: Size(w, 844));
          expect(tester.takeException(), isNull, reason: language.code);
        }
      });
    }

    testWidgets('the card does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        _of(tester, _panelButton).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(320, 640));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.tripMap,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$locale');
        }
      });
    }
  });

  testWidgets('the map credit never covers Back', (tester) async {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      await _open(tester, locale: locale);
      final credit = tester.getRect(
        find
            .descendant(
              of: find.byType(SimpleAttributionWidget),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      final back = tester.getCenter(
        find
            .bySemanticsLabel(locale.languageCode == 'ar' ? 'رجوع' : 'Back')
            .first,
      );
      expect(credit.contains(back), isFalse, reason: '$locale');
      expect((credit.center.dx < 195) == (back.dx > 195), isTrue);
    }
  });

  group('Accessibility', () {
    testWidgets('tap targets are at least 48 × 48 and labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('the map, car and driver are each read as one thing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        find.bySemanticsLabel('9 min · Heavy traffic, 40 min'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('XYZ-7842, Škoda . White'), findsOneWidget);
      expect(find.bySemanticsLabel('Ahmed Ali, 5.0'), findsOneWidget);
      handle.dispose();
    });
  });
}
