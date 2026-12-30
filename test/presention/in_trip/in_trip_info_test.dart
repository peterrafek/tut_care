import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/in_trip/views_model/in_trip_info.dart';
import 'package:tut_care/presention/request/report_sheet/views/report_sheet.dart';

InTripInfo _info({String name = 'Mona Ahmed', double progress = 0.18}) =>
    InTripInfo(
      tripId: 't-1',
      remaining: '26 min',
      distanceLeft: '11.0 km left',
      destination: 'Dar Al Fouad Hospital',
      clientName: name,
      status: 'Ride in progress',
      progress: progress,
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    Intl.defaultLocale = 'en';
  });

  test('the sample is marked as fake: one id, the design\'s 18%', () {
    expect(InTripInfo.sampleTripId, isNotEmpty);
    expect(InTripInfo.sampleProgress, 0.18);
  });

  group('the letter in the avatar', () {
    test('is the first letter of the name', () {
      expect(_info().initial, 'M');
      expect(_info(name: 'منى أحمد').initial, 'م');
    });

    test('ignores spaces around the name, and copes with an empty one', () {
      expect(_info(name: '  Mona').initial, 'M');
      expect(_info(name: '').initial, '');
      expect(_info(name: '   ').initial, '');
    });

    test('keeps a whole emoji, not half of it', () {
      expect(_info(name: '😀 Mona').initial, '😀');
    });
  });

  group('the first name', () {
    test('is the first word', () {
      expect(_info().firstName, 'Mona');
      expect(_info(name: 'منى أحمد').firstName, 'منى');
    });

    test('copes with extra spaces and an empty name', () {
      expect(_info(name: '  Mona   Ahmed ').firstName, 'Mona');
      expect(_info(name: '').firstName, '');
    });
  });

  group('what a screen reader says', () {
    test('time and distance left', () {
      expect(_info().tripSemantics, '26 min, 11.0 km left');
    });

    test('the person and what the trip is doing', () {
      expect(_info().clientSemantics, 'Mona Ahmed, Ride in progress');
    });

    test('how much of the trip is done, as a percentage', () {
      expect(_info().progressSemantics, '18%');
      expect(_info(progress: 0).progressSemantics, '0%');
      expect(_info(progress: 1).progressSemantics, '100%');
    });
  });

  test('every key the screen and the popups use is in LocaleKeys', () {
    expect(LocaleKeys.inTripEta, 'inTrip.eta');
    expect(LocaleKeys.inTripEndTrip, 'inTrip.endTrip');
    expect(LocaleKeys.endTripConfirmTitle, 'endTrip.confirmTitle');
    expect(LocaleKeys.endTripRetry, 'endTrip.retry');
  });

  test('the route name', () {
    expect(RouteNames.inTrip, '/inTripView');
  });

  group('ReportSheetArgs and the trip id', () {
    test('has none when it is made as before (from a booking)', () {
      const args = ReportSheetArgs(assistantName: 'Peter');
      expect(args.tripId, isNull);
    });

    test('carries the trip it is about', () {
      const args = ReportSheetArgs(assistantName: 'Mona', tripId: 't-1');
      expect(args.tripId, 't-1');
      expect(args.assistantName, 'Mona');
    });
  });
}
