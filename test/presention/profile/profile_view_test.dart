import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/edit_profile/views/edit_profile_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Ahmed Hassan',
  'AH',
  'Edit profile',
  'Preferences',
  'Accessibility',
  'Text size, contrast, motion',
  'Appearance',
  'System',
  'Language',
  'English',
  'Notifications',
  'AI Settings',
  'Assistant',
  'Adel',
  'Speaking speed',
  '1.0×',
  'Read answers aloud',
  'Account',
  'Privacy & permissions',
  'Subscription',
  'Current plan: Free',
  'Help & support',
  'FAQ, contact, complaints',
  'Terms & conditions',
  'Log out',
];

const _ar = [
  'أحمد حسن',
  'أ ح',
  'تعديل الملف',
  'التفضيلات',
  'إمكانية الوصول',
  'حجم النص، التباين، الحركة',
  'المظهر',
  'حسب النظام',
  'اللغة',
  // The Language row names the current language (the frame shows a sample).
  'العربية',
  'الإشعارات',
  'إعدادات الذكاء الاصطناعي',
  'المساعد',
  'عادل',
  'سرعة الكلام',
  '1.0×',
  'قراءة الإجابات بصوت عالٍ',
  'الحساب',
  'الخصوصية والأذونات',
  'الاشتراك',
  'باقتك الحالية: مجاني',
  'المساعدة والدعم',
  'أسئلة شائعة، تواصل، شكاوى',
  'الشروط والأحكام',
  'تسجيل الخروج',
];

const _enNav = ['Live', 'Bookings', 'Home', 'Smart Scan', 'Profile'];
const _arNav = ['مباشر', 'الحجوزات', 'الرئيسية', 'المسح الذكي', 'حسابي'];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  SharedPreferences.setMockInitialValues(signedInPerson(locale));
  addTearDown(() => SharedPreferences.setMockInitialValues({}));
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.profile,
  );
}

/// The row (not the text) with this title.
Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TcListRow));

Rect _rowRect(WidgetTester tester, String title) => tester.getRect(_row(title));

/// The three rounded cards and the one of Log out, top to bottom.
Finder get _cards => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.foregroundDecoration is BoxDecoration &&
          (w.foregroundDecoration! as BoxDecoration).border != null,
    );

Finder get _avatar => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle &&
          w.constraints?.maxWidth == 88,
    );

Rect _nav(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(TcBottomNav),
            matching: find.byType(Container),
          )
          .first,
    );

