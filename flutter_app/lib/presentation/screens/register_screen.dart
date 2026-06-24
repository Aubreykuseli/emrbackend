import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/loading_overlay.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  String? _selectedRole;
  String? _selectedDepartment;
  bool _obscurePassword = true;
  bool _obscurePasswordConfirm = true;
  String? _generalError;

  final List<String> _roles = [
    'Clinician',
    'Nurse',
    'Pharmacist',
    'Receptionist',
    'Admin',
    'Lab Technician',
    'Radiologist',
    'Therapist',
  ];

  final List<String> _departments = [
    'General Medicine',
    'Surgery',
    'Pediatrics',
    'Obstetrics',
    'Emergency',
    'ICU',
    'Pharmacy',
    'Laboratory',
    'Radiology',
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  void _clearGeneralError() {
    if (_generalError != null) {
      setState(() => _generalError = null);
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRole == null) {
      setState(() => _generalError = 'Please select a role');
      return;
    }

    _clearGeneralError();

    try {
      await ref.read(authProvider.notifier).register(
            email: _emailController.text.trim(),
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            password: _passwordController.text,
            passwordConfirm: _passwordConfirmController.text,
            role: _selectedRole!,
            phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
            department: _selectedDepartment,
          );

      if (!mounted) return;

      context.showSuccessSnackBar('Registration successful! Please sign in.');
      AppRoutes.goToLogin(context);
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = context.isSmallScreen;
    final isMobilePortrait = context.isPortrait && isSmallScreen;

    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Create Account'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: LoadingOverlay(
        isLoading: authState.isLoading,
        message: 'Creating your account...',
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobilePortrait ? 20 : 40,
                vertical: isMobilePortrait ? 24 : 32,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // General Error Message
                    if (_generalError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF5F5),
                          border: Border.all(
                            color: AppTheme.error.withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppTheme.error,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _generalError!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.error,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isMobilePortrait ? 20 : 24),
                    ],

                    // First Name
                    CustomTextField(
                      label: 'First Name',
                      hint: 'Enter your first name',
                      controller: _firstNameController,
                      validator: (value) => Validators.validateName(value),
                      onChanged: (_) => _clearGeneralError(),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Last Name
                    CustomTextField(
                      label: 'Last Name',
                      hint: 'Enter your last name',
                      controller: _lastNameController,
                      validator: (value) => Validators.validateName(value),
                      onChanged: (_) => _clearGeneralError(),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Email
                    CustomTextField(
                      label: 'Email Address',
                      hint: 'Enter your email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                      onChanged: (_) => _clearGeneralError(),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Phone (Optional)
                    CustomTextField(
                      label: 'Phone Number (Optional)',
                      hint: 'Enter your phone number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return null;
                        return Validators.validatePhoneNumber(value);
                      },
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Role Dropdown
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Role *',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppTheme.darkGray,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedRole,
                          decoration: InputDecoration(
                            hintText: 'Select your role',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E2E8),
                                width: 0.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E2E8),
                                width: 0.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryBlue,
                                width: 1.5,
                              ),
                            ),
                            filled: true,
                            fillColor: AppTheme.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          items: _roles
                              .map((role) => DropdownMenuItem(
                                    value: role,
                                    child: Text(role),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedRole = value);
                            _clearGeneralError();
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a role';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Department Dropdown (Optional)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Department (Optional)',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppTheme.darkGray,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedDepartment,
                          decoration: InputDecoration(
                            hintText: 'Select your department',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E2E8),
                                width: 0.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E2E8),
                                width: 0.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryBlue,
                                width: 1.5,
                              ),
                            ),
                            filled: true,
                            fillColor: AppTheme.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          items: _departments
                              .map((dept) => DropdownMenuItem(
                                    value: dept,
                                    child: Text(dept),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedDepartment = value);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Password
                    CustomTextField(
                      label: 'Password',
                      hint: 'Create a strong password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: Validators.validatePassword,
                      onChanged: (_) => _clearGeneralError(),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Color(0xFFC0C0CC),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'At least 8 characters, uppercase, lowercase, number, and special character',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Color(0xFFC0C0CC),
                          ),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Confirm Password
                    CustomTextField(
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      controller: _passwordConfirmController,
                      obscureText: _obscurePasswordConfirm,
                      validator: (value) => Validators.validatePasswordConfirm(
                        value,
                        _passwordController.text,
                      ),
                      onChanged: (_) => _clearGeneralError(),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setState(
                            () => _obscurePasswordConfirm = !_obscurePasswordConfirm,
                          );
                        },
                        child: Icon(
                          _obscurePasswordConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Color(0xFFC0C0CC),
                          size: 20,
                        ),
                      ),
                    ),
                    SizedBox(height: isMobilePortrait ? 24 : 32),

                    // Register Button
                    CustomButton(
                      label: 'Create Account',
                      onPressed: _handleRegister,
                      isLoading: authState.isLoading,
                      isEnabled: !authState.isLoading,
                    ),

                    SizedBox(height: isMobilePortrait ? 20 : 28),

                    // Login Link
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Color(0xFF666666),
                                ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Text(
                              'Sign In',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.primaryBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: isMobilePortrait ? 24 : 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
