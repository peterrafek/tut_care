import 'package:flutter/material.dart';
import 'package:tut_care/core/availability/bookings_feature.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/auth/login/views/login_view.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/your_name/views/your_name_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/profile/language/views/language_view.dart';
import 'package:tut_care/presention/profile/help_support/views/help_support_view.dart';
import 'package:tut_care/presention/profile/log_out/views/log_out_view.dart';
import 'package:tut_care/presention/profile/ai_settings/views/ai_settings_view.dart';
import 'package:tut_care/presention/bookings/views/bookings_view.dart';
import 'package:tut_care/presention/trip_map/views/trip_map_view.dart';
import 'package:tut_care/presention/auth/services_card/views/services_card_view.dart';
import 'package:tut_care/presention/profile/delete_account/views/account_deleted_view.dart';
import 'package:tut_care/presention/profile/delete_account/views/delete_account_view.dart';
import 'package:tut_care/presention/profile/privacy/views/privacy_view.dart';
import 'package:tut_care/presention/profile/appearance/views/appearance_view.dart';
import 'package:tut_care/presention/profile/notification_settings/views/notification_settings_view.dart';
import 'package:tut_care/presention/profile/accessibility/views/accessibility_view.dart';
import 'package:tut_care/presention/profile/edit_profile/views/edit_profile_view.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/presention/camera_access/views/camera_off_view.dart';
import 'package:tut_care/presention/camera_access/views/camera_permission_view.dart';
import 'package:tut_care/presention/live_assist/views/live_assist_view.dart';
import 'package:tut_care/presention/share_screen/views/share_screen_view.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/notifications/views/notifications_view.dart';
import 'package:tut_care/presention/request/request_cancelled/views/request_cancelled_view.dart';
import 'package:tut_care/presention/request/booking_cancelled/views/booking_cancelled_view.dart';
import 'package:tut_care/presention/offline/views/offline_view.dart';
import 'package:tut_care/presention/request/report_sheet/views/report_sheet_page.dart';
import 'package:tut_care/presention/payment/payment_data/payment_route_args.dart';
import 'package:tut_care/presention/payment/payment_done/views/payment_done_view.dart';
import 'package:tut_care/presention/payment/payment_failed/views/payment_failed_view.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/request/no_one_available/views/no_one_available_view.dart';
import 'package:tut_care/presention/request/service_complete/views/service_complete_view.dart';
import 'package:tut_care/presention/request/assistant_profile/views/assistant_profile_view.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/follow_up/views/follow_up_view.dart';
import 'package:tut_care/presention/request/counteroffer/views/counteroffer_sheet_page.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';
import 'package:tut_care/presention/permissions/location_permission/views/location_permission_view.dart';
import 'package:tut_care/presention/onboarding/welcome/views/welcome_view.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/presention/auth/account_unavailable/views/account_unavailable_view.dart';
import 'package:tut_care/core/app_info/app_info.dart';
import 'package:tut_care/core/config/store_links.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/router/launch_destination.dart';
import 'package:tut_care/presention/auth/terms/views/terms_view.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/presention/update_required/views/update_required_view.dart';
import 'package:tut_care/presention/splash/views/splash_view.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/checkout/views_model/subscribed_args.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';
import 'package:tut_care/presention/in_trip/views/in_trip_view.dart';
import 'package:tut_care/presention/to_pickup/views/to_pickup_view.dart';

