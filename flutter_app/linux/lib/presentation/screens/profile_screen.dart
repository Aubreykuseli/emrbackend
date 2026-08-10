import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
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
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _initialized = false;
  bool _isSavingProfile = false;
  bool _isUploadingPhoto = false;
  bool _isChangingPassword = false;
  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoName;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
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
      }
      _initialized = true;
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 80,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _selectedPhotoBytes = bytes;
      _selectedPhotoName = picked.name;
    });
    AppAlert.info(context, AppStrings.of(ref.read(languageProvider), 'photoSelectedSaveToUpload'));
  }

  Future<void> _saveProfile() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    if (!_profileFormKey.currentState!.validate()) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim();

    try {
      setState(() => _isSavingProfile = true);
      if (_selectedPhotoBytes != null) {
        setState(() => _isUploadingPhoto = true);
        final imageUrl = await ref.read(authProvider.notifier).uploadProfilePhoto(
              bytes: _selectedPhotoBytes!,
              fileName: _selectedPhotoName ?? '${user.id}.jpg',
            );
        if (imageUrl.isNotEmpty) {
          AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'profilePhotoUploadedSuccessfully'));
        }
        _selectedPhotoBytes = null;
        _selectedPhotoName = null;
      }

      await ref.read(authProvider.notifier).updateProfile(
            firstName: firstName,
            lastName: lastName,
            phone: phone,
          );

      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'profileUpdatedSuccessfully'));
    } catch (error) {
      AppAlert.error(
        context,
        '${AppStrings.of(ref.read(languageProvider), 'unableToSaveProfile')} ${error.toString()}',
        title: AppStrings.of(ref.read(languageProvider), 'saveFailed'),
      );
    } finally {
      setState(() {
        _isUploadingPhoto = false;
        _isSavingProfile = false;
      });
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
    final isDoctorRole = RolePermissions.isClinicalRole(user?.role) || user?.role == UserRoles.specialist || user?.role == UserRoles.surgeon || user?.role == UserRoles.anesthetist || user?.role == UserRoles.surgicalCoordinator;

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
                                Expanded(child: _buildProfileForm(user, isDoctorRole)),
                                const SizedBox(width: 18),
                                SizedBox(width: 320, child: _buildPasswordSection()),
                              ],
                            )
                          else ...[
                            _buildProfileForm(user, isDoctorRole),
                            const SizedBox(height: 18),
                            _buildPasswordSection(),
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
          CircleAvatar(
            radius: 46,
            backgroundColor: AppTheme.accentMuted,
            backgroundImage: _selectedPhotoBytes != null
                ? MemoryImage(_selectedPhotoBytes!) as ImageProvider
                : (user.imageUrl != null && user.imageUrl!.isNotEmpty ? NetworkImage(user.imageUrl!) : null),
            child: _selectedPhotoBytes == null && (user.imageUrl == null || user.imageUrl!.isEmpty)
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
          ElevatedButton(
            onPressed: _isUploadingPhoto ? null : _pickPhoto,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.white,
              elevation: 0,
              shadowColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
            child: Text(AppStrings.t(ref, 'changePhoto')),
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

  Widget _buildProfileForm(UserModel user, bool isDoctorRole) {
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
                if (user.specialization != null && user.specialization!.isNotEmpty) ...[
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
