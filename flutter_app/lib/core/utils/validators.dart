import 'package:mustteach_emr/config/app_config.dart';

class Validators {
  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validate password strength
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < AppConfig.minPasswordLength) {
      return 'Password must be at least ${AppConfig.minPasswordLength} characters';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    // Use a double-quoted string to avoid raw string quote termination issues
    if (!value.contains(RegExp("[!@#\$%^&*()_+\\-=\\[\\]{};:'\",.<>?/\\\\|`~]"))) {
      return 'Password must contain at least one special character (!@#\$%^&*)';
    }

    return null;
  }

  /// Validate password confirmation
  static String? validatePasswordConfirm(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Validate full name
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < AppConfig.minNameLength) {
      return 'Name must be at least ${AppConfig.minNameLength} characters';
    }

    if (value.length > AppConfig.maxNameLength) {
      return 'Name must not exceed ${AppConfig.maxNameLength} characters';
    }

    if (!RegExp(r"^[a-zA-Z\s'\-]+$").hasMatch(value)) {
      return 'Name can only contain letters, spaces, hyphens and apostrophes';
    }

    return null;
  }

  /// Validate phone number (Malawi format: +265XXXXXXXXX or 0XXXXXXXXX)
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    final phoneRegex = RegExp(r'^\+?[0-9]{9,15}$');

    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s\-()]'), ''))) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  /// Validate ID number (national ID, staff ID)
  static String? validateIdNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'ID number is required';
    }

    if (value.length < 5) {
      return 'ID number must be at least 5 characters';
    }

    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate minimum length
  static String? validateMinLength(String? value, int minLength) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.length < minLength) {
      return 'Must be at least $minLength characters';
    }
    return null;
  }

  /// Validate maximum length
  static String? validateMaxLength(String? value, int maxLength) {
    if (value != null && value.length > maxLength) {
      return 'Must not exceed $maxLength characters';
    }
    return null;
  }

  /// Validate MFA code (6 digits)
  static String? validateMFACode(String? value) {
    if (value == null || value.isEmpty) {
      return 'MFA code is required';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'MFA code must be 6 digits';
    }
    return null;
  }

  /// Check password strength and return score (0-6)
  static int getPasswordStrength(String password) {
    int score = 0;
    if (password.length >= AppConfig.minPasswordLength) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp("[!@#\$%^&*()_+\\-=\\[\\]{};:'\",.<>?/\\\\|`~]").hasMatch(password)) score++;
    return score;
  }

  /// Get password strength label
  static String getPasswordStrengthLabel(String password) {
    final score = getPasswordStrength(password);
    if (score < 2) return 'Weak';
    if (score < 4) return 'Fair';
    if (score < 6) return 'Good';
    return 'Strong';
  }

  /// Get password strength color as hex string
  static String getPasswordStrengthColor(String password) {
    final score = getPasswordStrength(password);
    if (score < 2) return '#FF6B6B';
    if (score < 4) return '#FFA500';
    if (score < 6) return '#4CAF50';
    return '#2196F3';
  }
}
