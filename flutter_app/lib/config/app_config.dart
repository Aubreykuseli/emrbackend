import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  // API Configuration
  //
  // Preferred: pass the base URL explicitly at build/run time so nobody has
  // to remember to edit this file, e.g.:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.42:4000/api
  //   flutter build apk --dart-define=API_BASE_URL=https://api.yourdomain.com/api
  //
  // If API_BASE_URL isn't provided, falls back to sensible per-platform
  // defaults for local development:
  //   Web              → localhost works fine in the browser
  //   Android emulator → 10.0.2.2 maps to the host machine
  //   Physical device / iOS simulator → uses _lanIp below, which you MUST
  //     change to your machine's actual LAN IP (run `ipconfig`/`ifconfig`)
  //     for a physical device to reach your dev backend.
  static const String _dartDefineApiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const String _lanIp = '192.168.1.100'; // <-- CHANGE THIS to your machine's LAN IP
  static const int _apiPort = 4000;

  static String get apiBaseUrl {
    if (_dartDefineApiBaseUrl.isNotEmpty) return _dartDefineApiBaseUrl;
    if (kIsWeb) return 'http://localhost:$_apiPort/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:$_apiPort/api';
    if (Platform.isIOS) return 'http://$_lanIp:$_apiPort/api';
    return 'http://$_lanIp:$_apiPort/api';
  }
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // Token Configuration
  static const Duration accessTokenExpiry = Duration(minutes: 15);
  static const Duration refreshTokenExpiry = Duration(days: 7);
  static const Duration sessionTimeout = Duration(minutes: 15);
  
  // App Info
  static const String appName = 'MUST EMR';
  static const String appVersion = '1.0.0';
  static const String hospitalName = 'MUST Teaching Hospital';
  
  // Feature Flags
  static const bool enableMFA = true;
  static const bool enableOfflineMode = true;
  static const bool enableBiometric = true;
  static const bool enableDebugLogging = true;
  
  // Storage Keys
  static const String storageKeyAccessToken = 'access_token';
  static const String storageKeyRefreshToken = 'refresh_token';
  static const String storageKeyUser = 'user_data';
  static const String storageKeyMFASecret = 'mfa_secret';
  static const String storageKeyRememberMe = 'remember_me';
  
  // Validation Rules
  static const int minPasswordLength = 8;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
}

/// API endpoint constants — kept as a top-level class (Dart does not allow nested classes)
class Endpoints {
  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';
  static const String changePassword = '/auth/change-password';
  static const String resetPassword = '/auth/reset-password';
  static const String forgotPassword = '/auth/forgot-password';
  static const String forgotPasswordVerify = '/auth/forgot-password/verify';
  static const String forgotPasswordReset = '/auth/forgot-password/reset';
  static const String me = '/auth/me';
  
  // MFA
  static const String mfaSetup = '/auth/mfa/setup';
  static const String mfaVerify = '/auth/mfa/verify';
  static const String mfaValidate = '/auth/mfa/validate';
  static const String mfaDisable = '/auth/mfa/disable';
  static const String mfaStatus = '/auth/mfa/status';
  static const String profile = '/auth/profile';
  static const String profilePhoto = '/auth/profile/photo';
  
  // Patients
  static const String patients = '/patients';
  static const String patientSearch = '/patients?search=';
  static const String patientDetail = '/patients';
  static const String patientUpdate = '/patients';
  
  // Appointments
  static const String appointments = '/appointments';
  static const String appointmentCreate = '/appointments';
  static const String appointmentDetail = '/appointments';
  static const String appointmentCancel = '/appointments';
  // Admissions
  static const String admissions = '/admissions';

  // Encounters
  static const String encounters = '/encounters';

  // Lab
  static const String labOrders = '/lab/orders';
  static const String labResults = '/lab/results';

  // Prescriptions & Pharmacy
  static const String prescriptions = '/prescriptions';

