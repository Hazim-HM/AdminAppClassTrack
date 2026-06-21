part of 'semester_workflow_cubit.dart';

abstract class SemesterWorkflowState extends Equatable {
  const SemesterWorkflowState();

  @override
  List<Object?> get props => [];
}

class SemesterWorkflowInitial extends SemesterWorkflowState {
  const SemesterWorkflowInitial();
}

class SemesterWorkflowLoading extends SemesterWorkflowState {
  final int currentStep;
  final String message;

  const SemesterWorkflowLoading({required this.currentStep, required this.message});

  @override
  List<Object?> get props => [currentStep, message];
}

class SemesterWorkflowError extends SemesterWorkflowState {
  final int currentStep;
  final String message;

  const SemesterWorkflowError({required this.currentStep, required this.message});

  @override
  List<Object?> get props => [currentStep, message];
}

class SemesterWorkflowStep1Completed extends SemesterWorkflowState {
  final int level;
  final String major;
  final String academicYear;
  final String semester;

  const SemesterWorkflowStep1Completed({
    required this.level,
    required this.major,
    required this.academicYear,
    required this.semester,
  });

  @override
  List<Object?> get props => [level, major, academicYear, semester];
}

class SemesterWorkflowStep2Ready extends SemesterWorkflowState {
  final String semester;
  final List<String> courseCodes;
  final List<LectureOffering> emptyLectures;
  final List<SectionOffering> emptySections;

  const SemesterWorkflowStep2Ready({
    required this.semester,
    required this.courseCodes,
    required this.emptyLectures,
    required this.emptySections,
  });

  @override
  List<Object?> get props => [semester, courseCodes, emptyLectures, emptySections];
}

class SemesterWorkflowCompleted extends SemesterWorkflowState {
  const SemesterWorkflowCompleted();
}
