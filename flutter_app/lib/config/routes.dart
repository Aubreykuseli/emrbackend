import 'package:flutter/material.dart';
import 'package:mustteach_emr/presentation/screens/splash_screen.dart';
import 'package:mustteach_emr/presentation/screens/login_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_setup_screen.dart';
import 'package:mustteach_emr/presentation/screens/mfa_verify_screen.dart';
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
import 'package:mustteach_emr/presentation/screens/clinical_notes_screen.dart';
import 'package:mustteach_emr/presentation/screens/prescriptions_screen.dart';
import 'package:mustteach_emr/presentation/screens/nursing_screen.dart';
import 'package:mustteach_emr/presentation/screens/imaging_screen.dart';
import 'package:mustteach_emr/presentation/screens/dialysis_screen.dart';
import 'package:mustteach_emr/presentation/screens/billing_screen.dart';
import 'package:mustteach_emr/presentation/screens/audit_screen.dart';
import 'package:mustteach_emr/presentation/screens/pharmacy_screen.dart';
import 'package:mustteach_emr/presentation/screens/theatre_screen.dart';
import 'package:mustteach_emr/presentation/screens/interoperability_screen.dart';
import 'package:mustteach_emr/presentation/screens/reports_screen.dart';
import 'package:mustteach_emr/presentation/screens/notifications_screen.dart';
import 'package:mustteach_emr/presentation/screens/messages_screen.dart';
import 'package:mustteach_emr/presentation/screens/message_thread_screen.dart';
import 'package:mustteach_emr/presentation/screens/broadcast_compose_screen.dart';
// ADDED (incidents screen build-out)
import 'package:mustteach_emr/presentation/screens/incidents_screen.dart';
import 'package:mustteach_emr/presentation/screens/forgot_password_screen.dart';
import 'package:mustteach_emr/presentation/screens/reset_password_otp_screen.dart';
import 'package:mustteach_emr/presentation/screens/reset_password_new_screen.dart';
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
  static const String encounters = '/encounters';
  static const String vitals = '/vitals';
  static const String laboratory = '/laboratory';
  static const String labResults = '/lab-results';
  static const String emergency = '/emergency';
  static const String icu = '/icu';
  static const String clinicalNotes = '/clinical-notes';
  static const String prescriptions = '/prescriptions';
  static const String nursing = '/nursing';
  static const String imaging = '/imaging';
  static const String dialysis = '/dialysis';
  static const String billing = '/billing';
  static const String audit = '/audit';
  static const String pharmacy = '/pharmacy';
  static const String theatre = '/theatre';
  static const String interop = '/interoperability';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String messages = '/messages';
  static const String messageThread = '/messages/thread';
  static const String broadcastCompose = '/messages/broadcast';
  // ADDED (incidents screen build-out)
  static const String incidents = '/incidents';
  static const String forgotPassword = '/forgot-password';
  static const String resetPasswordOtp = '/reset-password-otp';
  static const String resetPasswordNew = '/reset-password-new';
  static const String users = '/admin/users';
  static const String profile = '/profile';
  // '/queue' route removed — queue is a tab on /appointments

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      mfaSetup: (context) => const MFASetupScreen(),
      mfaVerify: (context) => const MFAVerifyScreen(),
      // FIX: this route key existed as a constant and the login screen's
      // "Forgot password" link already called goToForgotPassword() to
      // push it, but the route was never registered here — pushNamed()
      // for an unregistered route is a silent no-op (or an unknown-route
      // fallback), so the link looked unclickable even though its
      // onPressed handler was wired correctly all along.
      forgotPassword: (context) => const ForgotPasswordScreen(),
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
      clinicalNotes: (context) => const ClinicalNotesScreen(),
      prescriptions: (context) => const PrescriptionsScreen(),
      nursing: (context) => const NursingScreen(),
      imaging: (context) => const ImagingScreen(),
      dialysis: (context) => const DialysisScreen(),
      billing: (context) => const BillingScreen(),
      audit: (context) => const AuditScreen(),
      pharmacy: (context) => const PharmacyScreen(),
      theatre: (context) => const TheatreScreen(),
      interop: (context) => const InteroperabilityScreen(),
      reports: (context) => const ReportsScreen(),
      notifications: (context) => const NotificationsScreen(),
      messages: (context) => const MessagesScreen(),
      messageThread: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return MessageThreadScreen(
          conversationId: args?['conversationId'] as String? ?? '',
          title: args?['title'] as String?,
        );
      },
      broadcastCompose: (context) => const BroadcastComposeScreen(),
      // ADDED (incidents screen build-out)
      incidents: (context) => const IncidentsScreen(),
      users: (context) => const UsersScreen(),
      profile: (context) => const ProfileScreen(),
      resetPasswordOtp: (context) => const ResetPasswordOtpScreen(),
      resetPasswordNew: (context) => const ResetPasswordNewScreen(),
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

  static void goToUsers(BuildContext context) {
    Navigator.of(context).pushNamed(users);
  }

  static void goToMessageThread(BuildContext context, {required String conversationId, String? title}) {
    Navigator.of(context).pushNamed(
      messageThread,
      arguments: {'conversationId': conversationId, 'title': title},
    );
  }

  static void goToBroadcastCompose(BuildContext context) {
    Navigator.of(context).pushNamed(broadcastCompose);
  }

  static void goToResetPasswordOtp(BuildContext context) {
    Navigator.of(context).pushNamed(resetPasswordOtp);
  }

  static void goToResetPasswordNew(BuildContext context) {
    Navigator.of(context).pushNamed(resetPasswordNew);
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
