import 'package:flutter/material.dart';
import 'package:mustteach_emr/presentation/screens/splash_screen.dart';
import 'package:mustteach_emr/presentation/screens/login_screen.dart';
import 'package:mustteach_emr/presentation/screens/register_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_setup_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_verify_screen.dart';
import 'package:mustteach_emr/presentation/screens/home_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String mfaSetup = '/mfa-setup';
  static const String mfaVerify = '/mfa-verify';
  static const String home = '/home';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      mfaSetup: (context) => const MFASetupScreen(),
      mfaVerify: (context) => const MFAVerifyScreen(),
      home: (context) => const HomeScreen(),
    };
  }

  // Named route navigation helpers
  static void goToLogin(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      login,
      (route) => false,
    );
  }

  static void goToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      home,
      (route) => false,
    );
  }

  static void goToRegister(BuildContext context) {
    Navigator.of(context).pushNamed(register);
  }

  static void goToMFASetup(BuildContext context) {
    Navigator.of(context).pushNamed(mfaSetup);
  }

  static void goToMFAVerify(BuildContext context) {
    Navigator.of(context).pushNamed(mfaVerify);
  }
}
