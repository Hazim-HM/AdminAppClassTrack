import '../core/constants.dart';
import '../models/models.dart';

/// Service layer for Teaching Assistant-related API calls
/// Handles all Supabase interactions for TA entity
class TAService {
  /// Fetch all teaching assistants
  Future<List<TA>> getAllTAs() async {
    final response = await supabase
        .from('ta')
        .select()
        .order('tasnn', ascending: false);
    
    return (response as List)
        .map((json) => TA.fromJson(json))
        .toList();
  }

  /// Get TA by SSN
  Future<TA?> getTABySnn(String snn) async {
    final response = await supabase
        .from('ta')
        .select()
        .eq('tasnn', snn)
        .single();
    
    return TA.fromJson(response);
  }

  /// Create new teaching assistant
  Future<void> createTA(TA ta) async {
    await supabase.from('ta').insert(ta.toJson());
  }

  /// Update existing teaching assistant
  Future<void> updateTA(String snn, TA ta) async {
    await supabase
        .from('ta')
        .update(ta.toJson())
        .eq('tasnn', snn);
  }

  /// Delete teaching assistant
  Future<void> deleteTA(String snn) async {
    await supabase
        .from('ta')
        .delete()
        .eq('tasnn', snn);
  }

  /// Search TAs by query
  Future<List<TA>> searchTAs(String query) async {
    final response = await supabase
        .from('ta')
        .select()
        .or('fullname.ilike.%$query%,email.ilike.%$query%,tasnn.ilike.%$query%')
        .order('tasnn', ascending: false);
    
    return (response as List)
        .map((json) => TA.fromJson(json))
        .toList();
  }

  /// Get total count of TAs
  Future<int> getTACount() async {
    final response = await supabase
        .from('ta')
        .select('tasnn')
        .count();
    return response.count;
  }
}
