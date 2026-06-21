import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../models/models.dart';
import '../repositories/course_offering_repository.dart';

// ==================== STATES ====================

abstract class CourseOfferingState extends Equatable {
  const CourseOfferingState();

  @override
  List<Object?> get props => [];
}

class CourseOfferingInitial extends CourseOfferingState {}

class CourseOfferingLoading extends CourseOfferingState {}

class CourseOfferingLoaded extends CourseOfferingState {
  final List<CourseOffering> offerings;
  final List<String> availableSemesters;
  final String? selectedSemester;

  const CourseOfferingLoaded({
    required this.offerings,
    required this.availableSemesters,
    this.selectedSemester,
  });

  @override
  List<Object?> get props => [offerings, availableSemesters, selectedSemester];

  CourseOfferingLoaded copyWith({
    List<CourseOffering>? offerings,
    List<String>? availableSemesters,
    String? selectedSemester,
    bool clearSemester = false,
  }) {
    return CourseOfferingLoaded(
      offerings: offerings ?? this.offerings,
      availableSemesters: availableSemesters ?? this.availableSemesters,
      selectedSemester:
          clearSemester ? null : (selectedSemester ?? this.selectedSemester),
    );
  }
}

class CourseOfferingError extends CourseOfferingState {
  final String message;

  const CourseOfferingError(this.message);

  @override
  List<Object?> get props => [message];
}

// ==================== CUBIT ====================

class CourseOfferingCubit extends Cubit<CourseOfferingState> {
  final CourseOfferingRepository _repository = CourseOfferingRepository();

  CourseOfferingCubit() : super(CourseOfferingInitial());

  /// Load all offered courses and available semesters
  Future<void> loadOfferedCourses() async {
    try {
      emit(CourseOfferingLoading());

      final offerings = await _repository.getOfferedCourses();
      final semesters = await _repository.getAvailableSemesters();

      emit(CourseOfferingLoaded(
        offerings: offerings,
        availableSemesters: semesters,
        selectedSemester: null,
      ));
    } catch (e) {
      emit(CourseOfferingError(e.toString()));
    }
  }

  /// Search by text query
  Future<void> searchOfferedCourses(String query) async {
    try {
      final currentState = state;
      List<String> semesters = [];
      if (currentState is CourseOfferingLoaded) {
        semesters = currentState.availableSemesters;
      }

      emit(CourseOfferingLoading());

      final offerings = await _repository.searchOfferedCourses(query);

      emit(CourseOfferingLoaded(
        offerings: offerings,
        availableSemesters: semesters,
        selectedSemester: null,
      ));
    } catch (e) {
      emit(CourseOfferingError(e.toString()));
    }
  }

  /// Filter by semester chip
  Future<void> filterBySemester(String semester) async {
    try {
      final currentState = state;
      List<String> semesters = [];
      if (currentState is CourseOfferingLoaded) {
        semesters = currentState.availableSemesters;
      }

      emit(CourseOfferingLoading());

      final offerings = await _repository.getOfferedCoursesBySemester(semester);

      emit(CourseOfferingLoaded(
        offerings: offerings,
        availableSemesters: semesters,
        selectedSemester: semester,
      ));
    } catch (e) {
      emit(CourseOfferingError(e.toString()));
    }
  }

  /// Clear semester filter and reload all
  Future<void> clearFilter() async {
    await loadOfferedCourses();
  }
}
