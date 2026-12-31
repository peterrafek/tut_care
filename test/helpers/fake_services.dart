import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/usage.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/user/account_deletion.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/camera/live_camera.dart';
import 'package:tut_care/core/device/screen_awake.dart';
import 'package:tut_care/core/device/torch.dart';
import 'package:tut_care/core/live_assist/live_assistant.dart';
import 'package:tut_care/core/location/location_service.dart';
import 'package:tut_care/core/map/map_tile_source.dart';
import 'package:tut_care/core/media/photo_picker.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/exceptions/response_exceptions.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/trips/trip_ending_service.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_picker.dart';

/// The backend's account deletion, answered by hand: no request is sent.
class FakeAccountDeletion implements AccountDeletion {
  int calls = 0;

  /// Why it fails; null confirms the deletion.
  ApiErrorKind? failure;

  /// Holds the answer until completed.
  Completer<void>? gate;

  @override
  Future<Result<void>> deleteAccount() async {
    calls++;
    await gate?.future;
    return switch (failure) {
      null => Success(null),
      final kind => Failure(
          responseException: ResponseException.fromApiError(
            ApiError(kind: kind),
          ),
        ),
    };
  }
}

/// A [SpeechService] a test drives by hand: no microphone involved.
class FakeSpeechService implements SpeechService {
  /// What [prepare] answers; null means ready.
  SpeechFailure? prepareResult;

  /// What [start] answers; null means listening started.
  SpeechFailure? startResult;

  int prepareCalls = 0;
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  int openSettingsCalls = 0;
  String? lastLanguageCode;

  void Function(String text, bool isFinal)? _onResult;
  void Function(SpeechFailure failure)? _onError;
  void Function()? _onStopped;

  @override
  Future<SpeechFailure?> prepare() async {
    prepareCalls++;
    return prepareResult;
  }

  @override
  Future<SpeechFailure?> start({
    required String languageCode,
    required void Function(String text, bool isFinal) onResult,
    required void Function(SpeechFailure failure) onError,
    required void Function() onStopped,
  }) async {
    startCalls++;
    lastLanguageCode = languageCode;
    _onResult = onResult;
    _onError = onError;
    _onStopped = onStopped;
    return startResult;
  }

  @override
  Future<void> stop() async => stopCalls++;

  @override
  Future<void> cancel() async => cancelCalls++;

  @override
  Future<void> openAppSettings() async => openSettingsCalls++;

  // What the recogniser would report while the user speaks.
  void hear(String text, {bool isFinal = false}) =>
      _onResult?.call(text, isFinal);

  void fail(SpeechFailure failure) => _onError?.call(failure);

  void finish() => _onStopped?.call();
}

/// A [LocationService] a test drives by hand: no GPS or geocoder involved.
class FakeLocationService implements LocationService {
  /// What [requestPermission] answers.
  LocationPermissionResult permissionResult = LocationPermissionResult.granted;

  /// What [currentLocation] answers, unless [pending] holds it back.
  LocationResult result = const LocationSuccess(
    ResolvedLocation(
      latitude: 30.0444,
      longitude: 31.2357,
      address: 'Tahrir Square, Downtown, Cairo',
      area: 'Downtown, Cairo',
    ),
  );

  /// When set, [currentLocation] waits for it: a test completes it to end the
  /// lookup, and can look at the screen while it runs.
  Completer<LocationResult>? pending;

  int requestPermissionCalls = 0;
  int currentLocationCalls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;
  String? lastLanguageCode;

  @override
  Future<LocationPermissionResult> requestPermission() async {
    requestPermissionCalls++;
    return permissionResult;
  }

  @override
  Future<LocationResult> currentLocation({required String languageCode}) {
    currentLocationCalls++;
    lastLanguageCode = languageCode;
    return pending?.future ?? Future.value(result);
  }

  @override
  Future<void> openAppSettings() async => openAppSettingsCalls++;

  @override
  Future<void> openLocationSettings() async => openLocationSettingsCalls++;
}

/// Map tiles without the network: an empty layer.
class BlankMapTileSource implements MapTileSource {
  @override
  Widget buildLayer() => const SizedBox.shrink();

  @override
  String get attribution => '';
}

/// A [PhotoPicker] that returns [result] without opening the gallery.
class FakePhotoPicker implements PhotoPicker {
  Uint8List? result;
  int calls = 0;

  @override
  Future<Uint8List?> pick({double maxSize = 512}) async {
    calls++;
    return result;
  }
}

/// A [PermissionStatusService] whose answers a test sets in [states].
class FakePermissionStatusService implements PermissionStatusService {
  final states = <AppPermission, AppPermissionState>{
    AppPermission.location: AppPermissionState.whileUsing,
    AppPermission.camera: AppPermissionState.allowed,
    AppPermission.microphone: AppPermissionState.allowed,
    AppPermission.notifications: AppPermissionState.allowed,
  };
  int statusCalls = 0;
  int openSettingsCalls = 0;

