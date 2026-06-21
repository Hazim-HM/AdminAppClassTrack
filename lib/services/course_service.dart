import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Course-related API calls
/// Handles all Supabase interactions for Course entity
class CourseService {
  /// Fetch all courses
  Future<List<Course>> getAllCourses() async {
    final response = await supabase
        .from('course')
        .select()
        .order('coursecode', ascending: true);
    
    return (response as List)
        .map((json) => Course.fromJson(json))
        .toList();
  }

  /// Get course by code
  Future<Course?> getCourseByCode(String code) async {
    final response = await supabase
        .from('course')
        .select()
        .eq('coursecode', code)
        .single();
    
    return Course.fromJson(response);
  }

  /// Create new course
  Future<void> createCourse(Course course) async {
    await supabase.from('course').insert(course.toJson());
  }

  /// Update existing course
  Future<void> updateCourse(String code, Course course) async {
    await supabase
        .from('course')
        .update(course.toJson())
        .eq('coursecode', code);
  }

  /// Delete course
  Future<void> deleteCourse(String code) async {
    await supabase
        .from('course')
        .delete()
        .eq('coursecode', code);
  }

  /// Search courses by query
  Future<List<Course>> searchCourses(String query) async {
    final response = await supabase
        .from('course')
        .select()
        .or('coursecode.ilike.%$query%,coursename.ilike.%$query%')
        .order('coursecode', ascending: true);
    
    return (response as List)
        .map((json) => Course.fromJson(json))
        .toList();
  }

  /// Get total count of courses
  Future<int> getCourseCount() async {
    final response = await supabase
        .from('course')
        .select('coursecode')
        .count();
    return response.count;
  }
}
