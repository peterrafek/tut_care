import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/terms/views/legal_text.dart';
import 'package:tut_care/presention/auth/terms/views/terms_consent.dart';
import 'package:tut_care/presention/auth/terms/views/terms_section.dart';
import 'package:tut_care/presention/auth/terms/views/terms_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/whole_words.dart';

/// Remembers what was opened instead of opening it.
class _FakeLauncher extends UrlLauncherPlatform {
  final List<String> opened = [];

  /// Whether the phone has an app for it; null throws, as Android does.
  bool? hasApp = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    expect(options.mode, PreferredLaunchMode.externalApplication);
    opened.add(url);
    return hasApp ?? (throw PlatformException(code: 'ACTIVITY_NOT_FOUND'));
  }
}

const _en = Locale('en');
const _ar = Locale('ar');

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = _en,
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  Map<String, Object> stored = const {},
  String route = RouteNames.terms,
  AppPreferences? preferences,
}) async {
  final harness = await setUpServices(tester, storedValues: stored);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    initialRoute: route,
    wrap: preferences == null
        ? null
        : (child) => TcAccessibilityScope(
              preferences: preferences,
              child: child,
            ),
  );
  return harness;
}

Finder _section(int number) => find.byKey(ValueKey(number));

Future<void> _tapSection(WidgetTester tester, int number) async {
  final row = find
      .descendant(of: _section(number), matching: find.byType(InkWell))
      .first;
  await tester.ensureVisible(row);
  await tester.pump();
  await tester.tap(row);
  await settle(tester);
}

/// The clauses and paragraphs shown in section [number].
List<String> _texts(WidgetTester tester, int number) => [
      for (final text in tester.widgetList<LegalText>(
        find.descendant(of: _section(number), matching: find.byType(LegalText)),
      ))
        [if (text.block.clause != null) text.block.clause, text.block.text]
            .join(' '),
    ];

