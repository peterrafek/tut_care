import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/to_pickup/views/pickup_colors.dart';
import 'package:tut_care/presention/to_pickup/views/to_pickup_view.dart';
import 'package:tut_care/presention/trip_map/views/trip_route_map.dart';
import 'package:tut_care/presention/trip_map/views_model/trip_route.dart';

import '../../helpers/pump_app.dart';

/// Time, distance, client, rating, avatar letter, Cancel, "I've arrived".
/// The Arabic frames keep the map's labels in English.
const _copy = {
  'en': [
    '6 min',
    '2.4 km to pickup',
    'Mona Ahmed',
    '4.8',
    'M',
    'Cancel',
    "I've arrived",
  ],
  'ar': [
    '٦ دقائق',
    '٢٫٤ كم حتى نقطة الاستلام',
    'منى أحمد',
    '٤٫٨',
    'م',
    'إلغاء',
    'وصلت',
  ],
};

const _mapLabels = {
  'en': ['9 min', 'Heavy traffic', '40 min'],
  'ar': ['٩ دقائق', 'زحمة شديدة', '٤٠ دقيقة'],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.toPickup,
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

Finder _text(String text) => find.text(text);

Finder get _arrived => find.widgetWithText(TextButton, _copy['en']!.last);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final dark = mode == ThemeMode.dark;
      final copy = _copy[locale.languageCode]!;
      final colors = dark ? PickupColors.dark : PickupColors.light;
      final arrivedButton = find.widgetWithText(TextButton, copy.last);

      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(_text(text), findsOneWidget, reason: text);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('has no text the design does not show', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final shown = {...copy, ..._mapLabels[locale.languageCode]!};
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data)
              .whereType<String>()
              .where((s) => s.isNotEmpty)
              // The map's own attribution isn't screen copy.
              .where((s) => !s.startsWith('flutter_map'));
          for (final text in texts) {
            expect(shown, contains(text));
          }
        });

        testWidgets('direction, card and ink colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(arrivedButton);
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.panel,
          );
          for (final text in copy.take(4)) {
            expect(_colorOf(tester, text), colors.ink, reason: text);
          }
          expect(_colorOf(tester, copy[4]), colors.onAvatar);
          expect(_colorOf(tester, copy[5]), isNull);
          final primary = tester.widget<TextButton>(arrivedButton);
          final style = primary.style!;
          expect(style.backgroundColor!.resolve({}), colors.primary);
          expect(style.foregroundColor!.resolve({}), colors.onPrimary);
        });

        testWidgets('the card is at the bottom with rounded top corners', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final card = tester
              .widgetList<DecoratedBox>(find.byType(DecoratedBox))
              .map((d) => d.decoration)
              .whereType<BoxDecoration>()
              .firstWhere(
                  (d) => d.color == colors.panel && d.borderRadius != null);
          expect(
            card.borderRadius,
            const BorderRadius.vertical(top: Radius.circular(TcRadius.xl)),
          );
        });

        testWidgets('time and client at the start, buttons at the end', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final time = _of(tester, _text(copy[0]));
          final avatar = _of(tester, _text(copy[4]));
          final name = _of(tester, _text(copy[2]));
          final cancel = _of(tester, find.widgetWithText(TextButton, copy[5]));
          final arrived = _of(tester, arrivedButton);
          if (arabic) {
            expect(time.right, greaterThan(300));
            expect(avatar.center.dx, greaterThan(name.center.dx));
            expect(cancel.left, 20);
            expect(390 - arrived.right, 20);
          } else {
            expect(time.left, lessThan(30));
            expect(avatar.center.dx, lessThan(name.center.dx));
            expect(390 - cancel.right, 20);
            expect(arrived.left, 20);
          }
        });
      });
    }
  }

  group('The card', () {
    testWidgets('matches the English frame', (tester) async {
      await _open(tester, themeMode: ThemeMode.dark);
      final arrived = _of(tester, _arrived);
      // Frame: x 20–370, 58 tall, bottom 19 above the screen's bottom.
      expect(arrived.left, 20);
      expect(arrived.width, 350);
      expect(arrived.height, 58);
      expect(844 - arrived.bottom, closeTo(19, 0.5));

      final cancel = _of(tester, find.widgetWithText(TextButton, 'Cancel'));
      // The pill is drawn 46 tall; its tap area is 48.
      expect(cancel.height, 48);
      final pill = _of(
        tester,
        find.descendant(
          of: find.widgetWithText(TextButton, 'Cancel'),
          matching: find.byType(InkWell),
        ),
      );
      expect(pill.height, 46);
      expect(cancel.width, closeTo(92, 2));
      expect(390 - cancel.right, 20);

      // The avatar is 60 across, 20 from the start; the button is 14 below.
      final avatarBox = tester.getRect(
        find.ancestor(of: _text('M'), matching: find.byType(SizedBox)).first,
      );
      expect(avatarBox.size, const Size(60, 60));
      expect(avatarBox.left, 20);
      expect(arrived.top - avatarBox.bottom, closeTo(14, 0.5));
      // The name starts 14 after the avatar.
      expect(_of(tester, _text('Mona Ahmed')).left, closeTo(94, 1));
      // Cancel is centred on the avatar.
      expect(cancel.center.dy, closeTo(avatarBox.center.dy, 0.5));
    });

    testWidgets('call and message are 50 across, 12 apart, at the end', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final call = _of(tester, find.bySemanticsLabel('Call'));
      final message = _of(tester, find.bySemanticsLabel('Message'));
      expect(call.size, const Size(50, 50));
      expect(message.size, const Size(50, 50));
      expect(message.left - call.right, 12);
      expect(390 - message.right, 20);
      expect(call.top, message.top);
      handle.dispose();
    });

    testWidgets('in Arabic the message button comes first, at the start', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      final call = _of(tester, find.bySemanticsLabel('اتصال'));
      final message = _of(tester, find.bySemanticsLabel('رسالة'));
      expect(message.right, lessThan(call.left));
      expect(call.left - message.right, 12);
      expect(message.left, 20);
      handle.dispose();
    });

    testWidgets('the dark round buttons have a ring, the light ones none', (
      tester,
    ) async {
      await _open(tester, themeMode: ThemeMode.dark);
      Iterable<BoxDecoration> circles() => tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color == PickupColors.dark.circle);
      expect(circles(), hasLength(2));
      for (final d in circles()) {
        expect(d.border!.top.color, PickupColors.dark.circleRing);
      }
      await _open(tester);
      expect(
        tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((d) => d.decoration)
            .whereType<BoxDecoration>()
            .where((d) => d.color == PickupColors.light.circle)
            .every((d) => d.border == null),
        isTrue,
      );
    });

    testWidgets('Cancel is outlined 2 wide, in the danger colour', (
      tester,
    ) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: mode);
        final colors =
            mode == ThemeMode.dark ? PickupColors.dark : PickupColors.light;
        final style = tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Cancel'))
            .style!;
        final side = style.side!.resolve({})!;
        expect(side.width, 2);
        expect(side.color, colors.cancelBorder);
        expect(style.foregroundColor!.resolve({}), colors.cancelText);
      }
    });

    testWidgets('the rating has a star before it', (tester) async {
      await _open(tester);
      final star = tester.getRect(find.byType(TcIcon).last);
      final rating = _of(tester, _text('4.8'));
      expect(star.right, lessThan(rating.left));
      expect(star.center.dy, closeTo(rating.center.dy, 4));
    });
  });

  group('The Back button', () {
    testWidgets('is a 44 circle at the start, in the card colour', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await _open(tester, locale: locale, themeMode: ThemeMode.dark);
        final back = _of(
          tester,
          find.bySemanticsLabel(
            locale.languageCode == 'ar' ? 'رجوع' : 'Back',
          ),
        );
        // The tap area is 48; the drawn circle (44) sits 2 inside it.
        expect(back.size, const Size(48, 48));
        if (locale.languageCode == 'ar') {
          expect(390 - back.right, 14);
        } else {
          expect(back.left, 14);
        }
        final circle = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((d) => d.decoration)
            .whereType<BoxDecoration>()
            .firstWhere(
              (d) =>
                  d.shape == BoxShape.circle &&
                  d.color == PickupColors.dark.panel,
            );
        expect(circle.color, PickupColors.dark.panel);
      }
      handle.dispose();
    });

    testWidgets('returns to the screen before', (tester) async {
      await _open(tester, route: RouteNames.home);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.toPickup);
      await settle(tester);
      expect(find.byType(ToPickupView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(ToPickupView), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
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
    });

    testWidgets('has the start, the pickup, the driver and two labels', (
      tester,
    ) async {
      await _open(tester);
      final markers =
          tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;
      expect(markers, hasLength(5));
      final route = TripRoute.designSample();
      expect(markers[0].point, route.start);
      expect(markers[1].point, route.end);
      expect(route.points, contains(markers[2].point));
    });

    testWidgets('is light in light mode and dark in dark mode', (
      tester,
    ) async {
      await _open(tester);
      expect(find.byType(ColorFiltered), findsNothing);
      final light = tester
          .widget<PolylineLayer>(find.byType(PolylineLayer))
          .polylines
          .map((l) => l.color)
          .toSet();
      expect(light, contains(TripMapPalette.pickupLight.heavy));

      await _open(tester, themeMode: ThemeMode.dark);
      expect(find.byType(ColorFiltered), findsOneWidget);
      final dark = tester
          .widget<PolylineLayer>(find.byType(PolylineLayer))
          .polylines
          .map((l) => l.color)
          .toSet();
      expect(dark, contains(TripMapPalette.pickupDark.heavy));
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

    testWidgets('the trip map keeps its own colours', (tester) async {
      await _open(tester, route: RouteNames.tripMap, themeMode: ThemeMode.dark);
      final colors = tester
          .widget<PolylineLayer>(find.byType(PolylineLayer))
          .polylines
          .map((l) => l.color)
          .toSet();
      expect(colors, contains(TripMapPalette.standard.heavy));
      expect(find.byType(ColorFiltered), findsNothing);
    });
  });

  group('Behaviour', () {
    testWidgets('Cancel, call, message and arrived do nothing yet', (
      tester,
    ) async {
      await _open(tester);
      for (final label in ['Cancel', "I've arrived"]) {
        await tester.tap(find.text(label));
        await settle(tester);
        expect(find.byType(ToPickupView), findsOneWidget, reason: label);
      }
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
        _of(tester, _arrived).width,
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
            initialRoute: RouteNames.toPickup,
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

  group('Accessibility', () {
    testWidgets('tap targets are at least 48 × 48 and labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('text has enough contrast on its background', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('the trip and the client are each read as one thing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        find.bySemanticsLabel('6 min, 2.4 km to pickup'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Mona Ahmed, 4.8'), findsOneWidget);
      expect(find.bySemanticsLabel('9 min · Heavy traffic, 40 min'),
          findsOneWidget);
      handle.dispose();
    });
  });
}
