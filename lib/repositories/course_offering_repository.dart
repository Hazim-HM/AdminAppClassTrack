import '../models/models.dart';
import '../services/course_offering_service.dart';
import 'base_repository.dart';

/// Repository layer for Course Offering feature
class CourseOfferingRepository extends BaseRepository {
  final CourseOfferingService _service = CourseOfferingService();

  Future<List<CourseOffering>> getOfferedCourses() async {
    try {
      return await _service.getOfferedCourses();
    } catch (e) {
      throw handleError('Load offered courses', e);
    }
  }

  Future<List<CourseOffering>> searchOfferedCourses(String query) async {
    try {
      if (query.trim().isEmpty) return await getOfferedCourses();
      return await _service.searchOfferedCourses(query);
    } catch (e) {
      throw handleError('Search offered courses', e);
    }
  }

  Future<List<CourseOffering>> getOfferedCoursesBySemester(
      String semester) async {
    try {
      return await _service.getOfferedCoursesBySemester(semester);
    } catch (e) {
      throw handleError('Filter courses by semester', e);
    }
  }

  Future<List<String>> getAvailableSemesters() async {
    try {
      return await _service.getAvailableSemesters();
    } catch (e) {
      throw handleError('Load semesters', e);
    }
  }

  // --- Workflow Methods ---

  Future<List<String>> openCoursesForLevel({
    required int level,
    required String major,
    required String academicYear,
    required String semester,
  }) async {
    try {
      return await _service.openCoursesForLevel(
          level: level, major: major, academicYear: academicYear, semester: semester);
    } catch (e) {
      throw handleError('Open courses for level', e);
    }
  }

  Future<List<LectureOffering>> getEmptyLectureOfferings(String semester, List<String> courseCodes) async {
    try {
      return await _service.getEmptyLectureOfferings(semester, courseCodes);
    } catch (e) {
      throw handleError('Load empty lecture offerings', e);
    }
  }

  Future<List<SectionOffering>> getEmptySectionOfferings(String semester, List<String> courseCodes) async {
    try {
      return await _service.getEmptySectionOfferings(semester, courseCodes);
    } catch (e) {
      throw handleError('Load empty section offerings', e);
    }
  }

  Future<void> updateLectureOffering(String id,
      {String? facultySnn, String? roomId, String? slotId}) async {
    try {
      await _service.updateLectureOffering(id,
          facultySnn: facultySnn, roomId: roomId, slotId: slotId);
    } catch (e) {
      throw handleError('Update lecture offering', e);
    }
  }

  Future<void> updateSectionOffering(String id,
      {String? taSnn, String? roomId, String? slotId}) async {
    try {
      await _service.updateSectionOffering(id,
          taSnn: taSnn, roomId: roomId, slotId: slotId);
    } catch (e) {
      throw handleError('Update section offering', e);
    }
  }

  Future<void> generateInstancesForSemester(
      String academicYear, String semester, String startDate) async {
    try {
      await _service.generateInstancesForSemester(academicYear, semester, startDate);
    } catch (e) {
      throw handleError('Generate instances', e);
    }
  }
}
