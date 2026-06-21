import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Course Offering data
/// Fetches opened/offered courses by joining:
/// courselevel + course + lecturecourseoffering + sectioncourseoffering
class CourseOfferingService {
  /// Fetch all offered courses with their level, major, semester info
  /// Joins courselevel → course tables
  /// Also counts lecture and section offerings per course+semester
  Future<List<CourseOffering>> getOfferedCourses() async {
    // Step 1: Get all course-level entries (these define what's open)
    final courseLevelResponse = await supabase
        .from('courselevel')
        .select('coursecode, academiclevel, major, semester')
        .order('semester', ascending: false);

    if ((courseLevelResponse as List).isEmpty) return [];

    // Step 2: Get all unique course codes
    final courseCodes = courseLevelResponse
        .map<String>((e) => e['coursecode'] as String)
        .toSet()
        .toList();

    // Step 3: Fetch course details for those codes
    final courseResponse = await supabase
        .from('course')
        .select('coursecode, coursename, credithours, haslab, depcode')
        .inFilter('coursecode', courseCodes);

    final courseMap = <String, Map<String, dynamic>>{};
    for (final c in (courseResponse as List)) {
      courseMap[c['coursecode'] as String] = c as Map<String, dynamic>;
    }

    // Step 4: Count lectures per (coursecode, semester)
    final lectureResponse = await supabase
        .from('lecturecourseoffering')
        .select('coursecode, semester');

    final lectureCountMap = <String, int>{};
    for (final l in (lectureResponse as List)) {
      final key = '${l['coursecode']}_${l['semester']}';
      lectureCountMap[key] = (lectureCountMap[key] ?? 0) + 1;
    }

    // Step 5: Count sections per (coursecode, semester)
    final sectionResponse = await supabase
        .from('sectioncourseoffering')
        .select('coursecode, semester');

    final sectionCountMap = <String, int>{};
    for (final s in (sectionResponse as List)) {
      final key = '${s['coursecode']}_${s['semester']}';
      sectionCountMap[key] = (sectionCountMap[key] ?? 0) + 1;
    }

    // Step 6: Build CourseOffering objects
    final offerings = <CourseOffering>[];
    for (final cl in courseLevelResponse) {
      final code = cl['coursecode'] as String;
      final semester = cl['semester'] as String? ?? '';
      final courseData = courseMap[code];
      if (courseData == null) continue;

      final key = '${code}_$semester';

      offerings.add(CourseOffering(
        courseCode: code,
        courseName: courseData['coursename'] ?? '',
        creditHours: courseData['credithours'] ?? 0,
        hasLab: courseData['haslab'] ?? 'NO',
        depCode: courseData['depcode'],
        academicLevel: cl['academiclevel'],
        major: cl['major'],
        semester: semester,
        lectureCount: lectureCountMap[key] ?? 0,
        sectionCount: sectionCountMap[key] ?? 0,
      ));
    }

    return offerings;
  }

