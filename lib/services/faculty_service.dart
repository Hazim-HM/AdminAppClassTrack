import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Faculty-related API calls
/// Handles all Supabase interactions for Faculty entity
class FacultyService {
  /// Fetch all faculty members
  Future<List<Faculty>> getAllFaculty() async {
    final response = await supabase
        .from('faculty')
        .select()
        .order('facultysnn', ascending: false);
    
    return (response as List)
        .map((json) => Faculty.fromJson(json))
        .toList();
  }

  /// Get faculty by SSN
  Future<Faculty?> getFacultyBySnn(String snn) async {
    final response = await supabase
        .from('faculty')
        .select()
        .eq('facultysnn', snn)
        .single();
    
    return Faculty.fromJson(response);
  }

  /// Create new faculty member
  Future<void> createFaculty(Faculty faculty) async {
    await supabase.from('faculty').insert(faculty.toJson());
  }

  /// Update existing faculty member
  Future<void> updateFaculty(String snn, Faculty faculty) async {
    await supabase
        .from('faculty')
        .update(faculty.toJson())
        .eq('facultysnn', snn);
  }

  /// Delete faculty member
  Future<void> deleteFaculty(String snn) async {
    await supabase
        .from('faculty')
        .delete()
        .eq('facultysnn', snn);
  }

  /// Search faculty by query
  Future<List<Faculty>> searchFaculty(String query) async {
    final response = await supabase
        .from('faculty')
        .select()
        .or('fullname.ilike.%$query%,email.ilike.%$query%,facultysnn.ilike.%$query%')
        .order('facultysnn', ascending: false);
    
    return (response as List)
        .map((json) => Faculty.fromJson(json))
        .toList();
  }

  /// Get total count of faculty
  Future<int> getFacultyCount() async {
    final response = await supabase
        .from('faculty')
        .select('facultysnn')
        .count();
    return response.count;
  }
}
