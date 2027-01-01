import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_cubit.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_intent.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_picker.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_state.dart';

import '../../helpers/fake_services.dart';

void main() {
  late FakeServicesCardPicker picker;
  late FakePermissionStatusService permissions;
  late ServicesCardCubit cubit;

  setUp(() {
    picker = FakeServicesCardPicker();
    permissions = FakePermissionStatusService();
    cubit = ServicesCardCubit(picker, permissions);
  });

  tearDown(() => cubit.close());

  test('starts with no card and no picker open', () {
    expect(cubit.state, const ServicesCardState());
    expect(cubit.state.hasCard, isFalse);
  });

  test('Upload uses the gallery and keeps the photo', () async {
    picker.uploadResult = Uint8List.fromList([1, 2]);
    await cubit.doIntent(intent: UploadCardIntent());
    expect(picker.uploadCalls, 1);
    expect(picker.scanCalls, 0);
    expect(cubit.state.card, [1, 2]);
    expect(cubit.state.hasCard, isTrue);
    expect(cubit.state.picking, isFalse);
  });

  test('Scan uses the camera and keeps the photo', () async {
    picker.scanResult = Uint8List.fromList([7]);
    await cubit.doIntent(intent: ScanCardIntent());
    expect(picker.scanCalls, 1);
    expect(picker.uploadCalls, 0);
    expect(cubit.state.card, [7]);
  });

  test('refusing the camera keeps the card and is reported each time',
      () async {
    picker.uploadResult = Uint8List.fromList([1]);
    await cubit.doIntent(intent: UploadCardIntent());
    picker.cameraDenied = true;
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.cameraDenials, 1);
    expect(cubit.state.picking, isFalse);
    expect(cubit.state.card, [1]);
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.cameraDenials, 2);
    // Allowed after all.
    picker
      ..cameraDenied = false
      ..scanResult = Uint8List.fromList([5]);
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.card, [5]);
    expect(cubit.state.cameraDenials, 2);
  });

  test('cancelling the camera is not a refusal', () async {
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.cameraDenials, 0);
  });

  test('Settings opens the app settings', () async {
    await cubit.doIntent(intent: OpenSettingsIntent());
    expect(permissions.openSettingsCalls, 1);
  });

  test('a newer photo replaces the older one', () async {
    picker.uploadResult = Uint8List.fromList([1]);
    await cubit.doIntent(intent: UploadCardIntent());
    picker.scanResult = Uint8List.fromList([2]);
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.card, [2]);
  });

  test('cancelling keeps the photo chosen before', () async {
    picker.uploadResult = Uint8List.fromList([1]);
    await cubit.doIntent(intent: UploadCardIntent());
    picker.scanResult = null;
    await cubit.doIntent(intent: ScanCardIntent());
    expect(cubit.state.card, [1]);
    expect(cubit.state.picking, isFalse);
  });

  test('cancelling with no photo leaves none', () async {
    await cubit.doIntent(intent: UploadCardIntent());
    expect(cubit.state.hasCard, isFalse);
  });

  test('is picking while a picker is open, and ignores a second one', () async {
    final hold = picker.hold = Completer<void>();
    final first = cubit.doIntent(intent: UploadCardIntent());
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.picking, isTrue);
    await cubit.doIntent(intent: ScanCardIntent());
    expect(picker.scanCalls, 0);
    hold.complete();
    await first;
    expect(cubit.state.picking, isFalse);
  });

  test('a photo arriving after close is dropped', () async {
    final hold = picker.hold = Completer<void>();
    picker.uploadResult = Uint8List.fromList([1]);
    final pick = cubit.doIntent(intent: UploadCardIntent());
    await cubit.close();
    hold.complete();
    await pick;
    expect(cubit.state.card, isNull);
  });

  test('the device picker scales the photo down to a readable size', () {
    expect(DeviceServicesCardPicker.maxSize, 1600);
    expect(DeviceServicesCardPicker(CachedFiles()), isA<ServicesCardPicker>());
  });

  test('route and copy keys', () {
    expect(RouteNames.servicesCard, '/servicesCardView');
    expect(LocaleKeys.servicesCardTitle, 'servicesCard.title');
    expect(LocaleKeys.servicesCardUpload, 'servicesCard.upload');
    expect(LocaleKeys.servicesCardScan, 'servicesCard.scan');
    expect(LocaleKeys.servicesCardContinue, 'servicesCard.continue');
  });
}
