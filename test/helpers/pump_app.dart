import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/tc_digits.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';

/// Loads the app's fonts so text measures as it does on a device. Without them
/// the test font makes every glyph a square and layouts overflow.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('Inter', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/inter/Inter_18pt-$w.ttf',
  ]);
  await load('Cairo', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/cairo/Cairo-$w.ttf',
  ]);
}

/// Reads the translation files from disk, synchronously, so tests don't need
/// real async asset loading.
class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    final file = File('$path/${locale.languageCode}.json');
    return Future.value(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
  }
}

/// Sets the screen size in logical pixels (the device pixel ratio is 3).
void setScreenSize(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = size * 3;
  addTearDown(tester.view.reset);
}

/// Opens the app on [initialRoute] with the real router, in [locale] and
/// [themeMode].
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  String initialRoute = RouteNames.splash,
  Widget Function(Widget child)? wrap,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      saveLocale: false,
      assetLoader: const _FileAssetLoader(),
      child: Builder(
        builder: (context) {
          final isArabic = context.isArabic;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: TcTheme.light(isArabic: isArabic),
            darkTheme: TcTheme.dark(isArabic: isArabic),
            themeMode: themeMode,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            initialRoute: initialRoute,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            builder: wrap == null ? null : (_, child) => wrap(child!),
          );
        },
      ),
    ),
  );
  await settle(tester);
}

/// Lets frames, route transitions and snack bars run. `pumpAndSettle` is
/// avoided because the map and text cursors never fully settle.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}
