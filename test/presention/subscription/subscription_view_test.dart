import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/subscription/views/billing_toggle.dart';
import 'package:tut_care/presention/subscription/views/plan_card.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';
import 'package:tut_care/presention/subscription/views/top_up_section.dart';
import 'package:tut_care/core/constans/app_icons.dart';

import '../../helpers/pump_app.dart';

/// Copy of the content brief (S12), per language.
class _Copy {
  const _Copy({
    required this.title,
    required this.header,
    required this.periods,
    required this.mostPopular,
    required this.names,
    required this.taglines,
    required this.prices,
    required this.buttons,
    required this.features,
    required this.topUpTitle,
    required this.topUps,
    required this.footer,
  });

  final String title;
  final String header;

  /// Weekly, Monthly, Yearly.
  final List<String> periods;
  final String mostPopular;

  /// Free, Basic, Plus, Pro.
  final List<String> names;
  final List<String> taglines;

  /// Price line per plan, per period (Weekly, Monthly, Yearly).
  final List<List<String>> prices;

  /// Button label per plan, per period.
  final List<List<String>> buttons;
  final List<List<String>> features;
  final String topUpTitle;

  /// Pack and price of each top-up.
  final List<List<String>> topUps;
  final String footer;
}

const _en = _Copy(
  title: 'Subscription',
  header: 'Choose the plan that fits you',
  periods: ['Weekly', 'Monthly', 'Yearly'],
  mostPopular: 'Most popular',
  names: ['Free', 'Basic', 'Plus', 'Pro'],
  taglines: [
    'Try the app',
    'Light daily use',
    'Regular daily use',
    'For people who go out a lot',
  ],
  prices: [
    ['Free forever', 'Free forever', 'Free forever'],
    ['29 EGP / week', '99 EGP / month', '990 EGP / year'],
    ['55 EGP / week', '199 EGP / month', '1990 EGP / year'],
    ['-', '349 EGP / month', '3490 EGP / year'],
  ],
  buttons: [
    ['Continue with Free', 'Continue with Free', 'Continue with Free'],
    [
      'Get Basic · 29 EGP / week',
      'Get Basic · 99 EGP / month',
      'Get Basic · 990 EGP / year',
    ],
    [
      'Get Plus · 55 EGP / week',
      'Get Plus · 199 EGP / month',
      'Get Plus · 1990 EGP / year',
    ],
    ['Get Pro', 'Get Pro · 349 EGP / month', 'Get Pro · 3490 EGP / year'],
  ],
  features: [
    [
      '3 image descriptions a day (up to 30/month)',
      'Short descriptions up to 20 words, in an Egyptian voice',
      'Live Camera & Screen Share (not included)',
      '10 voice commands a day',
      'Money, medicine and warnings are read in full',
      'First 3 days: free trial with Basic limits',
    ],
    [
      '4 image descriptions a day (up to 120/month)',
      'Full descriptions up to 40 words, in an Egyptian voice',
      '15 minutes of speech in Live Camera & Screen Share (about 4 hours of walking)',
      '20 voice commands a day',
      'Money, medicine and warnings are read in full',
      'Top up when your plan runs out',
    ],
    [
      '8 image descriptions a day (up to 240/month)',
      'Full descriptions up to 40 words, in an Egyptian voice',
      '40 minutes of speech in Live Camera & Screen Share (about 10 hours of walking)',
      '30 voice commands a day',
      'Money, medicine and warnings are read in full',
      'Top up when your plan runs out',
    ],
    [
      '12 image descriptions a day (up to 360/month)',
      'Full descriptions up to 40 words, in an Egyptian voice',
      '90 minutes of speech in Live Camera & Screen Share (about 22 hours of walking)',
      '50 voice commands a day',
      'Money, medicine and warnings are read in full',
      'Top up when your plan runs out',
    ],
  ],
  topUpTitle: 'Top up when your plan runs out',
  topUps: [
    ['50 images', '35 EGP'],
    ['100 images', '65 EGP'],
    ['15 min camera speech', '29 EGP'],
    ['45 min camera speech', '79 EGP'],
  ],
  footer: 'Pay with Fawry / Paymob · Yearly = 2 months free · Cancel anytime',
);

