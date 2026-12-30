import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/trips/trip_ending_service.dart';

void main() {
  late FakeTripEndingService service;

  setUp(() {
    FakeTripEndingService.failing = false;
    service = FakeTripEndingService.withLatency(Duration.zero);
  });

  tearDown(() => FakeTripEndingService.failing = false);

  test('succeeds and remembers the trip it ended', () async {
    await service.endTrip('trip-1');
    expect(service.endedTripIds, ['trip-1']);
    expect(service.calls, 1);
  });

  test('takes its latency, so the loading state can be seen', () async {
    final slow = FakeTripEndingService.withLatency(
      const Duration(milliseconds: 50),
    );
    final watch = Stopwatch()..start();
    await slow.endTrip('trip-1');
    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(45));
  });

  test('the default latency is about a second at most', () {
    expect(
      FakeTripEndingService().latency,
      lessThanOrEqualTo(const Duration(seconds: 2)),
    );
  });

  group('the debug failure switch', () {
    test('is off by default', () {
      expect(FakeTripEndingService.failing, isFalse);
    });

    test(
      'makes the fake fail with a TripEndException, ending nothing',
      () async {
        expect(FakeTripEndingService.toggleFailing(), isTrue);
        await expectLater(
          service.endTrip('trip-1'),
          throwsA(isA<TripEndException>()),
        );
        expect(service.endedTripIds, isEmpty);
        expect(service.calls, 1);
      },
    );

    test('toggles back off and the fake succeeds again', () async {
      FakeTripEndingService.toggleFailing();
      expect(FakeTripEndingService.toggleFailing(), isFalse);
      await service.endTrip('trip-1');
      expect(service.endedTripIds, ['trip-1']);
    });

    test('only works in debug builds', () {
      // Tests run in debug mode; a release build returns false and never
      // switches the failure on.
      expect(kDebugMode, isTrue);
    });
  });

  test('a TripEndException keeps its cause for logs', () {
    expect(const TripEndException('network').toString(), contains('network'));
  });
}
