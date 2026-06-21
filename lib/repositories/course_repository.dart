import '../models/models.dart';
import '../services/course_service.dart';
import 'base_repository.dart';

/// Repository layer for Course entity
class CourseRepository extends BaseRepository {
  final CourseService _service = CourseService();

  Future<List<Course>> getCourses() async {
    try {
      return await _service.getAllCourses();
    } catch (e) {
      throw handleError('Load courses', e);
    }
  }

  Future<void> createCourse(Course course) async {
    try {
      validateNotEmpty(course.courseCode, 'Course code');
      validateNotEmpty(course.courseName, 'Course name');
      
      await _service.createCourse(course);
    } catch (e) {
      throw handleError('Create course', e);
    }
  }

  Future<void> updateCourse(String code, Course course) async {
    try {
      validateNotEmpty(course.courseName, 'Course name');
      await _service.updateCourse(code, course);
    } catch (e) {
      throw handleError('Update course', e);
    }
  }

  Future<void> deleteCourse(String code) async {
    try {
      await _service.deleteCourse(code);
    } catch (e) {
      throw handleError('Delete course', e);
    }
  }

  Future<List<Course>> searchCourses(String query) async {
    try {
      if (query.trim().isEmpty) return await getCourses();
      return await _service.searchCourses(query);
    } catch (e) {
      throw handleError('Search courses', e);
    }
  }

  Future<int> getCourseCount() async {
    try {
      return await _service.getCourseCount();
    } catch (e) {
      throw handleError('Get course count', e);
    }
  }
}
