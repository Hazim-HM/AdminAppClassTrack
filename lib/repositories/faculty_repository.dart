import '../models/models.dart';
import '../services/faculty_service.dart';
import 'base_repository.dart';

/// Repository layer for Faculty entity
class FacultyRepository extends BaseRepository {
  final FacultyService _service = FacultyService();

  Future<List<Faculty>> getFaculty() async {
    try {
      return await _service.getAllFaculty();
    } catch (e) {
      throw handleError('Load faculty', e);
    }
  }

  Future<void> createFaculty(Faculty faculty) async {
    try {
      validateNotEmpty(faculty.fullName, 'Faculty name');
      if (faculty.email != null) {
        validateNotEmpty(faculty.email!, 'Faculty email');
      }
      if (faculty.facultysnn != null) {
        validateLength(faculty.facultysnn!, 'Faculty SSN', 14);
      }

      await _service.createFaculty(faculty);
    } catch (e) {
      throw handleError('Create faculty', e);
    }
  }

  Future<void> updateFaculty(String snn, Faculty faculty) async {
    try {
      validateNotEmpty(faculty.fullName, 'Faculty name');
      await _service.updateFaculty(snn, faculty);
    } catch (e) {
      throw handleError('Update faculty', e);
    }
  }

  Future<void> deleteFaculty(String snn) async {
    try {
      await _service.deleteFaculty(snn);
    } catch (e) {
      throw handleError('Delete faculty', e);
    }
  }

  Future<List<Faculty>> searchFaculty(String query) async {
    try {
      if (query.trim().isEmpty) return await getFaculty();
      return await _service.searchFaculty(query);
    } catch (e) {
      throw handleError('Search faculty', e);
    }
  }

  Future<int> getFacultyCount() async {
    try {
      return await _service.getFacultyCount();
    } catch (e) {
      throw handleError('Get faculty count', e);
    }
  }
}
