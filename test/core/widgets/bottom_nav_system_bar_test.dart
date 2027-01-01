import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(loadAppFonts);

  // A different colour here shows as an empty strip under the bottom nav.
  const routes = [
    RouteNames.home,
    RouteNames.bookings,
    RouteNames.smartScan,
    RouteNames.profile,
  ];
  for (final route in routes) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$route ${mode.name}: the phone navigation bar has the '
          'bottom nav colour', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        await pumpApp(tester, initialRoute: route, themeMode: mode);
        await settle(tester);

        final colors = mode == ThemeMode.dark ? TcColors.dark : TcColors.light;
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find
              .descendant(
                of: find.byType(TcSystemUiRegion),
                matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              )
              .first,
        );
        expect(find.byType(TcBottomNav), findsOneWidget);
        expect(
          region.value.systemNavigationBarColor,
          colors.bgSurfaceRaised,
        );
      });
    }
  }
}
