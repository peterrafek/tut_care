import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/presention/in_trip/views_model/end_trip_cubit.dart';
import 'package:tut_care/presention/in_trip/views_model/end_trip_intent.dart';
import 'package:tut_care/presention/in_trip/views_model/end_trip_state.dart';

import '../../helpers/fake_services.dart';

/// Lets the cubit's pending futures and the stream's events run.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late ScriptedTripEndingService service;
  late EndTripCubit cubit;
  late List<EndTripPhase> phases;

  setUp(() {
    service = ScriptedTripEndingService();
    cubit = EndTripCubit(service);
    phases = [];
    cubit.stream.listen((state) => phases.add(state.phase));
  });

  tearDown(() => cubit.close());

  Future<void> confirm([String id = 'trip-1']) =>
      cubit.doIntent(intent: ConfirmEndTripIntent(tripId: id));

  test('starts idle, with nothing asked of the server', () {
    expect(cubit.state.phase, EndTripPhase.idle);
    expect(cubit.state.isEnding, isFalse);
    expect(service.calls, isEmpty);
  });

  group('confirm', () {
    test('ends the trip: ending, then ended', () async {
      await confirm();
      await _flush();
      expect(phases, [EndTripPhase.ending, EndTripPhase.ended]);
      expect(service.calls, ['trip-1']);
      expect(service.ended, ['trip-1']);
    });

    test(
      'is "ending" while the request runs, and ends nothing before',
      () async {
        service.hold = Completer<void>();
        final done = confirm();
        await _flush();
        expect(cubit.state.phase, EndTripPhase.ending);
        expect(cubit.state.isEnding, isTrue);
        expect(service.ended, isEmpty);
        service.hold!.complete();
        await done;
        expect(cubit.state.phase, EndTripPhase.ended);
        expect(service.ended, ['trip-1']);
      },
    );
  });

  group('failure and retry', () {
    test('a failure leaves the trip active: ending, then failed', () async {
      service.failuresLeft = 1;
      await confirm();
      await _flush();
      expect(phases, [EndTripPhase.ending, EndTripPhase.failed]);
      expect(service.ended, isEmpty);
    });

    test('"Try again" asks again, and can succeed', () async {
      service.failuresLeft = 1;
      await confirm();
      await confirm();
      await _flush();
      expect(phases, [
        EndTripPhase.ending,
        EndTripPhase.failed,
        EndTripPhase.ending,
        EndTripPhase.ended,
      ]);
      expect(service.calls, ['trip-1', 'trip-1']);
      expect(service.ended, ['trip-1']);
    });

    test('can fail again and again, one request per try', () async {
      service.failuresLeft = 3;
      for (var i = 0; i < 3; i++) {
        await confirm();
        expect(cubit.state.phase, EndTripPhase.failed);
      }
      expect(service.calls, hasLength(3));
      await confirm();
      expect(cubit.state.phase, EndTripPhase.ended);
    });

    test('any error, not only the service\'s own, is a failure', () async {
      final broken = _ThrowingService();
      final c = EndTripCubit(broken);
      await c.doIntent(intent: ConfirmEndTripIntent(tripId: 'x'));
      expect(c.state.phase, EndTripPhase.failed);
      await c.close();
    });
  });

  group('double tap', () {
    test('a second tap while the request runs sends nothing', () async {
      service.hold = Completer<void>();
      final first = confirm();
      await _flush();
      await confirm();
      await confirm();
      expect(service.calls, hasLength(1));
      service.hold!.complete();
      await first;
      await _flush();
      expect(service.ended, ['trip-1']);
      expect(phases, [EndTripPhase.ending, EndTripPhase.ended]);
    });

    test('a tap after the trip ended sends nothing', () async {
      await confirm();
      await confirm();
      expect(service.calls, hasLength(1));
      expect(cubit.state.phase, EndTripPhase.ended);
    });
  });

  test(
    'closing while the request runs emits nothing and does not throw',
    () async {
      service.hold = Completer<void>();
      final done = confirm();
      await _flush();
      await cubit.close();
      service.hold!.complete();
      await done;
      expect(phases, [EndTripPhase.ending]);
    },
  );

  test('state equality is by phase', () {
    expect(
      const EndTripState(phase: EndTripPhase.failed),
      const EndTripState(phase: EndTripPhase.failed),
    );
    expect(
      const EndTripState(),
      isNot(const EndTripState(phase: EndTripPhase.ended)),
    );
  });
}

class _ThrowingService extends ScriptedTripEndingService {
  @override
  Future<void> endTrip(String tripId) async => throw StateError('boom');
}
