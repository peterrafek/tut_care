import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/live_assist/live_assistant.dart';
import 'package:tut_care/presention/live_assist/views_model/live_assist_state.dart';
import 'package:tut_care/presention/share_screen/views_model/share_screen_cubit.dart';
import 'package:tut_care/presention/share_screen/views_model/share_screen_intent.dart';
import 'package:tut_care/presention/share_screen/views_model/share_screen_state.dart';

import '../../helpers/fake_services.dart';

void main() {
  late FakeTorch torch;

  setUp(() => torch = FakeTorch());

  Future<ShareScreenCubit> start({LiveAssistant? assistant}) async {
    final cubit = ShareScreenCubit(
      torch,
      assistant ?? const UnavailableLiveAssistant(),
    );
    addTearDown(cubit.close);
    await cubit.doIntent(intent: StartShareIntent());
    return cubit;
  }

  test('starts live, with the torch off', () async {
    final cubit = await start();
    expect(cubit.state, const ShareScreenState(hasTorch: true));
    expect(torch.log, isEmpty);
  });

  test('a phone without a torch has none', () async {
    torch.available = false;
    final cubit = await start();
    expect(cubit.state.hasTorch, isFalse);
    await cubit.doIntent(intent: ToggleShareTorchIntent());
    expect(torch.log, isEmpty);
  });

  test('Pause and Resume', () async {
    final cubit = await start();
    await cubit.doIntent(intent: TogglePauseShareIntent());
    expect(cubit.state.status, LiveStatus.paused);
    await cubit.doIntent(intent: TogglePauseShareIntent());
    expect(cubit.state.status, LiveStatus.live);
  });

  group('Torch', () {
    test('on and off', () async {
      final cubit = await start();
      await cubit.doIntent(intent: ToggleShareTorchIntent());
      expect(cubit.state.torchOn, isTrue);
      expect(torch.isOn, isTrue);
      await cubit.doIntent(intent: ToggleShareTorchIntent());
      expect(cubit.state.torchOn, isFalse);
      expect(torch.isOn, isFalse);
    });

    test('says off when it does not come on', () async {
      torch.fails = true;
      final cubit = await start();
      await cubit.doIntent(intent: ToggleShareTorchIntent());
      expect(cubit.state.torchOn, isFalse);
    });

    test('a double tap switches it once', () async {
      final cubit = await start();
      torch.hold = Completer();
      final first = cubit.doIntent(intent: ToggleShareTorchIntent());
      await cubit.doIntent(intent: ToggleShareTorchIntent());
      torch.hold!.complete();
      await first;
      expect(torch.log, [true]);
      expect(cubit.state.torchOn, isTrue);
    });

    for (final (name, leave) in [
      ('End', (ShareScreenCubit c) => c.doIntent(intent: EndShareIntent())),
      (
        'the background',
        (ShareScreenCubit c) => c.doIntent(intent: ShareHiddenIntent()),
      ),
      ('closing', (ShareScreenCubit c) => c.close()),
    ]) {
      test('goes off with $name', () async {
        final cubit = await start();
        await cubit.doIntent(intent: ToggleShareTorchIntent());
        await leave(cubit);
        expect(torch.isOn, isFalse);
        expect(cubit.state.torchOn, isFalse);
      });

      test('does not stay on when $name came first', () async {
        final cubit = await start();
        torch.hold = Completer();
        final switching = cubit.doIntent(intent: ToggleShareTorchIntent());
        await leave(cubit);
        torch.hold!.complete();
        await switching;
        expect(torch.isOn, isFalse);
        expect(cubit.state.torchOn, isFalse);
      });
    }

    test('works again after the background', () async {
      final cubit = await start();
      await cubit.doIntent(intent: ShareHiddenIntent());
      await cubit.doIntent(intent: ShareShownIntent());
      await cubit.doIntent(intent: ToggleShareTorchIntent());
      expect(cubit.state.torchOn, isTrue);
    });
  });

  test('ended stays ended', () async {
    final cubit = await start();
    await cubit.doIntent(intent: EndShareIntent());
    await cubit.doIntent(intent: TogglePauseShareIntent());
    await cubit.doIntent(intent: ToggleShareTorchIntent());
    expect(cubit.state.status, LiveStatus.ended);
    expect(torch.log, isEmpty);
  });

  group('Ask', () {
    test('without an AI, every tap says so', () async {
      final cubit = await start();
      await cubit.doIntent(intent: AskAboutScreenIntent(languageCode: 'en'));
      await cubit.doIntent(intent: AskAboutScreenIntent(languageCode: 'en'));
      expect(cubit.state.askRefusals, 2);
    });

    test('with one, it asks in the app’s language, but not while paused',
        () async {
      final assistant = FakeLiveAssistant();
      final cubit = await start(assistant: assistant);
      await cubit.doIntent(intent: AskAboutScreenIntent(languageCode: 'ar'));
      await cubit.doIntent(intent: TogglePauseShareIntent());
      await cubit.doIntent(intent: AskAboutScreenIntent(languageCode: 'ar'));
      expect(assistant.asked, ['ar']);
      expect(cubit.state.askRefusals, 0);
    });
  });
}
