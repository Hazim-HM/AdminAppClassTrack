import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../core/constants.dart';
import '../models/models.dart';

// States
abstract class FacultyState extends Equatable {
  const FacultyState();

  @override
  List<Object?> get props => [];
}

class FacultyInitial extends FacultyState {}

class FacultyLoading extends FacultyState {}

class FacultyLoaded extends FacultyState {
  final List<Faculty> faculty;

  const FacultyLoaded(this.faculty);

  @override
  List<Object?> get props => [faculty];
}

class FacultyError extends FacultyState {
  final String message;

  const FacultyError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class FacultyCubit extends Cubit<FacultyState> {
  FacultyCubit() : super(FacultyInitial());

  Future<void> loadFaculty() async {
    try {
      emit(FacultyLoading());
      final response = await supabase.from('faculty').select();
      final faculty = (response as List)
          .map((e) => Faculty.fromJson(e))
          .toList();
      emit(FacultyLoaded(faculty));
    } catch (e) {
      emit(FacultyError(e.toString()));
    }
  }

  Future<void> searchFaculty(String query) async {
    try {
      emit(FacultyLoading());
      final response = await supabase
          .from('faculty')
          .select()
          .or(
            'fullname.ilike.%$query%,facultysnn.ilike.%$query%,email.ilike.%$query%',
          );
      final faculty = (response as List)
          .map((e) => Faculty.fromJson(e))
          .toList();
      emit(FacultyLoaded(faculty));
    } catch (e) {
      emit(FacultyError(e.toString()));
    }
  }

  Future<void> createFaculty(Faculty faculty) async {
    try {
      emit(FacultyLoading());
      await supabase.from('faculty').insert(faculty.toJson());
      await loadFaculty();
    } catch (e) {
      emit(FacultyError(e.toString()));
    }
  }

  Future<void> updateFaculty(String id, Faculty faculty) async {
    try {
      emit(FacultyLoading());
      await supabase
          .from('faculty')
          .update(faculty.toJson())
          .eq('facultysnn', id);
      await loadFaculty();
    } catch (e) {
      emit(FacultyError(e.toString()));
    }
  }

  Future<void> deleteFaculty(String id) async {
    try {
      emit(FacultyLoading());
      await supabase.from('faculty').delete().eq('facultysnn', id);
      await loadFaculty();
    } catch (e) {
      emit(FacultyError(e.toString()));
    }
  }
}