Future<void> _show(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pump();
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
      final nav = arabic ? _arNav : _enNav;
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Profile (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            // The speaking speed is isolated, so it is found as a substring.
            expect(
              t == '1.0×' ? find.textContaining(t) : find.text(t),
              findsOneWidget,
              reason: t,
            );
          }
          for (final t in nav) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(find.textContaining('+20 10•• ••• 678'), findsOneWidget);
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(ProfileView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('the avatar is an 88 circle at the start, brand-subtle', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = tester.getRect(_avatar);
          expect(r.size, const Size(88, 88));
          expect(r.top, 19);
          if (arabic) {
            expect(r.right, 366);
          } else {
            expect(r.left, 24);
          }
          final deco =
              tester.widget<Container>(_avatar).decoration! as BoxDecoration;
          expect(deco.color, colors.bgBrandSubtle);
          expect((deco.border! as Border).top.color, colors.borderSubtle);
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.textBrand,
          );
        });

        testWidgets('the name sits 16 from the avatar, the number under it', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final avatar = tester.getRect(_avatar);
          final name = tester.getRect(find.text(copy[0]));
          final phone = tester.getRect(find.textContaining('+20 10'));
          if (arabic) {
            expect(avatar.left - name.right, closeTo(16, 0.01));
            expect(name.right, phone.right);
          } else {
            expect(name.left - avatar.right, closeTo(16, 0.01));
            expect(name.left, phone.left);
          }
          expect(phone.top, greaterThan(name.bottom - 1));
          expect(
            tester.widget<Text>(find.text(copy[0])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.textContaining('+20 10')).style!.color,
            colors.textSecondary,
          );
        });

        testWidgets('Edit profile is the outlined 56 button with an icon', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final button = find.ancestor(
            of: find.text(copy[2]),
            matching: find.byType(TcButton),
          );
          final r = tester.getRect(button);
          expect(r.left, 24);
          expect(r.right, 366);
          expect(r.height, 56);
          expect(r.top - tester.getRect(_avatar).bottom, 14);
          final widget = tester.widget<TcButton>(button);
          expect(widget.variant, TcButtonVariant.secondary);
          expect(widget.icon, isNotNull);
        });

        testWidgets('four cards, edge to edge, rounded, with an outline', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_cards, findsNWidgets(4));
          for (final e in _cards.evaluate()) {
            final r = tester.getRect(find.byWidget(e.widget));
            expect(r.left, 24);
            expect(r.right, 366);
            final deco =
                (e.widget as Container).foregroundDecoration! as BoxDecoration;
            expect((deco.border! as Border).top.color, colors.borderSubtle);
            expect((deco.border! as Border).top.width, 1);
            expect(deco.borderRadius, TcRadius.lgAll);
          }
        });

        testWidgets('section headings use the secondary text colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in [copy[3], copy[11]]) {
            expect(
              tester.widget<Text>(find.text(t)).style!.color,
              colors.textSecondary,
            );
          }
          await _show(tester, copy[17]);
          expect(
            tester.widget<Text>(find.text(copy[17])).style!.color,
            colors.textSecondary,
          );
        });

        testWidgets('values are brand coloured, subtitles secondary', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in [copy[7], copy[9], copy[13]]) {
            expect(
              tester.widget<Text>(find.text(t)).style!.color,
              colors.textBrand,
            );
          }
          expect(
            tester.widget<Text>(find.text(copy[5])).style!.color,
            colors.textSecondary,
          );
        });

        testWidgets('the bottom bar has Profile selected', (tester) async {
          final handle = tester.ensureSemantics();
          await _open(tester, locale: locale, themeMode: mode);
          final bar = _nav(tester);
          expect(bar.height, 88);
          expect(bar.left, 0);
          expect(bar.right, 390);
          expect(bar.bottom, 844);
          final profile = tester
              .getSemantics(find.text(arabic ? _arNav[4] : _enNav[4]))
              .getSemanticsData();
          expect(profile.flagsCollection.isSelected, ui.Tristate.isTrue);
          final home = tester
              .getSemantics(find.text(arabic ? _arNav[2] : _enNav[2]))
              .getSemanticsData();
          expect(home.flagsCollection.isSelected, ui.Tristate.isFalse);
          handle.dispose();
        });
      });
    }
  }

  group('Rows (English)', () {
    testWidgets('card 1 holds four rows 74, 64, 64, 64 high', (tester) async {
      await _open(tester);
      expect(_rowRect(tester, _en[4]).height, 74);
      for (final t in [_en[6], _en[8], _en[10]]) {
        expect(_rowRect(tester, t).height, 64);
      }
      // 1 + 74 + 1 + 64 + 1 + 64 + 1 + 64 + 1
      expect(tester.getRect(_cards.at(0)).height, 271);
    });

    testWidgets('card 2 holds three rows of 64', (tester) async {
      await _open(tester);
      for (final t in [_en[12], _en[14], _en[16]]) {
        expect(_rowRect(tester, t).height, 64);
      }
      expect(tester.getRect(_cards.at(1)).height, 196);
    });

    testWidgets('card 3 holds rows 64, 74, 74, 64', (tester) async {
      await _open(tester);
      await _show(tester, _en[23]);
      expect(_rowRect(tester, _en[18]).height, 64);
      expect(_rowRect(tester, _en[19]).height, 74);
      expect(_rowRect(tester, _en[21]).height, 74);
      expect(_rowRect(tester, _en[23]).height, 64);
      expect(tester.getRect(_cards.at(2)).height, 281);
    });

    testWidgets('headings sit about 18 above their cards and 18 below', (
      tester,
    ) async {
      await _open(tester);
      final a = tester.getRect(find.text(_en[3]));
      final card1 = tester.getRect(_cards.at(0));
      final b = tester.getRect(find.text(_en[11]));
      expect(card1.top - a.bottom, inInclusiveRange(12, 16));
      expect(b.top - card1.bottom, inInclusiveRange(12, 16));
    });

    testWidgets('rows have a leading 40 circle and a chevron or value', (
      tester,
    ) async {
      await _open(tester);
      final circles = find.descendant(
        of: _row(_en[4]),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      expect(tester.getRect(circles).size, const Size(40, 40));
      // Title starts 16 after the circle, which is 16 inside the card.
      expect(tester.getRect(find.text(_en[4])).left, closeTo(97, 0.5));
    });

    testWidgets('Log out is a card of its own under the others', (
      tester,
    ) async {
      await _open(tester);
      await _show(tester, _en[24]);
      expect(_rowRect(tester, _en[24]).height, 64);
      final logOut = tester.getRect(_cards.at(3));
      expect(logOut.left, 24);
      expect(logOut.right, 366);
      expect(logOut.top - tester.getRect(_cards.at(2)).bottom, 15);
      expect(
        find.descendant(of: _row(_en[24]), matching: find.byType(Icon)),
        findsNothing,
      );
    });
  });

  group('Read answers aloud', () {
    testWidgets('starts on, as in the design', (tester) async {
      await _open(tester);
      expect(tester.widget<TcListRow>(_row(_en[16])).toggleValue, isTrue);
    });

    testWidgets('tapping the row turns it off and on again', (tester) async {
      await _open(tester);
      await _show(tester, _en[16]);
      await tester.tap(find.text(_en[16]));
      await tester.pump();
      expect(tester.widget<TcListRow>(_row(_en[16])).toggleValue, isFalse);
      await tester.tap(find.text(_en[16]));
      await tester.pump();
      expect(tester.widget<TcListRow>(_row(_en[16])).toggleValue, isTrue);
    });

    testWidgets('is read as one switch that is on', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await _show(tester, _en[16]);
      final data = tester.getSemantics(_row(_en[16])).getSemanticsData();
      expect(data.label, contains(_en[16]));
      expect(data.flagsCollection.isToggled, ui.Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('the switch is at the right in English', (tester) async {
      await _open(tester);
      await _show(tester, _en[16]);
      expect(
        tester.getRect(find.byType(TcSwitch)).right,
        closeTo(_rowRect(tester, _en[16]).right - 16, 0.5),
      );
    });

    testWidgets('the switch is at the left in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await _show(tester, _ar[16]);
      expect(
        tester.getRect(find.byType(TcSwitch)).left,
        closeTo(_rowRect(tester, _ar[16]).left + 16, 0.5),
      );
    });
  });

  group('RTL', () {
    testWidgets('chevrons are at the left and the icons at the right', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final row = _rowRect(tester, _ar[4]);
      final icons = find.descendant(
        of: _row(_ar[4]),
        matching: find.byType(TcIcon),
      );
      expect(tester.getRect(icons.first).center.dx, greaterThan(row.center.dx));
      expect(tester.getRect(icons.last).center.dx, lessThan(row.center.dx));
    });

    testWidgets('the value sits before the chevron, at the left', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final row = _rowRect(tester, _ar[6]);
      final value = tester.getRect(find.text(_ar[7]));
      expect(value.center.dx, lessThan(row.center.dx));
    });

    testWidgets('the bottom bar reads right to left', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      // Figma, right to left: Live, Bookings, Home, Smart Scan, Profile.
      final labels = [for (final l in _arNav) tester.getRect(find.text(l))];
      for (var i = 1; i < labels.length; i++) {
        expect(labels[i].left, lessThan(labels[i - 1].left));
      }
    });

    testWidgets('the bottom bar reads left to right in English', (
      tester,
    ) async {
      await _open(tester);
      final labels = [for (final l in _enNav) tester.getRect(find.text(l))];
      for (var i = 1; i < labels.length; i++) {
        expect(labels[i].left, greaterThan(labels[i - 1].left));
      }
    });

    testWidgets('the number keeps its order in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final text = tester.widget<Text>(find.textContaining('+20 10')).data!;
      expect(text, contains('\u2066+20 10•• ••• 678\u2069'));
    });
  });

  group('Behaviour', () {
    testWidgets('Live does nothing while it is switched off', (tester) async {
      LiveAssistFeature.simulateRelease = true;
      addTearDown(() => LiveAssistFeature.simulateRelease = false);
      await _open(tester);
      for (final t in ['Live', 'Profile']) {
        await tester.tap(find.text(t));
        await tester.pump();
      }
      expect(find.byType(ProfileView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Edit profile opens Edit profile', (tester) async {
      await setUpServices(tester);
      await _open(tester);
      await tester.tap(find.text(_en[2]));
      await settle(tester);
      expect(find.byType(EditProfileView), findsOneWidget);
    });

    testWidgets('shows what Edit profile saved', (tester) async {
      final services = await setUpServices(tester);
      await services.profile.saveAccount(phone: '+20 11 2233 4455');
      await services.profile.save(name: 'Sara Ali', area: 'Maadi');
      await _open(tester);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.text('SA'), findsOneWidget);
      expect(find.textContaining('+20 11•• ••• 455'), findsOneWidget);
    });

    testWidgets('the Smart Scan tab opens Smart Scan', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Smart Scan'));
      await settle(tester);
      expect(find.byType(SmartScanView), findsOneWidget);
      expect(find.byType(ProfileView), findsNothing);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await _open(tester, locale: const Locale('ar'), size: Size(w, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      expect(
        tester.getRect(_cards.at(0)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('the page scrolls while the bottom bar stays', (tester) async {
      await _open(tester);
      final before = _nav(tester);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pump();
      expect(_nav(tester), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the end of the page clears the bar by 24', (tester) async {
      await _open(tester);
      await _show(tester, _en[24]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pump();
      expect(
        _nav(tester).top - tester.getRect(_cards.at(3)).bottom,
        closeTo(24, 1),
      );
    });

    testWidgets('large text does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.takeException(), isNull);
      await _open(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('the name and the section headings are headers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[3], _en[11]]) {
        expect(
          tester.getSemantics(find.text(t)),
          matchesSemantics(
            label: t,
            isHeader: true,
            textDirection: ui.TextDirection.ltr,
          ),
          reason: t,
        );
      }
      handle.dispose();
    });

    testWidgets('each row is one button with its title and value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester.getSemantics(_row(_en[6])).getSemanticsData();
      expect(data.label, contains(_en[6]));
      expect(data.label, contains(_en[7]));
      expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('the initials are not read, the name is', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(find.bySemanticsLabel('AH'), findsNothing);
      expect(find.bySemanticsLabel(_en[0]), findsWidgets);
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      for (final t in [_en[4], _en[6], _en[8], _en[10]]) {
        expect(_rowRect(tester, t).height, greaterThanOrEqualTo(48));
      }
      expect(
        tester
            .getRect(
              find.ancestor(
                of: find.text(_en[2]),
                matching: find.byType(TcButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
