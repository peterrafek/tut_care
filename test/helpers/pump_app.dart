import 'package:tut_care/core/cache/ai_settings_store.dart';
import 'package:tut_care/presention/payment/payment_data/mock_payment_service.dart';
import 'package:tut_care/presention/payment/payment_data/payment_service.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_cubit.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_cubit.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_picker.dart';
import 'package:tut_care/core/cache/suggestion_store.dart';
import 'package:tut_care/core/cache/terms_consent_store.dart';
import 'package:tut_care/presention/profile/help_support/views_model/help_support_cubit.dart';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:tut_care/api/auth/auth_repository.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/api_module.dart';
import 'package:tut_care/api/user/user_repository.dart';
import 'package:tut_care/api/user/account_repository.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/presention/profile/delete_account/views_model/delete_account_cubit.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/presention/auth/phone/views_model/phone_cubit.dart';
import 'package:tut_care/presention/auth/terms/terms_data/terms_document.dart';
import 'package:tut_care/presention/auth/terms/views_model/terms_cubit.dart';
import 'package:tut_care/presention/auth/your_name/views_model/your_name_cubit.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/accessibility/tap_guard.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/cache/notification_settings_store.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/request_flow_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/l10n/tc_digits.dart';
import 'package:tut_care/core/live_assist/live_assistant.dart';
import 'package:tut_care/core/location/location_service.dart';
import 'package:tut_care/core/map/map_tile_source.dart';
import 'package:tut_care/core/media/photo_picker.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/trips/trip_ending_service.dart';
import 'package:tut_care/presention/in_trip/views_model/end_trip_cubit.dart';
import 'package:tut_care/presention/camera_access/views_model/camera_access_cubit.dart';
import 'package:tut_care/presention/live_assist/views_model/live_assist_cubit.dart';
import 'package:tut_care/presention/share_screen/views_model/share_screen_cubit.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'fake_http.dart';
import 'package:tut_care/presention/profile/edit_profile/views_model/edit_profile_cubit.dart';
import 'package:tut_care/presention/request/request_person/views_model/request_person_cubit.dart';

import 'fake_services.dart';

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

/// Reads the legal text from disk, for the same reason.
Future<TermsDocument> _loadTerms(String languageCode) {
  final language = languageCode == 'ar' ? 'ar' : 'en';
  final file = File('assets/legal/terms_$language.json');
  return Future.value(
    TermsDocument.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    ),
  );
}

/// Everything a screen test can look at or drive.
class TestHarness {
  TestHarness({
    required this.speech,
    required this.location,
    required this.store,
    required this.preferences,
    required this.profile,
    required this.photos,
    required this.permissions,
    required this.suggestions,
    required this.servicesCards,
    required this.tripEnding,
    required this.camera,
    required this.torch,
    required this.screen,
    required this.deletion,
  });

  final FakeSpeechService speech;
  final FakeLocationService location;
  final RequestFlowStore store;
  final SharedPreferences preferences;
  final ProfileStore profile;
  final FakePhotoPicker photos;
  final FakePermissionStatusService permissions;
  final SuggestionStore suggestions;
  final FakeServicesCardPicker servicesCards;
  final ScriptedTripEndingService tripEnding;
  final FakeLiveCamera camera;

  /// Share Screen's torch.
  final FakeTorch torch;
  final FakeScreenAwake screen;
  final FakeAccountDeletion deletion;
}

/// The language screen lists what the config offers. Most screen tests want
/// every language the app has files for, so this offers all six; the real
/// filtering has its own tests (config_test, language_view_test).
class _AllLanguagesConfig extends ConfigRepository {
  _AllLanguagesConfig()
      : super(ApiHttp(Dio()), SharedPreferencesHelper(_NoPreferences()));

  @override
  List<AppLanguage> get offeredLanguages => AppLanguage.values;
}

class _NoPreferences implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

FakeReply _offline(RequestOptions _) => FakeReply.fail(connectionError());

