import '../models/models.dart';
import '../services/department_service.dart';
import 'base_repository.dart';

/// Repository layer for Department entity
class DepartmentRepository extends BaseRepository {
  final DepartmentService _service = DepartmentService();

  Future<List<Department>> getDepartments() async {
    try {
      return await _service.getAllDepartments();
    } catch (e) {
      throw handleError('Load departments', e);
    }
  }

  Future<void> createDepartment(Department department) async {
    try {
      validateNotEmpty(department.depCode, 'Department code');
      validateNotEmpty(department.title, 'Department title');
      
      await _service.createDepartment(department);
    } catch (e) {
      throw handleError('Create department', e);
    }
  }

  Future<void> updateDepartment(String code, Department department) async {
    try {
      validateNotEmpty(department.title, 'Department title');
      await _service.updateDepartment(code, department);
    } catch (e) {
      throw handleError('Update department', e);
    }
  }

  Future<void> deleteDepartment(String code) async {
    try {
      await _service.deleteDepartment(code);
    } catch (e) {
      throw handleError('Delete department', e);
    }
  }

  Future<List<Department>> searchDepartments(String query) async {
    try {
      if (query.trim().isEmpty) return await getDepartments();
      return await _service.searchDepartments(query);
    } catch (e) {
      throw handleError('Search departments', e);
    }
  }

  Future<int> getDepartmentCount() async {
    try {
      return await _service.getDepartmentCount();
    } catch (e) {
      throw handleError('Get department count', e);
    }
  }
}
