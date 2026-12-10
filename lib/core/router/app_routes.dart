import 'package:flutter/material.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/auth/login/views/login_view.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/your_name/views/your_name_view.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/onboarding/welcome/views/welcome_view.dart';
import 'package:tut_care/presention/splash/views/splash_view.dart';

abstract class AppRoutes {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.splash:
        return MaterialPageRoute(builder: (_) => const SplashView());
      case RouteNames.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeView());
      case RouteNames.role:
        return MaterialPageRoute(builder: (_) => const RoleView());
      case RouteNames.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case RouteNames.phone:
        return MaterialPageRoute(builder: (_) => const PhoneView());
      case RouteNames.verificationCode:
        return MaterialPageRoute(
          builder: (_) => const VerificationCodeView(),
        );
      case RouteNames.yourName:
        return MaterialPageRoute(builder: (_) => const YourNameView());
      default:
        return null;
    }
  }
}