abstract class AppRoutes {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (BookingsFeature.hides(settings.name)) return null;
    switch (settings.name) {
      case RouteNames.splash:
        return MaterialPageRoute(builder: (_) => const SplashView());
      case RouteNames.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeView());
      case RouteNames.accountUnavailable:
        final arguments = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => AccountUnavailableView(
            session: getIt<SessionStore>(),
            args: arguments is AccountUnavailableArgs
                ? arguments
                : const AccountUnavailableArgs(),
          ),
        );
      case RouteNames.updateRequired:
        final app = getIt<AppInfo>();
        return MaterialPageRoute(
          builder: (_) => UpdateRequiredView(
            storeUrl: StoreLinks.forApp(
              platform: app.platform,
              appId: app.appId,
            ),
          ),
        );
      case RouteNames.terms:
        return MaterialPageRoute(builder: (_) => const TermsView());
      case RouteNames.role:
        return MaterialPageRoute(builder: (_) => const RoleView());
      case RouteNames.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case RouteNames.phone:
        return MaterialPageRoute(builder: (_) => const PhoneView());
      case RouteNames.verificationCode:
        final codeArgs = settings.arguments;
        // Without the number there is nothing to verify: start again.
        return MaterialPageRoute(
          builder: (_) => codeArgs is VerificationArgs
              ? VerificationCodeView(args: codeArgs)
              : const PhoneView(),
        );
      case RouteNames.yourName:
        return MaterialPageRoute(builder: (_) => const YourNameView());
      case RouteNames.locationPermission:
        return MaterialPageRoute(
          builder: (_) => const LocationPermissionView(),
        );
      case RouteNames.assistantProfile:
        return MaterialPageRoute(builder: (_) => const AssistantProfileView());
      case RouteNames.bookingStatus:
        return MaterialPageRoute(builder: (_) => const BookingStatusView());
      case RouteNames.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsView());
      case RouteNames.serviceComplete:
        return MaterialPageRoute(builder: (_) => const ServiceCompleteView());
      case RouteNames.followUp:
        return MaterialPageRoute(builder: (_) => const FollowUpView());
      case RouteNames.counteroffer:
        return MaterialPageRoute(builder: (_) => const CounterofferSheetPage());
      case RouteNames.requestPerson:
        return MaterialPageRoute(
          // Named, so Cancel request on C23 can return to it.
          settings: settings,
          builder: (_) => const RequestPersonView(),
        );
      case RouteNames.yourRequest:
        return MaterialPageRoute(builder: (_) => const YourRequestView());
      case RouteNames.noOneAvailable:
        return MaterialPageRoute(builder: (_) => const NoOneAvailableView());
      case RouteNames.requestCancelled:
        return MaterialPageRoute(builder: (_) => const RequestCancelledView());
      case RouteNames.bookingCancelled:
        return MaterialPageRoute(builder: (_) => const BookingCancelledView());
      case RouteNames.offline:
        return MaterialPageRoute(builder: (_) => const OfflineView());
      case RouteNames.reportSheet:
        return MaterialPageRoute(builder: (_) => const ReportSheetPage());
      case RouteNames.payment:
        return MaterialPageRoute(
          builder: (_) => PaymentView(
            args: settings.arguments is PaymentArgs
                ? settings.arguments as PaymentArgs
                : const PaymentArgs(),
          ),
        );
      case RouteNames.paymentDone:
        return MaterialPageRoute(
          builder: (_) => PaymentDoneView(
            args: settings.arguments is PaymentDoneArgs
                ? settings.arguments as PaymentDoneArgs
                : null,
          ),
        );
      case RouteNames.paymentFailed:
        return MaterialPageRoute<PaymentFailedChoice>(
          builder: (_) => PaymentFailedView(
            args: settings.arguments is PaymentFailedArgs
                ? settings.arguments as PaymentFailedArgs
                : null,
          ),
        );
      // The client tabs keep their names so the bottom bar can find Home.
      case RouteNames.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileView(),
          settings: settings,
        );
      case RouteNames.notificationSettings:
        return MaterialPageRoute(
          builder: (_) => const NotificationSettingsView(),
        );
      case RouteNames.language:
        return MaterialPageRoute(
          builder: (_) => LanguageView(
            languages: getIt<ConfigRepository>().offeredLanguages,
            fromWelcome: settings.arguments == RouteNames.welcome,
          ),
        );
      case RouteNames.helpSupport:
        return MaterialPageRoute(builder: (_) => const HelpSupportView());
      case RouteNames.servicesCard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ServicesCardView(),
        );
      case RouteNames.bookings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BookingsView(),
        );
      case RouteNames.tripMap:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const TripMapView(),
        );
      case RouteNames.subscription:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SubscriptionView(),
        );
      case RouteNames.subscribed:
        // After a verified purchase, with its arguments; or from the app, for
        // a subscriber. Anyone else gets the plans.
        final active = getIt<SubscriptionRepository>().activeSubscription;
        final subscribedArgs = switch (settings.arguments) {
          final SubscribedArgs args => args,
          _ when active != null => SubscribedArgs(active, manage: true),
          _ => null,
        };
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => subscribedArgs == null
              ? const SubscriptionView()
              : SubscribedView(args: subscribedArgs),
        );
      case RouteNames.toPickup:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ToPickupView(),
        );
      case RouteNames.inTrip:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const InTripView(),
        );
      case RouteNames.aiSettings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AiSettingsView(),
        );
      case RouteNames.logOut:
        // Fades in over Profile, as a dialog does.
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, _, _) => const LogOutView(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      case RouteNames.privacy:
        return MaterialPageRoute(builder: (_) => const PrivacyView());
      case RouteNames.deleteAccount:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DeleteAccountView(),
        );
      case RouteNames.accountDeleted:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AccountDeletedView(),
        );
      case RouteNames.appearance:
        return MaterialPageRoute(builder: (_) => const AppearanceView());
      case RouteNames.accessibility:
        return MaterialPageRoute(builder: (_) => const AccessibilityView());
      case RouteNames.editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileView());
      case RouteNames.smartScan:
        return MaterialPageRoute(
          builder: (_) => const SmartScanView(),
          settings: settings,
        );
      case RouteNames.liveAssist when LiveAssistFeature.isEnabled:
        return MaterialPageRoute(
          builder: (_) => const LiveAssistView(),
          settings: settings,
        );
      case RouteNames.cameraPermission when LiveAssistFeature.isEnabled:
        return MaterialPageRoute(
          builder: (_) => const CameraPermissionView(),
          settings: settings,
        );
      case RouteNames.cameraOff when LiveAssistFeature.isEnabled:
        return MaterialPageRoute(
          builder: (_) => const CameraOffView(),
          settings: settings,
        );
      case RouteNames.shareScreen when LiveAssistFeature.isEnabled:
        return MaterialPageRoute(
          builder: (_) => const ShareScreenView(),
          settings: settings,
        );
      case RouteNames.home:
        return MaterialPageRoute(
          builder: (_) => const HomeView(),
          settings: settings,
        );
      default:
        return null;
    }
  }
}