/// What the fake server answers: offline unless a test replaces it. Nothing
/// ever reaches the network.
FakeReply Function(RequestOptions) testServer = _offline;

/// The person in the design, as stored after signing in.
Map<String, Object> signedInPerson(Locale locale) => locale.languageCode == 'ar'
    ? const {
        ConstKeys.profileName: 'أحمد حسن',
        ConstKeys.profilePhone: '+20 10 1234 5678',
        ConstKeys.profileArea: 'الدقي، الجيزة',
      }
    : const {
        ConstKeys.profileName: 'Ahmed Hassan',
        ConstKeys.profilePhone: '+20 10 1234 5678',
        ConstKeys.profileArea: 'Dokki, Giza',
      };

/// Registers the sign-in services that are not registered yet. Their calls go
/// to [testServer].
void registerAuthServices(SharedPreferences preferences, ProfileStore profile) {
  if (getIt.isRegistered<PhoneCubit>()) return;
  final session = getIt.isRegistered<SessionStore>()
      ? getIt<SessionStore>()
      : SessionStore(FakeSecureStorage());
  final api = ApiHttp(
    buildApiDio(
      session: session,
      baseUrl: 'https://example.test/api/v1',
      adapter: FakeServer((request) => testServer(request)),
    ),
  );
  final userData = LocalUserData(SharedPreferencesHelper(preferences), profile);
  if (!getIt.isRegistered<SessionStore>()) {
    getIt.registerSingleton<SessionStore>(session);
  }
  if (!getIt.isRegistered<SpeechService>()) {
    getIt.registerSingleton<SpeechService>(FakeSpeechService());
  }
  if (!getIt.isRegistered<ConfigRepository>()) {
    getIt.registerSingleton<ConfigRepository>(_AllLanguagesConfig());
  }
  if (!getIt.isRegistered<SubscriptionRepository>()) {
    getIt.registerSingleton<SubscriptionRepository>(
      SubscriptionRepository(
        FakeBillingService(),
        FakeSubscriptionBackend(),
        userData: userData,
        useLocal: true,
      ),
    );
  }
  getIt
    ..registerSingleton<LocalUserData>(userData)
    ..registerSingleton<UserRepository>(UserRepository(api))
    ..registerSingleton<AuthRepository>(
      AuthRepository(api, session, userData, profile),
    )
    ..registerFactory<PhoneCubit>(
      () => PhoneCubit(getIt<AuthRepository>(), getIt<ConfigRepository>()),
    )
    ..registerFactory<TermsCubit>(
      () => TermsCubit(
        TermsConsentStore(SharedPreferencesHelper(preferences)),
        null,
        _loadTerms,
      ),
    )
    ..registerFactory<YourNameCubit>(
      () => YourNameCubit(getIt<UserRepository>(), profile, userData),
    );
}

