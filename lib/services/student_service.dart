import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Student-related API calls
/// Handles all Supabase interactions for Student entity
class StudentService {
  /// Fetch all students
  Future<List<Student>> getAllStudents() async {
    final response = await supabase
        .from('student')
        .select()
        .order('studentid', ascending: false);
    
    return (response as List)
        .map((json) => Student.fromJson(json))
        .toList();
  }

  /// Get student by ID
  Future<Student?> getStudentById(String studentId) async {
    final response = await supabase
        .from('student')
        .select()
        .eq('studentid', studentId)
        .single();
    
    return Student.fromJson(response);
  }

  /// Create new student
  Future<void> createStudent(Student student) async {
    await supabase.from('student').insert(student.toJson());
  }

  /// Update existing student
  Future<void> updateStudent(String studentId, Student student) async {
    await supabase
        .from('student')
        .update(student.toJson())
        .eq('studentid', studentId);
  }

  /// Delete student
  Future<void> deleteStudent(String studentId) async {
    await supabase
        .from('student')
        .delete()
        .eq('studentid', studentId);
  }

  /// Search students by query
  Future<List<Student>> searchStudents(String query) async {
    final response = await supabase
        .from('student')
        .select()
        .or('fullname.ilike.%$query%,email.ilike.%$query%,studentid.ilike.%$query%')
        .order('studentid', ascending: false);
    
    return (response as List)
        .map((json) => Student.fromJson(json))
        .toList();
  }

  /// Get total count of students
  Future<int> getStudentCount() async {
    final response = await supabase
        .from('student')
        .select('studentid')
        .count();
    return response.count;
  }

  /// Get students count by academic level
  Future<Map<int, int>> getStudentCountByLevel() async {
    final response = await supabase
        .from('student')
        .select('academiclevel')
        .not('academiclevel', 'is', null);

    Map<int, int> levelCounts = {1: 0, 2: 0, 3: 0, 4: 0};
    for (var student in response) {
      int level = student['academiclevel'] ?? 0;
      if (level >= 1 && level <= 4) {
        levelCounts[level] = (levelCounts[level] ?? 0) + 1;
      }
    }
    return levelCounts;
  }

  /// Get students count by major
  Future<Map<String, int>> getStudentCountByMajor() async {
    final response = await supabase
        .from('student')
        .select('major')
        .not('major', 'is', null);

    Map<String, int> majorCounts = {};
    for (var student in response) {
      String major = student['major'] ?? 'Unknown';
      majorCounts[major] = (majorCounts[major] ?? 0) + 1;
    }
    return majorCounts;
  }
}
