import 'package:flutter/material.dart';
import 'package:mustteach_emr/presentation/screens/splash_screen.dart';
import 'package:mustteach_emr/presentation/screens/login_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_setup_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_verify_screen.dart';
import 'package:mustteach_emr/presentation/screens/forgot_password_screen.dart';
import 'package:mustteach_emr/presentation/screens/reset_password_otp_screen.dart';
import 'package:mustteach_emr/presentation/screens/reset_password_new_screen.dart';
import 'package:mustteach_emr/presentation/screens/home_screen.dart';
import 'package:mustteach_emr/presentation/screens/patients_screen.dart';
import 'package:mustteach_emr/presentation/screens/appointments_screen.dart';
import 'package:mustteach_emr/presentation/screens/admissions_screen.dart';
import 'package:mustteach_emr/presentation/screens/encounters_screen.dart';
import 'package:mustteach_emr/presentation/screens/vitals_screen.dart';
import 'package:mustteach_emr/presentation/screens/laboratory_screen.dart';
import 'package:mustteach_emr/presentation/screens/lab_results_screen.dart';
import 'package:mustteach_emr/presentation/screens/emergency_screen.dart';
import 'package:mustteach_emr/presentation/screens/icu_screen.dart';
import 'package:mustteach_emr/presentation/screens/theatre_screen.dart';
import 'package:mustteach_emr/presentation/screens/clinical_notes_screen.dart';
import 'package:mustteach_emr/presentation/screens/prescriptions_screen.dart';
import 'package:mustteach_emr/presentation/screens/nursing_screen.dart';
import 'package:mustteach_emr/presentation/screens/interoperability_screen.dart';
import 'package:mustteach_emr/presentation/screens/reports_screen.dart';
import 'package:mustteach_emr/presentation/screens/imaging_screen.dart';
import 'package:mustteach_emr/presentation/screens/dialysis_screen.dart';
import 'package:mustteach_emr/presentation/screens/billing_screen.dart';
// ADDED (pharmacy screen build-out)
import 'package:mustteach_emr/presentation/screens/pharmacy_screen.dart';
import 'package:mustteach_emr/presentation/screens/profile_screen.dart';
import 'package:mustteach_emr/presentation/screens/notifications_screen.dart';
import 'package:mustteach_emr/presentation/screens/users_screen.dart';
import 'package:mustteach_emr/presentation/screens/audit_screen.dart';
import 'package:mustteach_emr/presentation/screens/patient_form_screen.dart';
import 'package:mustteach_emr/presentation/screens/patient_detail_screen.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
// queue_screen.dart removed — queue is now embedded in AppointmentsScreen

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String mfaSetup = '/mfa-setup';
  static const String mfaVerify = '/mfa-verify';
  // ADDED (forgot-password OTP build-out): mirrors the mfaVerify step
  // above — see mfa_verify_screen.dart / MFAVerifyScreen for the UI this
  // is modeled on.
  static const String forgotPassword = '/forgot-password';
  static const String resetPasswordOtp = '/reset-password-otp';
  static const String resetPasswordNew = '/reset-password-new';
  static const String home = '/home';
  static const String patients = '/patients';
  static const String appointments = '/appointments';
  static const String admissions = '/admissions';
  static const String encounters = '/encounters';
  static const String vitals = '/vitals';
  static const String laboratory = '/laboratory';
  static const String labResults = '/lab-results';
  static const String emergency = '/emergency';
  static const String icu = '/icu';
  static const String theatre = '/theatre';
  static const String clinicalNotes = '/clinical-notes';
  static const String prescriptions = '/prescriptions';
  static const String nursing = '/nursing';
  static const String imaging = '/imaging';
  static const String dialysis = '/dialysis';
  static const String billing = '/billing';
  static const String interop = '/interop';
  static const String reports = '/reports';
  // ADDED (pharmacy screen build-out)
  static const String pharmacy = '/pharmacy';
  static const String users = '/admin/users';
  static const String audit = '/audit';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  // '/queue' route removed — queue is a tab on /appointments

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      mfaSetup: (context) => const MFASetupScreen(),
      mfaVerify: (context) => const MFAVerifyScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      resetPasswordOtp: (context) => const ResetPasswordOtpScreen(),
      resetPasswordNew: (context) => const ResetPasswordNewScreen(),
      home: (context) => const HomeScreen(),
      patients: (context) => const PatientsScreen(),
      appointments: (context) => const AppointmentsScreen(),
      admissions: (context) => const AdmissionsScreen(),
      encounters: (context) => const EncountersScreen(),
      vitals: (context) => const VitalsScreen(),
      laboratory: (context) => const LaboratoryScreen(),
      labResults: (context) => const LabResultsScreen(),
      emergency: (context) => const EmergencyScreen(),
      icu: (context) => const IcuScreen(),
      theatre: (context) => const TheatreScreen(),
      clinicalNotes: (context) => const ClinicalNotesScreen(),
      prescriptions: (context) => const PrescriptionsScreen(),
      nursing: (context) => const NursingScreen(),
      imaging: (context) => const ImagingScreen(),
      dialysis: (context) => const DialysisScreen(),
      billing: (context) => const BillingScreen(),
      interop: (context) => const InteroperabilityScreen(),
      reports: (context) => const ReportsScreen(),
      // ADDED (pharmacy screen build-out)
      pharmacy: (context) => const PharmacyScreen(),
      users: (context) => const UsersScreen(),
      audit: (context) => const AuditScreen(),
      profile: (context) => const ProfileScreen(),
      notifications: (context) => const NotificationsScreen(),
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

  static void goToForgotPassword(BuildContext context) {
    Navigator.of(context).pushNamed(forgotPassword);
  }

  static void goToResetPasswordOtp(BuildContext context) {
    Navigator.of(context).pushNamed(resetPasswordOtp);
  }

  static void goToResetPasswordNew(BuildContext context) {
    Navigator.of(context).pushNamed(resetPasswordNew);
  }

  static void goToUsers(BuildContext context) {
    Navigator.of(context).pushNamed(users);
  }

  static void goToAudit(BuildContext context) {
    Navigator.of(context).pushNamed(audit);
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