  /// Looks at the camera permission, and the phone's dialogs shown for it.
  int accessCalls = 0;
  int askCalls = 0;

  /// What the person answers in the phone's camera dialog.
  CameraAccess answer = CameraAccess.allowed;

  /// While set, the phone's answers about the camera wait for it.
  Completer<void>? hold;

  CameraAccess _notAllowed = CameraAccess.canAsk;

  /// The camera permission, in step with [states].
  CameraAccess get camera =>
      states[AppPermission.camera] == AppPermissionState.allowed
          ? CameraAccess.allowed
          : _notAllowed;

  set camera(CameraAccess access) {
    final allowed = access == CameraAccess.allowed;
    states[AppPermission.camera] =
        allowed ? AppPermissionState.allowed : AppPermissionState.notAllowed;
    if (!allowed) _notAllowed = access;
  }

  @override
  Future<AppPermissionState> status(AppPermission permission) async {
    statusCalls++;
    return states[permission]!;
  }

  @override
  Future<CameraAccess> cameraAccess() async {
    accessCalls++;
    await hold?.future;
    return camera;
  }

  @override
  Future<CameraAccess> askForCamera() async {
    askCalls++;
    await hold?.future;
    return camera = answer;
  }

  @override
  Future<void> openSettings() async => openSettingsCalls++;
}

/// A [ServicesCardPicker] a test drives by hand: no system picker involved.
class FakeServicesCardPicker implements ServicesCardPicker {
  /// What [upload] and [scan] answer; null means the person cancelled.
  Uint8List? uploadResult;
  Uint8List? scanResult;

  /// The person refuses the camera.
  bool cameraDenied = false;

  int uploadCalls = 0;
  int scanCalls = 0;

  /// While set, a pick waits for it (a picker still open).
  Completer<void>? hold;

  @override
  Future<Uint8List?> upload() async {
    uploadCalls++;
    await hold?.future;
    return uploadResult;
  }

  @override
  Future<Uint8List?> scan() async {
    scanCalls++;
    await hold?.future;
    if (cameraDenied) throw const CameraPermissionDenied();
    return scanResult;
  }
}

/// A [LiveCamera] without a camera. [log] has what was asked of it, in order.
class FakeLiveCamera implements LiveCamera {
  bool hasTorch = true;

  /// The torch doesn't do what it is told.
  bool torchFails = false;

  /// What [start] throws, if anything.
  Exception? failure;

  /// While set, [start] waits for it (the permission dialog is open).
  Completer<void>? hold;

  /// While set, [pause] waits for it.
  Completer<void>? holdPause;

  final log = <String>[];
  bool isOpen = false;
  bool isFrozen = false;
  bool torchOn = false;

  @override
  Future<bool> start() async {
    log.add('start');
    await hold?.future;
    if (failure case final e?) throw e;
    isOpen = true;
    isFrozen = false;
    return hasTorch;
  }

  @override
  Future<void> pause() async {
    log.add('pause');
    await holdPause?.future;
    isFrozen = true;
  }

  @override
  Future<void> resume() async {
    log.add('resume');
    isFrozen = false;
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    log.add(on ? 'torch on' : 'torch off');
    if (torchFails) return false;
    torchOn = on;
    return true;
  }

  @override
  Future<void> stop() async {
    log.add('stop');
    isOpen = false;
    torchOn = false;
  }

  static const previewKey = Key('camera picture');

  @override
  Widget buildPreview() => const SizedBox.expand(key: previewKey);
}

/// A [Torch] without a light. [log] has what it was told, in order.
class FakeTorch implements Torch {
  bool available = true;

  /// The torch doesn't do what it is told.
  bool fails = false;

  /// While set, [set] waits for it.
  Completer<void>? hold;

  final log = <bool>[];
  bool isOn = false;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> set({required bool on}) async {
    log.add(on);
    await hold?.future;
    if (fails) return false;
    isOn = on;
    return true;
  }
}

/// A [ScreenAwake] that remembers what it was told, in order.
class FakeScreenAwake implements ScreenAwake {
  final log = <bool>[];
  bool get isOn => log.isNotEmpty && log.last;

  @override
  Future<void> keepOn({required bool on}) async => log.add(on);
}

/// A [LiveAssistant] that counts the questions.
class FakeLiveAssistant implements LiveAssistant {
  @override
  bool isAvailable = true;

  final asked = <String>[];

  @override
  Future<void> ask({required String languageCode}) async =>
      asked.add(languageCode);
}

/// A [TripEndingService] a test drives by hand: it can hold the request open,
/// and fail a given number of times.
class ScriptedTripEndingService implements TripEndingService {
  /// While set, [endTrip] waits for it (the request is "running").
  Completer<void>? hold;