/// Registers fakes in the real service locator, as the app registers the real
/// services, and returns them.
Future<TestHarness> setUpServices(
  WidgetTester tester, {
  Map<String, Object> storedValues = const {},
}) async {
  SharedPreferences.setMockInitialValues(storedValues);
  testServer = _offline;
  // Values saved during a test must not leak into the next one.
  addTearDown(() => SharedPreferences.setMockInitialValues({}));
  final preferences = (await tester.runAsync(SharedPreferences.getInstance))!;

  final speech = FakeSpeechService();
  final location = FakeLocationService();
  final store = RequestFlowStore(SharedPreferencesHelper(preferences));
  final profile = ProfileStore(SharedPreferencesHelper(preferences));
  final photos = FakePhotoPicker();
  final permissions = FakePermissionStatusService();
  final suggestions = SuggestionStore(SharedPreferencesHelper(preferences));
  final servicesCards = FakeServicesCardPicker();
  final camera = FakeLiveCamera();
  final torch = FakeTorch();
  final screen = FakeScreenAwake();
  final tripEnding = ScriptedTripEndingService();

  await getIt.reset();
  getIt
    ..registerSingleton<SpeechService>(speech)
    ..registerSingleton<LocationService>(location)
    ..registerSingleton<MapTileSource>(BlankMapTileSource())
    ..registerSingleton<RequestFlowStore>(store)
    ..registerFactory<RequestPersonCubit>(
      () => RequestPersonCubit(speech, location, store),
    )
    ..registerSingleton<ProfileStore>(profile)
    ..registerSingleton<NotificationSettingsStore>(
      NotificationSettingsStore(SharedPreferencesHelper(preferences)),
    )
    ..registerSingleton<PhotoPicker>(photos)
    // Never the computer's own temporary folder.
    ..registerSingleton<CachedFiles>(
      CachedFiles(folders: () async => const []),
    )
    ..registerSingleton<PermissionStatusService>(permissions)
    ..registerFactory<EditProfileCubit>(
      () => EditProfileCubit(speech, photos, profile, getIt<UserRepository>()),
    )
    ..registerSingleton<ServicesCardPicker>(servicesCards)
    ..registerSingleton<TripEndingService>(tripEnding)
    ..registerFactory<EndTripCubit>(() => EndTripCubit(tripEnding))
    ..registerSingleton<PaymentService>(
      MockPaymentService(latency: Duration.zero),
    )
    ..registerFactory<PaymentCubit>(() => PaymentCubit(getIt<PaymentService>()))
    ..registerFactory<ServicesCardCubit>(
      () => ServicesCardCubit(servicesCards, permissions),
    )
    ..registerFactory<CameraAccessCubit>(() => CameraAccessCubit(permissions))
    // The assistant is the real one: no AI is connected.
    ..registerFactory<LiveAssistCubit>(
      () => LiveAssistCubit(
        camera,
        const UnavailableLiveAssistant(),
        permissions,
        screen,
      ),
    )
    ..registerFactory<ShareScreenCubit>(
      () => ShareScreenCubit(torch, const UnavailableLiveAssistant()),
    )
    ..registerSingleton<AiSettingsStore>(
      AiSettingsStore(SharedPreferencesHelper(preferences)),
    )
    ..registerSingleton<SuggestionStore>(suggestions)
    ..registerFactory<HelpSupportCubit>(
      () => HelpSupportCubit(speech, suggestions),
    );
  registerAuthServices(preferences, profile);
  final deletion = FakeAccountDeletion();
  getIt.registerFactory<DeleteAccountCubit>(
    () => DeleteAccountCubit(
      AccountRepository(
        deletion,
        getIt<SessionStore>(),
        getIt<LocalUserData>(),
      ),
      getIt<SubscriptionRepository>(),
    ),
  );
  addTearDown(getIt.reset);

  return TestHarness(
    speech: speech,
    location: location,
    store: store,
    preferences: preferences,
    profile: profile,
    photos: photos,
    permissions: permissions,
    suggestions: suggestions,
    servicesCards: servicesCards,
    tripEnding: tripEnding,
    camera: camera,
    torch: torch,
    screen: screen,
    deletion: deletion,
  );
}

/// Sets the screen size in logical pixels (the device pixel ratio is 3).
void setScreenSize(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = size * 3;
  addTearDown(tester.view.reset);
}