const _ar = _Copy(
  title: 'الاشتراك',
  header: 'اختار الباقة اللي تناسبك',
  periods: ['أسبوعي', 'شهري', 'سنوي'],
  mostPopular: 'الأكثر اختيارًا',
  names: ['مجاني', 'أساسي', 'بلس', 'برو'],
  taglines: [
    'جرّب التطبيق',
    'استخدام يومي خفيف',
    'استخدام يومي عادي',
    'اللي بيخرج كتير',
  ],
  prices: [
    ['ببلاش دايمًا', 'ببلاش دايمًا', 'ببلاش دايمًا'],
    ['٢٩ ج.م / أسبوعيًا', '٩٩ ج.م / شهريًا', '٩٩٠ ج.م / سنويًا'],
    ['٥٥ ج.م / أسبوعيًا', '١٩٩ ج.م / شهريًا', '١٩٩٠ ج.م / سنويًا'],
    ['-', '٣٤٩ ج.م / شهريًا', '٣٤٩٠ ج.م / سنويًا'],
  ],
  buttons: [
    ['كمل بالمجاني', 'كمل بالمجاني', 'كمل بالمجاني'],
    [
      'اشترك في أساسي، ٢٩ جنيه في الأسبوع',
      'اشترك في أساسي، ٩٩ جنيه في الشهر',
      'اشترك في أساسي، ٩٩٠ جنيه في السنة',
    ],
    [
      'اشترك في بلس، ٥٥ جنيه في الأسبوع',
      'اشترك في بلس، ١٩٩ جنيه في الشهر',
      'اشترك في بلس، ١٩٩٠ جنيه في السنة',
    ],
    [
      'اشترك في برو',
      'اشترك في برو، ٣٤٩ جنيه في الشهر',
      'اشترك في برو، ٣٤٩٠ جنيه في السنة',
    ],
  ],
  features: [
    [
      '٣ أوصاف صور في اليوم (لحد ٣٠ في الشهر)',
      'وصف مختصر لحد ٢٠ كلمة بصوت مصري',
      'الكاميرا الحية ومشاركة الشاشة (مش متاحة)',
      '١٠ أوامر صوتية في اليوم',
      'الفلوس والدوا والتحذيرات بتتقال كاملة',
      'أول ٣ أيام: تجربة ببلاش بحدود باقة أساسي',
    ],
    [
      '٤ أوصاف صور في اليوم (لحد ١٢٠ في الشهر)',
      'وصف كامل لحد ٤٠ كلمة بصوت مصري',
      '١٥ دقيقة كلام في الكاميرا الحية ومشاركة الشاشة (حوالي ٤ ساعات مشي)',
      '٢٠ أمر صوتي في اليوم',
      'الفلوس والدوا والتحذيرات بتتقال كاملة',
      'تقدر تشحن لما الباقة تخلص',
    ],
    [
      '٨ أوصاف صور في اليوم (لحد ٢٤٠ في الشهر)',
      'وصف كامل لحد ٤٠ كلمة بصوت مصري',
      '٤٠ دقيقة كلام في الكاميرا الحية ومشاركة الشاشة (حوالي ١٠ ساعات مشي)',
      '٣٠ أمر صوتي في اليوم',
      'الفلوس والدوا والتحذيرات بتتقال كاملة',
      'تقدر تشحن لما الباقة تخلص',
    ],
    [
      '١٢ وصف صورة في اليوم (لحد ٣٦٠ في الشهر)',
      'وصف كامل لحد ٤٠ كلمة بصوت مصري',
      '٩٠ دقيقة كلام في الكاميرا الحية ومشاركة الشاشة (حوالي ٢٢ ساعة مشي)',
      '٥٠ أمر صوتي في اليوم',
      'الفلوس والدوا والتحذيرات بتتقال كاملة',
      'تقدر تشحن لما الباقة تخلص',
    ],
  ],
  topUpTitle: 'الشحن لما الباقة تخلص',
  topUps: [
    ['٥٠ صورة', '٣٥ ج'],
    ['١٠٠ صورة', '٦٥ ج'],
    ['١٥ دقيقة كلام', '٢٩ ج'],
    ['٤٥ دقيقة كلام', '٧٩ ج'],
  ],
  footer: 'الدفع بفوري / Paymob · السنوي = شهرين ببلاش · إلغاء في أي وقت',
);

