import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/data/malawi_locations.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/presentation/providers/patient_provider.dart';
import 'package:mustteach_emr/presentation/providers/sync_service_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/utils/camera_capture.dart';

import 'package:mustteach_emr/core/utils/patient_option_labels.dart';
export 'package:mustteach_emr/core/utils/patient_option_labels.dart'
    show displayPatientOptionLabel;

/// Translates a stored option [value] using [keyMap] (matched
/// case-insensitively), falling back to [displayPatientOptionLabel] for any
/// value without a known translation key (e.g. district names, which are
/// real place names and aren't translated).
///
/// Thin wrapper around the shared [translatedPatientOption] helper so
/// existing call sites in this file don't need to change.
String _translatedOption(
  WidgetRef ref,
  Map<String, String> keyMap,
  String value,
) =>
    translatedPatientOption(ref, keyMap, value);

const Map<String, String> _sexLabelKeys = sexLabelKeys;
const Map<String, String> _genderIdentityLabelKeys = genderIdentityLabelKeys;
const Map<String, String> _categoryLabelKeys = categoryLabelKeys;
const Map<String, String> _regionLabelKeys = regionLabelKeys;

/// Full-screen Add/Edit patient flow. Replaces the previous `_PatientFormDialog`
/// modal — this screen is pushed via `Navigator.push` and wrapped in
/// [AuthenticatedShell] so it matches the rest of the app (sidebar + header
/// stay visible, only the content area changes).
///
/// Pass no [patient] to register a new patient, or an existing [PatientModel]
/// to edit it. Pops with the saved [PatientModel] on a successful save (so
/// the caller can go straight to that patient's detail screen), or `null`
/// on cancel/failure.
/// NOTE ON LOCALIZATION: user-facing strings on this screen (tab labels,
/// section titles, photo-upload status) go through `AppStrings.t(ref, 'key')`
/// (see core/localization/app_strings.dart) for English/Chichewa support —
/// please add new keys there rather than hardcoding new `Text('...')`.
class PatientFormScreen extends ConsumerStatefulWidget {
  final PatientModel? patient;
  const PatientFormScreen({super.key, this.patient});

  @override
  ConsumerState<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends ConsumerState<PatientFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabController;
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _middleNameController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _passportNoController;
  late final TextEditingController _phoneController;
  late final TextEditingController _phoneAltController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _villageController;
  late final TextEditingController _traditionalAuthorityController;
  late final TextEditingController _countryController;
  late final TextEditingController _occupationController;
  late final TextEditingController _schoolWorkplaceController;
  late final TextEditingController _religionController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _referralSourceController;
  late final TextEditingController _referralSourceTypeController;
  late final TextEditingController _nokNameController;
  late final TextEditingController _nokPhoneController;
  late final TextEditingController _nokRelationshipController;
  late final TextEditingController _nokAddressController;
  late final TextEditingController _biometricRefController;
  late final TextEditingController _ageController;

  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoName;
  final ImagePicker _imagePicker = ImagePicker();

  DateTime? _dateOfBirth;
  DateTime? _dateOfDeath;
  String? _sex;
  String? _genderIdentity;
  String? _category;
  String? _region;
  String? _district;
  bool _isDeceased = false;
  bool _biometricEnrolled = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  String? _generalError;

  static const _sexOptions = ['male', 'female', 'intersex', 'unknown'];
  static const _genderIdentityOptions = [
    'man',
    'woman',
    'non_binary',
    'prefer_not_to_say',
    'other',
  ];
  static const _categoryOptions = [
    'outpatient',
    'inpatient',
    'student',
    'staff',
    'private',
    'referred',
    'emergency',
    'research_participant',
  ];

  bool get _isNew => widget.patient == null;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    final p = widget.patient;
    _firstNameController = TextEditingController(text: p?.firstName ?? '');
    _lastNameController = TextEditingController(text: p?.lastName ?? '');
    _middleNameController = TextEditingController(text: p?.middleName ?? '');
    _nationalIdController = TextEditingController(text: p?.nationalId ?? '');
    _passportNoController = TextEditingController(text: p?.passportNo ?? '');
    _phoneController = TextEditingController(text: p?.phone ?? '');
    _phoneAltController = TextEditingController(text: p?.phoneAlt ?? '');
    _emailController = TextEditingController(text: p?.email ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
    _villageController = TextEditingController(text: p?.village ?? '');
    _traditionalAuthorityController = TextEditingController(text: p?.traditionalAuthority ?? '');
    _countryController = TextEditingController(text: p?.country ?? '');
    _occupationController = TextEditingController(text: p?.occupation ?? '');
    _schoolWorkplaceController = TextEditingController(text: p?.schoolWorkplace ?? '');
    _religionController = TextEditingController(text: p?.religion ?? '');
    _imageUrlController = TextEditingController(text: p?.imageUrl ?? '');
    _referralSourceController = TextEditingController(text: p?.referralSource ?? '');
    _referralSourceTypeController = TextEditingController(text: p?.referralSourceType ?? '');
    _nokNameController = TextEditingController(text: p?.nokName ?? '');
    _nokPhoneController = TextEditingController(text: p?.nokPhone ?? '');
    _nokRelationshipController = TextEditingController(
      text: p?.nokRelationship ?? '',
    );
    _nokAddressController = TextEditingController(text: p?.nokAddress ?? '');
    _biometricRefController = TextEditingController(text: p?.biometricRef ?? '');
    _ageController = TextEditingController(text: p?.ageYears?.toString() ?? '');
    _dateOfBirth = p?.dateOfBirth;
    _dateOfDeath = p?.dateOfDeath;
    _sex = _matchOption(_sexOptions, p?.sex) ?? 'unknown';
    _genderIdentity = _matchOption(_genderIdentityOptions, p?.genderIdentity);
    _category = _matchOption(_categoryOptions, p?.category) ?? 'outpatient';
    _region = _matchOption(MalawiLocations.regions, p?.region);
    _district = p?.district.isNotEmpty == true ? p!.district : null;
    _isDeceased = p?.isDeceased ?? false;
    _biometricEnrolled = p?.biometricEnrolled ?? false;
  }