/// Opens the app on [initialRoute] with the real router, in [locale] and
/// [themeMode]. Pass [home] to open that widget instead (e.g. a screen with
/// fake services); the router still handles everything it pushes.
///
/// Pass [preferences] to run the app as main.dart does: the theme (Same as
/// phone / Light / Dark), sizes and accessibility come from that cubit and
/// change live; [themeMode] is then ignored.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  String initialRoute = RouteNames.requestPerson,
  Widget Function(Widget child)? wrap,
  Widget? home,
  AppPreferencesCubit? preferences,

  /// Ignores touches right after a screen change, as the app does. Off by
  /// default, so that tests don't have to wait for it.
  bool tapGuard = false,
}) async {
  // Start from nothing, so a second call in the same test really switches
  // the language (EasyLocalization keeps the first one otherwise).
  await tester.pumpWidget(const SizedBox.shrink());
  // Profile and its settings read saved values; tests that don't set up
  // services get empty stores (the design's defaults).
  // Screens that start a payment read the fare from the payment service.
  if (!getIt.isRegistered<PaymentService>()) {
    getIt.registerSingleton<PaymentService>(
      MockPaymentService(latency: Duration.zero),
    );
    addTearDown(() {
      if (getIt.isRegistered<PaymentService>()) {
        getIt.unregister<PaymentService>();
      }
    });
  }
  if (!getIt.isRegistered<ProfileStore>()) {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    getIt.registerSingleton<ProfileStore>(
      ProfileStore(SharedPreferencesHelper(prefs)),
    );
    addTearDown(() {
      if (getIt.isRegistered<ProfileStore>()) getIt.unregister<ProfileStore>();
    });
  }
  if (!getIt.isRegistered<PhoneCubit>()) {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    registerAuthServices(prefs, getIt<ProfileStore>());
    addTearDown(() {
      for (final unregister in <void Function()>[
        () => getIt.unregister<PhoneCubit>(),
        () => getIt.unregister<TermsCubit>(),
        () => getIt.unregister<YourNameCubit>(),
        () => getIt.unregister<AuthRepository>(),
        () => getIt.unregister<UserRepository>(),
        () => getIt.unregister<LocalUserData>(),
        () => getIt.unregister<ConfigRepository>(),
        () => getIt.unregister<SessionStore>(),
        () => getIt.unregister<SpeechService>(),
      ]) {
        try {
          unregister();
        } on Object {
          // Already removed by getIt.reset().
        }
      }
    });
  }
  if (!getIt.isRegistered<NotificationSettingsStore>()) {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    getIt.registerSingleton<NotificationSettingsStore>(
      NotificationSettingsStore(SharedPreferencesHelper(prefs)),
    );
    addTearDown(() {
      if (getIt.isRegistered<NotificationSettingsStore>()) {
        getIt.unregister<NotificationSettingsStore>();
      }
    });
  }
  if (!getIt.isRegistered<AiSettingsStore>()) {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    getIt.registerSingleton<AiSettingsStore>(
      AiSettingsStore(SharedPreferencesHelper(prefs)),
    );
    addTearDown(() {
      if (getIt.isRegistered<AiSettingsStore>()) {
        getIt.unregister<AiSettingsStore>();
      }
    });
  }
  // Every screen can read the app preferences, as under main.dart. Tests
  // that pass their own cubit in [wrap] shadow this one.
  final defaultPrefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final preferencesCubit =
      preferences ?? AppPreferencesCubit(SharedPreferencesHelper(defaultPrefs));
  if (preferences == null) addTearDown(preferencesCubit.close);
  final observer = TapGuardObserver();
  Widget guarded(Widget child) =>
      tapGuard ? TapGuard(observer: observer, child: child) : child;
  await tester.pumpWidget(
    BlocProvider<AppPreferencesCubit>.value(
      value: preferencesCubit,
      child: EasyLocalization(
        supportedLocales: AppLanguage.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        useFallbackTranslations: true,
        startLocale: locale,
        saveLocale: false,
        assetLoader: const _FileAssetLoader(),
        child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
          builder: (context, prefs) {
            final isArabic = context.isArabic;
            final followPrefs = preferences != null;
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorObservers: [if (tapGuard) observer],
              theme: TcTheme.light(isArabic: isArabic),
              darkTheme: TcTheme.dark(isArabic: isArabic),
              themeMode: followPrefs ? prefs.themeMode : themeMode,
              onGenerateRoute: AppRoutes.onGenerateRoute,
              initialRoute: home == null ? initialRoute : null,
              home: home,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              builder: followPrefs
                  ? (_, child) => TcAccessibilityScope(
                        preferences: prefs,
                        child: guarded(wrap == null ? child! : wrap(child!)),
                      )
                  : (_, child) => guarded(wrap == null ? child! : wrap(child!)),
            );
          },
        ),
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
