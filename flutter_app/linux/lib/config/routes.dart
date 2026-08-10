import 'package:flutter/material.dart';
import 'package:mustteach_emr/presentation/screens/splash_screen.dart';
import 'package:mustteach_emr/presentation/screens/login_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_setup_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_verify_screen.dart';
import 'package:mustteach_emr/presentation/screens/home_screen.dart';
import 'package:mustteach_emr/presentation/screens/patients_screen.dart';
import 'package:mustteach_emr/presentation/screens/appointments_screen.dart';
import 'package:mustteach_emr/presentation/screens/admissions_screen.dart';
import 'package:mustteach_emr/presentation/screens/profile_screen.dart';
import 'package:mustteach_emr/presentation/screens/users_screen.dart';
import 'package:mustteach_emr/presentation/screens/patient_form_screen.dart';
import 'package:mustteach_emr/presentation/screens/patient_detail_screen.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
// queue_screen.dart removed — queue is now embedded in AppointmentsScreen

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String mfaSetup = '/mfa-setup';
  static const String mfaVerify = '/mfa-verify';
  static const String home = '/home';
  static const String patients = '/patients';
  static const String appointments = '/appointments';
  static const String admissions = '/admissions';
  static const String users = '/admin/users';
  static const String profile = '/profile';
  // '/queue' route removed — queue is a tab on /appointments

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      mfaSetup: (context) => const MFASetupScreen(),
      mfaVerify: (context) => const MFAVerifyScreen(),
      home: (context) => const HomeScreen(),
      patients: (context) => const PatientsScreen(),
      appointments: (context) => const AppointmentsScreen(),
      admissions: (context) => const AdmissionsScreen(),
      users: (context) => const UsersScreen(),
      profile: (context) => const ProfileScreen(),
    };
  }

  static void goToLogin(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(login, (route) => false);
  }

  static void goToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(home, (route) => false);
  }
  static void goToHomeWithInitialNav(BuildContext context, String initialNav) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      home,
      (route) => false,
      arguments: {'initialNav': initialNav},
    );
  }

  static void goToMFASetup(BuildContext context) {
    Navigator.of(context).pushNamed(mfaSetup);
  }

  static void goToMFAVerify(BuildContext context) {
    Navigator.of(context).pushNamed(mfaVerify);
  }

  static void goToUsers(BuildContext context) {
    Navigator.of(context).pushNamed(users);
  }

  // Patient form/detail screens carry a PatientModel via constructor args
  // (the same convention AdmissionDetailScreen uses) rather than a named
  // route, since the named-route map above only supports zero-arg builders.
  // These helpers keep that pattern consistent and in one place.
  /// Returns the saved [PatientModel] (newly created or freshly updated) on
  /// a successful save, or `null` if the user cancelled / the save failed.
  static Future<PatientModel?> goToPatientForm(BuildContext context, {PatientModel? patient}) {
    return Navigator.of(context).push<PatientModel>(
      MaterialPageRoute(builder: (_) => PatientFormScreen(patient: patient)),
    );
  }

  static Future<bool?> goToPatientDetail(BuildContext context, PatientModel patient) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PatientDetailScreen(patient: patient)),
    );
  }
}
