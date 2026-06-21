import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/models.dart';
import '../repositories/student_repository.dart';

// States
abstract class StudentsState extends Equatable {
  const StudentsState();

  @override
  List<Object?> get props => [];
}

class StudentsInitial extends StudentsState {}

class StudentsLoading extends StudentsState {}

class StudentsLoaded extends StudentsState {
  final List<Student> students;

  const StudentsLoaded(this.students);

  @override
  List<Object?> get props => [students];
}

class StudentsError extends StudentsState {
  final String message;

  const StudentsError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit (ViewModel in MVVM architecture)
class StudentsCubit extends Cubit<StudentsState> {
  final StudentRepository _repository = StudentRepository();

  StudentsCubit() : super(StudentsInitial());

  /// Load all students
  Future<void> loadStudents() async {
    try {
      emit(StudentsLoading());
      final students = await _repository.getStudents();
      emit(StudentsLoaded(students));
    } catch (e) {
      emit(StudentsError(e.toString()));
    }
  }

  /// Search students by query
  Future<void> searchStudents(String query) async {
    try {
      emit(StudentsLoading());
      final students = await _repository.searchStudents(query);
      emit(StudentsLoaded(students));
    } catch (e) {
      emit(StudentsError(e.toString()));
    }
  }

  /// Create new student
  Future<void> createStudent(Student student) async {
    try {
      emit(StudentsLoading());
      await _repository.createStudent(student);
      await loadStudents();
    } catch (e) {
      emit(StudentsError(e.toString()));
    }
  }

  /// Update existing student
  Future<void> updateStudent(String id, Student student) async {
    try {
      emit(StudentsLoading());
      await _repository.updateStudent(id, student);
      await loadStudents();
    } catch (e) {
      emit(StudentsError(e.toString()));
    }
  }

  /// Delete student
  Future<void> deleteStudent(String id) async {
    try {
      emit(StudentsLoading());
      await _repository.deleteStudent(id);
      await loadStudents();
    } catch (e) {
      emit(StudentsError(e.toString()));
    }
  }
}
