import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'language_provider.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// READ THIS BEFORE ADDING ANY NEW SCREEN OR USER-FACING STRING.
///
/// MustTeach EMR supports English and Chichewa. From now on, **no new
/// user-facing text should be hardcoded** as a raw string inside a `Text()`,
/// `hintText:`, `label:`, `tooltip:`, `AppAlert.xxx(...)`, dialog title, etc.
///
/// Instead:
///   1. Add a new entry below in `_values` with a short, descriptive key,
///      and BOTH an `'en'` and an `'ny'` (Chichewa) translation. Never add
///      a key with only one language — untranslated keys silently fall
///      back to English, which defeats the point and is easy to miss.
///   2. Use it in your widget with `AppStrings.t(ref, 'yourKey')` (needs a
///      `WidgetRef`, which `ConsumerWidget` / `ConsumerStatefulWidget`
///      screens already have — this app is built on flutter_riverpod, so
///      almost every screen already qualifies).
///   3. If you genuinely need a translated string outside of `build()`
///      (e.g. in a `SnackBar` triggered from a callback), read the current
///      language once with `ref.read(languageProvider)` and pass it to
///      `AppStrings.of(language, 'yourKey')`.
///
/// Example:
///   Text(AppStrings.t(ref, 'save'))
///   // NOT: Text('Save')
///
/// The Chichewa translations here are a solid first pass for everyday
/// hospital-admin vocabulary, but they have NOT been reviewed by a
/// professional Chichewa medical translator — before relying on them for
/// real patient-facing clinical use, have someone fluent (ideally a
/// Malawian clinician) proofread `_values` below.
/// ═══════════════════════════════════════════════════════════════════════
class AppStrings {
  AppStrings._();

  /// Looks up [key] in the currently-selected language (via
  /// `languageProvider`), rebuilding the caller whenever the language
  /// changes. This is the one you want inside `build()` methods.
  static String t(WidgetRef ref, String key) {
    final language = ref.watch(languageProvider);
    return of(language, key);
  }

  /// Looks up [key] for an explicit [language] — for the rare case where
  /// you need a translated string outside of a widget's `build()` (e.g. a
  /// one-off snackbar triggered from a button callback), where you should
  /// read the language once with `ref.read(languageProvider)` rather than
  /// `watch`.
  static String of(AppLanguage language, String key) {
    final entry = _values[key];
    if (entry == null) {
      // Missing key entirely — surface it loudly in debug rather than
      // silently showing blank text, so it gets added instead of ignored.
      assert(() {
        // ignore: avoid_print
        print('AppStrings: no translations found for key "$key"');
        return true;
      }());
      return key;
    }
    return entry[language.code] ?? entry[AppLanguage.english.code] ?? key;
  }

