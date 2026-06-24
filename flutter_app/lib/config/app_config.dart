class AppConfig {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:4000/api';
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
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';
  static const String changePassword = '/auth/change-password';
  static const String resetPassword = '/auth/reset-password';
  
  // MFA
  static const String mfaSetup = '/auth/mfa/setup';
  static const String mfaVerify = '/auth/mfa/verify';
  static const String mfaDisable = '/auth/mfa/disable';
  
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
  
  // Vitals
  static const String vitals = '/vitals';
  static const String patientVitals = '/patients';
}
