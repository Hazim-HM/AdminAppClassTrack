import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../core/constants.dart';
import '../models/models.dart';

// States
abstract class DepartmentsState extends Equatable {
  const DepartmentsState();
  
  @override
  List<Object?> get props => [];
}

class DepartmentsInitial extends DepartmentsState {}
class DepartmentsLoading extends DepartmentsState {}
class DepartmentsLoaded extends DepartmentsState {
  final List<Department> departments;
  
  const DepartmentsLoaded(this.departments);
  
  @override
  List<Object?> get props => [departments];
}
class DepartmentsError extends DepartmentsState {
  final String message;
  
  const DepartmentsError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Cubit
class DepartmentsCubit extends Cubit<DepartmentsState> {
  DepartmentsCubit() : super(DepartmentsInitial());

  Future<void> loadDepartments() async {
    try {
      emit(DepartmentsLoading());
      final response = await supabase.from('department').select();
      final departments = (response as List).map((e) => Department.fromJson(e)).toList();
      emit(DepartmentsLoaded(departments));
    } catch (e) {
      emit(DepartmentsError(e.toString()));
    }
  }

  Future<void> searchDepartments(String query) async {
    try {
      emit(DepartmentsLoading());
      final response = await supabase
          .from('department')
          .select()
          .or('title.ilike.%$query%,depcode.ilike.%$query%');
      final departments = (response as List).map((e) => Department.fromJson(e)).toList();
      emit(DepartmentsLoaded(departments));
    } catch (e) {
      emit(DepartmentsError(e.toString()));
    }
  }

  Future<void> createDepartment(Department department) async {
    try {
      emit(DepartmentsLoading());
      await supabase.from('department').insert(department.toJson());
      await loadDepartments();
    } catch (e) {
      emit(DepartmentsError(e.toString()));
    }
  }

  Future<void> updateDepartment(String code, Department department) async {
    try {
      emit(DepartmentsLoading());
      await supabase.from('department').update(department.toJson()).eq('depcode', code);
      await loadDepartments();
    } catch (e) {
      emit(DepartmentsError(e.toString()));
    }
  }

  Future<void> deleteDepartment(String code) async {
    try {
      emit(DepartmentsLoading());
      await supabase.from('department').delete().eq('depcode', code);
      await loadDepartments();
    } catch (e) {
      emit(DepartmentsError(e.toString()));
    }
  }
}