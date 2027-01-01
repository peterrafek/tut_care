import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/device/torch.dart';

import '../../helpers/fake_services.dart';

class _Module extends TorchModule {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('tut_care/torch');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('The phone’s torch', () {
    void answer(Future<Object?> Function(MethodCall call)? handler) =>
        messenger.setMockMethodCallHandler(channel, handler);
    tearDown(() => answer(null));

    test('asks the phone', () async {
      final calls = <(String, Object?)>[];
      answer((call) async {
        calls.add((call.method, call.arguments));
        return true;
      });
      final torch = DeviceTorch();
      expect(await torch.isAvailable(), isTrue);
      expect(await torch.set(on: true), isTrue);
      expect(await torch.set(on: false), isTrue);
      expect(calls, [('isAvailable', null), ('set', true), ('set', false)]);
    });

    test('a failing or missing torch is no torch', () async {
      expect(await DeviceTorch().isAvailable(), isFalse);
      answer((_) async => throw PlatformException(code: 'busy'));
      expect(await DeviceTorch().isAvailable(), isFalse);
      expect(await DeviceTorch().set(on: true), isFalse);
    });
  });

  group('The pretend torch', () {
    test('stands in where there is none, and lights nothing', () async {
      final phone = FakeTorch()..available = false;
      final torch = PretendTorch(phone);
      expect(await torch.isAvailable(), isTrue);
      expect(await torch.set(on: true), isTrue);
      expect(phone.log, isEmpty);
    });

    test('leaves a real torch as it is', () async {
      final phone = FakeTorch();
      final torch = PretendTorch(phone);
      expect(await torch.isAvailable(), isTrue);
      expect(await torch.set(on: true), isTrue);
      expect(phone.isOn, isTrue);
      phone.fails = true;
      expect(await torch.set(on: false), isFalse);
    });

    test('is in debug builds', () {
      expect(_Module().torch(), isA<PretendTorch>());
    });
  });
}
