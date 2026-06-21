import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/models.dart';
import '../repositories/course_offering_repository.dart';

part 'semester_workflow_state.dart';

class SemesterWorkflowCubit extends Cubit<SemesterWorkflowState> {
  final CourseOfferingRepository _repository = CourseOfferingRepository();

  SemesterWorkflowCubit() : super(const SemesterWorkflowInitial());

  // --- Step 1: Open Courses ---
  Future<void> openCourses({
    required int level,
    required String major,
    required String academicYear,
    required String semester,
  }) async {
    emit(SemesterWorkflowLoading(
      currentStep: 1,
      message: 'Opening courses for Level $level...',
    ));

    try {
      // Step 1: open courses and get back the list of opened course codes
      final courseCodes = await _repository.openCoursesForLevel(
        level: level,
        major: major,
        academicYear: academicYear,
        semester: semester,
      );
      
      emit(SemesterWorkflowStep1Completed(
        level: level,
        major: major,
        academicYear: academicYear,
        semester: semester,
      ));
      
      // Step 2: only load offerings for those specific course codes
      await loadEmptyOfferings(semester, courseCodes);
    } catch (e) {
      emit(SemesterWorkflowError(
        currentStep: 1,
        message: e.toString(),
      ));
    }
  }

  // --- Step 2: Load & Update Empty Offerings ---
  Future<void> loadEmptyOfferings(String semester, List<String> courseCodes) async {
    emit(SemesterWorkflowLoading(
      currentStep: 2,
      message: 'Fetching empty offerings...',
    ));

    try {
      final lectures = await _repository.getEmptyLectureOfferings(semester, courseCodes);
      final sections = await _repository.getEmptySectionOfferings(semester, courseCodes);

      emit(SemesterWorkflowStep2Ready(
        semester: semester,
        courseCodes: courseCodes,
        emptyLectures: lectures,
        emptySections: sections,
      ));
    } catch (e) {
      emit(SemesterWorkflowError(
        currentStep: 2,
        message: e.toString(),
      ));
    }
  }

  void updateLectureLocal(String id, {String? doctorSnn, String? roomId, String? slotId}) {
    final currentState = state;
    if (currentState is SemesterWorkflowStep2Ready) {
      final updatedLectures = currentState.emptyLectures.map((l) {
        if (l.lectureOfferingId == id) {
          return l.copyWith(
            facultySnn: doctorSnn,
            roomId: roomId,
            slotId: slotId,
          );
        }
        return l;
      }).toList();

      emit(SemesterWorkflowStep2Ready(
        semester: currentState.semester,
        courseCodes: currentState.courseCodes,
        emptyLectures: updatedLectures,
        emptySections: currentState.emptySections,
      ));
    }
  }

  void updateSectionLocal(String id, {String? taSnn, String? roomId, String? slotId}) {
    final currentState = state;
    if (currentState is SemesterWorkflowStep2Ready) {
      final updatedSections = currentState.emptySections.map((s) {
        if (s.sectionOfferingId == id) {
          return s.copyWith(
            facultySnn: taSnn,
            roomId: roomId,
            slotId: slotId,
          );
        }
        return s;
      }).toList();

      emit(SemesterWorkflowStep2Ready(
        semester: currentState.semester,
        courseCodes: currentState.courseCodes,
        emptyLectures: currentState.emptyLectures,
        emptySections: updatedSections,
      ));
    }
  }

  Future<void> saveAssignments() async {
    final currentState = state;
    if (currentState is SemesterWorkflowStep2Ready) {
      emit(SemesterWorkflowLoading(
        currentStep: 2,
        message: 'Saving assignments to database...',
      ));

      try {
        for (final l in currentState.emptyLectures) {
          if (l.facultySnn != null || l.roomId != null || l.slotId != null) {
            await _repository.updateLectureOffering(
              l.lectureOfferingId,
              facultySnn: l.facultySnn,
              roomId: l.roomId,
              slotId: l.slotId,
            );
          }
        }

        for (final s in currentState.emptySections) {
          if (s.facultySnn != null || s.roomId != null || s.slotId != null) {
            await _repository.updateSectionOffering(
              s.sectionOfferingId,
              taSnn: s.facultySnn,
              roomId: s.roomId,
              slotId: s.slotId,
            );
          }
        }

        // Reload data to confirm and refresh the list (which will remove assigned offerings)
        await loadEmptyOfferings(currentState.semester, currentState.courseCodes);
      } catch (e) {
        emit(SemesterWorkflowError(
          currentStep: 2,
          message: e.toString(),
        ));
      }
    }
  }

  // --- Step 3: Generate Instances ---
  Future<void> generateInstances({
    required String academicYear,
    required String semester,
    required String startDate,
  }) async {
    emit(SemesterWorkflowLoading(
      currentStep: 3,
      message: 'Generating course instances...',
    ));

    try {
      await _repository.generateInstancesForSemester(
        academicYear,
        semester,
        startDate,
      );
      
      emit(const SemesterWorkflowCompleted());
    } catch (e) {
      emit(SemesterWorkflowError(
        currentStep: 3,
        message: e.toString(),
      ));
    }
  }
}
