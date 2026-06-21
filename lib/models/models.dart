import 'package:equatable/equatable.dart';

// class OpenCourse extends Equatable {
//   final String? courseCodeID;
//   final String level;
//   final String major;
//   final int? academicYear;
//   final String? semester;

//   const OpenCourse({
//     this.courseCodeID,
//     required this.level,
//     required this.major,
//     this.academicYear,
//     this.semester,
//   });
// }
class Student extends Equatable {
  final String? studentid;
  final String fullName;
  final String email;
  final String? major;
  final int? academiclevel;
  final String? entryyYear;

  const Student({
    this.studentid,
    required this.fullName,
    required this.email,
    this.entryyYear,
    this.major,
    this.academiclevel,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      studentid: json['studentid'] ?? '',
      fullName: json['fullname'] ?? '',
      email: json['email'] ?? '',
      major: json['major'],
      entryyYear: json['entryyear'] != null ? '${json['entryyear']}' : null,
      academiclevel: json['academiclevel'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentid': studentid,
      'fullname': fullName,
      'email': email,
      'major': major,
      'entryyear': entryyYear,
      'academiclevel': academiclevel,
    };
  }

  @override
  List<Object?> get props => [
        studentid,
        fullName,
        email,
        major,
        entryyYear,
        academiclevel,
      ];
}

class Faculty extends Equatable {
  final String? facultysnn;
  final String fullName;
  final String? email;
  final String? depCode;

  const Faculty({
    this.facultysnn,
    required this.fullName,
    this.email,
    this.depCode,
  });

  factory Faculty.fromJson(Map<String, dynamic> json) {
    return Faculty(
      facultysnn: json['facultysnn'] ?? '',
      fullName: json['fullname'] ?? '',
      email: json['email'] ?? '',
      depCode: json['depcode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'facultysnn': facultysnn,
      'fullname': fullName,
      'email': email,
      'depcode': depCode,
    };
  }

  @override
  List<Object?> get props => [
        facultysnn,
        fullName,
        email,
        depCode,
      ];
}

class TA extends Equatable {
  final String tasnn;
  final String fullName;
  final String email;
  final String? depCode;

  const TA({
    required this.tasnn,
    required this.fullName,
    required this.email,
    this.depCode,
  });

  factory TA.fromJson(Map<String, dynamic> json) {
    return TA(
      tasnn: json['tasnn'] ?? '',
      fullName: json['fullname'] ?? '',
      email: json['email'] ?? '',
      depCode: json['depcode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tasnn': tasnn,
      'fullname': fullName,
      'email': email,
      'depcode': depCode,
    };
  }

  @override
  List<Object?> get props => [
        tasnn,
        fullName,
        email,
        depCode,
      ];
}

class Course extends Equatable {
  final String courseCode;
  final String courseName;
  final int creditHours;
  final String hasLab;
  final String? depCode;

  const Course({
    required this.courseCode,
    required this.courseName,
    required this.creditHours,
    required this.hasLab,
    this.depCode,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      courseCode: json['coursecode'] ?? '',
      courseName: json['coursename'] ?? '',
      creditHours: json['credithours'] ?? 0,
      hasLab: json['haslab'] ?? 'NO',
      depCode: json['depcode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coursecode': courseCode,
      'coursename': courseName,
      'credithours': creditHours,
      'haslab': hasLab,
      'depcode': depCode,
    };
  }

  @override
  List<Object?> get props => [
        courseCode,
        courseName,
        creditHours,
        hasLab,
        depCode,
      ];
}

class Department extends Equatable {
  final String depCode;
  final String title;
  final String? headOfDepartment;

  const Department({
    required this.depCode,
    required this.title,
    this.headOfDepartment,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      depCode: json['depcode'] ?? '',
      title: json['title'] ?? '',
      headOfDepartment: json['headofdepartment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'depcode': depCode,
      'title': title,
      'headofdepartment': headOfDepartment,
    };
  }

  @override
  List<Object?> get props => [depCode, title, headOfDepartment];
}

/// Represents an open/offered course in a semester
/// Joins data from: courselevel, course, lecturecourseoffering, sectioncourseoffering, sectionta
class CourseOffering extends Equatable {
  final String courseCode;
  final String courseName;
  final int creditHours;
  final String hasLab;
  final String? depCode;