ScrollPosition _page(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(TermsView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

TcButton _agree(WidgetTester tester) =>
    tester.widget<TcButton>(find.byType(TcButton));

Future<void> _tapCheckbox(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(TermsConsentRow));
  await tester.pump();
  await tester.tap(find.byType(TermsConsentRow));
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('the four variants', () {
    for (final locale in const [_en, _ar]) {
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$locale ${mode.name}', (tester) async {
          await _open(tester, locale: locale, mode: mode);
          final arabic = locale == _ar;
          final colors =
              mode == ThemeMode.dark ? TcColors.dark : TcColors.light;

          expect(
            find.text(arabic ? 'الشروط والأحكام' : 'Terms & conditions'),
            findsOneWidget,
          );
          expect(
            find.text(
              arabic
                  ? 'الإصدار ١٫٠ · آخر تحديث ديسمبر ٢٠٢٦'
                  : 'Version 1.0 · Last updated December 2026',
            ),
            findsOneWidget,
          );
          expect(find.textContaining('• '), findsNWidgets(6));
          expect(find.byType(TermsSection), findsNWidgets(22));
          expect(
            find.text(
              arabic
                  ? '٢٠. القانون الواجب التطبيق وتسوية النزاعات'
                  : '18. Disclaimer & limitation of liability',
            ),
            findsOneWidget,
          );
          expect(
            find.text(arabic ? 'موافق ومتابعة' : 'Agree & continue'),
            findsOneWidget,
          );
          // Every section starts closed.
          expect(find.byType(LegalText), findsNothing);

          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          final heading = tester.widget<Text>(
            find.text(arabic ? 'أهم النقاط' : 'Key points'),
          );
          expect(heading.style!.color, colors.textBrand);
          expect(heading.style!.fontFamily, arabic ? 'Cairo' : 'Inter');

          // The arrow is at the end of the row, Back at the start.
          final title = tester.getCenter(
            find.text(arabic ? '٣. الأهلية' : '3. Eligibility'),
          );
          final arrow = tester.getCenter(
            find.descendant(of: _section(3), matching: find.byType(TcIcon)),
          );
          final back = tester.getCenter(
            find.descendant(
              of: find.byType(TcAppBar),
              matching: find.byType(IconButton),
            ),
          );
          expect(arrow.dx < title.dx, arabic);
          expect(back.dx > 195, arabic);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('the layout has the measures of the design', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      final first = tester.getRect(_section(1));
      final second = tester.getRect(_section(2));
      expect(first.height, 52);
      expect(second.top - first.top, 53);
      expect(first.left, 25);
      expect(first.right, 365);
      // Two-line titles: 76 high.
      expect(tester.getSize(_section(14)).height, 76);
      expect(
        tester.getTopLeft(find.text('1. Interpretation & definitions')).dx,
        41,
      );
      // 147 below the top of the design, whose title bar ends at 111.
      final keyPoints = tester.getRect(
        find
            .ancestor(
              of: find.text('Key points'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(keyPoints.top - bar.bottom, 36);
      expect(first.top - keyPoints.bottom, 12 + 1 + 1);
    });
  });

  group('sections', () {
    testWidgets('open under their row and close again', (tester) async {
      await _open(tester);
      final before = tester.getTopLeft(_section(2)).dy;
      await _tapSection(tester, 2);
      expect(_texts(tester, 2), [
        startsWith('2.1 These Terms govern your use of the app'),
        startsWith('2.2 Creating an account'),
        '2.3 If you do not agree to any of these Terms, you must not use '
            'the app.',
        startsWith('2.4 The Company keeps a record'),
      ]);
      expect(tester.getTopLeft(_section(2)).dy, lessThanOrEqualTo(before));
      final arrow = find.descendant(
        of: _section(2),
        matching: find.byType(RotatedBox),
      );
      expect(tester.widget<RotatedBox>(arrow).quarterTurns, 2);
      await _tapSection(tester, 2);
      expect(_texts(tester, 2), isEmpty);
      expect(tester.widget<RotatedBox>(arrow).quarterTurns, 0);
    });

    testWidgets('several stay open, and the tapped row does not move', (
      tester,
    ) async {
      await _open(tester);
      await _tapSection(tester, 2);
      _page(tester).jumpTo(700);
      await tester.pump();
      final offset = _page(tester).pixels;
      final top = tester.getTopLeft(_section(5)).dy;
      await tester.tapAt(tester.getCenter(find.text('5. AI features '
          'disclaimer')));
      await settle(tester);
      expect(_page(tester).pixels, offset);
      expect(tester.getTopLeft(_section(5)).dy, top);
      expect(_texts(tester, 2), hasLength(4));
      expect(_texts(tester, 5), hasLength(4));
    });

    testWidgets('the arrow opens a section too', (tester) async {
      await _open(tester);
      final arrow =
          find.descendant(of: _section(3), matching: find.byType(TcIcon));
      await tester.ensureVisible(arrow);
      await tester.tap(arrow);
      await settle(tester);
      expect(_texts(tester, 3), hasLength(3));
    });

    testWidgets('Arabic clauses keep their number format and order', (
      tester,
    ) async {
      await _open(tester, locale: _ar);
      await _tapSection(tester, 2);
      expect(_texts(tester, 2).first, startsWith('٢-١ تنظم هذه الشروط'));
      // The section number is to the right of the clause number.
      final paragraph = tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: find.byType(LegalText),
              matching: find.byType(RichText),
            )
            .first,
      );
      double x(int i) => paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: i, extentOffset: i + 1),
          )
          .single
          .left;
      expect(x(0), greaterThan(x(2)));
    });

    testWidgets('English and Arabic open text use the brief’s sizes', (
      tester,
    ) async {
      for (final (locale, height) in const [(_en, 24.0), (_ar, 28.0)]) {
        await _open(tester, locale: locale);
        await _tapSection(tester, 2);
        final text = tester.widget<RichText>(
          find
              .descendant(
                of: find.byType(LegalText),
                matching: find.byType(RichText),
              )
              .first,
        );
        final span = text.text as TextSpan;
        expect(span.style!.fontSize, 16);
        expect(span.style!.fontSize! * span.style!.height!, height);
        expect(span.children!.first.style!.fontWeight, FontWeight.w600);
        final all = tester
            .widgetList<LegalText>(find.byType(LegalText))
            .map((w) => tester.getRect(find.byWidget(w)))
            .toList();
        expect(all[1].top - all[0].bottom, 12);
        expect(all[0].left, 41);
        expect(tester.getRect(_section(2)).bottom - all.last.bottom, 16);
      }
    });

    testWidgets('opens step by step, or at once with reduced motion', (
      tester,
    ) async {
      for (final reduce in [false, true]) {
        await _open(
          tester,
          preferences: AppPreferences(reduceMotion: reduce),
        );
        final closed = tester.getSize(_section(4)).height;
        await tester.ensureVisible(_section(4));
        await tester.pump();
        await tester.tap(find.text('4. Nature of the service'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        final early = tester.getSize(_section(4)).height;
        await settle(tester);
        final full = tester.getSize(_section(4)).height;
        expect(full, greaterThan(closed));
        expect(early, reduce ? full : lessThan(full));
      }
    });
  });

  group('addresses', () {
    late _FakeLauncher launcher;
    setUp(() {
      final original = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher = _FakeLauncher();
      addTearDown(() => UrlLauncherPlatform.instance = original);
    });

    /// Taps [address] in the text itself.
    Future<void> tapAddress(WidgetTester tester, String address) async {
      final paragraph = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains(address),
      );
      await tester.ensureVisible(paragraph.first);
      await tester.pump();
      final render = tester.renderObject<RenderParagraph>(paragraph.first);
      final start = render.text.toPlainText().indexOf(address);
      final box = render
          .getBoxesForSelection(
            TextSelection(
              baseOffset: start,
              extentOffset: start + address.length,
            ),
          )
          .first
          .toRect();
      await tester.tapAt(render.localToGlobal(box.center));
      await tester.pump();
    }

    for (final locale in const [_en, _ar]) {
      testWidgets('$locale: email opens the mail app, Apple the browser', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        await _tapSection(tester, 22);
        await tapAddress(tester, 'info@tutcare.com');
        expect(launcher.opened, ['mailto:info@tutcare.com']);
        await _tapSection(tester, 22);

        await _tapSection(tester, 9);
        launcher.opened.clear();
        await tapAddress(tester, 'reportaproblem.apple.com');
        expect(launcher.opened, ['https://reportaproblem.apple.com']);
      });
    }

    /// What the app copied, with a phone that accepts it or not.
    List<String> clipboard(WidgetTester tester, {bool works = true}) {
      final copied = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          if (!works) throw PlatformException(code: 'error');
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      return copied;
    }

    for (final (locale, message) in const [
      (_en, "Couldn't open it. The address was copied."),
      (_ar, 'ما قدرناش نفتحه. العنوان اتنسخ.'),
    ]) {
      for (final hasApp in const [false, null]) {
        testWidgets(
            '$locale: without an app (${hasApp ?? 'throws'}) the '
            'address is copied, shown and announced', (tester) async {
          final copied = clipboard(tester);
          await _open(tester, locale: locale);
          launcher.hasApp = hasApp;

          await _tapSection(tester, 22);
          await tapAddress(tester, 'info@tutcare.com');
          await settle(tester);
          expect(copied, ['info@tutcare.com']);
          expect(find.text(message), findsOneWidget);
          final node = tester.getSemantics(find.text(message));
          expect(node.flagsCollection.isLiveRegion, isTrue);
          await _tapSection(tester, 22);

          await _tapSection(tester, 9);
          copied.clear();
          await tapAddress(tester, 'reportaproblem.apple.com');
          await settle(tester);
          expect(copied, ['reportaproblem.apple.com']);
          expect(find.text(message), findsOneWidget);
        });
      }
    }

    testWidgets('the message fits with 200% text on a phone 320 wide', (
      tester,
    ) async {
      clipboard(tester);
      launcher.hasApp = false;
      await _open(
        tester,
        locale: _ar,
        size: const Size(320, 568),
        preferences: const AppPreferences(uiScale: 2),
      );
      await _tapSection(tester, 22);
      // Broken over two lines here, so by its link.
      final link = find.bySemanticsLabel('info@tutcare.com');
      await tester.ensureVisible(link);
      await tester.pump();
      await tester.tap(link);
      await settle(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(brokenTexts(tester), isEmpty);
    });

    testWidgets('an address that opens is not copied', (tester) async {
      final copied = clipboard(tester);
      await _open(tester);
      await _tapSection(tester, 22);
      await tapAddress(tester, 'info@tutcare.com');
      await settle(tester);
      expect(copied, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says nothing when it could not be copied either', (
      tester,
    ) async {
      clipboard(tester, works: false);
      launcher.hasApp = false;
      await _open(tester);
      await _tapSection(tester, 22);
      await tapAddress(tester, 'info@tutcare.com');
      await settle(tester);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the words around an address open nothing', (tester) async {
      await _open(tester);
      await _tapSection(tester, 9);
      final clause = find.byWidgetPredicate(
        (w) => w is LegalText && w.block.clause == '9.4',
      );
      await tester.ensureVisible(clause);
      await tester.pump();
      await tester.tapAt(tester.getTopLeft(clause) + const Offset(20, 4));
      await tester.pump();
      expect(launcher.opened, isEmpty);
    });
  });

  group('consent', () {
    testWidgets('starts unchecked with the button disabled', (tester) async {
      final harness = await _open(tester);
      expect(
        tester.widget<TermsConsentRow>(find.byType(TermsConsentRow)).checked,
        isFalse,
      );
      expect(_agree(tester).onPressed, isNull);
      await tester.ensureVisible(find.byType(TcButton));
      await tester.tap(find.byType(TcButton));
      await settle(tester);
      expect(find.byType(TermsView), findsOneWidget);
      expect(harness.preferences.getString('termsAcceptedVersion'), isNull);

      await _tapCheckbox(tester);
      expect(_agree(tester).onPressed, isNotNull);
      await _tapCheckbox(tester);
      expect(_agree(tester).onPressed, isNull);
    });

    testWidgets('is shown checked for someone who accepted this version', (
      tester,
    ) async {
      await _open(tester, stored: {
        'termsAcceptedVersion': '1.0',
        'termsAcceptedAt': '2026-12-31T10:00:00.000Z',
      });
      expect(
        tester.widget<TermsConsentRow>(find.byType(TermsConsentRow)).checked,
        isTrue,
      );
      expect(_agree(tester).onPressed, isNotNull);
    });

    testWidgets('scrolls with the page', (tester) async {
      await _open(tester);
      expect(
        tester.getTopLeft(find.byType(TermsConsentRow)).dy,
        greaterThan(844),
      );
      _page(tester).jumpTo(_page(tester).maxScrollExtent);
      await tester.pump();
      expect(
        tester.getBottomLeft(find.byType(TcButton)).dy,
        moreOrLessEquals(844 - 20, epsilon: .1),
      );
      // The title stays.
      expect(tester.getTopLeft(find.byType(TcAppBar)).dy, 0);
    });
  });

  group('from Profile', () {
    Future<void> openFromProfile(WidgetTester tester, String row) async {
      await tester.scrollUntilVisible(
        find.text(row),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text(row));
      await settle(tester);
      expect(find.byType(TermsView), findsOneWidget);
    }

    double profileOffset(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(ProfileView, skipOffstage: false),
                matching: find.byType(Scrollable, skipOffstage: false),
                skipOffstage: false,
              )
              .first,
        )
        .position
        .pixels;

    for (final (locale, row) in const [
      (_en, 'Terms & conditions'),
      (_ar, 'الشروط والأحكام'),
    ]) {
      testWidgets('$locale: opens, and Back returns to the same place', (
        tester,
      ) async {
        await _open(tester, locale: locale, route: RouteNames.profile);
        for (final phoneBack in [false, true]) {
          await openFromProfile(tester, row);
          final offset = profileOffset(tester);
          expect(offset, greaterThan(0));
          if (phoneBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(
              find.descendant(
                of: find.byType(TcAppBar),
                matching: find.byType(IconButton),
              ),
            );
          }
          await settle(tester);
          expect(find.byType(TermsView), findsNothing);
          expect(find.byType(ProfileView), findsOneWidget);
          expect(profileOffset(tester), offset);
        }
      });
    }

    testWidgets('Agree & continue saves and returns; next time it is checked', (
      tester,
    ) async {
      final harness = await _open(tester, route: RouteNames.profile);
      await openFromProfile(tester, 'Terms & conditions');
      await _tapCheckbox(tester);
      final before = DateTime.now().toUtc();
      await tester.tap(find.byType(TcButton));
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(find.byType(TermsView), findsNothing);
      expect(harness.preferences.getString('termsAcceptedVersion'), '1.0');
      final saved =
          DateTime.parse(harness.preferences.getString('termsAcceptedAt')!);
      expect(saved.difference(before).inMinutes, 0);

      await openFromProfile(tester, 'Terms & conditions');
      expect(
        tester.widget<TermsConsentRow>(find.byType(TermsConsentRow)).checked,
        isTrue,
      );
    });
  });

  group('screen reader', () {
    testWidgets('sections are headings and buttons that say their state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      SemanticsNode row() => tester.getSemantics(
            find.text('2. Acceptance of the terms'),
          );
      Matcher section({required bool open}) => isSemantics(
            label: '2. Acceptance of the terms',
            isButton: true,
            isHeader: true,
            hasExpandedState: true,
            isExpanded: open,
            hasTapAction: true,
          );
      expect(row(), section(open: false));
      await _tapSection(tester, 2);
      expect(row(), section(open: true));
      handle.dispose();
    });

    testWidgets('each clause is read on its own, then its links', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await _tapSection(tester, 2);
      expect(
        find.bySemanticsLabel(
          '2.3 If you do not agree to any of these Terms, you must not use '
          'the app.',
        ),
        findsOneWidget,
      );
      await _tapSection(tester, 2);
      await _tapSection(tester, 9);
      expect(find.bySemanticsLabel(RegExp(r'^9\.4 Apple')), findsOneWidget);
      final link = find.semantics.byLabel('reportaproblem.apple.com');
      expect(link, findsOne);
      final node = link.evaluate().single;
      expect(node, isSemantics(isLink: true, hasTapAction: true));
      expect(node.rect.height, greaterThanOrEqualTo(48));
      handle.dispose();
    });

    testWidgets('the checkbox says whether it is checked', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      Matcher box({required bool checked}) => isSemantics(
            label: 'I have read and agree to the Terms and Privacy Policy',
            hasCheckedState: true,
            isChecked: checked,
            hasTapAction: true,
          );
      final row = find.text(
        'I have read and agree to the Terms and Privacy Policy',
      );
      await tester.ensureVisible(row);
      await tester.pump();
      expect(tester.getSemantics(row), box(checked: false));
      await _tapCheckbox(tester);
      expect(tester.getSemantics(row), box(checked: true));
      handle.dispose();
    });

    testWidgets('every target is at least 48', (tester) async {
      final handle = tester.ensureSemantics();
      for (final locale in const [_en, _ar]) {
        await _open(tester, locale: locale, size: const Size(390, 9000));
        for (final n in [9, 16, 22]) {
          await _tapSection(tester, n);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });
  });

  group('large text', () {
    for (final locale in const [_en, _ar]) {
      testWidgets('$locale: every section open, whole words, no overflow', (
        tester,
      ) async {
        for (final (width, percent, bold) in const [
          (320.0, 100, false),
          (320.0, 150, false),
          (320.0, 200, false),
          (320.0, 200, true),
          (390.0, 200, false),
        ]) {
          await _open(
            tester,
            locale: locale,
            size: Size(width, 640),
            preferences: AppPreferences(uiScale: percent / 100, boldText: bold),
          );
          for (var n = 1; n <= 22; n++) {
            await tester.ensureVisible(_section(n));
            await tester.pump();
            tester.widget<TermsSection>(_section(n)).onTap();
            await tester.pump();
          }
          await settle(tester);
          final reason = '$percent% on $width, bold: $bold';
          expect(find.byType(LegalText), findsNWidgets(71 + 17 + 2 + 1),
              reason: reason);
          expect(tester.takeException(), isNull, reason: reason);
          expect(brokenTexts(tester), isEmpty, reason: reason);
        }
      });
    }

    testWidgets('a tablet keeps the readable width', (tester) async {
      await _open(tester, size: const Size(1024, 1366));
      expect(tester.getSize(_section(1)).width, lessThanOrEqualTo(600));
      expect(tester.getSize(find.byType(TcButton)).width, 600);
      expect(tester.getCenter(find.byType(TcButton)).dx, 512);
    });
  });
}