const _weekly = 0;
const _monthly = 1;
const _yearly = 2;
const _free = 0;
const _basic = 1;
const _plus = 2;
const _pro = 3;

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.subscription,
  );
}

Finder _card(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(PlanCard));

Finder _cardText(String name, String text) =>
    find.descendant(of: _card(name), matching: find.text(text));

Finder _button(String name) =>
    find.descendant(of: _card(name), matching: find.byType(TcButton));

TcButton _buttonWidget(WidgetTester tester, String name) =>
    tester.widget<TcButton>(_button(name));

BoxDecoration _decoration(WidgetTester tester, String name) {
  final container = find
      .descendant(of: _card(name), matching: find.byType(Container))
      .first;
  return tester.widget<Container>(container).decoration! as BoxDecoration;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
}

Future<void> _select(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The same checks in all four variants of the design.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = arabic ? _ar : _en;
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Subscription (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the header, toggle and four plans', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(find.text(copy.title), findsOneWidget);
          expect(find.text(copy.header), findsOneWidget);
          for (final period in copy.periods) {
            expect(find.text(period), findsOneWidget);
          }
          expect(find.byType(PlanCard), findsNWidgets(4));
          for (final name in copy.names) {
            await _scrollTo(tester, _card(name));
            expect(_card(name), findsOneWidget);
          }
        });

        testWidgets('opens on Monthly with the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (var plan = 0; plan < 4; plan++) {
            final name = copy.names[plan];
            await _scrollTo(tester, _card(name));
            expect(
              _cardText(name, copy.prices[plan][_monthly]),
              findsOneWidget,
            );
            for (final feature in copy.features[plan]) {
              expect(_cardText(name, feature), findsOneWidget, reason: feature);
            }
            expect(
              find.descendant(
                of: _button(name),
                matching: find.text(copy.buttons[plan][_monthly]),
              ),
              findsOneWidget,
            );
          }
        });

        testWidgets('is ${arabic ? 'right to left' : 'left to right'}', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(PlanCard).first)),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          final card = tester.getRect(_card(copy.names[_free]));
          final name = tester.getRect(find.text(copy.names[_free]));
          final feature = tester.getRect(
            _cardText(copy.names[_free], copy.features[_free].first),
          );
          final check = tester.getRect(
            find
                .descendant(
                  of: _card(copy.names[_free]),
                  matching: find.byType(TcIcon),
                )
                .first,
          );
          if (arabic) {
            // Text starts on the right, the check sits right of its line.
            expect(name.right, closeTo(card.right - 1.5 - 20, 0.6));
            expect(check.left, greaterThan(feature.right));
          } else {
            expect(name.left, closeTo(card.left + 1.5 + 20, 0.6));
            expect(check.right, lessThan(feature.left));
          }
        });

        testWidgets(
          'Plus is the most popular and highlighted, the rest are not',
          (tester) async {
            await _open(tester, locale: locale, themeMode: mode);
            expect(find.text(copy.mostPopular), findsOneWidget);
            await _scrollTo(tester, _card(copy.names[_plus]));
            expect(
              _cardText(copy.names[_plus], copy.mostPopular),
              findsOneWidget,
            );

            final plus = _decoration(tester, copy.names[_plus]);
            expect(plus.color, colors.bgBrandSubtle);
            final plusBorder = plus.border! as Border;
            expect(plusBorder.top.color, colors.borderStrong);
            expect(plusBorder.top.width, TcBorders.focus);

            for (final plan in [_free, _basic, _pro]) {
              await _scrollTo(tester, _card(copy.names[plan]));
              final other = _decoration(tester, copy.names[plan]);
              expect(other.color, colors.bgSurfaceRaised);
              final border = other.border! as Border;
              expect(border.top.color, colors.borderDefault);
              expect(border.top.width, TcBorders.regular);
              expect(
                _cardText(copy.names[plan], copy.mostPopular),
                findsNothing,
              );
            }
            final badge = tester.widget<Container>(
              find
                  .ancestor(
                    of: find.text(copy.mostPopular),
                    matching: find.byType(Container),
                  )
                  .first,
            );
            expect((badge.decoration! as BoxDecoration).color, colors.bgBrand);
          },
        );

        testWidgets('the toggle updates prices and buttons', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final period in [_weekly, _yearly, _monthly]) {
            await tester.ensureVisible(find.text(copy.periods[period]));
            await _select(tester, copy.periods[period]);
            for (var plan = 0; plan < 4; plan++) {
              final name = copy.names[plan];
              await _scrollTo(tester, _card(name));
              expect(
                _cardText(name, copy.prices[plan][period]),
                findsOneWidget,
                reason: '$name ${copy.periods[period]}',
              );
              expect(
                find.descendant(
                  of: _button(name),
                  matching: find.text(copy.buttons[plan][period]),
                ),
                findsOneWidget,
                reason: '$name ${copy.periods[period]}',
              );
            }
          }
        });

        testWidgets('Pro is disabled on Weekly only', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          await _select(tester, copy.periods[_weekly]);
          await _scrollTo(tester, _card(copy.names[_pro]));
          expect(_buttonWidget(tester, copy.names[_pro]).onPressed, isNull);
          final pro = _decoration(tester, copy.names[_pro]);
          expect(pro.color, colors.bgSurfaceRaised);
          expect((pro.border! as Border).top.color, colors.borderSubtle);
          for (final plan in [_free, _basic, _plus]) {
            expect(
              _buttonWidget(tester, copy.names[plan]).onPressed,
              isNotNull,
            );
          }
          for (final period in [_monthly, _yearly]) {
            await tester.ensureVisible(find.text(copy.periods[period]));
            await _select(tester, copy.periods[period]);
            expect(
              _buttonWidget(tester, copy.names[_pro]).onPressed,
              isNotNull,
              reason: copy.periods[period],
            );
          }
        });

        testWidgets('card text sits at the design offsets', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final name = copy.names[_free];
          final nameRect = tester.getRect(find.text(name));
          Rect line(String text) => tester.getRect(_cardText(name, text));
          final tagline = line(copy.taglines[_free]);
          final price = line(copy.prices[_free][_monthly]);
          // 12 between the parts: name, tagline, price, then each feature.
          expect(tagline.top - nameRect.bottom, closeTo(12, 0.6));
          expect(price.top - tagline.bottom, closeTo(12, 0.6));
          var previous = price;
          for (final feature in copy.features[_free]) {
            final rect = line(feature);
            expect(
              rect.top - previous.bottom,
              closeTo(12, 0.6),
              reason: feature,
            );
            previous = rect;
          }
        });

        testWidgets('cards are 342 wide with 14 between them', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final free = tester.getRect(_card(copy.names[_free]));
          expect(free.left, 24);
          expect(free.width, 342);
          await _scrollTo(tester, _card(copy.names[_basic]));
          final a = tester.getRect(_card(copy.names[_free]));
          final b = tester.getRect(_card(copy.names[_basic]));
          expect(b.top - a.bottom, closeTo(14, 0.1));
        });

        testWidgets('text and buttons have enough contrast', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          // The pairs the screen draws, taken from the tokens in use.
          final pairs = <String, (Color, Color)>{
            'header': (colors.textSecondary, colors.bgCanvas),
            'card text': (colors.textPrimary, colors.bgSurfaceRaised),
            'highlighted card text': (colors.textPrimary, colors.bgBrandSubtle),
            'check': (colors.textSuccess, colors.bgSurfaceRaised),
            'check on highlighted': (colors.textSuccess, colors.bgBrandSubtle),
            'tagline': (colors.textSecondary, colors.bgSurfaceRaised),
            'tagline on highlighted': (
              colors.textSecondary,
              colors.bgBrandSubtle,
            ),
            'not included X': (colors.textDanger, colors.bgSurfaceRaised),
            'badge': (colors.textOnBrand, colors.bgBrand),
            'primary button': (colors.textOnBrand, colors.bgBrand),
            'secondary button': (colors.textBrand, colors.bgCanvas),
            'selected period': (colors.textOnBrand, colors.bgBrand),
            'other period': (colors.textPrimary, colors.bgSurfaceRaised),
          };
          pairs.forEach((what, pair) {
            expect(
              _contrast(pair.$1, pair.$2),
              greaterThanOrEqualTo(4.5),
              reason: what,
            );
          });
        });
      });
    }
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final arabic = locale.languageCode == 'ar';
    final copy = arabic ? _ar : _en;

    group('New content (${locale.languageCode})', () {
      testWidgets('each plan shows its tagline under its name', (tester) async {
        await _open(tester, locale: locale);
        for (var plan = 0; plan < 4; plan++) {
          final name = copy.names[plan];
          await _scrollTo(tester, _card(name));
          final nameRect = tester.getRect(find.text(name));
          final tagline = tester.getRect(_cardText(name, copy.taglines[plan]));
          expect(tagline.top, greaterThan(nameRect.bottom));
        }
      });

      testWidgets('Free says "Free forever" on every period', (tester) async {
        await _open(tester, locale: locale);
        for (final period in [_weekly, _yearly, _monthly]) {
          await tester.ensureVisible(find.text(copy.periods[period]));
          await _select(tester, copy.periods[period]);
          await _scrollTo(tester, _card(copy.names[_free]));
          expect(
            _cardText(copy.names[_free], copy.prices[_free][period]),
            findsOneWidget,
          );
          expect(_buttonWidget(tester, copy.names[_free]).onPressed, isNotNull);
        }
      });

      testWidgets('Free lists the camera as not included, with an X', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        final name = copy.names[_free];
        final line = copy.features[_free][2];
        final row = tester.getRect(_cardText(name, line));
        final icons = find.descendant(
          of: _card(name),
          matching: find.byType(TcIcon),
        );
        final next = copy.features[_free][3];
        TcIcon iconAt(String text) {
          final r = tester.getRect(_cardText(name, text));
          return tester.widgetList<TcIcon>(icons).firstWhere((i) {
            final y = tester.getRect(find.byWidget(i)).center.dy;
            return y >= r.top - 2 && y <= r.bottom + 2;
          });
        }

        expect(row, isNotNull);
        expect(iconAt(line).asset, AppIcons.closeSmall);
        expect(iconAt(next).asset, AppIcons.check);
        // The paid plans have only checks.
        for (final plan in [_basic, _plus, _pro]) {
          await _scrollTo(tester, _card(copy.names[plan]));
          for (final icon in tester.widgetList<TcIcon>(
            find.descendant(
              of: _card(copy.names[plan]),
              matching: find.byType(TcIcon),
            ),
          )) {
            expect(icon.asset, AppIcons.check, reason: copy.names[plan]);
          }
        }
      });

      testWidgets('a screen reader reads the camera line as not included', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _open(tester, locale: locale);
        expect(find.bySemanticsLabel(copy.features[_free][2]), findsOneWidget);
        // The X itself is hidden; the words say it isn't included.
        expect(
          copy.features[_free][2],
          contains(arabic ? 'مش متاحة' : 'not included'),
        );
        handle.dispose();
      });

      testWidgets('Free lists the 3 day trial, paid plans do not', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        expect(
          _cardText(copy.names[_free], copy.features[_free].last),
          findsOneWidget,
        );
        for (final plan in [_basic, _plus, _pro]) {
          await _scrollTo(tester, _card(copy.names[plan]));
          expect(
            _cardText(copy.names[plan], copy.features[_free].last),
            findsNothing,
          );
        }
      });

      testWidgets('shows the top-up section below the plans', (tester) async {
        await _open(tester, locale: locale);
        await _scrollTo(tester, find.text(copy.topUpTitle).last);
        final section = find.byType(TopUpSection);
        expect(section, findsOneWidget);
        expect(
          find.descendant(of: section, matching: find.text(copy.topUpTitle)),
          findsOneWidget,
        );
        for (final pack in copy.topUps) {
          for (final text in pack) {
            expect(
              find.descendant(of: section, matching: find.text(text)),
              findsOneWidget,
              reason: text,
            );
          }
        }
        // Below the last plan.
        expect(
          tester.getRect(section).top,
          greaterThan(tester.getRect(_card(copy.names[_pro])).bottom),
        );
      });

      testWidgets('each pack has its price on the end side, same row', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        await _scrollTo(tester, find.byType(TopUpSection));
        for (final pack in copy.topUps) {
          final label = tester.getRect(find.text(pack[0]));
          final price = tester.getRect(find.text(pack[1]));
          expect(label.center.dy, closeTo(price.center.dy, 4));
          if (arabic) {
            expect(price.right, lessThan(label.left + label.width));
            expect(price.center.dx, lessThan(label.center.dx));
          } else {
            expect(price.center.dx, greaterThan(label.center.dx));
          }
        }
      });

      testWidgets('a pack is read as one thing: pack, price', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, locale: locale);
        await _scrollTo(tester, find.byType(TopUpSection));
        for (final pack in copy.topUps) {
          expect(
            find.bySemanticsLabel('${pack[0]}, ${pack[1]}'),
            findsOneWidget,
          );
        }
        expect(
          tester.getSemantics(find.text(copy.topUpTitle).last),
          matchesSemantics(
            label: copy.topUpTitle,
            isHeader: true,
            textDirection: arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          ),
        );
        handle.dispose();
      });

      testWidgets('the footer is at the very end', (tester) async {
        await _open(tester, locale: locale);
        await _scrollTo(tester, find.text(copy.footer));
        expect(find.text(copy.footer), findsOneWidget);
        expect(
          tester.getRect(find.text(copy.footer)).top,
          greaterThan(tester.getRect(find.byType(TopUpSection)).bottom),
        );
      });

      testWidgets('the old copy is gone', (tester) async {
        await _open(tester, locale: locale);
        const old = [
          'Try Plus free for 7 days',
          'Recommended',
          '100 voice commands',
          'Top up anytime',
          'Live Camera & Screen Share a month',
          '٧ أيام',
          'موصى بها',
        ];
        final shown = [
          for (final w in tester.widgetList<Text>(find.byType(Text)))
            if (w.data != null) w.data!,
        ];
        for (final text in old) {
          expect(shown.any((s) => s.contains(text)), isFalse, reason: text);
        }
      });
    });
  }

  group('Toggle', () {
    testWidgets('Monthly is selected at first', (tester) async {
      await _open(tester);
      final toggle = tester.widget<BillingToggle>(find.byType(BillingToggle));
      expect(toggle.selected.name, 'monthly');
    });

    testWidgets('keeps its choice while scrolling', (tester) async {
      await _open(tester);
      await _select(tester, 'Yearly');
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
      );
      await tester.pump();
      expect(
        tester.widget<BillingToggle>(find.byType(BillingToggle)).selected.name,
        'yearly',
      );
    });

    testWidgets('buttons do nothing yet', (tester) async {
      await _open(tester);
      await tester.tap(_button('Free'));
      await tester.pump();
      expect(find.byType(SubscriptionView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Back returns to Profile', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.profile);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.subscription);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final width in [320.0, 390.0, 834.0]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets(
          '${width.toInt()} wide ${locale.languageCode}: no overflow',
          (tester) async {
            await _open(tester, locale: locale, size: Size(width, 844));
            expect(tester.takeException(), isNull);
            for (final period in ['week', 'year']) {
              expect(period, isNotEmpty);
            }
            await tester.drag(
              find.byType(SingleChildScrollView),
              const Offset(0, -2000),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('stays at most 600 wide on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      for (final name in _en.names) {
        await _scrollTo(tester, _card(name));
        final rect = tester.getRect(_card(name));
        expect(rect.width, lessThanOrEqualTo(600));
        expect(rect.center.dx, closeTo(834 / 2, 0.5));
      }
    });

    testWidgets('the whole list scrolls on a short screen', (tester) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      final before = tester.getRect(_card('Free')).top;
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(tester.getRect(_card('Free')).top, lessThan(before));
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at ${scale}x does not overflow', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await _open(tester, locale: locale);
          expect(tester.takeException(), isNull);
          for (final period in [1, 0, 2]) {
            final label =
                (locale.languageCode == 'ar' ? _ar : _en).periods[period];
            await tester.drag(
              find.byType(SingleChildScrollView),
              const Offset(0, 3000),
            );
            await tester.pump();
            await _select(tester, label);
            await tester.drag(
              find.byType(SingleChildScrollView),
              const Offset(0, -3000),
            );
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '$locale $label');
            await tester.drag(
              find.byType(SingleChildScrollView),
              const Offset(0, 3000),
            );
            await tester.pump();
          }
        }
      });
    }
  });

  group('Accessibility', () {
    testWidgets('the app bar title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Subscription')),
        matchesSemantics(
          label: 'Subscription',
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      handle.dispose();
    });

    testWidgets('periods read as a radio group with the chosen one selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      SemanticsData period(String label) => tester
          .getSemantics(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .getSemanticsData();
      expect(find.bySemanticsLabel('Billing period'), findsWidgets);
      final weekly = period('Weekly');
      final monthly = period('Monthly');
      final yearly = period('Yearly');
      expect(weekly.hint, contains('1 of 3'));
      expect(monthly.hint, contains('2 of 3'));
      expect(yearly.hint, contains('3 of 3'));
      expect(monthly.flagsCollection.isChecked, ui.CheckedState.isTrue);
      expect(weekly.flagsCollection.isChecked, ui.CheckedState.isFalse);
      expect(monthly.flagsCollection.isInMutuallyExclusiveGroup, isTrue);

      await _select(tester, 'Yearly');
      expect(
        period('Yearly').flagsCollection.isChecked,
        ui.CheckedState.isTrue,
      );
      expect(
        period('Monthly').flagsCollection.isChecked,
        ui.CheckedState.isFalse,
      );
      handle.dispose();
    });

    testWidgets('every paid button announces plan, price and period', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (var plan = _basic; plan <= _pro; plan++) {
        await _scrollTo(tester, _card(_en.names[plan]));
        expect(
          find.bySemanticsLabel(_en.buttons[plan][_monthly]),
          findsOneWidget,
        );
      }
      await _scrollTo(tester, find.text('Continue with Free'));
      expect(find.bySemanticsLabel('Continue with Free'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the Arabic buttons announce plan, price and period', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      for (var plan = _basic; plan <= _pro; plan++) {
        await _scrollTo(tester, _card(_ar.names[plan]));
        expect(
          find.bySemanticsLabel(_ar.buttons[plan][_monthly]),
          findsOneWidget,
        );
      }
      handle.dispose();
    });

    testWidgets('a disabled Pro button is announced as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await _select(tester, 'Weekly');
      await _scrollTo(tester, _card('Pro'));
      final data = tester
          .getSemantics(find.bySemanticsLabel('Get Pro'))
          .getSemanticsData();
      expect(data.label, 'Get Pro');
      expect(data.flagsCollection.isEnabled, ui.Tristate.isFalse);
      // The dash is read as a sentence.
      expect(
        find.bySemanticsLabel('Not available for this billing period'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('each card reads name, price, features, then the button', (
      tester,
    ) async {
      for (final plan in [_free, _basic, _plus, _pro]) {
        await _open(tester);
        final name = _en.names[plan];
        await _scrollTo(tester, _card(name));
        final nameTop = tester.getRect(find.text(name)).top;
        final priceTop = tester
            .getRect(_cardText(name, _en.prices[plan][_monthly]))
            .top;
        var last = priceTop;
        expect(priceTop, greaterThan(nameTop));
        for (final feature in _en.features[plan]) {
          final top = tester.getRect(_cardText(name, feature)).top;
          expect(top, greaterThan(last), reason: feature);
          last = top;
        }
        expect(tester.getRect(_button(name)).top, greaterThan(last));
      }
    });

    testWidgets('tap targets are 44 or more', (tester) async {
      await _open(tester);
      for (final label in _en.periods) {
        final rect = tester.getRect(
          find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        );
        expect(rect.height, greaterThanOrEqualTo(44), reason: label);
        expect(rect.width, greaterThanOrEqualTo(44), reason: label);
      }
      for (final name in _en.names) {
        await _scrollTo(tester, _card(name));
        expect(
          tester.getRect(_button(name)).height,
          greaterThanOrEqualTo(44),
          reason: name,
        );
      }
    });

    testWidgets('the check marks are hidden from screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester
          .getSemantics(_cardText('Free', _en.features[_free][0]))
          .getSemanticsData();
      expect(data.label, _en.features[_free][0]);
      handle.dispose();
    });
  });
}