  // Nursing
  static const String nursingAssessments = '/nursing/assessments';
  static const String nursingCarePlans = '/nursing/care-plans';
  static const String nursingWoundCare = '/nursing/wound-care';
  static const String nursingMar = '/nursing/mar';

  // Imaging
  static const String imagingRequests = '/imaging/requests';
  static const String imagingResults = '/imaging/results';

  // Emergency & Triage
  static const String emergency = '/emergency';
  static const String emergencyQueue = '/emergency/queue';
  static const String emergencyTriage = '/emergency/triage';
  static const String emergencyResuscitate = '/emergency/resuscitate';
  static const String emergencyEscalate = '/emergency/escalate';

  // ICU / HDU
  static const String icu = '/icu';
  static const String icuAdmissions = '/icu/admissions';
  static const String icuCensus = '/icu/census';
  static const String icuObservations = '/icu/observations';
  static const String icuInfusions = '/icu/infusions';
  static const String icuDischarge = '/icu/discharge';
  static const String icuDashboard = '/icu/dashboard';
  
  // Queue
  static const String queue = '/queue';
  static const String queueCheckin = '/queue/checkin';
  static const String appointmentCheckIn = '/appointments/check-in';

  // Lookups (searchable dropdowns — departments, clinicians)
  static const String lookupDepartments = '/lookups/departments';
  static const String lookupClinicians = '/lookups/clinicians';
  static const String adminUsers = '/admin/users';
  
  // Vitals
  static const String vitals = '/vitals';
  static const String patientVitals = '/patients';

  // Pharmacy / allergy safety check (patient allergies live under
  // /patients/:id/allergies — built at the call site, same as
  // patientDetail).
  static const String pharmacyAllergyCheck = '/pharmacy/allergy-check';

  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsReadAll = '/notifications/read-all';

  // Messages (internal staff messaging — see messages.controller.js)
  static const String messagesDirectory = '/messages/directory';
  static const String messagesConversations = '/messages/conversations';
  static const String messagesUnreadCount = '/messages/unread-count';
  static const String messagesBroadcast = '/messages/broadcast';
  static const String messagesMessages = '/messages/messages';

  // Clinical notes
  static const String clinicalNotes = '/clinical-notes';

  // Dialysis / CKD program
  static const String dialysisPatients = '/dialysis/patients';

  // Dashboard (home screen)
  static const String dashboardSummary = '/dashboard/summary';

  // Audit log + reports (used by audit_repository_impl.dart and
  // reports_repository_impl.dart). NOTE: paths below are best-guess,
  // inferred from this codebase's naming convention — the backend
  // api/ source wasn't part of this upload, so verify these four
  // against the actual Express routes before relying on them.
  static const String auditLogs = '/audit/logs';
  static const String auditUserActivityReport = '/audit/reports/user-activity';
  static const String auditDataModificationsReport = '/audit/reports/data-modifications';
  static const String auditComplianceSummary = '/audit/reports/compliance-summary';
  static const String auditSystemOverview = '/audit/reports/system-overview';

  // Billing (used by billing_repository_impl.dart). Same caveat as
  // audit above — best-guess, verify against api/ routes.
  static const String billingInvoices = '/billing/invoices';
  static const String billingPayments = '/billing/payments';
  static const String billingAdjustments = '/billing/adjustments';
  static const String billingServices = '/billing/services';

  // Pharmacy stock (used by pharmacy_repository_impl.dart). Same
  // caveat as audit above — best-guess, verify against api/ routes.
  static const String pharmacyStockItems = '/pharmacy/stock-items';
  static const String pharmacyStockLocations = '/pharmacy/stock-locations';

  // Theatre bookings (used by theatre_repository_impl.dart). Same
  // caveat as audit above — best-guess, verify against api/ routes.
  static const String theatreBookings = '/theatre/bookings';

  // Incidents
  static const String incidents = '/incidents';
}
