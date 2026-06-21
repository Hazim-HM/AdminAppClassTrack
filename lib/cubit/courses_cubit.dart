import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../core/constants.dart';
import '../models/models.dart';

// States
abstract class CoursesState extends Equatable {
  const CoursesState();
  
  @override
  List<Object?> get props => [];
}

class CoursesInitial extends CoursesState {}
class CoursesLoading extends CoursesState {}
class CoursesLoaded extends CoursesState {
  final List<Course> courses;
  
  const CoursesLoaded(this.courses);
  
  @override
  List<Object?> get props => [courses];
}
class CoursesError extends CoursesState {
  final String message;
  
  const CoursesError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Cubit
class CoursesCubit extends Cubit<CoursesState> {
  CoursesCubit() : super(CoursesInitial());

  Future<void> loadCourses() async {
    try {
      emit(CoursesLoading());
      final response = await supabase.from('course').select();
      final courses = (response as List).map((e) => Course.fromJson(e)).toList();
      emit(CoursesLoaded(courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> searchCourses(String query) async {
    try {
      emit(CoursesLoading());
      final response = await supabase
          .from('course')
          .select()
          .or('coursename.ilike.%$query%,coursecode.ilike.%$query%');
      final courses = (response as List).map((e) => Course.fromJson(e)).toList();
      emit(CoursesLoaded(courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> createCourse(Course course) async {
    try {
      emit(CoursesLoading());
      await supabase.from('course').insert(course.toJson());
      await loadCourses();
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> updateCourse(String code, Course course) async {
    try {
      emit(CoursesLoading());
      await supabase.from('course').update(course.toJson()).eq('coursecode', code);
      await loadCourses();
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> deleteCourse(String code) async {
    try {
      emit(CoursesLoading());
      await supabase.from('course').delete().eq('coursecode', code);
      await loadCourses();
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }
}