/// Utility class for generating university email addresses
class EmailGenerator {
  static const String emailDomain = '@cs.mti.edu.eg';

  /// Generates student email: firstname.numericid@cs.mti.edu.eg
  ///
  /// Example:
  /// ```dart
  /// generateStudentEmail('John Doe', 'CMP-100990-F2026')
  /// // returns 'john.100990@cs.mti.edu.eg'
  /// ```
  static String generateStudentEmail(String fullName, String studentId) {
    if (fullName.isEmpty) return '';

    // Get first name only
    final firstName = _getFirstName(fullName);

    // If no student ID provided, just use first name
    if (studentId.isEmpty) {
      return '$firstName$emailDomain';
    }

    // Extract only numeric part from ID (e.g., CMP-100990-F2026 -> 100990)
    String numericId = studentId;
    if (studentId.contains('-')) {
      // Split by '-' and get the numeric part (middle section)
      final parts = studentId.split('-');
      if (parts.length >= 2) {
        numericId = parts[1]; // Get the numeric part (100990)
      }
    }

    // Format: firstname.numericid@cs.mti.edu.eg
    return '$firstName.$numericId$emailDomain';
  }

  /// Generates faculty email: dr+firstname@cs.mti.edu.eg
  ///
  /// Example:
  /// ```dart
  /// generateFacultyEmail('John Doe')
  /// // returns 'drjohn@cs.mti.edu.eg'
  /// ```
  static String generateFacultyEmail(String fullName) {
    if (fullName.isEmpty) return '';

    final firstName = _getFirstName(fullName);

    // Format: dr+firstname@cs.mti.edu.eg
    return 'dr$firstName$emailDomain';
  }

  /// Generates TA email: firstname.secondname@cs.mti.edu.eg
  ///
  /// Example:
  /// ```dart
  /// generateTAEmail('John Doe Smith')
  /// // returns 'john.doe@cs.mti.edu.eg'
  /// ```
  static String generateTAEmail(String fullName) {
    if (fullName.isEmpty) return '';

    final names = fullName.trim().toLowerCase().split(RegExp(r'\s+'));

    if (names.length == 1) {
      // Only one name provided
      return '${names[0]}$emailDomain';
    }

    // Format: firstname.secondname@cs.mti.edu.eg
    final firstName = names[0];
    final secondName = names[1];

    return '$firstName.$secondName$emailDomain';
  }

  /// Helper method to extract and clean the first name
  static String _getFirstName(String fullName) {
    final name = fullName.trim().toLowerCase();
    final names = name.split(RegExp(r'\s+'));

    // List of titles to skip
    final titlesToSkip = [
      'prof.',
      'prof',
      'dr.',
      'dr',
      'mr.',
      'mr',
      'ms.',
      'ms',
      'mrs.',
      'mrs'
    ];

    // Find the first name that is not a title
    String firstName = '';
    for (var namePart in names) {
      final cleanedPart = namePart.replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (!titlesToSkip.contains(cleanedPart) && cleanedPart.isNotEmpty) {
        firstName = cleanedPart;
        break;
      }
    }

    // If no valid name found, use the first element
    if (firstName.isEmpty && names.isNotEmpty) {
      firstName = names[0].replaceAll(RegExp(r'[^a-z0-9]'), '');
    }

    return firstName;
  }

  /// Validates if an email is in the correct university format
  static bool isValidUniversityEmail(String email) {
    if (email.isEmpty) return false;
    return email.endsWith(emailDomain) && email.contains('@');
  }
}