  /// Search offered courses by name, code, semester, or major
  Future<List<CourseOffering>> searchOfferedCourses(String query) async {
    final all = await getOfferedCourses();
    final q = query.toLowerCase();
    return all.where((o) {
      return o.courseName.toLowerCase().contains(q) ||
          o.courseCode.toLowerCase().contains(q) ||
          (o.semester?.toLowerCase().contains(q) ?? false) ||
          (o.major?.toLowerCase().contains(q) ?? false) ||
          (o.depCode?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// Get offered courses filtered by semester
  Future<List<CourseOffering>> getOfferedCoursesBySemester(
      String semester) async {
    final all = await getOfferedCourses();
    return all.where((o) => o.semester == semester).toList();
  }

  /// Get distinct semesters from courselevel table
  Future<List<String>> getAvailableSemesters() async {
    final response = await supabase
        .from('courselevel')
        .select('semester')
        .order('semester', ascending: false);

    final semesters = (response as List)
        .map<String>((e) => e['semester'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    return semesters;
  }

  /// Workflow Step 1: Open courses for a specific level via RPC
  Future<List<String>> openCoursesForLevel({
    required int level,
    required String major,
    required String academicYear,
    required String semester,
  }) async {
    // Fetch only courses for the given level AND semester
    final response = await supabase
        .from('courselevel')
        .select('coursecode')
        .eq('academiclevel', level)
        .eq('semester', semester);
    
    final courses = (response as List).map((e) => e['coursecode'] as String).toSet().toList();

    for (String courseCode in courses) {
      try {
        await supabase.rpc('auto_open_course_for_level', params: {
          'p_course_code': courseCode,
          'p_level': level,
          'p_major': major,
          'p_academic_year': academicYear,
          'p_semester': semester,
        });
      } catch (e) {
        print('Error opening $courseCode: $e');
      }
    }

    return courses; // Return opened course codes for Step 2 filtering
  }

  /// Workflow Step 2: Get Empty Lecture Offerings
  Future<List<LectureOffering>> getEmptyLectureOfferings(String semester, List<String> courseCodes) async {
    if (courseCodes.isEmpty) return [];
    final response = await supabase
        .from('lecturecourseoffering')
        .select()
        .eq('semester', semester)
        .inFilter('coursecode', courseCodes)
        .or('facultysnn.is.null,roomid.is.null,slotid.is.null');

    return (response as List).map((e) => LectureOffering.fromJson(e)).toList();
  }

  /// Workflow Step 2: Get Empty Section Offerings
  Future<List<SectionOffering>> getEmptySectionOfferings(String semester, List<String> courseCodes) async {
    if (courseCodes.isEmpty) return [];
    final response = await supabase
        .from('sectioncourseoffering')
        .select('*, sectionta(tasnn)')
        .eq('semester', semester)
        .inFilter('coursecode', courseCodes);

    final emptyOfferings = (response as List).where((e) {
      final taList = e['sectionta'] as List?;
      final hasNoTa = taList == null || taList.isEmpty || taList.first['tasnn'] == null;
      return hasNoTa || e['roomid'] == null || e['slotid'] == null;
    }).map((e) {
      final taList = e['sectionta'] as List?;
      // Flatten the TA SSN into the map so SectionOffering.fromJson can read it
      e['facultysnn'] = (taList != null && taList.isNotEmpty) ? taList.first['tasnn'] : null;
      return SectionOffering.fromJson(e);
    }).toList();

    return emptyOfferings;
  }

  /// Workflow Step 2: Update Lecture Offering
  Future<void> updateLectureOffering(String id, {String? facultySnn, String? roomId, String? slotId}) async {
    await supabase
        .from('lecturecourseoffering')
        .update({
          if (facultySnn != null) 'facultysnn': facultySnn,
          if (roomId != null) 'roomid': roomId, 
          if (slotId != null) 'slotid': int.tryParse(slotId) ?? slotId,
        })
        .eq('lectureofferingid', id);
  }

  /// Workflow Step 2: Update Section Offering
  Future<void> updateSectionOffering(String id, {String? taSnn, String? roomId, String? slotId}) async {
    // 1. Update room and slot on sectioncourseoffering
    if (roomId != null || slotId != null) {
      await supabase
          .from('sectioncourseoffering')
          .update({
            if (roomId != null) 'roomid': roomId,
            if (slotId != null) 'slotid': int.tryParse(slotId) ?? slotId,
          })
          .eq('sectionofferingid', id);
    }

    // 2. Manage TA assignment via sectionta table
    if (taSnn != null) {
      final existing = await supabase.from('sectionta').select().eq('sectionofferingid', id);
      if ((existing as List).isNotEmpty) {
        await supabase.from('sectionta').update({'tasnn': taSnn}).eq('sectionofferingid', id);
      } else {
        await supabase.from('sectionta').insert({
          'sectiontaid': 'STA-$id', // Ensure unique PK
          'sectionofferingid': id,
          'tasnn': taSnn,
        });
      }
    }
  }

  /// Workflow Step 3: Generate Instances
  Future<void> generateInstancesForSemester(String academicYear, String semester, String startDate) async {
    // Find all distinct courses offered in this semester
    final response = await supabase
        .from('lecturecourseoffering')
        .select('coursecode')
        .eq('semester', semester)
        .eq('academicyear', academicYear);
    
    final courses = (response as List).map((e) => e['coursecode'] as String).toSet().toList();

    for (String courseCode in courses) {
      try {
        await supabase.rpc('generate_course_instances', params: {
          'p_course_code': courseCode,
          'p_year': academicYear,
          'p_semester': semester,
          'p_semester_start': startDate,
        });
      } catch (e) {
        print('Error generating instances for $courseCode: $e');
        throw Exception('Failed to generate instances for $courseCode. Error: $e \n(Did you forget to change generate_course_instances to FUNCTION in Supabase SQL?)');
      }
    }
  }
}
