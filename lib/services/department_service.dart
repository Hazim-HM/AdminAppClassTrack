import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Department-related API calls
/// Handles all Supabase interactions for Department entity
class DepartmentService {
  /// Fetch all departments
  Future<List<Department>> getAllDepartments() async {
    final response = await supabase
        .from('department')
        .select()
        .order('depcode', ascending: true);
    
    return (response as List)
        .map((json) => Department.fromJson(json))
        .toList();
  }

  /// Get department by code
  Future<Department?> getDepartmentByCode(String code) async {
    final response = await supabase
        .from('department')
        .select()
        .eq('depcode', code)
        .single();
    
    return Department.fromJson(response);
  }

  /// Create new department
  Future<void> createDepartment(Department department) async {
    await supabase.from('department').insert(department.toJson());
  }

  /// Update existing department
  Future<void> updateDepartment(String code, Department department) async {
    await supabase
        .from('department')
        .update(department.toJson())
        .eq('depcode', code);
  }

  /// Delete department
  Future<void> deleteDepartment(String code) async {
    await supabase
        .from('department')
        .delete()
        .eq('depcode', code);
  }

  /// Search departments by query
  Future<List<Department>> searchDepartments(String query) async {
    final response = await supabase
        .from('department')
        .select()
        .or('depcode.ilike.%$query%,title.ilike.%$query%')
        .order('depcode', ascending: true);
    
    return (response as List)
        .map((json) => Department.fromJson(json))
        .toList();
  }

  /// Get total count of departments
  Future<int> getDepartmentCount() async {
    final response = await supabase
        .from('department')
        .select('depcode')
        .count();
    return response.count;
  }
}
