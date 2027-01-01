// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import '../../api/client/api_http.dart' as _i9102;
import '../../api/config/config_repository.dart' as _i9103;
import '../../api/auth/auth_repository.dart' as _i9106;
import '../cache/local_user_data.dart' as _i9107;
import '../../presention/auth/phone/views_model/phone_cubit.dart' as _i9108;
import '../../presention/auth/terms/views_model/terms_cubit.dart' as _i9109;
import '../cache/terms_consent_store.dart' as _i9116;
import '../cache/cached_files.dart' as _i9117;
import '../../api/user/account_deletion.dart' as _i9118;
import '../../api/user/debug_account_deletion.dart' as _i9121;
import '../../api/user/account_repository.dart' as _i9119;
import '../../presention/profile/delete_account/views_model/delete_account_cubit.dart'
    as _i9120;
import '../../presention/auth/your_name/views_model/your_name_cubit.dart'
    as _i9110;
import '../../api/user/user_repository.dart' as _i9104;
import '../app_info/app_info.dart' as _i9105;
import '../../api/client/session_store.dart' as _i9101;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../api/client/api_module.dart' as _i272;
import '../../presention/auth/services_card/views_model/services_card_cubit.dart'
    as _i13;
import '../../presention/auth/services_card/views_model/services_card_picker.dart'
    as _i661;
import '../../presention/in_trip/views_model/end_trip_cubit.dart' as _i771;
import '../../presention/payment/payment_data/mock_payment_service.dart'
    as _i9002;
import '../../presention/payment/payment_data/payment_service.dart' as _i9003;
import '../../presention/payment/payment_method/views_model/payment_cubit.dart'
    as _i9001;
import '../../presention/profile/edit_profile/views_model/edit_profile_cubit.dart'
    as _i404;
import '../../presention/profile/help_support/views_model/help_support_cubit.dart'
    as _i845;
import '../../presention/request/request_person/views_model/request_person_cubit.dart'
    as _i487;
import '../accessibility/app_preferences_cubit.dart' as _i804;
import '../cache/ai_settings_store.dart' as _i75;
import '../cache/notification_settings_store.dart' as _i159;
import '../cache/profile_store.dart' as _i87;
import '../cache/request_flow_store.dart' as _i37;
import '../cache/shared_preferences_helper.dart' as _i686;
import '../cache/shared_preferences_module.dart' as _i912;
import '../cache/suggestion_store.dart' as _i22;
import '../global_cubit/global_cubit.dart' as _i209;
import '../location/geolocator_location_service.dart' as _i589;
import '../location/location_service.dart' as _i85;
import '../map/map_tile_source.dart' as _i680;
import '../media/photo_picker.dart' as _i357;
import '../permissions/permission_status_service.dart' as _i995;
import '../billing/billing_service.dart' as _i9201;
import '../billing/play_billing_service.dart' as _i9202;
import '../../api/subscription/subscription_repository.dart' as _i9203;
import '../billing/debug_billing_service.dart' as _i9204;
import '../../api/subscription/subscription_backend.dart' as _i9205;
import '../../api/subscription/local_subscription_backend.dart' as _i9206;
import '../../presention/subscription/demo_store/demo_payment_sheet.dart'
    as _i9207;
import '../../tut_care_app.dart' as _i9208;
import '../camera/camera_module.dart' as _i9301;
import '../camera/live_camera.dart' as _i9302;
import '../device/screen_awake.dart' as _i9305;
import '../device/torch.dart' as _i9306;
import '../live_assist/live_assistant.dart' as _i9303;
import '../../presention/live_assist/views_model/live_assist_cubit.dart'
    as _i9304;
import '../../presention/share_screen/views_model/share_screen_cubit.dart'
    as _i9307;
import '../../presention/camera_access/views_model/camera_access_cubit.dart'
    as _i9308;