  /// Case-insensitively matches a stored value (e.g. "male", "OUTPATIENT")
  /// against the canonical option list so existing records still preselect
  /// correctly in the dropdown.
  String? _matchOption(List<String> options, String? value) {
    if (value == null || value.trim().isEmpty) return null;
    for (final option in options) {
      if (option.toLowerCase() == value.trim().toLowerCase()) return option;
    }
    return null;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _middleNameController.dispose();
    _nationalIdController.dispose();
    _passportNoController.dispose();
    _phoneController.dispose();
    _phoneAltController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _villageController.dispose();
    _traditionalAuthorityController.dispose();
    _countryController.dispose();
    _occupationController.dispose();
    _schoolWorkplaceController.dispose();
    _religionController.dispose();
    _imageUrlController.dispose();
    _referralSourceController.dispose();
    _referralSourceTypeController.dispose();
    _nokNameController.dispose();
    _nokPhoneController.dispose();
    _nokRelationshipController.dispose();
    _nokAddressController.dispose();
    _biometricRefController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _clearGeneralError() {
    if (_generalError != null) setState(() => _generalError = null);
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: AppStrings.t(ref, 'selectDateOfBirthHelp'),
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
      _clearGeneralError();
    }
  }

  Future<void> _handleSave() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_sex == null) {
      setState(() => _generalError = AppStrings.t(ref, 'pleaseSelectSex'));
      _tabController.animateTo(0); // Identification tab
      return;
    }
    if (_region == null) {
      setState(() => _generalError = AppStrings.t(ref, 'pleaseSelectRegion'));
      _tabController.animateTo(1); // Contact & location tab
      return;
    }
    if (_district == null) {
      setState(() => _generalError = AppStrings.t(ref, 'pleaseSelectDistrict'));
      _tabController.animateTo(1); // Contact & location tab
      return;
    }

    setState(() {
      _generalError = null;
      _isSaving = true;
    });

    final notifier = ref.read(patientProvider.notifier);
    final dobString = _dateOfBirth != null
        ? DateFormat('yyyy-MM-dd').format(_dateOfBirth!)
        : null;
    final deathDateString = _dateOfDeath != null
        ? DateFormat('yyyy-MM-dd').format(_dateOfDeath!)
        : null;

    // The patient returned by a successful create/update — popped back to
    // the caller so it can navigate straight to that patient's detail
    // screen instead of dropping back onto the patient list.
    PatientModel? savedPatient;
    if (_isNew) {
      try {
        final patient = await notifier.createPatient(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          middleName: _middleNameController.text.trim().isEmpty
              ? null
              : _middleNameController.text.trim(),
          dateOfBirth: dobString,
          ageYears: _ageController.text.trim().isEmpty
              ? null
              : int.tryParse(_ageController.text.trim()),
          sex: _sex,
          genderIdentity: _genderIdentity,
          nationalId: _nationalIdController.text.trim().isEmpty
              ? null
              : _nationalIdController.text.trim(),
          passportNo: _passportNoController.text.trim().isEmpty
              ? null
              : _passportNoController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          phoneAlt: _phoneAltController.text.trim().isEmpty
              ? null
              : _phoneAltController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
          imageUrl: _imageUrlController.text.trim().isEmpty
              ? null
              : _imageUrlController.text.trim(),
          village: _villageController.text.trim().isEmpty
              ? null
              : _villageController.text.trim(),
          traditionalAuthority: _traditionalAuthorityController.text.trim().isEmpty
              ? null
              : _traditionalAuthorityController.text.trim(),
          district: _district,
          region: _region,
          country: _countryController.text.trim().isEmpty
              ? null
              : _countryController.text.trim(),
          occupation: _occupationController.text.trim().isEmpty
              ? null
              : _occupationController.text.trim(),
          schoolWorkplace: _schoolWorkplaceController.text.trim().isEmpty
              ? null
              : _schoolWorkplaceController.text.trim(),
          religion: _religionController.text.trim().isEmpty
              ? null
              : _religionController.text.trim(),
          category: _category,
          referralSource: _referralSourceController.text.trim().isEmpty
              ? null
              : _referralSourceController.text.trim(),
          referralSourceType: _referralSourceTypeController.text.trim().isEmpty
              ? null
              : _referralSourceController.text.trim(),
          isDeceased: _isDeceased,
          dateOfDeath: deathDateString,
          biometricEnrolled: _biometricEnrolled,
          biometricRef: _biometricRefController.text.trim().isEmpty
              ? null
              : _biometricRefController.text.trim(),
          nokName: _nokNameController.text.trim().isEmpty
              ? null
              : _nokNameController.text.trim(),
          nokPhone: _nokPhoneController.text.trim().isEmpty
              ? null
              : _nokPhoneController.text.trim(),
          nokRelationship: _nokRelationshipController.text.trim().isEmpty
              ? null
              : _nokRelationshipController.text.trim(),
          nokAddress: _nokAddressController.text.trim().isEmpty
              ? null
              : _nokAddressController.text.trim(),
        );

        String? uploadedImageUrl;
        if (_selectedPhotoBytes != null && patient.patientId.isNotEmpty) {
          // patient.patientId is the local-only id createPatient just
          // generated — its create mutation is still sitting in the
          // outbox at this point, not yet visible to the server. The
          // photo endpoint is online-only, so uploading against that id
          // right now 404s ("Patient not found"). Push the create now
          // and resolve to whatever id the row lives under afterward.
          await ref.read(syncServiceProvider).pushEntityNow('patient');
          final resolvedId = await ref
              .read(patientRepositoryProvider)
              .resolveCurrentPatientId(patient.patientId);
          uploadedImageUrl = await _uploadPendingPhoto(resolvedId);
          if (resolvedId != patient.patientId) {
            savedPatient = patient.copyWith(patientId: resolvedId);
          }
        }
        savedPatient = uploadedImageUrl != null
            ? (savedPatient ?? patient).copyWith(imageUrl: uploadedImageUrl)
            : (savedPatient ?? patient);
      } catch (e) {
        setState(() => _generalError = e.toString());
        savedPatient = null;
      }
    } else {
      String? uploadedImageUrl;
      if (_selectedPhotoBytes != null && widget.patient?.patientId != null) {
        // Same reasoning as the create branch above: if this patient was
        // created offline and hasn't synced yet, its id is still
        // local-only and the online-only photo endpoint would 404.
        await ref.read(syncServiceProvider).pushEntityNow('patient');
        final resolvedId = await ref
            .read(patientRepositoryProvider)
            .resolveCurrentPatientId(widget.patient!.patientId);
        uploadedImageUrl = await _uploadPendingPhoto(resolvedId);
      }
      savedPatient = await notifier.updatePatient(
        widget.patient!.patientId,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        middleName: _middleNameController.text.trim().isEmpty
            ? null
            : _middleNameController.text.trim(),
        dateOfBirth: dobString,
        sex: _sex,
        genderIdentity: _genderIdentity,
        nationalId: _nationalIdController.text.trim().isEmpty
            ? null
            : _nationalIdController.text.trim(),
        passportNo: _passportNoController.text.trim().isEmpty
            ? null
            : _passportNoController.text.trim(),
        ageYears: _ageController.text.trim().isEmpty
            ? null
            : int.tryParse(_ageController.text.trim()),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        phoneAlt: _phoneAltController.text.trim().isEmpty
            ? null
            : _phoneAltController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        imageUrl: _imageUrlController.text.trim().isEmpty
            ? null
            : _imageUrlController.text.trim(),
        village: _villageController.text.trim().isEmpty
            ? null
            : _villageController.text.trim(),
        traditionalAuthority: _traditionalAuthorityController.text.trim().isEmpty
            ? null
            : _traditionalAuthorityController.text.trim(),
        district: _district,
        region: _region,
        country: _countryController.text.trim().isEmpty
            ? null
            : _countryController.text.trim(),
        occupation: _occupationController.text.trim().isEmpty
            ? null
            : _occupationController.text.trim(),
        schoolWorkplace: _schoolWorkplaceController.text.trim().isEmpty
            ? null
            : _schoolWorkplaceController.text.trim(),
        religion: _religionController.text.trim().isEmpty
            ? null
            : _religionController.text.trim(),
        category: _category,
        referralSource: _referralSourceController.text.trim().isEmpty
            ? null
            : _referralSourceController.text.trim(),
        referralSourceType: _referralSourceTypeController.text.trim().isEmpty
            ? null
            : _referralSourceController.text.trim(),
        isDeceased: _isDeceased,
        dateOfDeath: deathDateString,
        biometricEnrolled: _biometricEnrolled,
        biometricRef: _biometricRefController.text.trim().isEmpty
            ? null
            : _biometricRefController.text.trim(),
        nokName: _nokNameController.text.trim().isEmpty
            ? null
            : _nokNameController.text.trim(),
        nokPhone: _nokPhoneController.text.trim().isEmpty
            ? null
            : _nokPhoneController.text.trim(),
        nokRelationship: _nokRelationshipController.text.trim().isEmpty
            ? null
            : _nokRelationshipController.text.trim(),
        nokAddress: _nokAddressController.text.trim().isEmpty
            ? null
            : _nokAddressController.text.trim(),
      );
    }

    if (!mounted) return;

    if (savedPatient != null) {
      // Return the saved patient so the caller can go straight to their
      // detail screen, instead of just a bare `true`.
      Navigator.of(context).pop(savedPatient);
    } else {
      setState(() {
        _isSaving = false;
        _generalError = ref.read(patientProvider).error ??
            AppStrings.t(ref, 'unableToSavePatient');
      });
    }
  }

  Future<String?> _uploadPendingPhoto(String patientId) async {
    if (_selectedPhotoBytes == null) return null;

    setState(() => _isUploadingPhoto = true);
    try {
      final imageUrl = await ref.read(patientRepositoryProvider).uploadPatientPhoto(
            patientId,
            bytes: _selectedPhotoBytes!,
            fileName: _selectedPhotoName ?? 'photo.jpg',
          );
      if (!mounted) return null;
      setState(() {
        _imageUrlController.text = imageUrl;
        _selectedPhotoBytes = null;
        _selectedPhotoName = null;
      });
      return imageUrl;
    } finally {
      if (!mounted) return null;
      setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _pickPhoto() async {
    final typeGroup = XTypeGroup(
      label: AppStrings.t(ref, 'imagesFileType'),
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final XFile? picked = await openFile(acceptedTypeGroups: [typeGroup]);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    await _handlePickedPhoto(bytes, picked.name);
  }

  /// Capture a photo directly from the device/webcam camera.
  /// Patients are registered in person, so being able to snap a photo on the
  /// spot (phone camera on mobile, webcam capture on web via
  /// image_picker_for_web) is more practical than requiring a pre-saved
  /// file. Shares the same upload/state logic as the file-picker path via
  /// _handlePickedPhoto below.
  Future<void> _capturePhoto() async {
    if (kIsWeb) {
      // On web, use the device-picker dialog instead of image_picker's
      // default single-camera capture — this lets the admin explicitly
      // choose a phone acting as a virtual webcam (Iriun Webcam, EpocCam,
      // DroidCam, etc.) instead of whatever camera the browser defaults to.
      try {
        final bytes = await showWebCameraCaptureDialog(context);
        if (bytes == null) return;
        await _handlePickedPhoto(
          bytes,
          'patient_photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      } catch (error) {
        // Note: showWebCameraCaptureDialog already surfaces a specific,
        // actionable reason (permission blocked for this site, camera busy,
        // no device found, insecure origin, etc.) inside its own dialog UI.
        // Reaching this catch means something failed *outside* that dialog
        // (e.g. it couldn't even be shown), so we still avoid a silent
        // failure but keep the real error visible for diagnosis.
        if (!mounted) return;
        AppAlert.error(
          context,
          '${AppStrings.t(ref, 'couldNotOpenCameraDialog')}: $error',
          title: AppStrings.t(ref, 'cameraUnavailable'),
        );
      }
      return;
    }

    // Native mobile/desktop builds: image_picker talks to the device's
    // own camera directly.
    try {
      final XFile? captured = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (captured == null) return;
      final bytes = await captured.readAsBytes();
      await _handlePickedPhoto(bytes, captured.name);
    } catch (error) {
      if (!mounted) return;
      final message = error is PlatformException
          ? _describeCameraPlatformException(error)
          : '${AppStrings.t(ref, 'couldNotAccessCamera')}: $error';
      AppAlert.error(
        context,
        message,
        title: AppStrings.t(ref, 'cameraUnavailable'),
      );
    }
  }

  /// Turns image_picker's PlatformException codes into an actionable
  /// message instead of a generic "check permissions" string, since the
  /// fix differs by cause (app-level permission vs. OS-level toggle).
  String _describeCameraPlatformException(PlatformException error) {
    switch (error.code) {
      case 'camera_access_denied':
        return AppStrings.t(ref, 'cameraPermissionDeniedMsg');
      case 'camera_access_denied_without_prompt':
        return AppStrings.t(ref, 'cameraPermissionBlockedMsg');
      case 'camera_access_restricted':
        return AppStrings.t(ref, 'cameraAccessRestrictedMsg');
      case 'no_available_camera':
        return AppStrings.t(ref, 'noCameraFoundMsg');
      default:
        return '${AppStrings.t(ref, 'couldNotAccessCamera')} (${error.code}): '
            '${error.message ?? AppStrings.t(ref, 'unknownErrorLabel')}';
    }
  }

  /// Shared handling for a picked/captured photo: stage it for upload if
  /// the patient hasn't been saved yet, or upload immediately if editing
  /// an existing patient.
  Future<void> _handlePickedPhoto(Uint8List bytes, String fileName) async {
    if (_isNew) {
      setState(() {
        _selectedPhotoBytes = bytes;
        _selectedPhotoName = fileName;
        _imageUrlController.text = '';
      });
      AppAlert.info(context, AppStrings.t(ref, 'photoSelectedWillUpload'));
      return;
    }

    // Show the picked photo as a preview right away (instead of leaving the
    // old photo/blank box showing) while the upload is in flight.
    setState(() {
      _selectedPhotoBytes = bytes;
      _selectedPhotoName = fileName;
      _isUploadingPhoto = true;
    });
    try {
      final imageUrl = await ref.read(patientRepositoryProvider).uploadPatientPhoto(
            widget.patient!.patientId,
            bytes: bytes,
            fileName: fileName,
          );
      if (!mounted) return;
      setState(() {
        _selectedPhotoBytes = null;
        _selectedPhotoName = null;
        _imageUrlController.text = imageUrl;
      });
      AppAlert.success(context, AppStrings.t(ref, 'photoUploadedSuccessfully'));
    } catch (error) {
      if (!mounted) return;
      final message = error is Exception ? error.toString() : AppStrings.t(ref, 'unableToUploadPhoto');
      AppAlert.error(context, message, title: AppStrings.t(ref, 'uploadFailed'));
    } finally {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
    }
  }

  InputDecoration _decoration({String? hint, Widget? prefixIcon}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppTheme.inkFaint),
      prefixIcon: prefixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.error, width: 1.5),
      ),
      filled: true,
      fillColor: AppTheme.white,
      errorStyle: const TextStyle(fontSize: 11),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppTheme.error),
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    bool required = false,
    String? hint,
    TextInputType? keyboardType,
    Widget? prefixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          style: const TextStyle(fontSize: 13.5),
          decoration: _decoration(hint: hint, prefixIcon: prefixIcon),
          validator:
              validator ??
              (required
                  ? (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.t(ref, 'fieldRequired')
                      : null
                  : null),
          onChanged: (value) {
            _clearGeneralError();
            if (onChanged != null) onChanged(value);
          },
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    bool required = false,
    String? hint,
    String Function(String item)? itemLabelBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        _SearchableDropdown(
          value: value,
          items: items,
          hint: hint ?? AppStrings.t(ref, 'selectEllipsis'),
          itemLabelBuilder: itemLabelBuilder,
          searchHint: AppStrings.t(ref, 'searchEllipsis'),
          noResultsText: AppStrings.t(ref, 'noResultsFound'),
          onChanged: (v) {
            onChanged(v);
            _clearGeneralError();
          },
        ),
      ],
    );
  }

  Widget _checkboxField({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppTheme.ink,
        ),
      ),
      value: value,
      onChanged: (bool? newValue) {
        onChanged(newValue);
        _clearGeneralError();
      },
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _datePickerField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    String? hint,
  }) {
    final display = date != null ? DateFormat('dd MMM yyyy').format(date) : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(0),
          child: InputDecorator(
            decoration: _decoration(
              hint: hint ?? AppStrings.t(ref, 'selectDate'),
              prefixIcon: const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.inkFaint,
              ),
            ),
            child: Text(
              display.isEmpty ? (hint ?? AppStrings.t(ref, 'selectDate')) : display,
              style: TextStyle(
                fontSize: 13.5,
                color: display.isEmpty ? AppTheme.inkFaint : AppTheme.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _datePicker() {
    final display = _dateOfBirth != null
        ? DateFormat('dd MMM yyyy').format(_dateOfBirth!)
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(AppStrings.t(ref, 'fieldDateOfBirth')),
        InkWell(
          onTap: _pickDateOfBirth,
          borderRadius: BorderRadius.circular(0),
          child: InputDecorator(
            decoration: _decoration(
              hint: AppStrings.t(ref, 'selectDate'),
              prefixIcon: const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.inkFaint,
              ),
            ),
            child: Text(
              display.isEmpty ? AppStrings.t(ref, 'selectDate') : display,
              style: TextStyle(
                fontSize: 13.5,
                color: display.isEmpty ? AppTheme.inkFaint : AppTheme.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Lays children out two-to-a-row on wide screens, one-per-row on narrow
  /// screens.
  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children) ...[
                child,
                const SizedBox(height: 14),
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: 14),
                Expanded(
                  child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          rows.add(const SizedBox(height: 14));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        );
      },
    );
  }

  /// Visually separates the form into a titled card/panel — this is what
  /// replaces the previous single long scrolling column of fields.
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final title = _isNew
        ? AppStrings.t(ref, 'addNewPatient')
        : AppStrings.t(ref, 'editPatientTitle');
    final breadcrumb = _isNew
        ? '${AppStrings.t(ref, 'patientsBreadcrumb')} / ${AppStrings.t(ref, 'addNewPatient')}'
        : '${AppStrings.t(ref, 'patientsBreadcrumb')} / ${AppStrings.t(ref, 'editBreadcrumb')} — ${widget.patient!.fullName}';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToPatients'),
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  breadcrumb,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkMuted,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
            child: Text(AppStrings.t(ref, 'cancel')),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.white,
                    ),
                  )
                : Text(_isNew
                    ? AppStrings.t(ref, 'registerPatient')
                    : AppStrings.t(ref, 'saveChanges')),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.errorMuted,
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _generalError!,
              style: const TextStyle(
                color: AppTheme.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Pinned above the tabs (not just inside the Photo tab) so the upload is
  /// visible even if the user has switched to a different tab — e.g. while
  /// saving a new patient, the photo uploads right after the record is
  /// created, which used to happen with no visible feedback at all.
  Widget _buildPhotoUploadingBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryMuted,
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
          Text(
            AppStrings.t(ref, 'uploadingPhoto'),
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Wraps a tab's fields in a centered, max-width scroll view — same
  /// spacing the single long form used to have, just one section at a time.
  Widget _tabBody(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: child,
        ),
      ),
    );
  }

  Widget _buildIdentificationTab() {
    return _sectionCard(
      title: AppStrings.t(ref, 'tabIdentification'),
      icon: Icons.badge_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _grid([
            _field(
              label: AppStrings.t(ref, 'firstName'),
              controller: _firstNameController,
              required: true,
              hint: AppStrings.t(ref, 'egChimwemwe'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.validateName(v),
            ),
            _field(
              label: AppStrings.t(ref, 'lastName'),
              controller: _lastNameController,
              required: true,
              hint: AppStrings.t(ref, 'egBanda'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.validateName(v),
            ),
            _field(
              label: AppStrings.t(ref, 'middleName'),
              controller: _middleNameController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldNationalId'),
              controller: _nationalIdController,
              hint: AppStrings.t(ref, 'optional'),
            ),
            _field(
              label: AppStrings.t(ref, 'fieldPassportNo'),
              controller: _passportNoController,
              hint: AppStrings.t(ref, 'optional'),
            ),
            _dropdown(
              label: AppStrings.t(ref, 'fieldCategory'),
              value: _category,
              items: _categoryOptions,
              required: true,
              itemLabelBuilder: (item) =>
                  _translatedOption(ref, _categoryLabelKeys, item),
              onChanged: (v) => setState(() => _category = v),
            ),
          ]),
          const SizedBox(height: 14),
          _grid([
            _dropdown(
              label: AppStrings.t(ref, 'fieldSex'),
              value: _sex,
              items: _sexOptions,
              required: true,
              itemLabelBuilder: (item) =>
                  _translatedOption(ref, _sexLabelKeys, item),
              onChanged: (v) => setState(() => _sex = v),
            ),
            _field(
              label: AppStrings.t(ref, 'fieldAge'),
              controller: _ageController,
              hint: AppStrings.t(ref, 'optional'),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            _dropdown(
              label: AppStrings.t(ref, 'fieldGenderIdentity'),
              value: _genderIdentity,
              items: _genderIdentityOptions,
              required: false,
              hint: AppStrings.t(ref, 'optional'),
              itemLabelBuilder: (item) =>
                  _translatedOption(ref, _genderIdentityLabelKeys, item),
              onChanged: (v) =>
                  setState(() => _genderIdentity = v),
            ),
            _datePicker(),
          ]),
        ],
      ),
    );
  }

  Widget _buildContactTab() {
    final districtOptions = MalawiLocations.districtsFor(_region);
    return _sectionCard(
      title: AppStrings.t(ref, 'tabContactLocation'),
      icon: Icons.call_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _grid([
            _field(
              label: AppStrings.t(ref, 'fieldPhone'),
              controller: _phoneController,
              hint: '+265 …',
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(
                Icons.call_outlined,
                size: 16,
                color: AppTheme.inkFaint,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9+\s-]'),
                ),
              ],
              validator: Validators.validatePhoneNumber,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldSecondaryPhone'),
              controller: _phoneAltController,
              hint: '+265 …',
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(
                Icons.call_outlined,
                size: 16,
                color: AppTheme.inkFaint,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9+\s-]'),
                ),
              ],
              validator: Validators.validatePhoneNumber,
            ),
          ]),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'email'),
            controller: _emailController,
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(
              Icons.mail_outline,
              size: 16,
              color: AppTheme.inkFaint,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              return Validators.validateEmail(v);
            },
          ),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'fieldAddress'),
            controller: _addressController,
            hint: AppStrings.t(ref, 'streetVillageLandmark'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 14),
          _grid([
            _field(
              label: AppStrings.t(ref, 'fieldVillage'),
              controller: _villageController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldTraditionalAuthority'),
              controller: _traditionalAuthorityController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
          ]),
          const SizedBox(height: 14),
          _grid([
            _dropdown(
              label: AppStrings.t(ref, 'fieldRegion'),
              value: _region,
              items: MalawiLocations.regions,
              required: true,
              itemLabelBuilder: (item) =>
                  _translatedOption(ref, _regionLabelKeys, item),
              onChanged: (v) => setState(() {
                _region = v;
                // Reset district if it no longer belongs
                // to the newly selected region.
                if (_district != null &&
                    !MalawiLocations.districtsFor(
                      v,
                    ).contains(_district)) {
                  _district = null;
                }
              }),
            ),
            _dropdown(
              label: AppStrings.t(ref, 'fieldDistrict'),
              value: _district,
              items: districtOptions,
              required: true,
              hint: _region == null
                  ? AppStrings.t(ref, 'selectRegionFirst')
                  : AppStrings.t(ref, 'selectEllipsis'),
              onChanged: (v) => setState(() => _district = v),
            ),
          ]),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'fieldCountry'),
            controller: _countryController,
            hint: AppStrings.t(ref, 'optional'),
            textCapitalization: TextCapitalization.words,
          ),
        ],
      ),
    );
  }

  Widget _buildNextOfKinTab() {
    return _sectionCard(
      title: AppStrings.t(ref, 'tabNextOfKin'),
      icon: Icons.people_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _grid([
            _field(
              label: AppStrings.t(ref, 'fieldName'),
              controller: _nokNameController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldPhone'),
              controller: _nokPhoneController,
              hint: '+265 …',
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(
                Icons.call_outlined,
                size: 16,
                color: AppTheme.inkFaint,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9+\s-]'),
                ),
              ],
              validator: Validators.validatePhoneNumber,
            ),
          ]),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'fieldRelationship'),
            controller: _nokRelationshipController,
            hint: AppStrings.t(ref, 'optional'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'fieldAddress'),
            controller: _nokAddressController,
            hint: AppStrings.t(ref, 'optional'),
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundTab() {
    return _sectionCard(
      title: AppStrings.t(ref, 'tabBackground'),
      icon: Icons.work_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _grid([
            _field(
              label: AppStrings.t(ref, 'fieldOccupation'),
              controller: _occupationController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldSchoolWorkplace'),
              controller: _schoolWorkplaceController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
          ]),
          const SizedBox(height: 14),
          _field(
            label: AppStrings.t(ref, 'fieldReligion'),
            controller: _religionController,
            hint: AppStrings.t(ref, 'optional'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          _grid([
            _field(
              label: AppStrings.t(ref, 'fieldReferralSource'),
              controller: _referralSourceController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
            _field(
              label: AppStrings.t(ref, 'fieldReferralType'),
              controller: _referralSourceTypeController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.words,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildClinicalTab() {
    return _sectionCard(
      title: AppStrings.t(ref, 'clinicalRegistrationTitle'),
      icon: Icons.medical_information_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _checkboxField(
            label: AppStrings.t(ref, 'recordAsDeceased'),
            value: _isDeceased,
            onChanged: (v) =>
                setState(() => _isDeceased = v == true),
          ),
          if (_isDeceased) ...[
            const SizedBox(height: 10),
            _datePickerField(
              label: AppStrings.t(ref, 'fieldDateOfDeath'),
              date: _dateOfDeath,
              hint: AppStrings.t(ref, 'optional'),
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dateOfDeath ??
                      DateTime(now.year, now.month, now.day),
                  firstDate: DateTime(1900),
                  lastDate: now,
                  helpText: AppStrings.t(ref, 'selectDateOfDeathHelp'),
                );
                if (picked != null) {
                  setState(() => _dateOfDeath = picked);
                  _clearGeneralError();
                }
              },
            ),
          ],
          const SizedBox(height: 10),
          _checkboxField(
            label: AppStrings.t(ref, 'fieldBiometricEnrolled'),
            value: _biometricEnrolled,
            onChanged: (v) =>
                setState(() => _biometricEnrolled = v == true),
          ),
          if (_biometricEnrolled) ...[
            const SizedBox(height: 10),
            _field(
              label: AppStrings.t(ref, 'fieldBiometricRef'),
              controller: _biometricRefController,
              hint: AppStrings.t(ref, 'optional'),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoTab() {
    final hasPreview = _selectedPhotoBytes != null ||
        _imageUrlController.text.trim().isNotEmpty;
    return _sectionCard(
      title: AppStrings.t(ref, 'tabPhoto'),
      icon: Icons.photo_camera_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPreview || _isUploadingPhoto)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_selectedPhotoBytes != null)
                          Image.memory(
                            _selectedPhotoBytes!,
                            fit: BoxFit.cover,
                          )
                        else if (_imageUrlController.text.trim().isNotEmpty)
                          Image.network(
                            _imageUrlController.text.trim(),
                            fit: BoxFit.cover,
                            loadingBuilder:
                                (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: AppTheme.accentMuted,
                                child: const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    Container(
                              color: AppTheme.accentMuted,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  color: AppTheme.inkMuted,
                                  size: 30,
                                ),
                              ),
                            ),
                          )
                        else
                          Container(color: AppTheme.accentMuted),
                        // Dim overlay + spinner shown on top of whatever
                        // photo (old or newly picked) while the upload is
                        // actually in flight, so it's never silent.
                        if (_isUploadingPhoto)
                          Container(
                            color: Colors.black.withOpacity(0.45),
                            child: const Center(
                              child: SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppTheme.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_isUploadingPhoto)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.t(ref, 'uploadingPhoto'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                icon: _isUploadingPhoto
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.white,
                        ),
                      )
                    : const Icon(Icons.upload_file_rounded, size: 16),
                label: Text(_isUploadingPhoto ? AppStrings.t(ref, 'uploadingShort') : AppStrings.t(ref, 'choosePhoto')),
                onPressed: _isUploadingPhoto
                    ? null
                    : () async {
                        await _pickPhoto();
                      },
              ),
              // Capture directly from the device/webcam
              // camera — patients are registered in
              // person, so this avoids needing a
              // pre-saved file.
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                icon: _isUploadingPhoto
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_camera_rounded, size: 16),
                label: Text(_isUploadingPhoto ? AppStrings.t(ref, 'uploadingShort') : AppStrings.t(ref, 'takePhoto')),
                onPressed: _isUploadingPhoto
                    ? null
                    : () async {
                        await _capturePhoto();
                      },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _isUploadingPhoto
                ? AppStrings.t(ref, 'uploadingPleaseWait')
                : (_isNew
                    ? (_selectedPhotoBytes != null
                        ? AppStrings.t(ref, 'photoSelectedWillUpload')
                        : AppStrings.t(ref, 'selectOrCapturePhotoNow'))
                    : (_selectedPhotoBytes != null
                        ? AppStrings.t(ref, 'photoSelectedWillUpload')
                        : AppStrings.t(ref, 'chooseOrTakePhotoForPatient'))),
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'patients',
      child: Column(
        children: [
          _buildHeader(context),
          if (_generalError != null) _buildErrorBanner(),
          if (_isUploadingPhoto) _buildPhotoUploadingBanner(),
          Material(
            color: AppTheme.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.inkMuted,
              indicatorColor: AppTheme.primary,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: AppStrings.t(ref, 'tabIdentification')),
                Tab(text: AppStrings.t(ref, 'tabContactLocation')),
                Tab(text: AppStrings.t(ref, 'tabNextOfKin')),
                Tab(text: AppStrings.t(ref, 'tabBackground')),
                Tab(text: AppStrings.t(ref, 'tabClinical')),
                Tab(text: AppStrings.t(ref, 'tabPhoto')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Form(
              key: _formKey,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _tabBody(_buildIdentificationTab()),
                  _tabBody(_buildContactTab()),
                  _tabBody(_buildNextOfKinTab()),
                  _tabBody(_buildBackgroundTab()),
                  _tabBody(_buildClinicalTab()),
                  _tabBody(_buildPhotoTab()),
                ],
              ),
            ),
          ),
          _buildActionBar(),
        ],
      ),
    );
  }
}

class _SearchableDropdown extends StatefulWidget {
  final String? value;
  final List<String> items;
  final String hint;
  final ValueChanged<String?> onChanged;
  final String Function(String item)? itemLabelBuilder;
  final String searchHint;
  final String noResultsText;

  const _SearchableDropdown({
    required this.value,
    required this.items,
    required this.hint,
    required this.onChanged,
    this.itemLabelBuilder,
    required this.searchHint,
    required this.noResultsText,
  });

  @override
  State<_SearchableDropdown> createState() => _SearchableDropdownState();
}

class _SearchableDropdownState extends State<_SearchableDropdown> {
  late TextEditingController _searchController;
  late List<String> _filteredItems;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredItems = widget.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _showSearchDialog(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(0),
              color: AppTheme.canvas,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.value != null
                        ? (widget.itemLabelBuilder?.call(widget.value!) ??
                            displayPatientOptionLabel(widget.value!))
                        : widget.hint,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: widget.value != null
                          ? AppTheme.ink
                          : AppTheme.inkFaint,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppTheme.inkFaint,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSearchDialog(BuildContext context) {
    _searchController.clear();
    _filteredItems = widget.items;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 380),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    hintText: widget.searchHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(0),
                    ),
                    prefixIcon: const Icon(Icons.search, size: 16),
                  ),
                  style: const TextStyle(fontSize: 13),
                  onChanged: _filterItems,
                  autofocus: true,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _filteredItems.isEmpty
                      ? Center(
                          child: Text(
                            widget.noResultsText,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            return Material(
                              color: widget.value == item
                                  ? AppTheme.accentMuted
                                  : Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  widget.onChanged(item);
                                  Navigator.pop(context);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    widget.itemLabelBuilder?.call(item) ??
                                        displayPatientOptionLabel(item),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