  static const Map<String, Map<String, String>> _values = {
    // ── Common actions / generic UI ─────────────────────────────────────
    'save': {'en': 'Save', 'ny': 'Sungani'},
    'cancel': {'en': 'Cancel', 'ny': 'Lekani'},
    'edit': {'en': 'Edit', 'ny': 'Sinthani'},
    'delete': {'en': 'Delete', 'ny': 'Chotsani'},
    'add': {'en': 'Add', 'ny': 'Onjezani'},
    'addNew': {'en': 'Add new', 'ny': 'Onjezani Chatsopano'},
    'search': {'en': 'Search', 'ny': 'Fufuzani'},
    'loading': {'en': 'Loading…', 'ny': 'Zikutsegulidwa…'},
    'back': {'en': 'Back', 'ny': 'Bwererani'},
    'close': {'en': 'Close', 'ny': 'Tsekani'},
    'yes': {'en': 'Yes', 'ny': 'Inde'},
    'no': {'en': 'No', 'ny': 'Ayi'},
    'confirm': {'en': 'Confirm', 'ny': 'Tsimikizani'},
    'retry': {'en': 'Retry', 'ny': 'Yesaninso'},
    'ok': {'en': 'OK', 'ny': 'Chabwino'},
    'optional': {'en': 'Optional', 'ny': 'Sikofunikira'},
    'unknown': {'en': 'Unknown', 'ny': 'Sizikudziwika'},

    // ── Language picker ──────────────────────────────────────────────────
    'language': {'en': 'Language', 'ny': 'Chiyankhulo'},
    'selectLanguage': {'en': 'Select language', 'ny': 'Sankhani Chiyankhulo'},

    // ── Header / account menu ────────────────────────────────────────────
    'menu': {'en': 'Menu', 'ny': 'Menyu'},
    'accountOptions': {'en': 'Account options', 'ny': 'Zokhudza Akaunti'},
    'profile': {'en': 'Profile', 'ny': 'Mbiri Yanu'},
    'signOut': {'en': 'Sign out', 'ny': 'Tulukani'},

    // ── Auth screens ─────────────────────────────────────────────────────
    'login': {'en': 'Login', 'ny': 'Lowani'},
    'welcomeBack': {'en': 'Welcome back', 'ny': 'Takulandiraninso'},
    'email': {'en': 'Email', 'ny': 'Imelo'},
    'username': {'en': 'Username', 'ny': 'Dzina Lolowera'},
    'password': {'en': 'Password', 'ny': 'Mawu Achinsinsi'},
    'forgotPassword': {
      'en': 'Forgot password?',
      'ny': 'Mwaiwala mawu achinsinsi?',
    },
    'signIn': {'en': 'Sign in', 'ny': 'Lowani'},
    'enterCredentials': {
      'en': 'Enter your credentials to access the EMR.',
      'ny': 'Lembani zizindikiro zanu kuti mulowe mu EMR.',
    },
    'emailAddress': {'en': 'Email address', 'ny': 'Adilesi ya Imelo'},
    'passwordRequired': {
      'en': 'Password is required',
      'ny': 'Mawu achinsinsi ndi ofunikira',
    },
    'mfaSetupTitle': {
      'en': 'Set up two-factor authentication',
      'ny': 'Khazikitsani Chitetezo Chachiwiri',
    },
    'mfaVerifyTitle': {
      'en': 'Verify your identity',
      'ny': 'Tsimikizani Kuti Ndinu Amene Mukunena',
    },
    'enterCode': {
      'en': 'Enter the 6-digit code',
      'ny': 'Lembani manambala 6 omwe mwapatsidwa',
    },
    'verify': {'en': 'Verify', 'ny': 'Tsimikizani'},
    'settingUpMfa': {
      'en': 'Setting up MFA...',
      'ny': 'Kukonza chitetezo cha MFA...',
    },
    'twoFactorVerification': {
      'en': 'Two-factor verification',
      'ny': 'Kutsimikizira Kawiri',
    },
    'enterBackupCodeToContinue': {
      'en': 'Enter your backup code to continue.',
      'ny': 'Lembani nambala yanu yachiwiri kuti mupitirize.',
    },
    'enterAuthCodeFromApp': {
      'en': 'Enter the 6-digit code from your authenticator app.',
      'ny': 'Lembani manambala 6 ochokera pa app yanu yotsimikizira.',
    },
    'authenticationCode': {'en': 'Authentication code', 'ny': 'Nambala Yotsimikizira'},
    'expiresInSeconds': {
      'en': 'Expires in {seconds} seconds',
      'ny': 'Zimatha pa masekondi {seconds}',
    },
    'verifyCode': {'en': 'Verify code', 'ny': 'Tsimikizani Nambala'},
    'useBackupCodeInstead': {
      'en': 'Use backup code instead',
      'ny': 'Gwiritsani Nambala Yachiwiri M\'malo Mwake',
    },
    'backupCode': {'en': 'Backup code', 'ny': 'Nambala Yachiwiri'},
    'enterYourBackupCode': {
      'en': 'Enter your backup code',
      'ny': 'Lembani Nambala Yanu Yachiwiri',
    },
    'verifyBackupCode': {'en': 'Verify backup code', 'ny': 'Tsimikizani Nambala Yachiwiri'},
    'backToAuthCode': {
      'en': 'Back to authentication code',
      'ny': 'Bwererani ku Nambala Yotsimikizira',
    },
    'dontShareCode': {
      'en': "Don't share your code with anyone",
      'ny': 'Musagawane nambala yanu ndi wina aliyense',
    },
    'pleaseEnter6DigitCode': {
      'en': 'Please enter the 6-digit code',
      'ny': 'Chonde lembani manambala 6',
    },
    'codeMustBe6Digits': {
      'en': 'Code must be exactly 6 digits',
      'ny': 'Nambala iyenera kukhala manambala 6 basi',
    },
    'pleaseEnterBackupCode': {
      'en': 'Please enter a backup code',
      'ny': 'Chonde lembani nambala yachiwiri',
    },
    'twoFactorAuthentication': {
      'en': 'Two-factor authentication',
      'ny': 'Kutsimikizira Kawiri',
    },
    'scanQrCode': {'en': 'Scan QR code', 'ny': 'Sasani Khodi ya QR'},
    'scanQrInstructions': {
      'en': 'Open Google Authenticator, Microsoft Authenticator, or Authy and scan this QR code.',
      'ny': "Tsegulani Google Authenticator, Microsoft Authenticator, kapena Authy kenako sasani khodi iyi ya QR.",
    },
    'cantScanEnterManually': {
      'en': "Can't scan? Enter key manually",
      'ny': 'Simungathe kusasa? Lembani kiyi mmanja',
    },
    'keyCopied': {'en': 'Key copied', 'ny': 'Kiyi Yakopedwa'},
    'saveBackupCodesStep': {'en': 'Save backup codes', 'ny': 'Sungani Nambala Zachiwiri'},
    'saveBackupCodesInstructions': {
      'en': 'Save these codes safely. Use them to access your account if you lose your authenticator app.',
      'ny': "Sungani nambala izi bwinobwino. Gwiritsani ntchito ngati mwataya app yanu yotsimikizira.",
    },
    'backupCodesLabel': {'en': 'Backup codes', 'ny': 'Nambala Zachiwiri'},
    'copied': {'en': 'Copied', 'ny': 'Yakopedwa'},
    'copyAll': {'en': 'Copy all', 'ny': 'Kopani Zonse'},
    'confirmCompleteSetup': {
      'en': 'Confirm & complete setup',
      'ny': 'Tsimikizani ndi Kumaliza',
    },
    'mfaSetupErrorRetry': {
      'en': 'MFA setup error, please try again',
      'ny': 'Vuto pakukonza MFA, yesaninso',
    },
    'mfaSetupCompleted': {
      'en': 'MFA setup completed!',
      'ny': 'Kukonza kwa MFA Kwatha!',
    },
    'backupCodesCopiedClipboard': {
      'en': 'Backup codes copied to clipboard',
      'ny': 'Nambala zachiwiri zakopedwa',
    },

    // ── Sidebar navigation groups ────────────────────────────────────────
    'navOperationsTitle': {'en': 'Operations', 'ny': 'Ntchito Zazikulu'},
    'navOperationsSubtitle': {
      'en': 'Core patient flow and front-desk operations',
      'ny': "Ntchito zazikulu za odwala ndi pa positi",
    },
    'navOverview': {'en': 'Overview', 'ny': 'Chidziwitso Chonse'},
    'navOverviewDesc': {
      'en': 'System snapshot and daily workload',
      'ny': 'Chidziwitso cha machitidwe ndi ntchito za tsiku',
    },
    'navPatients': {'en': 'Patients', 'ny': 'Odwala'},
    'navPatientsDesc': {
      'en': 'Registration, search and record management',
      'ny': 'Kulembetsa, kufufuza ndi kasamalidwe ka zolemba',
    },
    'navAppointments': {'en': 'Appointments', 'ny': 'Nthawi Zokumana'},
    'navAppointmentsDesc': {
      'en': 'Scheduling, check-in & department queue',
      'ny': 'Kukonza nthawi, kulembetsa ndi mzere wa dipatimenti',
    },
    'navAdmissions': {'en': 'Admissions', 'ny': 'Kulowetsedwa Mchipatala'},
    'navAdmissionsDesc': {
      'en': 'Ward admission and discharge workflow',
      'ny': 'Kulowetsa ndi kutulutsa odwala mu wodi',
    },
    'navEmergency': {'en': 'Emergency', 'ny': 'Zadzidzidzi'},
    'navEmergencyDesc': {
      'en': 'Triage and resuscitation operations',
      'ny': 'Kuyesa kuopsa kwa matenda ndi kupulumutsa moyo',
    },

    'navClinicalTitle': {'en': 'Clinical Care', 'ny': 'Chithandizo Chamankhwala'},
    'navClinicalSubtitle': {
      'en': 'Encounter, monitoring and treatment workflows',
      'ny': "Kuonana ndi odwala, kuwayang'anira ndi kuwathandiza",
    },
    'navEncounters': {'en': 'Encounters', 'ny': 'Kukumana ndi Odwala'},
    'navEncountersDesc': {
      'en': 'Patient encounters and clinical context',
      'ny': 'Kukumana ndi odwala ndi mbiri ya mankhwala',
    },
    'navVitals': {'en': 'Vitals', 'ny': 'Ziwerengero Zaumoyo'},
    'navVitalsDesc': {
      'en': 'Tracking trends and patient status',
      'ny': "Kutsata kusintha ndi mkhalidwe wa wodwala",
    },
    'navClinicalNotes': {'en': 'Clinical Notes', 'ny': 'Zolemba Zamankhwala'},
    'navClinicalNotesDesc': {
      'en': 'SOAP notes and progress updates',
      'ny': 'Zolemba za SOAP ndi kupita patsogolo kwa chithandizo',
    },
    'navLaboratory': {'en': 'Laboratory', 'ny': 'Labotale'},
    'navLaboratoryDesc': {
      'en': 'Orders, results and verification',
      'ny': 'Ma odala, zotsatira ndi kutsimikizira',
    },
    'navPrescriptions': {'en': 'Prescriptions', 'ny': 'Mankhwala Operekedwa'},
    'navPrescriptionsDesc': {
      'en': 'Medication orders and dispensing',
      'ny': 'Ma odala a mankhwala ndi kuwapereka',
    },
    'navNursing': {'en': 'Nursing', 'ny': 'Unesi'},
    'navNursingDesc': {
      'en': 'Assessments, care plans and MAR',
      'ny': "Kuyesa mkhalidwe, mapulani a chithandizo ndi MAR",
    },
    'navImaging': {'en': 'Imaging', 'ny': 'Kujambula Mkati mwa Thupi'},
    'navImagingDesc': {
      'en': 'Radiology requests and reports',
      'ny': 'Mapempho a kujambula ndi malipoti',
    },

    'navSupportTitle': {'en': 'Pharmacy & Billing', 'ny': 'Famasi ndi Ndalama'},
    'navSupportSubtitle': {
      'en': 'Dispensing, stock and financial workflows',
      'ny': 'Kupereka mankhwala, katundu ndi ndalama',
    },
    'navPharmacy': {'en': 'Pharmacy', 'ny': 'Famasi'},
    'navPharmacyDesc': {
      'en': 'Drug stock and allergy checks',
      'ny': 'Katundu wa mankhwala ndi kuyang\'ana ma alergi',
    },
    'navBilling': {'en': 'Billing', 'ny': 'Ndalama'},
    'navBillingDesc': {
      'en': 'Invoices, payments and statements',
      'ny': 'Ma invoice, malipiro ndi malipoti a ndalama',
    },
    'navIcu': {'en': 'ICU / HDU', 'ny': 'ICU / HDU'},
    'navIcuDesc': {
      'en': 'Critical care monitoring and infusions',
      'ny': "Kuyang'anira odwala oopsa ndi ma infusion",
    },
    'navDialysis': {'en': 'Dialysis', 'ny': 'Dayalasisi'},
    'navDialysisDesc': {
      'en': 'CKD and dialysis session care',
      'ny': 'Chithandizo cha matenda a impso ndi dayalasisi',
    },
    'navTheatre': {'en': 'Theatre', 'ny': 'Chipinda Chochitira Opaleshoni'},
    'navTheatreDesc': {
      'en': 'Booking, procedures and anesthesia',
      'ny': 'Kukonza nthawi, opaleshoni ndi anesitezi',
    },

    'navAdminTitle': {'en': 'Governance', 'ny': "Oyang'anira"},
    'navAdminSubtitle': {
      'en': 'Safety, configuration and compliance',
      'ny': 'Chitetezo, kasinthidwe ndi kutsatira malamulo',
    },
    'navIncidents': {'en': 'Incidents', 'ny': 'Zochitika Zoyipa'},
    'navIncidentsDesc': {
      'en': 'Clinical incident reporting and review',
      'ny': 'Kunena ndi kuwunika zochitika zoyipa zamankhwala',
    },
    'navAdmin': {'en': 'Admin', 'ny': "Oyang'anira Machitidwe"},
    'navAdminDesc': {
      'en': 'User management and configuration',
      'ny': "Kasamalidwe ka ogwiritsa ntchito ndi kasinthidwe",
    },
    'navAudit': {'en': 'Audit', 'ny': 'Kuwunika'},
    'navAuditDesc': {
      'en': 'Security and activity review',
      'ny': 'Chitetezo ndi kuwunika zochitika',
    },
    'navInterop': {'en': 'Interoperability', 'ny': 'Kulumikizana kwa Machitidwe'},
    'navInteropDesc': {
      'en': 'FHIR, HL7 and MoH exports',
      'ny': 'Kutumiza deta ya FHIR, HL7 ndi Unduna wa Zaumoyo',
    },
    'navReports': {'en': 'Reports', 'ny': 'Malipoti'},
    'navReportsDesc': {
      'en': 'Analytics and operational exports',
      'ny': 'Kusanthula deta ndi kutumiza malipoti',
    },

    // ── Patients list ─────────────────────────────────────────────────────
    'patientsTitle': {'en': 'Patients', 'ny': 'Odwala'},
    'searchPatientsHint': {
      'en': 'Search patients by name, hospital no, or phone…',
      'ny': "Fufuzani wodwala ndi dzina, nambala ya sipitala, kapena foni…",
    },
    'addPatient': {'en': 'Add patient', 'ny': 'Onjezani Wodwala'},
    'editPatient': {'en': 'Edit patient', 'ny': 'Sinthani Wodwala'},
    'patientRegistered': {
      'en': 'Patient registered',
      'ny': 'Wodwala Walembetsedwa',
    },
    'patientUpdated': {
      'en': 'Patient updated',
      'ny': 'Zambiri za Wodwala Zasinthidwa',
    },
    'backToPatients': {'en': 'Back to patients', 'ny': 'Bwererani ku Odwala'},
    'newPatient': {'en': 'New patient', 'ny': 'Wodwala Watsopano'},
    'newShort': {'en': 'New', 'ny': 'Watsopano'},
    'clearSearch': {'en': 'Clear search', 'ny': 'Chotsani Kufufuza'},
    'liveTag': {'en': 'Live', 'ny': 'Pakadali Pano'},
    'import': {'en': 'Import', 'ny': 'Tumizani Kuchokera Kunja'},
    'exportCsv': {'en': 'Export CSV', 'ny': 'Tulutsani CSV'},

    // ── Patient add/edit form ────────────────────────────────────────────
    'addNewPatient': {'en': 'Add new patient', 'ny': 'Onjezani Wodwala Watsopano'},
    'editPatientTitle': {'en': 'Edit patient', 'ny': 'Sinthani Wodwala'},
    'patientsBreadcrumb': {'en': 'Patients', 'ny': 'Odwala'},
    'editBreadcrumb': {'en': 'Edit', 'ny': 'Sinthani'},
    'registerPatient': {'en': 'Register patient', 'ny': 'Lembetsani Wodwala'},
    'saveChanges': {'en': 'Save changes', 'ny': 'Sungani Zosintha'},
    'tabIdentification': {'en': 'Identification', 'ny': 'Zizindikiro'},
    'tabContactLocation': {
      'en': 'Contact & location',
      'ny': 'Kulumikizana ndi Kwawo',
    },
    'tabNextOfKin': {'en': 'Next of kin', 'ny': 'Wachibale Woyandikira'},
    'tabBackground': {'en': 'Background', 'ny': 'Mbiri Yakale'},
    'tabClinical': {'en': 'Clinical', 'ny': 'Zamankhwala'},
    'tabPhoto': {'en': 'Photo', 'ny': 'Chithunzi'},
    'uploadingPhoto': {'en': 'Uploading photo…', 'ny': 'Chithunzi Chikukwezedwa…'},
    'choosePhoto': {'en': 'Choose photo', 'ny': 'Sankhani Chithunzi'},
    'takePhoto': {'en': 'Take photo', 'ny': 'Jambulani Chithunzi'},
    'uploadingShort': {'en': 'Uploading…', 'ny': 'Chikukwezedwa…'},
    'clinicalRegistrationTitle': {
      'en': 'Clinical & registration',
      'ny': 'Zamankhwala ndi Kulembetsa',
    },
    'uploadingPleaseWait': {
      'en': 'Uploading your photo, please wait…',
      'ny': 'Chithunzi chikukwezedwa, dikirani…',
    },
    'photoSelectedWillUpload': {
      'en': 'Photo selected. It will upload after saving the patient.',
      'ny': 'Chithunzi chasankhidwa. Chidzakwezedwa mutasunga wodwala.',
    },
    'selectOrCapturePhotoNow': {
      'en': 'Select or capture a photo now — it will upload after you save.',
      'ny': 'Sankhani kapena jambulani chithunzi tsopano — chidzakwezedwa mutasunga.',
    },
    'chooseOrTakePhotoForPatient': {
      'en': 'Choose a file or take a photo to upload for this patient.',
      'ny': 'Sankhani fayilo kapena jambulani chithunzi kuti muchikweze cha wodwala uyu.',
    },
    'photoUploadedSuccessfully': {
      'en': 'Patient photo uploaded successfully',
      'ny': "Chithunzi cha wodwala chakwezedwa bwino",
    },
    'unableToUploadPhoto': {'en': 'Unable to upload photo', 'ny': 'Sitinathe kukweza chithunzi'},
    'uploadFailed': {'en': 'Upload failed', 'ny': 'Kukweza Kwalephera'},

    // ── Patient add/edit form: additional field labels & messages ───────
    'middleName': {'en': 'Middle name', 'ny': 'Dzina Lapakati'},
    'recordAsDeceased': {'en': 'Record as deceased', 'ny': 'Lembani Ngati Wamwalira'},
    'selectDate': {'en': 'Select date', 'ny': 'Sankhani Tsiku'},
    'selectDateOfBirthHelp': {'en': 'Select date of birth', 'ny': 'Sankhani Tsiku Lobadwa'},
    'selectDateOfDeathHelp': {'en': 'Select date of death', 'ny': 'Sankhani Tsiku Lomwalira'},
    'pleaseSelectSex': {'en': 'Please select a sex', 'ny': 'Chonde sankhani jinsi'},
    'pleaseSelectRegion': {'en': 'Please select a region', 'ny': 'Chonde sankhani chigawo'},
    'pleaseSelectDistrict': {'en': 'Please select a district', 'ny': 'Chonde sankhani boma'},
    'selectRegionFirst': {'en': 'Select region first', 'ny': 'Sankhani chigawo choyamba'},
    'unableToSavePatient': {'en': 'Unable to save patient', 'ny': 'Sitinathe kusunga wodwala'},
    'imagesFileType': {'en': 'Images', 'ny': 'Zithunzi'},
    'cameraUnavailable': {'en': 'Camera unavailable', 'ny': 'Kamera Sikupezeka'},
    'takePatientPhotoTitle': {'en': 'Take patient photo', 'ny': 'Jambulani Chithunzi cha Wodwala'},
    'tryAgainAction': {'en': 'Try Again', 'ny': 'Yesaninso'},
    'cameraSourceLabel': {'en': 'Camera source', 'ny': 'Komwe Kamera Ikuchokera'},
    'cameraNumberedLabel': {'en': 'Camera {n}', 'ny': 'Kamera {n}'},
    'cancelAction': {'en': 'Cancel', 'ny': 'Lekani'},
    'captureAction': {'en': 'Capture', 'ny': 'Jambulani'},
    'insecureConnectionTitle': {'en': 'Insecure connection', 'ny': 'Kulumikizana Kosatetezeka'},
    'insecureConnectionMsg': {
      'en': 'This page is not served over HTTPS (or localhost), so Chrome will not allow camera access here at all — this is a browser rule, not a site setting. Open the app via an https:// URL and try again.',
      'ny': 'Tsambali silikuperekedwa pa HTTPS (kapena localhost), choncho Chrome silolola kugwiritsa ntchito kamera pano konse — ili ndi lamulo la burawuza, osati kasinthidwe ka tsambalo. Tsegulani app iyi pogwiritsa ntchito adilesi ya https:// kenako yesaninso.',
    },
    'cameraNotSupportedTitle': {'en': 'Camera not supported', 'ny': 'Kamera Sithandizidwa'},
    'cameraNotSupportedMsg': {
      'en': 'This browser does not expose a camera API. Try the latest Chrome, Edge, or Firefox.',
      'ny': 'Bulawuzayi silinena za kamera. Yesani Chrome, Edge, kapena Firefox yatsopano.',
    },
    'noCameraFoundTitle': {'en': 'No camera found', 'ny': 'Palibe Kamera Yapezeka'},
    'noCameraFoundGrantedMsg': {
      'en': 'Permission was granted but no camera device was detected. Connect a camera (or start Iriun/EpocCam/DroidCam on your phone) and tap Try Again.',
      'ny': 'Chilolezo chinaperekedwa koma palibe kamera yomwe yapezeka. Lumikizani kamera (kapena yambitsani Iriun/EpocCam/DroidCam pa foni yanu) kenako dinani Yesaninso.',
    },
    'cameraBlockedForSiteTitle': {'en': 'Camera access blocked for this site', 'ny': 'Kamera Yaletsedwa pa Tsambali'},
    'cameraBlockedForSiteMsg': {
      'en': 'Chrome has a per-site exception blocking the camera for this exact page, which overrides the general "Sites can ask to use your camera" setting. Fix it here:\n\n1. Click the camera-blocked icon (or the padlock) at the left of the address bar.\n2. Set Camera to "Allow" for this site.\n3. Reload the page and tap Try Again.\n\nIf this app is embedded inside another site/preview frame, ask that page to allow camera access, since it can block it even when this site itself is allowed.',
      'ny': 'Chrome ili ndi malamulo apadera oletsa kamera pa tsamba lomweli, omwe amaposa kasinthidwe kalikonse ka "Sites can ask to use your camera". Konzani izi:\n\n1. Dinani chizindikiro choletsa kamera (kapena padlock) kumanzere kwa adilesi bala.\n2. Sinthani Camera kukhala "Allow" pa tsambali.\n3. Tsegulaninso tsambalo ndipo dinani Yesaninso.\n\nNgati app iyi ili mkati mwa tsamba lina, funsani tsambalo kuti lilole kamera, popeza lingathe kuletsa ngakhale tsambali lililoledwa.',
    },
    'noCameraDeviceFoundMsg': {
      'en': 'No camera device was detected. Connect a webcam (or a phone running Iriun/EpocCam/DroidCam) and try again.',
      'ny': 'Palibe kamera yomwe yapezeka. Lumikizani webcam (kapena foni yothamanga Iriun/EpocCam/DroidCam) kenako yesaninso.',
    },
    'cameraAlreadyInUseTitle': {'en': 'Camera already in use', 'ny': 'Kamera Ikugwiritsidwa Kale'},
    'cameraAlreadyInUseMsg': {
      'en': 'The camera could not be started because another application or browser tab is currently using it. Close it and try again.',
      'ny': 'Kamera sinathe kuyambika chifukwa chakuti pulogalamu ina kapena tab ina ya bulawuza ikuigwiritsa ntchito panopa. Tsekani ndipo yesaninso.',
    },
    'cameraSettingsUnsupportedMsg': {
      'en': 'The selected camera does not support the requested settings. Try a different camera from the list.',
      'ny': 'Kamera yomwe mwasankha sichindikiza kasinthidwe kofunsidwa. Yesani kamera ina pamndandanda.',
    },
    'blockedByPageSecurityTitle': {'en': 'Blocked by page security policy', 'ny': 'Yaletsedwa ndi Malamulo a Chitetezo'},
    'blockedByPageSecurityMsg': {
      'en': 'Camera access is blocked by a Permissions-Policy on this page or its hosting configuration. Ask your administrator to allow "camera" for this origin.',
      'ny': 'Kugwiritsa kamera kwaletsedwa ndi malamulo a Permissions-Policy pa tsambali kapena kasinthidwe kake. Funsani woyang\'anira wanu kuti alole "camera" pa tsambali.',
    },
    'cameraStartAbortedTitle': {'en': 'Camera start aborted', 'ny': 'Kuyambika kwa Kamera Kwalephera'},
    'cameraStartAbortedMsg': {
      'en': 'Starting the camera was interrupted. Tap Try Again.',
      'ny': 'Kuyambitsa kamera kwasokonezedwa. Dinani Yesaninso.',
    },
    'cameraUnavailableGenericMsg': {
      'en': 'Could not access the camera ({name}). Check the site\'s camera permission via the address bar icon and try again.',
      'ny': 'Sitinathe kulowa mu kamera ({name}). Onani chilolezo cha kamera pa chizindikiro cha adilesi bala kenako yesaninso.',
    },
    'captureFailedTitle': {'en': 'Capture failed', 'ny': 'Kujambula Kwalephera'},
    'captureFailedMsg': {
      'en': 'Could not capture a photo from this camera. Try a different camera source.',
      'ny': 'Sitinathe kujambula chithunzi kuchokera ku kamera iyi. Yesani kamera ina.',
    },
    'couldNotOpenCameraDialog': {
      'en': 'Could not open the camera dialog',
      'ny': 'Sitinathe kutsegula kamera',
    },
    'couldNotAccessCamera': {
      'en': 'Could not access the camera',
      'ny': 'Sitinathe kulowa mu kamera',
    },
    'cameraPermissionDeniedMsg': {
      'en': 'Camera permission was denied for this app. Enable it in the device Settings > Apps > this app > Permissions > Camera, then try again.',
      'ny': 'Chilolezo cha kamera chinakanidwa pa app iyi. Chiyambitseni mu Settings za pa foni > Apps > app iyi > Permissions > Camera, kenako yesaninso.',
    },
    'cameraPermissionBlockedMsg': {
      'en': 'Camera permission is blocked and can no longer be requested automatically. Enable it manually in the device Settings for this app.',
      'ny': 'Chilolezo cha kamera chatsekedwa ndipo sichingafunsidwenso chokha. Chiyambitseni manja mu Settings za pa foni pa app iyi.',
    },
    'cameraAccessRestrictedMsg': {
      'en': 'Camera access is restricted on this device (e.g. by a parental control or device policy).',
      'ny': 'Kugwiritsa kamera kwaletsedwa pa chipangizo ichi (mwachitsanzo ndi parental control kapena malamulo a chipangizo).',
    },
    'noCameraFoundMsg': {
      'en': 'No camera was found on this device.',
      'ny': 'Palibe kamera yomwe yapezeka pa chipangizo ichi.',
    },
    'unknownErrorLabel': {'en': 'unknown error', 'ny': 'cholakwika chosadziwika'},
    'searchEllipsis': {'en': 'Search…', 'ny': 'Fufuzani…'},
    'noResultsFound': {'en': 'No results found', 'ny': 'Palibe zomwe zapezeka'},
    'selectEllipsis': {'en': 'Select…', 'ny': 'Sankhani…'},
    'egChimwemwe': {'en': 'e.g. Chimwemwe', 'ny': 'mwachitsanzo: Chimwemwe'},
    'egChimwemweBanda': {'en': 'e.g. Chimwemwe Banda', 'ny': 'mwachitsanzo: Chimwemwe Banda'},
    'signOutLabel': {'en': 'Sign out', 'ny': 'Tulukani'},
    'userLabel': {'en': 'User', 'ny': 'Wogwiritsa Ntchito'},
    'staffLabel': {'en': 'Staff', 'ny': 'Antchito'},
    'egBanda': {'en': 'e.g. Banda', 'ny': 'mwachitsanzo: Banda'},
    'exportedFileLabel': {'en': 'Exported', 'ny': 'Yatumizidwa'},
    'savedToLabel': {'en': 'Saved to', 'ny': 'Yasungidwa ku'},
    'streetVillageLandmark': {
      'en': 'Street / village / landmark',
      'ny': 'Mseu / Mudzi / Chizindikiro',
    },
    'sexMale': {'en': 'Male', 'ny': 'Mwamuna'},
    'sexFemale': {'en': 'Female', 'ny': 'Mkazi'},
    'sexIntersex': {'en': 'Intersex', 'ny': 'Intersex'},
    'sexUnknown': {'en': 'Unknown', 'ny': 'Sizikudziwika'},
    'genderMan': {'en': 'Man', 'ny': 'Mwamuna'},
    'genderWoman': {'en': 'Woman', 'ny': 'Mkazi'},
    'genderNonBinary': {'en': 'Non Binary', 'ny': 'Non Binary'},
    'genderPreferNotToSay': {'en': 'Prefer Not To Say', 'ny': 'Sindikufuna Kunena'},
    'genderOther': {'en': 'Other', 'ny': 'Zina'},
    'regionNorthern': {'en': 'Northern', 'ny': 'Kumpoto'},
    'regionCentral': {'en': 'Central', 'ny': 'Pakati'},
    'regionSouthern': {'en': 'Southern', 'ny': 'Kummwera'},

    // ── Patient detail screen: section headers ──────────────────────────
    'sectionIdentity': {'en': 'Identity', 'ny': 'Zizindikiro'},
    'sectionContact': {'en': 'Contact', 'ny': 'Kulumikizana'},
    'sectionLocation': {'en': 'Location', 'ny': 'Kwawo'},
    'sectionPatientStatus': {'en': 'Patient status', 'ny': 'Mkhalidwe wa Wodwala'},
    'sectionRegistration': {'en': 'Registration', 'ny': 'Kulembetsa'},

    // ── Patient detail screen: field labels ──────────────────────────────
    'fieldHospitalNo': {'en': 'Hospital No', 'ny': 'Nambala ya Sipitala'},
    'fieldNationalId': {'en': 'National ID', 'ny': 'Nambala ya IDi'},
    'fieldPassportNo': {'en': 'Passport No', 'ny': 'Nambala ya Pasipoti'},
    'fieldSex': {'en': 'Sex', 'ny': 'Umuna/Ukazi'},
    'fieldGenderIdentity': {'en': 'Gender identity', 'ny': "Kudzizindikira kwa Jenda"},
    'fieldAge': {'en': 'Age', 'ny': 'Zaka'},
    'fieldDateOfBirth': {'en': 'Date of birth', 'ny': 'Tsiku Lobadwa'},
    'fieldCategory': {'en': 'Category', 'ny': 'Gulu'},
    'fieldPhone': {'en': 'Phone', 'ny': 'Foni'},
    'fieldSecondaryPhone': {'en': 'Secondary phone', 'ny': 'Foni Yachiwiri'},
    'fieldEmail': {'en': 'Email', 'ny': 'Imelo'},
    'fieldAddress': {'en': 'Address', 'ny': 'Adilesi'},
    'fieldVillage': {'en': 'Village', 'ny': 'Mudzi'},
    'fieldTraditionalAuthority': {
      'en': 'Traditional authority',
      'ny': 'Mfumu Yayikulu (T/A)',
    },
    'fieldDistrict': {'en': 'District', 'ny': 'Boma'},
    'fieldRegion': {'en': 'Region', 'ny': 'Chigawo'},
    'fieldCountry': {'en': 'Country', 'ny': 'Dziko'},
    'fieldName': {'en': 'Name', 'ny': 'Dzina'},
    'fieldRelationship': {'en': 'Relationship', 'ny': 'Ubale'},
    'fieldOccupation': {'en': 'Occupation', 'ny': 'Ntchito'},
    'fieldSchoolWorkplace': {
      'en': 'School / workplace',
      'ny': 'Sukulu / Malo Ogwirira Ntchito',
    },
    'fieldReligion': {'en': 'Religion', 'ny': 'Chipembedzo'},
    'fieldReferralSource': {'en': 'Referral source', 'ny': 'Kuchokera Kwa'},
    'fieldReferralType': {'en': 'Referral type', 'ny': 'Mtundu wa Refero'},
    'fieldDeceased': {'en': 'Deceased', 'ny': 'Wamwalira'},
    'fieldDateOfDeath': {'en': 'Date of death', 'ny': 'Tsiku Lomwalira'},
    'fieldBiometricEnrolled': {
      'en': 'Biometric enrolled',
      'ny': 'Zizindikiro Zathupi Zolembedwa',
    },
    'fieldBiometricRef': {
      'en': 'Biometric ref',
      'ny': 'Nambala ya Zizindikiro Zathupi',
    },
    'fieldRegistered': {'en': 'Registered', 'ny': 'Analembetsedwa'},
    'photoUploadedForPatient': {
      'en': 'A photo has been uploaded for this patient.',
      'ny': 'Chithunzi chakwezedwa cha wodwala uyu.',
    },
    'noPhotoUploadedYet': {
      'en': 'No photo has been uploaded for this patient yet.',
      'ny': 'Palibe chithunzi chomwe chakwezedwabe cha wodwala uyu.',
    },

    // ── Patient PDF export ───────────────────────────────────────────────
    'downloadPdf': {'en': 'Download PDF', 'ny': 'Tsitsani PDF'},
    'generatingPdf': {'en': 'Generating PDF…', 'ny': 'Kupanga PDF…'},
    'pdfDownloaded': {
      'en': 'Patient record downloaded',
      'ny': 'Zolemba za wodwala zatsitsidwa',
    },
    'pdfGenerationFailed': {
      'en': 'Unable to generate PDF',
      'ny': 'Sitinathe kupanga PDF',
    },
    'patientMedicalRecord': {
      'en': 'Patient Medical Record',
      'ny': 'Zolemba za Umoyo wa Wodwala',
    },
    'confidentialNotice': {
      'en': 'Confidential — for authorized clinical use only',
      'ny': 'Chinsinsi — chogwiritsidwa ntchito ndi antchito olorezedwa okha',
    },
    'generatedOn': {'en': 'Generated on', 'ny': 'Zapangidwa pa'},
    'page': {'en': 'Page', 'ny': 'Tsamba'},
    'noPhoto': {'en': 'No photo', 'ny': 'Palibe Chithunzi'},

    // ── Admission detail screen ──────────────────────────────────────────
    'admissionLabel': {'en': 'Admission', 'ny': 'Kulowetsedwa'},
    'patientLabel': {'en': 'Patient', 'ny': 'Wodwala'},
    'fieldWard': {'en': 'Ward', 'ny': 'Wadi'},
    'fieldBed': {'en': 'Bed', 'ny': 'Bedi'},
    'fieldType': {'en': 'Type', 'ny': 'Mtundu'},
    'fieldStatus': {'en': 'Status', 'ny': 'Mkhalidwe'},
    'fieldDiagnosis': {'en': 'Diagnosis', 'ny': 'Matenda Opezeka'},
    'fieldAdmitted': {'en': 'Admitted', 'ny': 'Analowetsedwa'},
    'fieldExpectedDischarge': {
      'en': 'Expected discharge',
      'ny': 'Tsiku Loyembekezeredwa Kutuluka',
    },
    'fieldActualDischarge': {
      'en': 'Actual discharge',
      'ny': 'Tsiku Lenileni Lotuluka',
    },

    // ── Profile screen ───────────────────────────────────────────────────
    'photoSelectedSaveToUpload': {
      'en': 'Photo selected. Save profile to upload it.',
      'ny': 'Chithunzi chasankhidwa. Sungani mbiri yanu kuti muchikweze.',
    },
    'profilePhotoUploadedSuccessfully': {
      'en': 'Profile photo uploaded successfully.',
      'ny': 'Chithunzi cha mbiri yanu chakwezedwa bwino.',
    },
    'profileUpdatedSuccessfully': {
      'en': 'Profile updated successfully.',
      'ny': 'Mbiri yanu yasinthidwa bwino.',
    },
    'unableToSaveProfile': {
      'en': 'Unable to save profile.',
      'ny': 'Sitinathe kusunga mbiri yanu.',
    },
    'saveFailed': {'en': 'Save failed', 'ny': 'Kusunga Kwalephera'},
    'passwordUpdatedSuccessfully': {
      'en': 'Password updated successfully.',
      'ny': 'Mawu achinsinsi asinthidwa bwino.',
    },
    'unableToUpdatePassword': {
      'en': 'Unable to update password.',
      'ny': 'Sitinathe kusintha mawu achinsinsi.',
    },
    'passwordUpdateFailed': {
      'en': 'Password update failed',
      'ny': 'Kusintha Mawu Achinsinsi Kwalephera',
    },
    'fieldRequired': {'en': 'This field is required', 'ny': 'Munda uwu ndi ofunikira'},
    'mustContainAtLeast2Chars': {
      'en': 'Must contain at least 2 characters',
      'ny': 'Ayenera kukhala ndi zilembo 2 kapena kuposera',
    },
    'invalidPhoneNumber': {'en': 'Invalid phone number', 'ny': 'Nambala ya foni si yolondola'},
    'currentPasswordRequired': {
      'en': 'Current password is required',
      'ny': 'Mawu achinsinsi apano ndi ofunikira',
    },
    'newPasswordRequired': {
      'en': 'New password is required',
      'ny': 'Mawu achinsinsi atsopano ndi ofunikira',
    },
    'passwordMinLength8': {
      'en': 'Password must be at least 8 characters',
      'ny': 'Mawu achinsinsi ayenera kukhala ndi zilembo 8 kapena kuposera',
    },
    'includeUppercaseLetter': {
      'en': 'Include at least one uppercase letter',
      'ny': 'Onjezerani chilembo chachikulu chimodzi',
    },
    'includeNumber': {
      'en': 'Include at least one number',
      'ny': 'Onjezerani nambala imodzi',
    },
    'includeSpecialCharacter': {
      'en': 'Include at least one special character',
      'ny': 'Onjezerani chizindikiro chapadera chimodzi',
    },
    'pleaseConfirmNewPassword': {
      'en': 'Please confirm your new password',
      'ny': 'Chonde tsimikizani mawu achinsinsi atsopano',
    },
    'passwordsDoNotMatch': {
      'en': 'Passwords do not match',
      'ny': 'Mawu achinsinsi safanana',
    },
    'profileDetails': {'en': 'Profile details', 'ny': 'Zambiri za Mbiri Yanu'},
    'updateContactDetailsHint': {
      'en': 'Update your basic contact details and save changes instantly.',
      'ny': 'Sinthani zambiri zanu zolumikizirana ndipo sungani nthawi yomweyo.',
    },
    'firstName': {'en': 'First name', 'ny': 'Dzina Loyamba'},
    'lastName': {'en': 'Last name', 'ny': 'Dzina Lomaliza'},
    'phoneNumber': {'en': 'Phone number', 'ny': 'Nambala ya Foni'},
    'roleLabel': {'en': 'Role', 'ny': 'Udindo'},
    'departmentLabel': {'en': 'Department', 'ny': 'Dipatimenti'},
    'notAssigned': {'en': 'Not assigned', 'ny': 'Sizinapatsidwe'},
    'staffIdLabel': {'en': 'Staff ID', 'ny': 'Nambala ya Wogwira Ntchito'},
    'notAvailable': {'en': 'Not available', 'ny': 'Zilibe'},
    'licenseLabel': {'en': 'License', 'ny': 'Layisensi'},
    'specializationLabel': {'en': 'Specialization', 'ny': 'Gawo Lodziwa Bwino'},
    'roleFieldsManagedByAdmin': {
      'en': 'Role and employee-specific fields are managed by your administrator.',
      'ny': "Minda ya udindo ndi ya wogwira ntchito imayendetsedwa ndi oyang'anira anu.",
    },
    'saveProfile': {'en': 'Save profile', 'ny': 'Sungani Mbiri Yanu'},
    'securityLabel': {'en': 'Security', 'ny': 'Chitetezo'},
    'changePasswordRegularlyHint': {
      'en': 'Change your password regularly to keep your account secure.',
      'ny': 'Sinthani mawu achinsinsi nthawi ndi nthawi kuti akaunti yanu ikhale yotetezeka.',
    },
    'currentPassword': {'en': 'Current password', 'ny': 'Mawu Achinsinsi Apano'},
    'newPassword': {'en': 'New password', 'ny': 'Mawu Achinsinsi Atsopano'},
    'confirmNewPassword': {'en': 'Confirm new password', 'ny': 'Tsimikizani Mawu Achinsinsi Atsopano'},
    'updatePasswordAction': {'en': 'Update password', 'ny': 'Sinthani Mawu Achinsinsi'},
    'changePhoto': {'en': 'Change photo', 'ny': 'Sinthani Chithunzi'},
    'notApplicableShort': {'en': 'N/A', 'ny': 'Zilibe'},
    'unassignedShort': {'en': 'Unassigned', 'ny': 'Sizinapatsidwe'},

    // ── Queue screen ──────────────────────────────────────────────────────
    'queueStatusWaiting': {'en': 'Waiting', 'ny': 'Kudikira'},
    'queueStatusCalled': {'en': 'Called', 'ny': 'Waitanidwa'},
    'queueStatusInProgress': {'en': 'In Progress', 'ny': 'Zikuchitika'},
    'queueStatusCompleted': {'en': 'Completed', 'ny': 'Zatha'},
    'queueStatusSkipped': {'en': 'Skipped', 'ny': 'Yadumphidwa'},
    'queueStatusFastTracked': {'en': 'Fast-tracked', 'ny': 'Yathamangitsidwa'},
    'queueManagementTitle': {'en': 'Queue management', 'ny': "Kayendetsedwe ka Mzere"},
    'tabQueue': {'en': 'Queue', 'ny': 'Mzere'},
    'tabCheckIn': {'en': 'Check-in', 'ny': 'Kulembetsa'},
    'tabUpdate': {'en': 'Update', 'ny': 'Sinthani'},
    'departmentLabelShort': {'en': 'Department', 'ny': 'Dipatimenti'},
    'tapToSearchDepartments': {'en': 'Tap to search departments', 'ny': 'Dinani kufufuza madipatimenti'},
    'statusLabel': {'en': 'Status', 'ny': 'Mkhalidwe'},
    'activeLabel': {'en': 'Active', 'ny': 'Ogwira Ntchito'},
    'inProgressLabel': {'en': 'In progress', 'ny': 'Zikuchitika'},
    'refresh': {'en': 'Refresh', 'ny': 'Tsitsani Zatsopano'},
    'loadingQueue': {'en': 'Loading queue...', 'ny': 'Mzere ukutsegulidwa...'},
    'selectDepartmentToViewQueue': {
      'en': 'Select a department above to view queue',
      'ny': 'Sankhani dipatimenti pamwambapa kuti muwone mzere',
    },
    'noPatientsInQueueForDept': {
      'en': 'No patients in queue for this department',
      'ny': 'Palibe wodwala amene ali mumzere wa dipatimenti ili',
    },
    'callPatient': {'en': 'Call patient', 'ny': 'Itanani Wodwala'},
    'skip': {'en': 'Skip', 'ny': 'Dumphani'},
    'fastTrack': {'en': 'Fast-track', 'ny': 'Thamangitsani'},
    'checkInPatientHint': {
      'en': 'Check a patient into the department queue — search for them by name or hospital number, no need to know any ID.',
      'ny': 'Lembetsani wodwala mumzere wa dipatimenti — mufufuzeni ndi dzina kapena nambala ya sipitala, palibe nambala ya ID yofunika.',
    },
    'patientAppointmentLabel': {'en': 'Patient / appointment', 'ny': 'Wodwala / Msonkhano'},
    'tapToSearchByNameOrHospitalNo': {
      'en': 'Tap to search by patient name or hospital no',
      'ny': 'Dinani kufufuza ndi dzina la wodwala kapena nambala ya sipitala',
    },
    'departmentOptionalOverride': {
      'en': 'Department (optional override)',
      'ny': 'Dipatimenti (osintha ngati mukufuna)',
    },
    'defaultsToAppointmentDept': {
      'en': "Defaults to the appointment's own department",
      'ny': 'Imayamba ndi dipatimenti ya msonkhano weniweni',
    },
    'checkInPatientAction': {'en': 'Check in patient', 'ny': 'Lembetsani Wodwala'},
    'patientCheckedInSuccess': {'en': 'Patient checked in successfully', 'ny': 'Wodwala walembetsedwa bwino'},
    'checkInFailedPrefix': {'en': 'Check-in failed', 'ny': 'Kulembetsa Kwalephera'},
    'statusUpdatedToPrefix': {'en': 'Status updated to', 'ny': 'Mkhalidwe wasinthidwa kukhala'},
    'failedToUpdateStatusPrefix': {'en': 'Failed to update status', 'ny': 'Kusintha Mkhalidwe Kwalephera'},
    'updateFailedTitle': {'en': 'Update failed', 'ny': 'Kusintha Kwalephera'},
    'pickPatientChooseNewStatus': {
      'en': 'Pick the patient from the loaded queue and choose a new status.',
      'ny': 'Sankhani wodwala mu mzere womwe watsegulidwa ndipo sankhani mkhalidwe watsopano.',
    },
    'loadDeptQueueFirstHint': {
      'en': 'Load a department queue on the "Queue" tab first, then come back here to pick a patient — no IDs to type.',
      'ny': 'Tsegulani mzere wa dipatimenti pa gawo la "Mzere" choyamba, kenako bwererani kuno kusankha wodwala — palibe ID yolemba.',
    },
    'patientInQueue': {'en': 'Patient in queue', 'ny': 'Wodwala Mumzere'},
    'pleaseSelectPatientFromQueue': {
      'en': 'Please select a patient from the queue',
      'ny': 'Chonde sankhani wodwala mumzere',
    },
    'newStatusLabel': {'en': 'New status', 'ny': 'Mkhalidwe Watsopano'},
    'queueStatusInConsultation': {'en': 'In consultation', 'ny': 'Pakukambirana'},
    'notesOptionalLabel': {'en': 'Notes (optional)', 'ny': 'Zolemba (Sikofunikira)'},
    'updateQueueStatusAction': {'en': 'Update queue status', 'ny': 'Sinthani Mkhalidwe wa Mzere'},
    'checkInShortLabel': {'en': 'Check-in', 'ny': 'Kulembetsa'},
    'waitShortLabel': {'en': 'Wait', 'ny': 'Kudikira'},

    // ── Admissions screen ─────────────────────────────────────────────────
    'newAdmission': {'en': 'New admission', 'ny': 'Kulowetsedwa Kwatsopano'},
    'searchAdmissionsLabel': {'en': 'Search admissions', 'ny': 'Fufuzani Olowetsedwa'},
    'clearSearchTooltip': {'en': 'Clear search', 'ny': 'Chotsani Kufufuza'},
    'filterAndSort': {'en': 'Filter & sort', 'ny': 'Sefani ndi Konzani'},
    'resetLabel': {'en': 'Reset', 'ny': 'Yambitsaninso'},
    'allStatuses': {'en': 'All statuses', 'ny': 'Mikhalidwe Yonse'},
    'admissionTypeLabel': {'en': 'Admission type', 'ny': 'Mtundu wa Kulowetsedwa'},
    'allAdmissionTypes': {'en': 'All admission types', 'ny': 'Mitundu Yonse ya Kulowetsedwa'},
    'sortByLabel': {'en': 'Sort by', 'ny': 'Konzani Ndi'},
    'sortDescending': {'en': 'Sort descending', 'ny': 'Konzani Kuchokera Pamwamba'},
    'sortAscending': {'en': 'Sort ascending', 'ny': 'Konzani Kuchokera Pansi'},
    'newestFirst': {'en': 'Newest first', 'ny': 'Zatsopano Choyamba'},
    'admissionDateLabel': {'en': 'Admission date', 'ny': 'Tsiku la Kulowetsedwa'},
    'wardNameLabel': {'en': 'Ward name', 'ny': 'Dzina la Wadi'},
    'patientNameLabel': {'en': 'Patient name', 'ny': 'Dzina la Wodwala'},
    'helpAndQuickReference': {'en': 'Help & quick reference', 'ny': 'Thandizo ndi Zothandiza Mwachangu'},
    'liveSearchTitle': {'en': 'Live search', 'ny': 'Kufufuza Mwachangu'},
    'liveSearchBody': {
      'en': 'Results update automatically as you type or when you press Enter.',
      'ny': 'Zotsatira zimasintha zokha pamene mukulemba kapena mukakanikiza Enter.',
    },
    'viewingDetailsTitle': {'en': 'Viewing details', 'ny': 'Kuwona Zambiri'},
    'viewingDetailsBody': {
      'en': 'Tap the eye icon on any row to open the full admission profile.',
      'ny': "Dinani chizindikiro cha diso pa mzere uliwonse kuti mutsegule mbiri yonse ya kulowetsedwa.",
    },
    'transfersTitle': {'en': 'Transfers', 'ny': 'Kusamutsa'},
    'transfersBody': {
      'en': 'Transfer a patient to another ward without leaving the page.',
      'ny': 'Samutsani wodwala kupita ku wadi ina osachoka patsamba.',
    },
    'dischargeTitle': {'en': 'Discharge', 'ny': 'Kutulutsa'},
    'dischargeBody': {
      'en': 'Discharge patients promptly and keep admission status up to date.',
      'ny': 'Tulutsani odwala mwachangu ndipo sungani mkhalidwe wa kulowetsedwa watsopano.',
    },
    'newAdmissionsTitle': {'en': 'New admissions', 'ny': 'Olowetsedwa Atsopano'},
    'newAdmissionsBody': {
      'en': 'Create new admissions using the form button in the top bar.',
      'ny': 'Pangani kulowetsedwa kwatsopano pogwiritsa ntchito batani la fomu pamwamba.',
    },
    'tipPressEnterAdmissions': {
      'en': 'Tip: Press Enter in the search box to fetch immediately. Use the arrow buttons below to navigate pages.',
      'ny': 'Phunziro: Kanikizani Enter mubokosi lofufuzira kuti mupeze nthawi yomweyo. Gwiritsani ntchito mizere yamivi pansi kuti muyende patsamba.',
    },
    'noAdmissionsFound': {
      'en': 'No admissions found. Try trimming your search or changing filters.',
      'ny': 'Palibe olowetsedwa opezeka. Yesani kufupikitsa kufufuza kwanu kapena kusintha zosefera.',
    },
    'showingOfAdmissions': {'en': 'Showing', 'ny': 'Zikuwonetsa'},
    'ofWord': {'en': 'of', 'ny': 'mwa'},
    'admissionsWord': {'en': 'admissions', 'ny': 'olowetsedwa'},
    'previousPageTooltip': {'en': 'Previous page', 'ny': 'Tsamba Lapitalo'},
    'nextPageTooltip': {'en': 'Next page', 'ny': 'Tsamba Lotsatira'},
    'admissionIdHeader': {'en': 'Admission ID', 'ny': 'Nambala ya Kulowetsedwa'},
    'patientHeader': {'en': 'Patient', 'ny': 'Wodwala'},
    'wardHeader': {'en': 'Ward', 'ny': 'Wadi'},
    'bedHeader': {'en': 'Bed', 'ny': 'Bedi'},
    'statusHeader': {'en': 'Status', 'ny': 'Mkhalidwe'},
    'admittedHeader': {'en': 'Admitted', 'ny': 'Analowetsedwa'},
    'actionsHeader': {'en': 'Actions', 'ny': 'Zochita'},
    'hospitalNoUnavailable': {'en': 'Hospital no unavailable', 'ny': 'Nambala ya Sipitala Ilibe'},
    'viewAdmissionTooltip': {'en': 'View admission', 'ny': 'Onani Kulowetsedwa'},
    'transferPatientTooltip': {'en': 'Transfer patient', 'ny': 'Samutsani Wodwala'},
    'dischargePatientTooltip': {'en': 'Discharge patient', 'ny': 'Tulutsani Wodwala'},
    'patientTransferredSuccess': {'en': 'Patient transferred successfully', 'ny': 'Wodwala wasamutsidwa bwino'},
    'patientDischargedSuccess': {'en': 'Patient discharged successfully', 'ny': 'Wodwala watulutsidwa bwino'},
    'dischargePatientDialogTitle': {'en': 'Discharge patient', 'ny': 'Tulutsani Wodwala'},
    'confirmDischargeQuestion': {
      'en': 'Are you sure you want to discharge this patient?',
      'ny': 'Kodi ndinu otsimikiza kuti mukufuna kutulutsa wodwala uyu?',
    },
    'dischargeAction': {'en': 'Discharge', 'ny': 'Tulutsani'},
    'transferPatientDialogTitle': {'en': 'Transfer patient', 'ny': 'Samutsani Wodwala'},
    'currentlyInLabel': {'en': 'Currently in', 'ny': 'Pakali pano ali ku'},
    'bedWord': {'en': 'bed', 'ny': 'bedi'},
    'pleaseSelectDestinationWard': {
      'en': 'Please select a destination ward',
      'ny': 'Chonde sankhani wadi yopita',
    },
    'reasonForTransferOptional': {'en': 'Reason for transfer (optional)', 'ny': 'Chifukwa Chosamutsira (Sikofunikira)'},
    'transferAction': {'en': 'Transfer', 'ny': 'Samutsani'},
    'unknownStatus': {'en': 'Unknown', 'ny': 'Sizikudziwika'},
    'statusAdmitted': {'en': 'Admitted', 'ny': 'Analowetsedwa'},
    'statusDischarged': {'en': 'Discharged', 'ny': 'Watulutsidwa'},
    'statusTransferred': {'en': 'Transferred', 'ny': 'Wasamutsidwa'},
    'statusPending': {'en': 'Pending', 'ny': 'Zikudikirabe'},
    'admissionTypeElective': {'en': 'Elective', 'ny': 'Kokonzedwa'},
    'admissionTypeEmergency': {'en': 'Emergency', 'ny': 'Dzidzidzi'},
    'admissionTypeMedical': {'en': 'Medical', 'ny': 'Zachipatala'},
    'admissionTypeSurgical': {'en': 'Surgical', 'ny': 'Zopaleza'},
    'admissionTypeTransfer': {'en': 'Transfer', 'ny': 'Kusamutsa'},
    'pleaseSelectPatient': {'en': 'Please select a patient', 'ny': 'Chonde sankhani wodwala'},
    'pleaseSelectWard': {'en': 'Please select a ward', 'ny': 'Chonde sankhani wadi'},
    'failedToCreateAdmission': {
      'en': 'Failed to create admission',
      'ny': 'Kulephera kupanga kulowetsedwa',
    },
    'creatingAdmissionLoading': {
      'en': 'Creating admission…',
      'ny': 'Kulowetsedwa kukupangidwa…',
    },
    'admissionCreatedSuccess': {'en': 'Admission created', 'ny': 'Kulowetsedwa Kwapangidwa'},
    'encounterOptionalLabel': {'en': 'Encounter (optional)', 'ny': 'Kukumana (Sikofunikira)'},
    'searchEncountersForPatient': {
      'en': 'Search encounters for selected patient',
      'ny': 'Fufuzani zokumana za wodwala wosankhidwa',
    },
    'admissionDiagnosisOptional': {
      'en': 'Admission diagnosis (optional)',
      'ny': 'Matenda Opezeka Polowetsedwa (Sikofunikira)',
    },
    'expectedDischargeNotSet': {
      'en': 'Expected discharge: not set',
      'ny': "Tsiku Loyembekezeredwa Kutuluka: silinaikidwe",
    },
    'expectedDischargeShort': {'en': 'Expected', 'ny': 'Loyembekezeredwa'},
    'pickDate': {'en': 'Pick date', 'ny': 'Sankhani Tsiku'},
    'createAction': {'en': 'Create', 'ny': 'Pangani'},
    'errorLabel': {'en': 'Error', 'ny': 'Cholakwika'},
    'couldNotLoadWardsRetry': {
      'en': 'Could not load wards. Pull to retry.',
      'ny': 'Sitinathe kutsitsa mawadi. Kokani kuti muyesenso.',
    },
    'couldNotLoadBedsForWard': {
      'en': 'Could not load beds for this ward.',
      'ny': 'Sitinathe kutsitsa mabedi a wadi iyi.',
    },
    'availableLabel': {'en': 'Available', 'ny': 'Ilipo'},
    'bedOptionalLabel': {'en': 'Bed (optional)', 'ny': 'Bedi (Sikofunikira)'},
    'selectWardFirst': {'en': 'Select a ward first', 'ny': 'Sankhani wadi choyamba'},
    'loadingBedsShort': {'en': 'Loading beds…', 'ny': 'Mabedi akutsitsidwa…'},
    'noAvailableBedsInWard': {
      'en': 'No available beds in this ward',
      'ny': 'Palibe bedi lomwe lilipo mu wadi iyi',
    },
    'searchByBedNumber': {'en': 'Search by bed number', 'ny': 'Fufuzani ndi nambala ya bedi'},
    'allBedsOccupiedNotice': {
      'en': 'Every bed in this ward is currently occupied. Choose a different ward, or leave the bed unset for now and assign one later.',
      'ny': 'Mabedi onse a wadi iyi ali ndi anthu pakadali pano. Sankhani wadi ina, kapena siyani bedi popanda kusankha ndipo mudzaliike pambuyo pake.',
    },
    'tapToSelect': {'en': 'Tap to select', 'ny': 'Dinani kuti musankhe'},
    'pleaseSelectGeneric': {'en': 'Please select', 'ny': 'Chonde sankhani'},
    'typeToFilterHint': {'en': 'Type to filter…', 'ny': 'Lembani kuti musefe…'},
    'failedToLoadPrefix': {'en': 'Failed to load', 'ny': 'Kulephera Kutsitsa'},

    // ── Home / dashboard screen ───────────────────────────────────────────
    'goodMorning': {'en': 'Good morning', 'ny': "Mwadzuka Bwanji"},
    'goodAfternoon': {'en': 'Good afternoon', 'ny': 'Mwatandala Bwanji'},
    'goodEvening': {'en': 'Good evening', 'ny': 'Mwauka Bwanji'},
    'navigationLabel': {'en': 'Navigation', 'ny': 'Kuyenda'},
    'workspaceLabel': {'en': 'Workspace', 'ny': 'Malo Ogwirira Ntchito'},
    'overviewLabel': {'en': 'Overview', 'ny': 'Chidule'},
    'todayLabel': {'en': 'Today', 'ny': 'Lero'},
    'menuTooltip': {'en': 'Menu', 'ny': 'Zosankha'},
    'accountOptionsTooltip': {'en': 'Account options', 'ny': "Zosankha za Akaunti"},
    'confirmLeaveDashboard': {
      'en': 'Are you sure you want to leave the dashboard?',
      'ny': 'Kodi ndinu otsimikiza kuti mukufuna kuchoka pa dashboard?',
    },
    'notAuthorizedModule': {
      'en': 'You do not have access to that module',
      'ny': 'Mulibe mwayi wolowa mu gawo limeneli',
    },
    'viewAppointments': {'en': 'View appointments', 'ny': 'Onani Misonkhano'},
    'viewAllLabel': {'en': 'View all', 'ny': 'Onani Zonse'},
    // Module groups
    'moduleOperations': {'en': 'Operations', 'ny': 'Ntchito'},
    'moduleOperationsDesc': {
      'en': 'Core patient flow and front-desk operations',
      'ny': 'Kuyenda kwa Odwala ndi Ntchito za Pa Positi',
    },
    'moduleClinicalCare': {'en': 'Clinical Care', 'ny': 'Chisamaliro Chachipatala'},
    'moduleClinicalCareDesc': {
      'en': 'Encounter, monitoring and treatment workflows',
      'ny': 'Kukumana, Kuyang\'anira ndi Njira za Chithandizo',
    },
    'modulePharmacyBilling': {'en': 'Pharmacy & Billing', 'ny': 'Famasi ndi Ndalama'},
    'modulePharmacyBillingDesc': {
      'en': 'Dispensing, stock and financial workflows',
      'ny': 'Kupereka Mankhwala, Katundu ndi Njira za Ndalama',
    },
    'moduleGovernance': {'en': 'Governance', 'ny': "Uyang'aniri"},
    'moduleGovernanceDesc': {
      'en': 'Safety, configuration and compliance',
      'ny': "Chitetezo, Makonzedwe ndi Kutsatira Malamulo",
    },
    // Module cards
    'cardPatients': {'en': 'Patients', 'ny': 'Odwala'},
    'cardPatientsDesc': {
      'en': 'Registration, search and record management',
      'ny': 'Kulembetsa, Kufufuza ndi Kayendetsedwe ka Mbiri',
    },
    'cardQueue': {'en': 'Queue', 'ny': 'Mzere'},
    'cardQueueDesc': {
      'en': 'Scheduling, check-in & department queue',
      'ny': 'Kukonza Nthawi, Kulembetsa ndi Mzere wa Dipatimenti',
    },
    'cardAppointments': {'en': 'Appointments', 'ny': 'Misonkhano'},
    'cardAppointmentsDesc': {
      'en': 'Patients & appointments',
      'ny': 'Odwala ndi Misonkhano',
    },
    'cardAdmissions': {'en': 'Admissions', 'ny': 'Olowetsedwa'},
    'cardAdmissionsDesc': {
      'en': 'Ward admission and discharge workflow',
      'ny': 'Njira za Kulowetsa ndi Kutulutsa mu Wadi',
    },
    'cardClinicalNotes': {'en': 'Clinical Notes', 'ny': 'Zolemba Zachipatala'},
    'cardClinicalNotesDesc': {
      'en': 'SOAP notes and progress updates',
      'ny': 'Zolemba za SOAP ndi Zosintha za Mmene Wodwala Alili',
    },
    'cardVitals': {'en': 'Vitals', 'ny': 'Zizindikiro Zamoyo'},
    'cardVitalsDesc': {
      'en': 'Tracking trends and patient status',
      'ny': "Kutsatira Kusintha ndi Mkhalidwe wa Wodwala",
    },
    'cardEncounters': {'en': 'Encounters', 'ny': 'Kukumana'},
    'cardEncountersDesc': {
      'en': 'Patient encounters and clinical context',
      'ny': 'Kukumana ndi Wodwala ndi Mbiri Yachipatala',
    },
    'cardLaboratory': {'en': 'Laboratory', 'ny': 'Labotale'},
    'cardLaboratoryDesc': {
      'en': 'Orders, results and verification',
      'ny': 'Ma Odala, Zotsatira ndi Kutsimikizira',
    },
    'cardImaging': {'en': 'Imaging', 'ny': 'Zithunzi Zamkati'},
    'cardImagingDesc': {
      'en': 'Radiology requests and reports',
      'ny': 'Zopempha za Radiology ndi Malipoti',
    },
    'cardTheatre': {'en': 'Theatre', 'ny': 'Chipinda Chopalira'},
    'cardTheatreDesc': {
      'en': 'Booking, procedures and anesthesia',
      'ny': 'Kubuka, Njira ndi Mankhwala Ogonetsa',
    },
    'cardICU': {'en': 'ICU / HDU', 'ny': 'ICU / HDU'},
    'cardICUDesc': {
      'en': 'Critical care monitoring and infusions',
      'ny': "Kuyang'anira Odwala Oopsa ndi Mankhwala Othiridwa",
    },
    'cardDialysis': {'en': 'Dialysis', 'ny': 'Dayalisisi'},
    'cardDialysisDesc': {
      'en': 'CKD and dialysis session care',
      'ny': 'Chisamaliro cha Matenda a Impso ndi Dayalisisi',
    },
    'cardEmergency': {'en': 'Emergency', 'ny': 'Dzidzidzi'},
    'cardEmergencyDesc': {
      'en': 'Triage and resuscitation operations',
      'ny': 'Kuyeza Kuopsa kwa Matenda ndi Kupulumutsa Moyo',
    },
    'cardPrescriptions': {'en': 'Prescriptions', 'ny': 'Ma Odala a Mankhwala'},
    'cardPrescriptionsDesc': {
      'en': 'Medication orders and dispensing',
      'ny': 'Ma Odala a Mankhwala ndi Kuwapereka',
    },
    'cardPharmacy': {'en': 'Pharmacy', 'ny': 'Famasi'},
    'cardPharmacyDesc': {
      'en': 'Drug stock and allergy checks',
      'ny': 'Katundu wa Mankhwala ndi Kuyang\'ana Ma Aleji',
    },
    'cardBilling': {'en': 'Billing', 'ny': 'Ndalama'},
    'cardBillingDesc': {
      'en': 'Invoices, payments and statements',
      'ny': 'Ma Invoyisi, Malipiro ndi Zikalata',
    },
    'cardClaims': {'en': 'Claims', 'ny': 'Zopempha Ndalama'},
    'cardClaimsDesc': {
      'en': 'Analytics and operational exports',
      'ny': 'Kusanthula ndi Kutumiza Zambiri',
    },
    'cardStaff': {'en': 'Staff', 'ny': "Ogwira Ntchito"},
    'cardStaffDesc': {
      'en': 'User management and configuration',
      'ny': 'Kayendetsedwe ndi Makonzedwe a Ogwiritsa Ntchito',
    },
    'cardAudit': {'en': 'Audit', 'ny': 'Kuwunika'},
    'cardAuditDesc': {
      'en': 'Security and activity review',
      'ny': 'Kuwunika Chitetezo ndi Zochitika',
    },
    'cardIncidents': {'en': 'Incidents', 'ny': 'Zochitika Zoipa'},
    'cardIncidentsDesc': {
      'en': 'Clinical incident reporting and review',
      'ny': 'Kunena ndi Kuwunika Zochitika Zachipatala',
    },
    'cardReports': {'en': 'Reports', 'ny': 'Malipoti'},
    'cardReportsDesc': {
      'en': 'Role-based insights',
      'ny': 'Zambiri Malinga ndi Udindo',
    },
    'cardInteroperability': {'en': 'Interoperability', 'ny': 'Kuyanjana kwa Machitidwe'},
    'cardInteroperabilityDesc': {
      'en': 'FHIR, HL7 and MoH exports',
      'ny': 'Kutumiza kwa FHIR, HL7 ndi Za Unduna wa Zaumoyo',
    },
    // Metrics
    'metricTotalPatients': {'en': 'Total patients', 'ny': 'Odwala Onse'},
    'metricPatientsToday': {'en': 'Patients today', 'ny': 'Odwala Lero'},
    'metricCheckedInToday': {'en': 'Checked in today', 'ny': 'Alembetsedwa Lero'},
    'metricQueueDepth': {'en': 'Queue depth', 'ny': 'Kukula kwa Mzere'},
    'metricAdmissions': {'en': 'Admissions', 'ny': 'Olowetsedwa'},
    'metricDischarges': {'en': 'Discharges', 'ny': 'Otulutsidwa'},
    'metricPendingVitals': {'en': 'Pending vitals', 'ny': 'Zizindikiro Zoyembekezera'},
    'metricCriticalFollowUp': {'en': 'Critical follow-up', 'ny': 'Kutsatira Kwadzidzidzi'},
    'metricOpenOrders': {'en': 'Open orders', 'ny': 'Ma Odala Otseguka'},
    'metricVerifiedOrders': {'en': 'Verified orders', 'ny': 'Ma Odala Otsimikizidwa'},
    'metricStockLow': {'en': 'Stock low', 'ny': 'Katundu Wochepa'},
    'metricDispensingRate': {'en': 'Dispensing rate', 'ny': 'Muyeso wa Kupereka Mankhwala'},
    'metricInvoicesDue': {'en': 'Invoices due', 'ny': 'Ma Invoyisi Oyembekezera'},
    'metricCollectionsToday': {'en': 'Collections today', 'ny': 'Ndalama Zolandidwa Lero'},
    'metricOutstanding': {'en': 'Outstanding', 'ny': 'Zosakwaniritsidwa'},
    'metricOverdueClaims': {'en': 'Overdue claims', 'ny': 'Zopempha Zapitirira Nthawi'},
    'metricActiveUsers': {'en': 'Active users', 'ny': "Ogwiritsa Ntchito Ogwira"},
    'metricPendingApprovals': {'en': 'Pending approvals', 'ny': 'Zovomerezedwa Zoyembekezera'},
    'metricCriticalAlerts': {'en': 'Critical alerts', 'ny': 'Machenjezo Adzidzidzi'},
    'metricComplianceAlerts': {'en': 'Compliance alerts', 'ny': 'Machenjezo a Kutsatira Malamulo'},
    'metricCashToday': {'en': 'Cash today', 'ny': 'Ndalama Lero'},
    'metricClaimsPending': {'en': 'Claims pending', 'ny': 'Zopempha Zoyembekezera'},
    'metricStockAlerts': {'en': 'Stock alerts', 'ny': 'Machenjezo a Katundu'},
    'metricPendingReview': {'en': 'Pending review', 'ny': 'Kuyembekezera Kuwunikidwa'},
    'metricOnTimeRate': {'en': 'On-time rate', 'ny': 'Muyeso wa Nthawi Yoyenera'},
    'metricSystemUptime': {'en': 'System uptime', 'ny': "Nthawi ya Kayendetsedwe ka Makina"},
    'metricPendingChecks': {'en': 'Pending checks', 'ny': 'Kuyang\'ana Koyembekezera'},
    'metricRoundsDue': {'en': 'Rounds due', 'ny': 'Kuyendera Koyembekezera'},
    'metricHighRiskPatients': {'en': 'High-risk patients', 'ny': "Odwala Oopsa Kwambiri"},
    'metricUserRoster': {'en': 'User roster', 'ny': 'Mndandanda wa Ogwiritsa Ntchito'},
    'metricApprovalPipeline': {'en': 'Approval pipeline', 'ny': 'Njira ya Zovomerezedwa'},
    'metricAuditLog': {'en': 'Audit log', 'ny': 'Zolemba za Kuwunika'},
    'metricStockReview': {'en': 'Stock review', 'ny': 'Kuwunika Katundu'},
    'metricLiveIntegrations': {'en': 'Live integrations', 'ny': 'Kulumikizana Kwapano'},
    'metricLabResultsAcknowledged': {
      'en': 'Lab results acknowledged',
      'ny': 'Zotsatira za Labotale Zovomerezedwa',
    },
    'metricPatientRounds': {'en': 'Patient rounds', 'ny': 'Kuyendera Odwala'},
    'metricMedicationQueue': {'en': 'Medication queue', 'ny': 'Mzere wa Mankhwala'},
    // Sections / misc
    'systemStatusLabel': {'en': 'System status', 'ny': "Mkhalidwe wa Makina"},
    'allSystemsNominal': {'en': 'All systems nominal', 'ny': 'Makina Onse Akuyenda Bwino'},
    'todayWorkload': {'en': "Today's workload", 'ny': 'Ntchito za Lero'},
    'systemSnapshotDaily': {
      'en': 'System snapshot and daily workload',
      'ny': 'Chidule cha Makina ndi Ntchito za Tsiku Ndi Tsiku',
    },
    'dailyTrendTitle': {'en': 'Daily trend', 'ny': 'Kusintha Kwatsiku ndi Tsiku'},
    'careActivityLast7Days': {
      'en': 'Care activity over the last 7 days',
      'ny': 'Chisamaliro cha Masiku 7 Apitawa',
    },
    'workloadMixTitle': {'en': 'Workload mix', 'ny': 'Kusakaniza kwa Ntchito'},
    'priorityDistributionTitle': {'en': 'Priority distribution', 'ny': 'Kugawa kwa Zofunika'},
    'admissionsVsDischargesTitle': {'en': 'Admissions vs discharges', 'ny': 'Olowetsedwa Poyerekeza ndi Otulutsidwa'},
    'last7DaysActivity': {'en': 'Last 7 days activity', 'ny': 'Zochitika za Masiku 7 Apitawa'},
    'recentActivityTitle': {'en': 'Recent activity', 'ny': 'Zochitika Zaposachedwa'},
    'latestWorkUpdates': {'en': 'Latest work updates', 'ny': 'Zosintha Zaposachedwa za Ntchito'},
    'newAppointmentBooked': {'en': 'New appointment booked', 'ny': 'Msonkhano Watsopano Wabuka'},
    'patientReviewCompleted': {'en': 'Patient review completed', 'ny': 'Kuwunika Wodwala Kwatha'},
    'careActivityShort': {'en': 'Care activity', 'ny': 'Chisamaliro'},
    'totalShort': {'en': 'Total', 'ny': 'Zonse'},
    'careShort': {'en': 'Care', 'ny': 'Chisamaliro'},
    'opsShort': {'en': 'Ops', 'ny': 'Ntchito'},
    'supportShort': {'en': 'Support', 'ny': 'Thandizo'},
    'roleLabelShort': {'en': 'Role', 'ny': 'Udindo'},
    'userLabelShort': {'en': 'User', 'ny': 'Wogwiritsa Ntchito'},
    'adminLabelShort': {'en': 'Admin', 'ny': "Woyang'anira"},
    'balanceTrendLabel': {'en': 'Balance trend', 'ny': 'Kusintha kwa Ndalama'},
    'moduleScheduling': {'en': 'Scheduling, check-in & department queue', 'ny': 'Kukonza Nthawi, Kulembetsa ndi Mzere wa Dipatimenti'},
    'cardNursing': {'en': 'Nursing', 'ny': 'Unesi'},
    'cardNursingDesc': {'en': 'Assessments, care plans and MAR', 'ny': 'Kuyeza, Mapulani a Chisamaliro ndi MAR'},
    'cardAdminDesc': {'en': 'User management and configuration', 'ny': 'Kayendetsedwe ndi Makonzedwe a Ogwiritsa Ntchito'},
    'metricOpenTasks': {'en': 'Open tasks', 'ny': 'Ntchito Zotseguka'},
    'metricTodaysAppointments': {'en': "Today's appointments", 'ny': 'Misonkhano ya Lero'},
    'metricCompletedToday': {'en': 'Completed today', 'ny': 'Zatha Lero'},
    'notificationsLabel': {'en': 'Notifications', 'ny': 'Zidziwitso'},
    'requestsPendingReviewTemplate': {'en': '{n} requests pending review', 'ny': 'Zopempha {n} zikuyembekezera kuwunikidwa'},
    'criticalIssuesCountTemplate': {'en': '{n} critical issues', 'ny': 'Zovuta {n} zadzidzidzi'},
    'activeFeedsCountTemplate': {'en': '{n} active feeds', 'ny': 'Malumikizidwe {n} ogwira ntchito'},
    'underWatchCountTemplate': {'en': '{n} under watch', 'ny': 'Odwala {n} akuyang\'aniridwa'},
    'wardsLeftCountTemplate': {'en': '{n} wards left', 'ny': 'Ma wadi {n} otsala'},
    'awaitingSignatureCountTemplate': {'en': '{n} awaiting signature', 'ny': 'Zopempha {n} zikuyembekezera siginecha'},
    'itemsBelowThresholdTemplate': {'en': '{n} items below threshold', 'ny': 'Zinthu {n} zotsika muyeso'},
    'onTimePercentTemplate': {'en': '{n}% on time', 'ny': '{n}% pa nthawi'},
    'prescriptionsCountTemplate': {'en': '{n} prescriptions', 'ny': 'Ma odala {n} a mankhwala'},
    'casesCountTemplate': {'en': '{n} cases', 'ny': 'Milandu {n}'},
    'growthPercentTemplate': {'en': '{n}% growth', 'ny': 'Kukula kwa {n}%'},
    'itemsPendingCountTemplate': {'en': '{n} items pending', 'ny': 'Zinthu {n} zikuyembekezera'},
    'unreadCountTemplate': {'en': '{n} unread', 'ny': 'Zosawerengedwa {n}'},
    'profileLabel': {'en': 'Profile', 'ny': 'Mbiri Yanu'},
    'settingsLabel': {'en': 'Settings', 'ny': 'Zokonzedwa'},

    // ── Users screen ──────────────────────────────────────────────────────
    'activateUsersQuestion': {'en': 'Activate users?', 'ny': "Kuyatsa Ogwiritsa Ntchito?"},
    'deactivateUsersQuestion': {'en': 'Deactivate users?', 'ny': 'Kuzimitsa Ogwiritsa Ntchito?'},
    'confirmActivateUsersTemplate': {
      'en': 'Are you sure you want to activate {n} selected user(s)?',
      'ny': 'Kodi ndinu otsimikiza kuyatsa ogwiritsa ntchito {n} osankhidwa?',
    },
    'confirmDeactivateUsersTemplate': {
      'en': 'Are you sure you want to deactivate {n} selected user(s)?',
      'ny': 'Kodi ndinu otsimikiza kuzimitsa ogwiritsa ntchito {n} osankhidwa?',
    },
    'confirmWord': {'en': 'Confirm', 'ny': 'Tsimikizani'},
    'deleteSelectedUsersQuestion': {'en': 'Delete selected users?', 'ny': 'Chotsani Ogwiritsa Ntchito Osankhidwa?'},
    'permanentlyDeleteUsersTemplate': {
      'en': 'This will permanently delete {n} selected user(s).',
      'ny': 'Izi zidzachotsa ogwiritsa ntchito {n} osankhidwa kwamuyaya.',
    },
    'deleteWord': {'en': 'Delete', 'ny': 'Chotsani'},
    'usersActivatedSuccess': {'en': 'Users activated successfully', 'ny': "Ogwiritsa ntchito ayatsidwa bwino"},
    'usersDeactivatedSuccess': {'en': 'Users deactivated successfully', 'ny': 'Ogwiritsa ntchito azimitsidwa bwino'},
    'someUsersCouldNotBeUpdated': {
      'en': 'Some users could not be updated. Refresh and try again.',
      'ny': "Ogwiritsa ntchito ena sanathe kusinthidwa. Tsitsani zatsopano ndipo yesaninso.",
    },
    'selectedUsersDeletedSuccess': {
      'en': 'Selected users deleted successfully',
      'ny': "Ogwiritsa ntchito osankhidwa achotsedwa bwino",
    },
    'someUsersCouldNotBeDeleted': {
      'en': 'Some users could not be deleted. Refresh and try again.',
      'ny': 'Ogwiritsa ntchito ena sanathe kuchotsedwa. Tsitsani zatsopano ndipo yesaninso.',
    },
    'deleteUserTitle': {'en': 'Delete user', 'ny': "Chotsani Wogwiritsa Ntchito"},
    'deleteUserConfirmTemplate': {
      'en': 'Delete {name}? This action cannot be undone.',
      'ny': 'Chotsani {name}? Izi sizingasinthidwe.',
    },
    'deleteFailedTitle': {'en': 'Delete failed', 'ny': 'Kuchotsa Kwalephera'},
    'unableToDeleteUser': {'en': 'Unable to delete user', 'ny': "Sitinathe kuchotsa wogwiritsa ntchito"},
    'searchUsersHint': {
      'en': 'Search users by email, name, or role…',
      'ny': 'Fufuzani ogwiritsa ntchito ndi imelo, dzina, kapena udindo…',
    },
    'viewDetailsTooltip': {'en': 'View details', 'ny': 'Onani Zambiri'},
    'editUserTooltip': {'en': 'Edit user', 'ny': "Sinthani Wogwiritsa Ntchito"},
    'deleteUserTooltip': {'en': 'Delete user', 'ny': "Chotsani Wogwiritsa Ntchito"},
    'newUserButton': {'en': 'New user', 'ny': 'Wogwiritsa Ntchito Watsopano'},
    'createUserTitle': {'en': 'Create user', 'ny': "Pangani Wogwiritsa Ntchito"},
    'editUserTitle': {'en': 'Edit user', 'ny': "Sinthani Wogwiritsa Ntchito"},
    'noUsersFound': {
      'en': 'No users found. Try a different search or refresh.',
      'ny': 'Palibe wogwiritsa ntchito wapezeka. Yesani kufufuza kwina kapena tsitsani zatsopano.',
    },
    'nameHeader': {'en': 'Name', 'ny': 'Dzina'},
    'emailHeader': {'en': 'Email', 'ny': 'Imelo'},
    'roleHeader': {'en': 'Role', 'ny': 'Udindo'},
    'departmentHeader': {'en': 'Department', 'ny': 'Dipatimenti'},
    'inactiveLabel': {'en': 'Inactive', 'ny': 'Osagwira Ntchito'},
    'identityLabel': {'en': 'Identity', 'ny': 'Umboni'},
    'employmentLabel': {'en': 'Employment', 'ny': 'Ntchito'},
    'assignmentLabel': {'en': 'Assignment', 'ny': 'Ntchito Yoperekedwa'},
    'fullNameLabel': {'en': 'Full name', 'ny': 'Dzina Lonse'},
    'licenseNumberLabel': {'en': 'License / council number', 'ny': "Nambala ya Layisensi"},
    'employeeStaffNoLabel': {'en': 'Employee / staff no.', 'ny': "Nambala ya Wogwira Ntchito"},
    'pleaseSelectRole': {'en': 'Please select a role', 'ny': 'Chonde sankhani udindo'},
    'roleIsRequired': {'en': 'Role is required', 'ny': 'Udindo ndi ofunikira'},
    'emailIsRequired': {'en': 'Email is required', 'ny': 'Imelo ndi yofunikira'},
    'enterValidEmail': {'en': 'Enter a valid email', 'ny': 'Lembani imelo yolondola'},
    'requiredWord': {'en': 'Required', 'ny': 'Zofunikira'},
    'optionalWord': {'en': 'Optional', 'ny': 'Sikofunikira'},
    'passwordLabel': {'en': 'Password', 'ny': 'Mawu Achinsinsi'},
    'leaveBlankAutoGenerate': {
      'en': 'Leave blank to auto-generate and email',
      'ny': 'Siyani chopanda kanthu kuti apange okha ndi kutumiza pa imelo',
    },
    'mustBeAtLeast8Chars': {
      'en': 'Must be at least 8 characters',
      'ny': 'Ayenera kukhala ndi zilembo 8 kapena kuposera',
    },
    'saveChangesButton': {'en': 'Save changes', 'ny': 'Sungani Zosinthidwa'},
    'searchDepartmentPlaceholder': {'en': 'Search department', 'ny': 'Fufuzani Dipatimenti'},
    'searchRolePlaceholder': {'en': 'Search role', 'ny': 'Fufuzani Udindo'},
    'resetPasswordTitle': {'en': 'Reset password', 'ny': 'Konzaninso Mawu Achinsinsi'},
    'setNewPasswordHint': {'en': 'Set a new password for this user.', 'ny': 'Ikani mawu achinsinsi atsopano a wogwiritsa ntchito uyu.'},
    'passwordResetSuccessfully': {'en': 'Password reset successfully', 'ny': "Mawu achinsinsi akonzedwanso bwino"},
    'unableToResetPassword': {'en': 'Unable to reset password', 'ny': "Sitinathe kukonzanso mawu achinsinsi"},
    'userCreatedSuccessfully': {'en': 'User created successfully', 'ny': "Wogwiritsa ntchito wapangidwa bwino"},
    'userUpdatedSuccessfully': {'en': 'User updated successfully', 'ny': "Wogwiritsa ntchito wasinthidwa bwino"},
    'userDeletedSuccessfully': {'en': 'User deleted successfully', 'ny': "Wogwiritsa ntchito wachotsedwa bwino"},
    'unableToSaveUser': {'en': 'Unable to save user', 'ny': "Sitinathe kusunga wogwiritsa ntchito"},
    'closeButton': {'en': 'Close', 'ny': 'Tsekani'},
    'activateWord': {'en': 'Activate', 'ny': 'Yatsani'},
    'deactivateWord': {'en': 'Deactivate', 'ny': 'Zimitsani'},
    'liveLabel': {'en': 'Live', 'ny': 'Pakali Pano'},
    'newLabel': {'en': 'New', 'ny': 'Yatsopano'},
    'activeUserLabel': {'en': 'Active user', 'ny': "Wogwiritsa Ntchito Wogwira"},
    'couldNotLoadUsersTemplate': {'en': 'Could not load users: {error}', 'ny': "Sitinathe kutsegula ogwiritsa ntchito: {error}"},
    'selectedCountTemplate': {'en': '{n} selected', 'ny': 'Osankhidwa {n}'},
    'showingOfUsersTemplate': {'en': 'Showing {shown} of {total} users', 'ny': "Zikuwonetsa {shown} mwa {total} ogwiritsa ntchito"},
    'newPasswordMinHint': {'en': 'New password (min. 8 characters)', 'ny': 'Mawu achinsinsi atsopano (zilembo 8 zochepera)'},
    'setNewPasswordForTemplate': {'en': 'Set a new password for {name}.', 'ny': 'Ikani mawu achinsinsi atsopano a {name}.'},
    'optionalForClinicalRolesHint': {'en': 'Optional — for clinical roles', 'ny': 'Sikofunikira — kwa maudindo achipatala'},

    // ── Appointments screen ───────────────────────────────────────────────
    'tabAppointmentsMain': {'en': 'Appointments', 'ny': 'Misonkhano'},
    'tabLiveQueue': {'en': 'Live queue', 'ny': 'Mzere Wapano'},
    'tabCheckInMain': {'en': 'Check-in', 'ny': 'Kulembetsa'},
    'newAppointmentButton': {'en': 'New appointment', 'ny': 'Msonkhano Watsopano'},
    'searchAppointmentsHint': {
      'en': 'Search patient name, hospital no, reason…',
      'ny': 'Fufuzani dzina la wodwala, nambala ya sipitala, chifukwa…',
    },
    'allWord': {'en': 'All', 'ny': 'Zonse'},
    'statusBooked': {'en': 'Booked', 'ny': 'Wabukidwa'},
    'statusConfirmed': {'en': 'Confirmed', 'ny': 'Watsimikizidwa'},
    'statusCheckedIn': {'en': 'Checked in', 'ny': 'Walembetsedwa'},
    'statusInProgress': {'en': 'In progress', 'ny': 'Zikuchitika'},
    'statusCompleted': {'en': 'Completed', 'ny': 'Zatha'},
    'statusCancelled': {'en': 'Cancelled', 'ny': 'Zaletsedwa'},
    'typeConsultation': {'en': 'Consultation', 'ny': 'Kukambirana'},
    'typeFollowUp': {'en': 'Follow-up', 'ny': 'Kutsatira'},
    'typeProcedure': {'en': 'Procedure', 'ny': 'Njira Yachipatala'},
    'typeEmergency': {'en': 'Emergency', 'ny': 'Dzidzidzi'},
    'helpQuickReference': {'en': 'Help & quick reference', 'ny': 'Thandizo ndi Zothandiza Mwachangu'},
    'liveSearchBodyAppt': {
      'en': 'Find the appointment by patient name or hospital number.',
      'ny': 'Pezani msonkhano ndi dzina la wodwala kapena nambala ya sipitala.',
    },
    'statusFilterTitle': {'en': 'Status filter', 'ny': 'Sefani Mkhalidwe'},
    'statusFilterBody': {
      'en': 'Try a different search term or clear the status filter.',
      'ny': 'Yesani mawu ena ofufuza kapena chotsani sefa la mkhalidwe.',
    },
    'viewingDetailsBodyAppt': {
      'en': 'Tap the eye icon on any row to open the full appointment details.',
      'ny': 'Dinani chizindikiro cha diso pa mzere uliwonse kuti mutsegule zambiri za msonkhano.',
    },
    'editingTitle': {'en': 'Editing', 'ny': 'Kusintha'},
    'editingBody': {
      'en': 'Tap the pencil icon to reschedule or update an appointment. Only authorised roles can edit.',
      'ny': 'Dinani chizindikiro cha pensulo kuti musinthe nthawi kapena zambiri za msonkhano. Ndi maudindo ovomerezeka okha amene angathe kusintha.',
    },
    'cancellingTitle': {'en': 'Cancelling', 'ny': 'Kuletsa'},
    'cancellingBody': {
      'en': 'Tap the cancel icon to cancel an appointment that\'s no longer needed.',
      'ny': "Dinani chizindikiro choletsa kuti muletse msonkhano womwe sufunikiranso.",
    },
    'exportingTitle': {'en': 'Exporting', 'ny': 'Kutumiza'},
    'exportingBody': {
      'en': 'Use the export button to download the current list as a CSV file.',
      'ny': 'Gwiritsani ntchito batani lotumiza kuti mutsitse mndandanda wapano ngati fayilo ya CSV.',
    },
    'noAppointmentsMatch': {
      'en': 'No appointments match your search or filter.',
      'ny': 'Palibe misonkhano yofanana ndi kufufuza kapena sefa yanu.',
    },
    'noAppointmentsYet': {'en': 'No appointments yet.', 'ny': 'Palibe misonkhano pakadali pano.'},
    'exportCsvLabel': {'en': 'Export CSV', 'ny': 'Tumizani CSV'},
    'exportLabel': {'en': 'Export', 'ny': 'Tumizani'},
    'emptyExportTitle': {'en': 'Empty export', 'ny': 'Kutumiza Kopanda Kanthu'},
    'noAppointmentsToExport': {
      'en': 'There are no appointments to export.',
      'ny': 'Palibe misonkhano yotumiza.',
    },
    'exportFailedRetry': {'en': 'Export failed. Please try again.', 'ny': 'Kutumiza kwalephera. Chonde yesaninso.'},
    'patientAppointmentColHeader': {'en': 'Patient / appointment', 'ny': 'Wodwala / Msonkhano'},
    'clinicianHeader': {'en': 'Clinician', 'ny': 'Wachipatala'},
    'dateHeader': {'en': 'Date', 'ny': 'Tsiku'},
    'typeHeader': {'en': 'Type', 'ny': 'Mtundu'},
    'callPatientTooltip': {'en': 'Call patient', 'ny': 'Itanani Wodwala'},
    'skipWord': {'en': 'Skip', 'ny': 'Dumphani'},
    'fastTrackWord': {'en': 'Fast-track', 'ny': 'Thamangitsani'},
    'queueActionsTooltip': {'en': 'Queue actions', 'ny': 'Zochita za Mzere'},
    'checkInTooltip': {'en': 'Check in', 'ny': 'Lembetsani'},
    'completeTooltip': {'en': 'Complete', 'ny': 'Malizani'},
    'cancelTooltip': {'en': 'Cancel', 'ny': 'Letsani'},
    'cancelAppointmentQuestion': {'en': 'Cancel appointment?', 'ny': 'Letsani Msonkhano?'},
    'cancellationReasonLabel': {'en': 'Cancellation reason', 'ny': 'Chifukwa Choletsera'},
    'thisCannotBeUndone': {'en': 'This cannot be undone.', 'ny': 'Izi sizingasinthidwe.'},
    'noKeepIt': {'en': 'No, keep it', 'ny': 'Ayi, Sungani'},
    'yesCancelWord': {'en': 'Yes, cancel', 'ny': 'Inde, Letsani'},
    'appointmentCancelledSuccess': {'en': 'Appointment cancelled', 'ny': 'Msonkhano waletsedwa'},
    'failedToCancelRetry': {
      'en': 'Failed to cancel the appointment. Please try again.',
      'ny': 'Kuletsa msonkhano kwalephera. Chonde yesaninso.',
    },
    'cancelFailedTitle': {'en': 'Cancel failed', 'ny': 'Kuletsa Kwalephera'},
    'appointmentCheckedInSuccess': {'en': 'Patient checked in', 'ny': 'Wodwala walembetsedwa'},
    'failedToCheckInRetry': {
      'en': 'Failed to check in the patient. Please try again.',
      'ny': 'Kulembetsa wodwala kwalephera. Chonde yesaninso.',
    },
    'checkInFailedTitle': {'en': 'Check-in failed', 'ny': 'Kulembetsa Kwalephera'},
    'appointmentCompletedSuccess': {'en': 'Appointment marked as completed', 'ny': "Msonkhano wasonyezedwa kuti watha"},
    'failedToCompleteRetry': {
      'en': 'Failed to complete the appointment. Please try again.',
      'ny': 'Kumaliza msonkhano kwalephera. Chonde yesaninso.',
    },
    'couldNotCompleteTitle': {'en': 'Could not complete', 'ny': 'Sitinathe Kumaliza'},
    'checkInTimeLabel': {'en': 'Check-in time', 'ny': 'Nthawi Yolembetsera'},
    'checkedInAtLabel': {'en': 'Checked in at', 'ny': 'Analembetsedwa pa'},
    'queuePositionLabel': {'en': 'Queue position', 'ny': 'Malo mu Mzere'},
    'waitTimeLabel': {'en': 'Wait time', 'ny': 'Nthawi Yodikira'},
    'queueStatusLabel2': {'en': 'Queue status', 'ny': 'Mkhalidwe wa Mzere'},
    'checkInAndCompleteTitle': {'en': 'Check-in & complete', 'ny': 'Lembetsani ndi Malizani'},
    'appointmentColumnHeader': {'en': 'Appointment', 'ny': 'Msonkhano'},
    'patientColumnHeader': {'en': 'Patient', 'ny': 'Wodwala'},
    'reasonLabel': {'en': 'Reason', 'ny': 'Chifukwa'},
    'reasonOptionalLabel': {'en': 'Reason (optional)', 'ny': 'Chifukwa (Sikofunikira)'},
    'pleasePickDate': {'en': 'Please pick a date', 'ny': 'Chonde sankhani tsiku'},
    'pleasePickTime': {'en': 'Please pick a time', 'ny': 'Chonde sankhani nthawi'},
    'timeLabel': {'en': 'Time', 'ny': 'Nthawi'},
    'clinicianOptionalLabel': {'en': 'Clinician (optional)', 'ny': 'Wachipatala (Sikofunikira)'},
    'searchCliniciansHint': {'en': 'Search clinicians', 'ny': 'Fufuzani Ogwira Zachipatala'},
    'appointmentBookedSuccess': {'en': 'Appointment booked', 'ny': 'Msonkhano wabukidwa'},
    'failedToBookRetry': {
      'en': 'Failed to book the appointment. Please try again.',
      'ny': 'Kubuka msonkhano kwalephera. Chonde yesaninso.',
    },
    'bookingFailedTitle': {'en': 'Booking failed', 'ny': 'Kubuka Kwalephera'},
    'saveWord': {'en': 'Save', 'ny': 'Sungani'},
    'editAppointmentTitle': {'en': 'Edit appointment', 'ny': 'Sinthani Msonkhano'},
    'unableToLoadApptDetails': {
      'en': 'Unable to load appointment details. Please try again.',
      'ny': 'Sitinathe kutsegula zambiri za msonkhano. Chonde yesaninso.',
    },
    'appointmentUpdatedSuccess': {'en': 'Appointment updated', 'ny': 'Msonkhano wasinthidwa'},
    'failedToUpdateRetry': {
      'en': 'Failed to update the appointment. Please try again.',
      'ny': 'Kusintha msonkhano kwalephera. Chonde yesaninso.',
    },
    'searchByNameOrHospitalNo': {'en': 'Search by name or hospital no', 'ny': 'Fufuzani ndi dzina kapena nambala ya sipitala'},
    'newCheckInTitle': {'en': 'New check-in', 'ny': 'Kulembetsa Kwatsopano'},
    'checkInPatientButton': {'en': 'Check in patient', 'ny': 'Lembetsani Wodwala'},
    'searchOrSelectDepartment': {'en': 'Search or select department', 'ny': 'Fufuzani kapena sankhani dipatimenti'},
    'selectDeptToLoadQueue': {
      'en': 'Select a department above to load its live queue.',
      'ny': 'Sankhani dipatimenti pamwambapa kuti mutsegule mzere wake wapano.',
    },
    'noPatientsInDeptQueue': {
      'en': "No patients currently in this department's queue.",
      'ny': 'Palibe wodwala amene ali pakali pano mumzere wa dipatimenti ili.',
    },
    'hospitalNoLabel': {'en': 'Hospital No', 'ny': 'Nambala ya Sipitala'},
    'cancelReasonExampleHint': {
      'en': 'e.g. Patient request, rescheduled…',
      'ny': 'mwachitsanzo: Pempho la wodwala, kusinthidwa nthawi…',
    },
    'minutesShort': {'en': 'min', 'ny': 'mphindi'},
    'cancelAppointmentForTemplate': {
      'en': 'Cancel the appointment for {name}.',
      'ny': 'Letsani msonkhano wa {name}.',
    },
    'noPatientsWithStatusTemplate': {
      'en': 'No patients with "{status}" status in this department right now.',
      'ny': 'Palibe wodwala ali ndi mkhalidwe "{status}" mu dipatimenti ino pakali pano.',
    },
    'openStatusDropdownHint': {
      'en': 'Open the Status dropdown above and choose "Active" to see everyone waiting, called, or in consultation.',
      'ny': 'Tsegulani chosankha cha Mkhalidwe pamwambapa ndipo sankhani "Ogwira Ntchito" kuti muwone onse odikira, oitanidwa, kapena akukambirana.',
    },
    'lastRefreshedTemplate': {'en': 'Last refreshed {time}', 'ny': 'Zatsitsidwa zatsopano {time}'},
    'patientsInQueueTemplate': {'en': '{n} patient(s) in queue', 'ny': "Odwala {n} ali mumzere"},
    'loadingQueueEllipsis': {'en': 'Loading queue…', 'ny': 'Mzere ukutsegulidwa…'},
    'statusScheduled': {'en': 'Scheduled', 'ny': 'Yakonzedwa'},
    'statusNoShow': {'en': 'No Show', 'ny': 'Sanabwere'},
    'typeReview': {'en': 'Review', 'ny': 'Kuwunikanso'},
    'liveSearchBodyApptFull': {
      'en': 'Search by patient name, hospital no, or reason — results refresh as the list reloads. Press Enter to search instantly.',
      'ny': 'Fufuzani ndi dzina la wodwala, nambala ya sipitala, kapena chifukwa — zotsatira zimasintha pamene mndandanda ukutsegulidwanso. Kanikizani Enter kufufuza nthawi yomweyo.',
    },
    'statusFilterBodyAppt': {
      'en': 'Narrow the list to a single appointment status — booked, confirmed, checked in, in progress, completed, or cancelled.',
      'ny': 'Fupikitsani mndandanda ku mkhalidwe umodzi wa msonkhano — wabukidwa, watsimikizidwa, walembetsedwa, zikuchitika, zatha, kapena zaletsedwa.',
    },
    'checkInCompleteBody': {
      'en': 'Check in a scheduled patient with the check-mark icon, then mark the visit complete once it ends.',
      'ny': 'Lembetsani wodwala wokonzedwa ndi chizindikiro cha tiki, kenako sonyezani kuti kuyendera kwatha pamene kwatha.',
    },
    'liveQueueBody': {
      'en': 'Once checked in, a patient appears in the department queue on the right. Use its menu to call, start consultation, complete, skip, or fast-track — only valid next steps are shown.',
      'ny': 'Akalembetsedwa, wodwala amaonekera mumzere wa dipatimenti kudzanja lamanja. Gwiritsani ntchito zosankha zake kuitana, kuyamba kukambirana, kumaliza, kudumpha, kapena kuthamangitsa — ndi njira zovomerezeka zokha zomwe zimawonetsedwa.',
    },
    'exportingBodyAppt': {
      'en': 'Export the current appointments (and queue, if included) to CSV for reporting or backup.',
      'ny': 'Tumizani misonkhano yapano (ndi mzere, ngati mwaphatikiza) ku CSV kwa malipoti kapena kusunga.',
    },
    'cancellingBodyAppt': {
      'en': 'Tap the cancel icon to cancel an appointment that hasn\'t already been completed.',
      'ny': 'Dinani chizindikiro choletsa kuti muletse msonkhano womwe subwera watha.',
    },
    'tipPressEnterAppt': {
      'en': 'Tip: Press Enter in the search box to search instantly. Use the arrow buttons at the bottom to paginate.',
      'ny': 'Phunziro: Kanikizani Enter mubokosi lofufuzira kufufuza nthawi yomweyo. Gwiritsani ntchito mizere yamivi pansi kuti muyende patsamba.',
    },
    'loadingAppointmentsEllipsis': {'en': 'Loading appointments…', 'ny': 'Misonkhano ikutsegulidwa…'},
    'unableToLoadAppointmentsTemplate': {
      'en': 'Unable to load appointments. {error}',
      'ny': 'Sitinathe kutsegula misonkhano. {error}',
    },
    'tapNewAppointmentHint': {
      'en': 'Tap "New appointment" above to book the first one.',
      'ny': 'Dinani "Msonkhano Watsopano" pamwambapa kubuka woyamba.',
    },
    'showingOfAppointmentsTemplate': {'en': 'Showing {shown} of {total} appointments', 'ny': 'Zikuwonetsa {shown} mwa {total} misonkhano'},
    'nextRefreshInTemplate': {'en': 'Next refresh in {n}s', 'ny': 'Kutsitsa kotsatira mu masekondi {n}'},
    'selectDeptToViewQueueHint': {'en': 'Select department to view queue', 'ny': 'Sankhani dipatimenti kuti muwone mzere'},
    'clearFilterShowActive': {'en': 'Clear filter (show Active)', 'ny': 'Chotsani Sefa (Onetsani Ogwira Ntchito)'},
    'minWaitTemplate': {'en': '{n}m wait', 'ny': 'Kudikira {n}m'},
    'pleaseSelectDepartment': {'en': 'Please select a department', 'ny': 'Chonde sankhani dipatimenti'},
    'searchDeptsByNameOrCode': {'en': 'Search departments by name or code', 'ny': 'Fufuzani madipatimenti ndi dzina kapena kodi'},
    'pleaseEnterAtLeast2Chars': {'en': 'Please enter at least 2 characters', 'ny': 'Chonde lembani zilembo 2 kapena kuposera'},
    'searchFailedTemplate': {'en': 'Search failed: {error}', 'ny': 'Kufufuza kwalephera: {error}'},
    'noDepartmentsFound': {'en': 'No departments found', 'ny': 'Palibe dipatimenti yapezeka'},
    'pleaseSelectAppointment': {'en': 'Please select an appointment', 'ny': 'Chonde sankhani msonkhano'},
    'noCheckableAppointmentsFound': {
      'en': 'No checkable appointments found for that search',
      'ny': 'Palibe misonkhano yolembeka yapezeka pa kufufuza kumeneku',
    },
    'appointmentIdTemplate': {'en': 'Appointment {id}', 'ny': 'Msonkhano {id}'},
    'statusUpdateFailedTitle': {'en': 'Status update failed', 'ny': 'Kusintha Mkhalidwe Kwalephera'},

    // ── Patients screen ───────────────────────────────────────────────────
    'hospitalNoHeader': {'en': 'Hospital No', 'ny': 'Nambala ya Sipitala'},
    'idPassportHeader': {'en': 'ID / Passport', 'ny': 'ID / Pasipoti'},
    'sexHeader': {'en': 'Sex', 'ny': 'Amuna/Akazi'},
    'categoryHeader': {'en': 'Category', 'ny': 'Gulu'},
    'changeFileWord': {'en': 'Change file', 'ny': 'Sinthani Fayilo'},
    'startImportWord': {'en': 'Start import', 'ny': 'Yambani Kutumiza'},
    'doneWord': {'en': 'Done', 'ny': 'Zatha'},
    'tryAgainWord': {'en': 'Try again', 'ny': 'Yesaninso'},
    'exportFailedTitle': {'en': 'Export failed', 'ny': 'Kutumiza Kwalephera'},
    'loadFailedTitle': {'en': 'Load failed', 'ny': 'Kutsegula Kwalephera'},
    'deletePatientTooltip': {'en': 'Delete patient', 'ny': "Chotsani Wodwala"},
    'editPatientTooltip': {'en': 'Edit patient', 'ny': "Sinthani Wodwala"},
    'categoryOutpatient': {'en': 'Outpatient', 'ny': 'Wodwala Wapaokha'},
    'categoryInpatient': {'en': 'Inpatient', 'ny': 'Wodwala Wogonekedwa'},
    'categoryStudent': {'en': 'Student', 'ny': 'Wophunzira'},
    'categoryStaff': {'en': 'Staff', 'ny': 'Wogwira Ntchito'},
    'categoryPrivate': {'en': 'Private', 'ny': 'Payekha'},
    'categoryReferred': {'en': 'Referred', 'ny': 'Wotumizidwa'},
    'categoryEmergency': {'en': 'Emergency', 'ny': 'Dzidzidzi'},
    'categoryResearchParticipant': {'en': 'Research Participant', 'ny': 'Wochita Kafukufuku'},
    'showingOfPatientsTemplate': {'en': 'Showing {shown} of {total} patients', 'ny': 'Zikuwonetsa {shown} mwa {total} odwala'},
    'exportFailedPrefix': {'en': 'Export failed', 'ny': 'Kutumiza Kwalephera'},
    'deletePatientConfirmTemplate': {
      'en': 'Delete {name}? This action cannot be undone.',
      'ny': 'Chotsani {name}? Izi sizingasinthidwe.',
    },
    'patientDeletedSuccessfully': {'en': 'Patient deleted successfully', 'ny': 'Wodwala wachotsedwa bwino'},
    'unableToLoadPatientDetails': {'en': 'Unable to load patient details', 'ny': 'Sitinathe kutsegula zambiri za wodwala'},
    'anErrorOccurred': {'en': 'An error occurred.', 'ny': 'Pachitika vuto.'},
    'exportingPatientsTitle': {'en': 'Exporting patients', 'ny': 'Kutumiza Odwala'},
    'preparingCsvFile': {'en': 'Preparing CSV file…', 'ny': 'Kukonza Fayilo ya CSV…'},
    'noPatientsFoundTryRefresh': {
      'en': 'No patients found. Try a different search or refresh.',
      'ny': 'Palibe wodwala wapezeka. Yesani kufufuza kwina kapena tsitsani zatsopano.',
    },
    'importPatientsTitle': {'en': 'Import patients', 'ny': 'Tumizani Odwala'},
    'acceptedFormatsCsvXlsx': {'en': 'Accepted formats: CSV, XLSX', 'ny': 'Mitundu Yovomerezeka: CSV, XLSX'},
    'clickToBrowseFile': {'en': 'Click to browse file', 'ny': 'Dinani Kufufuza Fayilo'},
    'csvOrXlsxMax10Mb': {'en': 'CSV or XLSX, max 10 MB', 'ny': 'CSV kapena XLSX, zochepera 10 MB'},
    'requiredColumnsHint': {
      'en': 'Required columns: first_name, last_name, dob, gender, national_id, phone',
      'ny': 'Maguluwe Ofunikira: first_name, last_name, dob, gender, national_id, phone',
    },
    'processingRowsEllipsis': {'en': 'Processing rows…', 'ny': 'Kukonza Mizere…'},
    'pleaseWaitDoNotClose': {
      'en': 'Please wait — do not close this window.',
      'ny': 'Chonde dikirani — musatseke wandeu iyi.',
    },
    'importCompleteTitle': {'en': 'Import complete', 'ny': 'Kutumiza Kwatha'},
    'deletePatientDialogTitle': {'en': 'Delete patient', 'ny': 'Chotsani Wodwala'},
    'noPatientsToExport': {'en': 'No patients to export', 'ny': 'Palibe wodwala wotumiza'},
    'exportStartedInBrowser': {'en': 'Export started in browser', 'ny': 'Kutumiza kwayamba mu bulawuza'},
    'exportedPatientsToTemplate': {'en': 'Exported {n} patients to {path}', 'ny': 'Odwala {n} atumizidwa ku {path}'},
    'exportStartedInBrowserFallback': {'en': 'Export started in browser (fallback)', 'ny': 'Kutumiza kwayamba mu bulawuza (njira ina)'},
    'failedToPickFileTemplate': {'en': 'Failed to pick file: {error}', 'ny': 'Kusankha fayilo kwalephera: {error}'},
    'noFileSelected': {'en': 'No file selected', 'ny': 'Palibe fayilo yosankhidwa'},
    'recordsImportedLabel': {'en': 'Records imported', 'ny': 'Zolemba Zotumizidwa'},
    'recordsSkippedLabel': {'en': 'Records skipped (duplicates / errors)', 'ny': 'Zolemba Zodumphidwa (zobwerezedwa / zolakwika)'},
    'liveSearchBodyPatients': {
      'en': 'Results update automatically as you type, or press Enter to search immediately.',
      'ny': 'Zotsatira zimasintha zokha pamene mukulemba, kapena kanikizani Enter kufufuza nthawi yomweyo.',
    },
    'viewingDetailsBodyPatients': {
      'en': 'Tap the eye icon on any row to open the full patient record.',
      'ny': 'Dinani chizindikiro cha diso pa mzere uliwonse kuti mutsegule mbiri yonse ya wodwala.',
    },
    'editingBodyPatients': {
      'en': 'Tap the pencil icon to update a patient\'s details. Only authorised roles can edit.',
      'ny': 'Dinani chizindikiro cha pensulo kuti musinthe zambiri za wodwala. Ndi maudindo ovomerezeka okha amene angathe kusintha.',
    },
    'deletingTitle': {'en': 'Deleting', 'ny': 'Kuchotsa'},
    'deletingBodyPatients': {
      'en': 'Tap the trash icon to remove a patient record. This cannot be undone.',
      'ny': 'Dinani chizindikiro cha basiketi kuti muchotse mbiri ya wodwala. Izi sizingasinthidwe.',
    },
    'importingTitle': {'en': 'Importing', 'ny': 'Kutumiza Mkati'},
    'importingBodyPatients': {
      'en': 'Bulk-add patients from a CSV or XLSX file using the Import button above.',
      'ny': 'Onjezerani odwala ambiri kuchokera ku fayilo ya CSV kapena XLSX pogwiritsa ntchito batani lotumiza pamwambapa.',
    },
    'exportingBodyPatients': {
      'en': 'Export the current patient list to CSV for reporting or backup.',
      'ny': 'Tumizani mndandanda wa odwala wapano ku CSV kwa malipoti kapena kusunga.',
    },
    'newPatientTitle': {'en': 'New patient', 'ny': 'Wodwala Watsopano'},
    'newPatientBodyHint': {
      'en': 'Register a new patient using the "New patient" button above.',
      'ny': 'Lembetsani wodwala watsopano pogwiritsa ntchito batani la "Wodwala Watsopano" pamwambapa.',
    },
    'tipPressEnterPatients': {
      'en': 'Tip: Press Enter in the search box to fetch immediately. Use the arrow buttons below to navigate pages.',
      'ny': 'Phunziro: Kanikizani Enter mubokosi lofufuzira kuti mupeze nthawi yomweyo. Gwiritsani ntchito mizere yamivi pansi kuti muyende patsamba.',
    },
  };
}