  /// How many of the next calls fail.
  int failuresLeft = 0;

  /// Every call, failed ones included, in order.
  final List<String> calls = [];

  /// The trips that were really ended.
  final List<String> ended = [];

  @override
  Future<void> endTrip(String tripId) async {
    calls.add(tripId);
    final gate = hold;
    if (gate != null) await gate.future;
    if (failuresLeft > 0) {
      failuresLeft--;
      throw const TripEndException('scripted failure');
    }
    ended.add(tripId);
  }
}

/// A store with no products: tests and debug builds use the brief's numbers,
/// so nothing here is asked for prices. Give [prices] to test a release build.
///
/// [onBuy] is what the store does when the sheet is opened: it returns the
/// events the store reports (default: nothing, the sheet just sits there).
class FakeBillingService implements BillingService {
  FakeBillingService({
    this.prices = const {},
    this.unavailable = false,
    this.onBuy,
    this.cannotOpenSheet = false,
  });

  final Map<String, StorePrice> prices;
  final bool unavailable;
  final bool cannotOpenSheet;

  /// Can be changed during a test, e.g. after buying a plan.
  List<BillingEvent> Function(String productId)? onBuy;
  int priceCalls = 0;
  final bought = <String>[];
  final changes = <SubscriptionChange?>[];
  final completed = <PurchaseReceipt>[];
  final _events = StreamController<BillingEvent>.broadcast();

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<Map<String, StorePrice>> loadPrices(Set<String> productIds) async {
    priceCalls++;
    if (unavailable) throw const BillingUnavailable('fake');
    return {
      for (final id in productIds)
        // ignore: use_null_aware_elements
        if (prices[id] case final price?) id: price,
    };
  }

  @override
  Future<void> buySubscription(
    String productId, {
    SubscriptionChange? change,
  }) async {
    changes.add(change);
    if (cannotOpenSheet) throw const BillingUnavailable('no sheet');
    bought.add(productId);
    final script = onBuy?.call(productId) ?? const [];
    Future<void>.delayed(Duration.zero, () {
      for (final event in script) {
        _events.add(event);
      }
    });
  }

  /// What the store says when asked whether the subscription renews.
  bool? renews;
  final pagesOpened = <String>[];

  /// Runs when the store's subscription page opens, e.g. to cancel there.
  void Function()? onPage;

  @override
  Future<void> openSubscriptionPage(String productId) async {
    if (cannotOpenSheet) throw const BillingUnavailable('no page');
    pagesOpened.add(productId);
    onPage?.call();
  }

  @override
  Future<bool?> willRenew(String productId) async => renews;

  @override
  Future<void> buyConsumable(String productId) => buySubscription(productId);

  @override
  Future<void> restorePurchases() async {}

  @override
  Future<void> completePurchase(PurchaseReceipt receipt) async {
    completed.add(receipt);
  }
}

/// The backend's purchase check. [fail] makes it refuse; [renewsOn] is the
/// date the "backend" says, to show it is used as given.
class FakeSubscriptionBackend implements SubscriptionBackend {
  FakeSubscriptionBackend({this.fail = false, DateTime? renewsOn, this.gate})
      : renewsOn = renewsOn ?? DateTime(2027, 3, 14);

  /// Holds the answer until completed: shows the "confirming" moment.
  final Completer<void>? gate;

  final bool fail;
  final DateTime renewsOn;
  final verified = <PurchaseReceipt>[];

  @override
  Future<ExtraBalance> verifyTopUp(PurchaseReceipt receipt) async {
    verified.add(receipt);
    if (gate != null) await gate!.future;
    if (fail) throw const VerificationFailed('fake');
    final pack = SubscriptionCatalogue.topUps.firstWhere(
      (p) => receipt.productId.endsWith(p.id),
    );
    return ExtraBalance(
      images: pack.kind == TopUpKind.images ? pack.amount : 0,
      speechMinutes: pack.kind == TopUpKind.speech ? pack.amount : 0,
      validUntil: DateTime(2027, 3, 30),
    );
  }

  @override
  Future<ActiveSubscription> verifyPurchase(PurchaseReceipt receipt) async {
    verified.add(receipt);
    if (gate != null) await gate!.future;
    if (fail) throw const VerificationFailed('fake');
    final parts = receipt.productId.split('.');
    final plan = PlanId.values.firstWhere((p) => p.name == parts[1]);
    final period = BillingPeriod.values.firstWhere((p) => p.name == parts[2]);
    return ActiveSubscription(
      plan: plan,
      period: period,
      priceEgp: SubscriptionCatalogue.plans
          .firstWhere((p) => p.id == plan)
          .priceFor(period)!,
      renewsOn: renewsOn,
    );
  }
}
