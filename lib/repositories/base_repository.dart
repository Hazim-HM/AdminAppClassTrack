/// Base repository class with common error handling
/// Can be extended by specific repositories
abstract class BaseRepository {
  /// Handle repository exceptions with meaningful messages
  Exception handleError(String operation, dynamic error) {
    return Exception('$operation failed: ${error.toString()}');
  }

  /// Validate non-empty string
  void validateNotEmpty(String value, String fieldName) {
    if (value.trim().isEmpty) {
      throw Exception('$fieldName cannot be empty');
    }
  }

  /// Validate string length
  void validateLength(String value, String fieldName, int expectedLength) {
    if (value.length != expectedLength) {
      throw Exception('$fieldName must be $expectedLength characters');
    }
  }
}
