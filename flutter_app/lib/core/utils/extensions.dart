import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension StringExtensions on String {
  /// Check if string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is a valid phone number
  bool get isValidPhoneNumber {
    final phoneRegex = RegExp(r'^[+]?[(]?[0-9]{3}[)]?[-\s.]?[0-9]{3}[-\s.]?[0-9]{4,6}$');
    return phoneRegex.hasMatch(this);
  }

  /// Capitalize first letter
  String get capitalize => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Get initials from name (e.g., "John Doe" -> "JD")
  String get initials {
    final parts = split(' ');
    final result = parts.map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
    return result.length > 2 ? result.substring(0, 2) : result;
  }

  /// Mask email address (e.g., "j***@example.com")
  String get maskEmail {
    if (!isValidEmail) return this;
    final parts = split('@');
    final username = parts[0];
    final domain = parts[1];
    
    if (username.length <= 2) {
      return '${username[0]}***@$domain';
    }
    
    final masked = username[0] + 
                   List.filled(username.length - 2, '*').join() + 
                   username[username.length - 1];
    return '$masked@$domain';
  }

  /// Check if string contains only numbers
  bool get isNumeric => double.tryParse(this) != null;

  /// Remove all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Truncate string with ellipsis
  String truncate(int length) {
    if (this.length <= length) return this;
    return '${substring(0, length)}...';
  }

  /// Check if string is empty or whitespace
  bool get isEmptyOrWhitespace => trim().isEmpty;

  /// Convert to title case
  String toTitleCase() {
    return split(' ')
        .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}

extension DateTimeExtensions on DateTime {
  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }

  /// Get relative time string (e.g., "2 hours ago", "Tomorrow")
  String toRelativeString() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (isToday) {
      if (difference.inSeconds < 60) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
      return '${difference.inHours}h ago';
    }

    if (isYesterday) return 'Yesterday';
    if (isTomorrow) return 'Tomorrow';

    if (difference.inDays < 7) return '${difference.inDays} days ago';

    return toFormattedString('dd MMM yyyy');
  }

  /// Format date to string (e.g., "25 Dec 2024")
  String toFormattedString(String pattern) {
    return DateFormat(pattern).format(this);
  }

  /// Format date and time (e.g., "25 Dec 2024, 10:30 AM")
  String toFormattedDateTime() {
    return DateFormat('dd MMM yyyy, hh:mm a').format(this);
  }

  /// Format time only (e.g., "10:30 AM")
  String toFormattedTime() {
    return DateFormat('hh:mm a').format(this);
  }

  /// Check if date is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Check if date is in the future
  bool get isFuture => isAfter(DateTime.now());

  /// Get day name (e.g., "Monday")
  String get dayName {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  /// Get month name (e.g., "January")
  String get monthName {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  /// Add hours
  DateTime addHours(int hours) => add(Duration(hours: hours));

  /// Add days
  DateTime addDays(int days) => add(Duration(days: days));

  /// Subtract hours
  DateTime subtractHours(int hours) => subtract(Duration(hours: hours));

  /// Subtract days
  DateTime subtractDays(int days) => subtract(Duration(days: days));
}

extension BuildContextExtensions on BuildContext {
  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;

  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if device is in landscape mode
  bool get isLandscape => MediaQuery.of(this).orientation == Orientation.landscape;

  /// Check if device is in portrait mode
  bool get isPortrait => MediaQuery.of(this).orientation == Orientation.portrait;

  /// Check if screen is small (< 600 width)
  bool get isSmallScreen => screenWidth < 600;

  /// Check if screen is medium (600-900 width)
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 900;

  /// Check if screen is large (>= 900 width)
  bool get isLargeScreen => screenWidth >= 900;

  /// Get padding for responsive design
  EdgeInsets get responsivePadding {
    if (isSmallScreen) return const EdgeInsets.all(16);
    if (isMediumScreen) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }

  /// Get text scale factor (useful for responsive text)
  double get textScaleFactor => MediaQuery.of(this).textScaleFactor;

  /// Check if keyboard is visible
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;

  /// Get keyboard height
  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;

  /// Get device padding (for notch/safe area)
  EdgeInsets get devicePadding => MediaQuery.of(this).padding;

  /// Show snackbar
  void showSnackBar(String message, {Duration duration = const Duration(seconds: 4)}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
      ),
    );
  }

  /// Show error snackbar
  void showErrorSnackBar(String message, {Duration duration = const Duration(seconds: 4)}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: duration,
      ),
    );
  }

  /// Show success snackbar
  void showSuccessSnackBar(String message, {Duration duration = const Duration(seconds: 4)}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.greenAccent,
        duration: duration,
      ),
    );
  }

  /// Push named route
  Future<T?> pushNamed<T>(String routeName, {Object? arguments}) =>
      Navigator.of(this).pushNamed<T>(routeName, arguments: arguments);

  /// Push named route and remove all previous routes
  Future<T?> pushNamedAndRemoveUntil<T>(String routeName, {Object? arguments}) =>
      Navigator.of(this).pushNamedAndRemoveUntil<T>(
        routeName,
        (route) => false,
        arguments: arguments,
      );

  /// Pop current route
  void pop<T>([T? result]) => Navigator.of(this).pop(result);

  /// Get theme data
  ThemeData get theme => Theme.of(this);

  /// Get text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Get color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}