import 'package:flutter/foundation.dart' show kReleaseMode;
import '../secure_storage/secure_storage.dart' as _i23;
import '../speech/speech_service.dart' as _i926;
import '../speech/speech_to_text_service.dart' as _i352;
import '../trips/trip_ending_service.dart' as _i903;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final sharedPreferencesModule = _$SharedPreferencesModule();
    final apiModule = _$ApiModule();
    final cameraModule = _$CameraModule();
    final torchModule = _$TorchModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => sharedPreferencesModule.prefs,
      preResolve: true,
    );
    gh.singleton<_i23.SecureStorage>(() => _i23.SecureStorage());
    gh.singleton<_i9101.SessionStore>(
      () => _i9101.SessionStore(gh<_i23.SecureStorage>()),
    );
    gh.singleton<_i361.Dio>(
      () => apiModule.provideDio(gh<_i9101.SessionStore>()),
    );
    gh.lazySingleton<_i9102.ApiHttp>(() => _i9102.ApiHttp(gh<_i361.Dio>()));
    // Release: Google Play and the (not yet available) backend verification.
    // Debug: a pretend store and backend, unless REAL_BILLING is defined.
    gh.lazySingleton<_i9201.BillingService>(
      () => _kUseRealBilling
          ? _i9202.PlayBillingService()
          : _i9204.DebugBillingService(
              askToPay: (productId) => _i9207.showDemoPaymentSheet(
                _i9208.TutCareApp.navigatorKey.currentContext!,
                productId,
              ),
            ),
    );
    gh.lazySingleton<_i9205.SubscriptionBackend>(
      () => _kUseRealBilling
          ? const _i9205.UnavailableSubscriptionBackend()
          : _i9206.LocalSubscriptionBackend(
              userData: gh<_i9107.LocalUserData>(),
            ),
    );
    gh.lazySingleton<_i9203.SubscriptionRepository>(
      () => _i9203.SubscriptionRepository(
        gh<_i9201.BillingService>(),
        gh<_i9205.SubscriptionBackend>(),
        userData: gh<_i9107.LocalUserData>(),
      ),
    );
    gh.lazySingleton<_i85.LocationService>(
      () => _i589.GeolocatorLocationService(),
    );
    gh.lazySingleton<_i995.PermissionStatusService>(
      () => _i995.DevicePermissionStatusService(),
    );
    gh.lazySingleton<_i9117.CachedFiles>(() => _i9117.CachedFiles());
    gh.lazySingleton<_i357.PhotoPicker>(
      () => _i357.DevicePhotoPicker(gh<_i9117.CachedFiles>()),
    );
    gh.lazySingleton<_i661.ServicesCardPicker>(
      () => _i661.DeviceServicesCardPicker(gh<_i9117.CachedFiles>()),
    );
    gh.lazySingleton<_i680.MapTileSource>(
      () => _i680.OpenStreetMapTileSource(),
    );
    gh.lazySingleton<_i903.TripEndingService>(
      () => _i903.FakeTripEndingService(),
    );
    gh.lazySingleton<_i926.SpeechService>(() => _i352.SpeechToTextService());
    gh.singleton<_i686.SharedPreferencesHelper>(
      () => _i686.SharedPreferencesHelper(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i13.ServicesCardCubit>(
      () => _i13.ServicesCardCubit(
        gh<_i661.ServicesCardPicker>(),
        gh<_i995.PermissionStatusService>(),
      ),
    );
    gh.factory<_i9302.LiveCamera>(() => cameraModule.liveCamera());
    gh.factory<_i9305.ScreenAwake>(() => _i9305.DeviceScreenAwake());
    gh.lazySingleton<_i9303.LiveAssistant>(
      () => const _i9303.UnavailableLiveAssistant(),
    );
    gh.factory<_i9304.LiveAssistCubit>(
      () => _i9304.LiveAssistCubit(
        gh<_i9302.LiveCamera>(),
        gh<_i9303.LiveAssistant>(),
        gh<_i995.PermissionStatusService>(),
        gh<_i9305.ScreenAwake>(),
      ),
    );
    gh.factory<_i9308.CameraAccessCubit>(
      () => _i9308.CameraAccessCubit(gh<_i995.PermissionStatusService>()),
    );
    gh.factory<_i9306.Torch>(() => torchModule.torch());
    gh.factory<_i9307.ShareScreenCubit>(
      () => _i9307.ShareScreenCubit(
        gh<_i9306.Torch>(),
        gh<_i9303.LiveAssistant>(),
      ),
    );
    gh.lazySingleton<_i9105.AppInfo>(() => _i9105.AppInfo());
    gh.lazySingleton<_i9104.UserRepository>(
      () => _i9104.UserRepository(gh<_i9102.ApiHttp>()),
    );
    gh.lazySingleton<_i9103.ConfigRepository>(
      () => _i9103.ConfigRepository(
        gh<_i9102.ApiHttp>(),
        gh<_i686.SharedPreferencesHelper>(),
      ),
    );
    gh.lazySingleton<_i9107.LocalUserData>(
      () => _i9107.LocalUserData(
        gh<_i686.SharedPreferencesHelper>(),
        gh<_i87.ProfileStore>(),
        gh<_i9117.CachedFiles>(),
      ),
    );
    gh.lazySingleton<_i9106.AuthRepository>(
      () => _i9106.AuthRepository(
        gh<_i9102.ApiHttp>(),
        gh<_i9101.SessionStore>(),
        gh<_i9107.LocalUserData>(),
        gh<_i87.ProfileStore>(),
      ),
    );
    // The API has no endpoint for it yet: it always fails, except in debug,
    // where it is a pretend one that sends nothing.
    gh.lazySingleton<_i9118.AccountDeletion>(
      () => _i9121.accountDeletionForThisBuild(),
    );
    gh.lazySingleton<_i9119.AccountRepository>(
      () => _i9119.AccountRepository(
        gh<_i9118.AccountDeletion>(),
        gh<_i9101.SessionStore>(),
        gh<_i9107.LocalUserData>(),
      ),
    );
    gh.factory<_i9120.DeleteAccountCubit>(
      () => _i9120.DeleteAccountCubit(
        gh<_i9119.AccountRepository>(),
        gh<_i9203.SubscriptionRepository>(),
      ),
    );
    gh.factory<_i9108.PhoneCubit>(
      () => _i9108.PhoneCubit(
        gh<_i9106.AuthRepository>(),
        gh<_i9103.ConfigRepository>(),
      ),
    );
    gh.lazySingleton<_i9116.TermsConsentStore>(
      () => _i9116.TermsConsentStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.factory<_i9109.TermsCubit>(
      () => _i9109.TermsCubit(gh<_i9116.TermsConsentStore>()),
    );
    gh.factory<_i9110.YourNameCubit>(
      () => _i9110.YourNameCubit(
        gh<_i9104.UserRepository>(),
        gh<_i87.ProfileStore>(),
        gh<_i9107.LocalUserData>(),
      ),
    );
    gh.factory<_i209.GlobalCubit>(
      () => _i209.GlobalCubit(
        gh<_i9101.SessionStore>(),
        gh<_i686.SharedPreferencesHelper>(),
        gh<_i9103.ConfigRepository>(),
        gh<_i9104.UserRepository>(),
        gh<_i9105.AppInfo>(),
        gh<_i9107.LocalUserData>(),
        gh<_i87.ProfileStore>(),
      ),
    );
    gh.lazySingleton<_i804.AppPreferencesCubit>(
      () => _i804.AppPreferencesCubit(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i75.AiSettingsStore>(
      () => _i75.AiSettingsStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i159.NotificationSettingsStore>(
      () =>
          _i159.NotificationSettingsStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i87.ProfileStore>(
      () => _i87.ProfileStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i37.RequestFlowStore>(
      () => _i37.RequestFlowStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i22.SuggestionStore>(
      () => _i22.SuggestionStore(gh<_i686.SharedPreferencesHelper>()),
    );
    gh.lazySingleton<_i9003.PaymentService>(
      () => _i9002.MockPaymentService(userData: gh<_i9107.LocalUserData>()),
    );
    gh.factory<_i9001.PaymentCubit>(
      () => _i9001.PaymentCubit(gh<_i9003.PaymentService>()),
    );
    gh.factory<_i771.EndTripCubit>(
      () => _i771.EndTripCubit(gh<_i903.TripEndingService>()),
    );
    gh.factory<_i845.HelpSupportCubit>(
      () => _i845.HelpSupportCubit(
        gh<_i926.SpeechService>(),
        gh<_i22.SuggestionStore>(),
      ),
    );
    gh.factory<_i487.RequestPersonCubit>(
      () => _i487.RequestPersonCubit(
        gh<_i926.SpeechService>(),
        gh<_i85.LocationService>(),
        gh<_i37.RequestFlowStore>(),
      ),
    );
    gh.factory<_i404.EditProfileCubit>(
      () => _i404.EditProfileCubit(
        gh<_i926.SpeechService>(),
        gh<_i357.PhotoPicker>(),
        gh<_i87.ProfileStore>(),
        gh<_i9104.UserRepository>(),
      ),
    );
    return this;
  }
}

class _$SharedPreferencesModule extends _i912.SharedPreferencesModule {}

class _$ApiModule extends _i272.ApiModule {}

class _$CameraModule extends _i9301.CameraModule {}

class _$TorchModule extends _i9306.TorchModule {}

/// Release builds always use Google Play; a debug build does only when run
/// with `--dart-define=REAL_BILLING=true`.
const bool _kUseRealBilling =
    kReleaseMode || bool.fromEnvironment('REAL_BILLING');
