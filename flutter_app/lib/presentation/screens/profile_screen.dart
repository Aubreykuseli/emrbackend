import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _initialized = false;
  bool _isSavingProfile = false;
  bool _isUploadingPhoto = false;
  bool _isChangingPassword = false;
  Uint8List? _selectedPhotoBytes;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        _firstNameController.text = user.firstName;
        _lastNameController.text = user.lastName;
        _phoneController.text = user.phone ?? '';
        _specializationController.text = user.specialization ?? '';
      }
      _initialized = true;
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final user = ref.read(authProvider).user;
    if (user == null || _isUploadingPhoto) return;

    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 80,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();

    // Uploads immediately on selection — the small camera badge on the
    // avatar is now the entire "change photo" affordance (see
    // _buildProfileHeader), so there's no separate Save step for it
    // anymore; the avatar shows the new photo (and a brief spinner) the
    // moment it's picked, same as most apps' avatar-edit pattern.
    setState(() {
      _selectedPhotoBytes = bytes;
      _isUploadingPhoto = true;
    });
    try {
      await ref.read(authProvider.notifier).uploadProfilePhoto(
            bytes: bytes,
            fileName: picked.name,
          );
      if (!mounted) return;
      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'profilePhotoUploadedSuccessfully'));
    } catch (error) {
      if (!mounted) return;
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'unableToSaveProfile')} ${error.toString()}',
        title: AppStrings.of(ref.read(languageProvider), 'saveFailed'),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
          // Keep showing the just-picked bytes rather than flicking back
          // to the old network image while the fresh imageUrl propagates
          // through provider state — cheap and avoids a visible flash.
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    if (!_profileFormKey.currentState!.validate()) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim();
    final canEditSpecialization = RolePermissions.isClinicalRole(user.role);
    final specialization = canEditSpecialization ? _specializationController.text.trim() : null;

    try {
      setState(() => _isSavingProfile = true);
      await ref.read(authProvider.notifier).updateProfile(
            firstName: firstName,
            lastName: lastName,
            phone: phone,
            specialization: specialization,
          );
      if (!mounted) return;
      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'profileUpdatedSuccessfully'));
    } catch (error) {
      if (!mounted) return;
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'unableToSaveProfile')} ${error.toString()}',
        title: AppStrings.of(ref.read(languageProvider), 'saveFailed'),
      );
    } finally {
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    final oldPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    try {
      setState(() => _isChangingPassword = true);
      await ref.read(authProvider.notifier).changePassword(
            oldPassword: oldPassword,
            newPassword: newPassword,
            passwordConfirm: confirmPassword,
          );
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'passwordUpdatedSuccessfully'));
    } catch (error) {
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'unableToUpdatePassword')} ${error.toString()}',
        title: AppStrings.of(ref.read(languageProvider), 'passwordUpdateFailed'),
      );
    } finally {
      setState(() => _isChangingPassword = false);
    }
  }

  String? _validateName(String? value) {
    final lang = ref.read(languageProvider);
    if (value == null || value.trim().isEmpty) {
      return AppStrings.of(lang, 'fieldRequired');
    }
    if (value.trim().length < 2) {
      return AppStrings.of(lang, 'mustContainAtLeast2Chars');
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.trim();
    final regex = RegExp(r'^[+]?[(]?[0-9]{1,4}[)]?[-\s.()0-9]*$');
    if (!regex.hasMatch(cleaned)) {
      return AppStrings.of(ref.read(languageProvider), 'invalidPhoneNumber');
    }
    return null;
  }

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.of(ref.read(languageProvider), 'currentPasswordRequired');
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    final lang = ref.read(languageProvider);
    if (value == null || value.trim().isEmpty) {
      return AppStrings.of(lang, 'newPasswordRequired');
    }
    final trimmed = value.trim();
    if (trimmed.length < 8) {
      return AppStrings.of(lang, 'passwordMinLength8');
    }
    if (!RegExp(r'[A-Z]').hasMatch(trimmed)) {
      return AppStrings.of(lang, 'includeUppercaseLetter');
    }
    if (!RegExp(r'[0-9]').hasMatch(trimmed)) {
      return AppStrings.of(lang, 'includeNumber');
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(trimmed)) {
      return AppStrings.of(lang, 'includeSpecialCharacter');
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final lang = ref.read(languageProvider);
    if (value == null || value.trim().isEmpty) {
      return AppStrings.of(lang, 'pleaseConfirmNewPassword');
    }
    if (value != _newPasswordController.text.trim()) {
      return AppStrings.of(lang, 'passwordsDoNotMatch');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    // RolePermissions.isClinicalRole already covers clinician/nurse/
    // icuNurse/clinicalOfficer/specialist/surgeon/anesthetist/
    // surgicalCoordinator/medicalDirector — the extra manual role checks
    // that used to sit here were entirely redundant with it.
    final canEditSpecialization = RolePermissions.isClinicalRole(user?.role);

    return AuthenticatedShell(
      activeNav: 'profile',
      child: user == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildProfileHeader(user),
                          const SizedBox(height: 18),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildProfileForm(user, canEditSpecialization)),
                                const SizedBox(width: 18),
                                SizedBox(
                                  width: 320,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      _buildPasswordSection(),
                                      const SizedBox(height: 18),
                                      _buildMFASection(user),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            _buildProfileForm(user, canEditSpecialization),
                            const SizedBox(height: 18),
                            _buildPasswordSection(),
                            const SizedBox(height: 18),
                            _buildMFASection(user),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAvatarWithUploadBadge(user),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  runSpacing: 10,
                  spacing: 10,
                  children: [
                    _buildTag(AppStrings.t(ref, 'roleLabel'), UserRoles.label(user.role)),
                    _buildTag(AppStrings.t(ref, 'departmentLabel'), user.department ?? AppStrings.t(ref, 'unassignedShort')),
                    _buildTag(AppStrings.t(ref, 'staffIdLabel'), user.staffId ?? AppStrings.t(ref, 'notApplicableShort')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The avatar circle with a small camera badge overlaid on its
  /// bottom-right edge — this is the entire "change photo" affordance now,
  /// replacing the old separate "Change photo" button next to the avatar.
  /// Tapping the badge opens the picker and uploads immediately; a dimmed
  /// overlay + spinner shows on the avatar itself while that upload is in
  /// flight, so there's no separate loading state to look for elsewhere.
  Widget _buildAvatarWithUploadBadge(UserModel user) {
    const double radius = 46;
    final hasImage = _selectedPhotoBytes != null || (user.imageUrl != null && user.imageUrl!.isNotEmpty);

    return SizedBox(
      width: radius * 2 + 6,
      height: radius * 2 + 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppTheme.accentMuted,
            backgroundImage: _selectedPhotoBytes != null
                ? MemoryImage(_selectedPhotoBytes!) as ImageProvider
                : (hasImage ? NetworkImage(user.imageUrl!) : null),
            child: !hasImage
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      color: AppTheme.accent,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : null,
          ),
          if (_isUploadingPhoto)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.35),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.white),
                  ),
                ),
              ),
            ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Material(
              color: AppTheme.primary,
              shape: const CircleBorder(side: BorderSide(color: AppTheme.white, width: 2)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _isUploadingPhoto ? null : _pickAndUploadPhoto,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Tooltip(
                    message: AppStrings.t(ref, 'changePhoto'),
                    child: Icon(Icons.camera_alt_rounded, size: 16, color: AppTheme.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppTheme.accentMuted,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.accent),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, color: AppTheme.ink),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileForm(UserModel user, bool canEditSpecialization) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(ref, 'profileDetails'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(ref, 'updateContactDetailsHint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 16),
          Form(
            key: _profileFormKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameController,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'firstName')),
                        validator: _validateName,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lastNameController,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'lastName')),
                        validator: _validateName,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: user.email,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'email')),
                  enabled: false,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'phoneNumber')),
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _readOnlyField(AppStrings.t(ref, 'roleLabel'), UserRoles.label(user.role))),
                    const SizedBox(width: 12),
                    Expanded(child: _readOnlyField(AppStrings.t(ref, 'departmentLabel'), user.department ?? AppStrings.t(ref, 'notAssigned'))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _readOnlyField(AppStrings.t(ref, 'staffIdLabel'), user.staffId ?? AppStrings.t(ref, 'notAvailable'))),
                    const SizedBox(width: 12),
                    Expanded(child: _readOnlyField(AppStrings.t(ref, 'licenseLabel'), user.licenseNumber ?? AppStrings.t(ref, 'notAvailable'))),
                  ],
                ),
                // Specialization is the one credential-adjacent field that's
                // self-editable — but only for clinical roles (see
                // RolePermissions.isClinicalRole / the backend's
                // CLINICAL_SELF_EDIT_ROLES guard). Everyone else still just
                // sees it read-only if a value happens to be set already.
                if (canEditSpecialization) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _specializationController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'specializationLabel')),
                  ),
                ] else if (user.specialization != null && user.specialization!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _readOnlyField(AppStrings.t(ref, 'specializationLabel'), user.specialization!),
                ],
                const SizedBox(height: 16),
                Text(
                  AppStrings.t(ref, 'roleFieldsManagedByAdmin'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _isSavingProfile ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _isSavingProfile
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.white),
                        )
                      : Text(AppStrings.t(ref, 'saveProfile')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordSection() {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(ref, 'securityLabel'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(ref, 'changePasswordRegularlyHint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 16),
          Form(
            key: _passwordFormKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _currentPasswordController,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'currentPassword')),
                  obscureText: true,
                  validator: _validateCurrentPassword,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _newPasswordController,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'newPassword')),
                  obscureText: true,
                  validator: _validateNewPassword,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'confirmNewPassword')),
                  obscureText: true,
                  validator: _validateConfirmPassword,
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _isChangingPassword ? null : _changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _isChangingPassword
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.white),
                        )
                      : Text(AppStrings.t(ref, 'updatePasswordAction')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMFASection(UserModel user) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(ref, 'twoFactorAuthLabel'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(ref, 'twoFactorAuthHint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 16),
          if (!user.mfaEnabled) ...[
            Row(
              children: [
                const Icon(Icons.gpp_maybe_outlined, size: 18, color: AppTheme.inkMuted),
                const SizedBox(width: 8),
                Text(AppStrings.t(ref, 'twoFactorOffLabel'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () => AppRoutes.goToMFASetup(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: Text(AppStrings.t(ref, 'enableTwoFactorButton')),
            ),
          ] else ...[
            Row(
              children: [
                const Icon(Icons.verified_user_rounded, size: 18, color: AppTheme.success),
                const SizedBox(width: 8),
                Text(AppStrings.t(ref, 'twoFactorOnLabel'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.success)),
              ],
            ),
            const SizedBox(height: 10),
            Consumer(
              builder: (context, ref, _) {
                final statusAsync = ref.watch(mfaStatusProvider);
                return statusAsync.when(
                  data: (status) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      AppStrings
                          .t(ref, 'backupCodesRemainingLabel')
                          .replaceFirst('{n}', '${status.backupCodesRemaining}'),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: status.backupCodesRemaining <= 2 ? AppTheme.warning : AppTheme.inkMuted,
                        fontWeight: status.backupCodesRemaining <= 2 ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                  loading: () => const SizedBox(
                    height: 16,
                    width: 16,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _showDisableMFADialog,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.no_encryption_gmailerrorred_rounded, size: 18),
              label: Text(AppStrings.t(ref, 'disableTwoFactorButton')),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showDisableMFADialog() async {
    final passwordController = TextEditingController();
    bool submitting = false;
    String? error;

    final disabled = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(AppStrings.t(ref, 'disableTwoFactorTitle'))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t(ref, 'disableTwoFactorBody'),
                style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passwordController,
                autofocus: true,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'currentPassword'),
                  errorText: error,
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.of(dialogContext).pop(false),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (passwordController.text.isEmpty) {
                        setDialogState(() => error = AppStrings.t(ref, 'passwordRequiredError'));
                        return;
                      }
                      setDialogState(() {
                        submitting = true;
                        error = null;
                      });
                      try {
                        await ref.read(authProvider.notifier).disableMFA(password: passwordController.text);
                        if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
                      } on NetworkException catch (e) {
                        setDialogState(() {
                          submitting = false;
                          error = e.message;
                        });
                      } catch (e) {
                        setDialogState(() {
                          submitting = false;
                          error = AppStrings.t(ref, 'somethingWentWrong');
                        });
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white),
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                    )
                  : Text(AppStrings.t(ref, 'disableTwoFactorButton')),
            ),
          ],
        ),
      ),
    );
    passwordController.dispose();

    if (disabled == true && mounted) {
      ref.invalidate(mfaStatusProvider);
      AppAlert.success(context, AppStrings.t(ref, 'twoFactorDisabledSuccess'));
    }
  }

  Widget _readOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Text(value.isNotEmpty ? value : '—', style: const TextStyle(fontSize: 14, color: AppTheme.ink)),
        ),
      ],
    );
  }
}