  // From courselevel
  final int? academicLevel;
  final String? major;
  final String? semester;

  // Lecture offerings count
  final int lectureCount;

  // Section offerings count
  final int sectionCount;

  const CourseOffering({
    required this.courseCode,
    required this.courseName,
    required this.creditHours,
    required this.hasLab,
    this.depCode,
    this.academicLevel,
    this.major,
    this.semester,
    this.lectureCount = 0,
    this.sectionCount = 0,
  });

  factory CourseOffering.fromJson(Map<String, dynamic> json) {
    return CourseOffering(
      courseCode: json['coursecode'] ?? '',
      courseName: json['coursename'] ?? '',
      creditHours: json['credithours'] ?? 0,
      hasLab: json['haslab'] ?? 'NO',
      depCode: json['depcode'],
      academicLevel: json['academiclevel'],
      major: json['major'],
      semester: json['semester'],
      lectureCount: json['lecture_count'] ?? 0,
      sectionCount: json['section_count'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        courseCode,
        courseName,
        creditHours,
        hasLab,
        depCode,
        academicLevel,
        major,
        semester,
        lectureCount,
        sectionCount,
      ];
}

/// Represents a single lecture offering for a course
class LectureOffering extends Equatable {
  final String lectureOfferingId;
  final String courseCode;
  final String semester;
  final String? facultySnn;
  final String? roomId;
  final String? slotId;

  const LectureOffering({
    required this.lectureOfferingId,
    required this.courseCode,
    required this.semester,
    this.facultySnn,
    this.roomId,
    this.slotId,
  });

  factory LectureOffering.fromJson(Map<String, dynamic> json) {
    return LectureOffering(
      lectureOfferingId: json['lectureofferingid']?.toString() ?? '',
      courseCode: json['coursecode'] ?? '',
      semester: json['semester'] ?? '',
      facultySnn: json['facultysnn'],
      roomId: json['roomid']?.toString(),
      slotId: json['slotid']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        lectureOfferingId,
        courseCode,
        semester,
        facultySnn,
        roomId,
        slotId,
      ];

  LectureOffering copyWith({
    String? facultySnn,
    String? roomId,
    String? slotId,
  }) {
    return LectureOffering(
      lectureOfferingId: lectureOfferingId,
      courseCode: courseCode,
      semester: semester,
      facultySnn: facultySnn ?? this.facultySnn,
      roomId: roomId ?? this.roomId,
      slotId: slotId ?? this.slotId,
    );
  }
}

/// Represents a single section offering for a course
class SectionOffering extends Equatable {
  final String sectionOfferingId;
  final String courseCode;
  final String semester;
  final String? facultySnn;
  final String? roomId;
  final String? slotId;
  final int? groupNumber;
  final String? academicYear;
  final String? sectionGroupId;

  const SectionOffering({
    required this.sectionOfferingId,
    required this.courseCode,
    required this.semester,
    this.facultySnn,
    this.roomId,
    this.slotId,
    this.groupNumber,
    this.academicYear,
    this.sectionGroupId,
  });

  factory SectionOffering.fromJson(Map<String, dynamic> json) {
    return SectionOffering(
      sectionOfferingId: json['sectionofferingid']?.toString() ?? '',
      courseCode: json['coursecode'] ?? '',
      semester: json['semester'] ?? '',
      facultySnn: json['facultysnn'],
      roomId: json['roomid']?.toString(),
      slotId: json['slotid']?.toString(),
      groupNumber: json['groupnumber'],
      academicYear: json['academicyear'],
      sectionGroupId: json['sectiongroupid']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        sectionOfferingId,
        courseCode,
        semester,
        facultySnn,
        roomId,
        slotId,
        groupNumber,
        academicYear,
        sectionGroupId,
      ];

  SectionOffering copyWith({
    String? facultySnn,
    String? roomId,
    String? slotId,
  }) {
    return SectionOffering(
      sectionOfferingId: sectionOfferingId,
      courseCode: courseCode,
      semester: semester,
      facultySnn: facultySnn ?? this.facultySnn,
      roomId: roomId ?? this.roomId,
      slotId: slotId ?? this.slotId,
      groupNumber: groupNumber,
      academicYear: academicYear,
      sectionGroupId: sectionGroupId,
    );
  }
}
