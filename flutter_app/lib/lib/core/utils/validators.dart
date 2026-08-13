import 'package:mustteach_emr/config/app_config.dart';

class Validators {
  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validate password strength
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Password is required';
    }

    if (trimmed.length < AppConfig.minPasswordLength) {
      return 'Password must be at least ${AppConfig.minPasswordLength} characters';
    }

    if (!trimmed.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!trimmed.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!trimmed.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    // Use a double-quoted string to avoid raw string quote termination issues
    if (!trimmed.contains(RegExp("[!@#\$%^&*()_+\\-=\\[\\]{};:'\",.<>?/\\\\|`~]"))) {
      return 'Password must contain at least one special character (!@#\$%^&*)';
    }

    return null;
  }

  /// Validate password confirmation
  static String? validatePasswordConfirm(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (password == null || password.isEmpty) {
      return 'Please enter a password first';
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

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Name is required';
    }

    if (trimmed.length < AppConfig.minNameLength) {
      return 'Name must be at least ${AppConfig.minNameLength} characters';
    }

    if (trimmed.length > AppConfig.maxNameLength) {
      return 'Name must not exceed ${AppConfig.maxNameLength} characters';
    }

    if (!RegExp(r"^[a-zA-Z\s'\-]+$").hasMatch(trimmed)) {
      return 'Name can only contain letters, spaces, hyphens and apostrophes';
    }

    return null;
  }

  /// Validate phone number (Malawi format: +265XXXXXXXXX or 0XXXXXXXXX)
  static String? validatePhoneNumber(String? value) {
    if (value == null) return null; // Optional field
    
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null; // Optional field

    final phoneRegex = RegExp(r'^\+?[0-9]{9,15}$');

    if (!phoneRegex.hasMatch(trimmed.replaceAll(RegExp(r'[\s\-()]'), ''))) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  /// Validate ID number (national ID, staff ID)
  static String? validateIdNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'ID number is required';
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'ID number is required';
    }

    if (trimmed.length < 5) {
      return 'ID number must be at least 5 characters';
    }

    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null) return null;
    
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate URL format
  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAbsolutePath || !(uri.isAbsolute && (uri.scheme == 'http' || uri.scheme == 'https'))) {
      return 'Please enter a valid URL';
    }

    return null;
  }

  /// Validate minimum length
  static String? validateMinLength(String? value, int minLength) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'This field is required';
    }
    
    if (trimmed.length < minLength) {
      return 'Must be at least $minLength characters';
    }
    
    return null;
  }

  /// Validate maximum length
  static String? validateMaxLength(String? value, int maxLength) {
    if (value == null) return null;
    
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      return 'Must not exceed $maxLength characters';
    }
    return null;
  }

  /// Validate MFA code (6 digits)
  static String? validateMFACode(String? value) {
    if (value == null) return null;
    
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'MFA code is required';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(trimmed)) {
      return 'MFA code must be 6 digits';
    }
    return null;
  }

  /// Validate backup code
  static String? validateBackupCode(String? value) {
    if (value == null) return null;
    
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Backup code is required';
    }
    if (trimmed.length < 6) {
      return 'Backup code must be at least 6 characters';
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
