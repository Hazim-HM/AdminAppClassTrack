import '../models/models.dart';
import '../services/student_service.dart';

/// Repository layer for Student entity
/// Provides abstraction over the service layer
/// Can add caching, error handling, and business logic here
class StudentRepository {
  final StudentService _service = StudentService();

  /// Get all students with error handling
  Future<List<Student>> getStudents() async {
    try {
      return await _service.getAllStudents();
    } catch (e) {
      throw Exception('Failed to load students: ${e.toString()}');
    }
  }

  /// Get student by ID
  Future<Student?> getStudentById(String studentId) async {
    try {
      return await _service.getStudentById(studentId);
    } catch (e) {
      throw Exception('Failed to load student: ${e.toString()}');
    }
  }

  /// Create new student with validation
  Future<void> createStudent(Student student) async {
    try {
      // Business logic: Validate student data
      if (student.fullName.trim().isEmpty) {
        throw Exception('Student name cannot be empty');
      }
      if (student.email.trim().isEmpty) {
        throw Exception('Student email cannot be empty');
      }
      
      await _service.createStudent(student);
    } catch (e) {
      throw Exception('Failed to create student: ${e.toString()}');
    }
  }

  /// Update student with validation
  Future<void> updateStudent(String studentId, Student student) async {
    try {
      // Business logic: Validate student data
      if (student.fullName.trim().isEmpty) {
        throw Exception('Student name cannot be empty');
      }
      
      await _service.updateStudent(studentId, student);
    } catch (e) {
      throw Exception('Failed to update student: ${e.toString()}');
    }
  }

  /// Delete student
  Future<void> deleteStudent(String studentId) async {
    try {
      await _service.deleteStudent(studentId);
    } catch (e) {
      throw Exception('Failed to delete student: ${e.toString()}');
    }
  }

  /// Search students
  Future<List<Student>> searchStudents(String query) async {
    try {
      if (query.trim().isEmpty) {
        return await getStudents();
      }
      return await _service.searchStudents(query);
    } catch (e) {
      throw Exception('Failed to search students: ${e.toString()}');
    }
  }

  /// Get student count
  Future<int> getStudentCount() async {
    try {
      return await _service.getStudentCount();
    } catch (e) {
      throw Exception('Failed to get student count: ${e.toString()}');
    }
  }

  /// Get students by academic level
  Future<Map<int, int>> getStudentsByLevel() async {
    try {
      return await _service.getStudentCountByLevel();
    } catch (e) {
      throw Exception('Failed to get students by level: ${e.toString()}');
    }
  }

  /// Get students by major
  Future<Map<String, int>> getStudentsByMajor() async {
    try {
      return await _service.getStudentCountByMajor();
    } catch (e) {
      throw Exception('Failed to get students by major: ${e.toString()}');
    }
  }
}
